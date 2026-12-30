import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/widgets/stamp.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// Stamps today's card when its proof is decided while the card is on the
/// screen (docs/05 §6): approved with bits of paper, rejected with a shake of
/// the head. Once per check-in and result, never for one that is decided
/// already, and not with reduced motion.
class ApprovalCelebration extends ConsumerStatefulWidget {
  const new({
    required this.checkIn,
    required this.child,
    this.keepsStamp = false,
    super.key,
  });

  /// Where the stamp rests, from the top right corner of the card.
  static const stampInset = Offset(6, 14);

  final CheckIn? checkIn;
  final Widget child;

  /// Whether the stamp stays in the corner. Also without an animation then.
  final bool keepsStamp;

  @override
  ConsumerState<ApprovalCelebration> createState() =>
      _ApprovalCelebrationState();
}

enum _Result {
  approved(Duration(milliseconds: 1400)),
  rejected(Duration(milliseconds: 950));

  new(this.duration);

  final Duration duration;

  static _Result? of(CheckIn? checkIn) => checkIn == null
      ? null
      : checkIn.status.isApproved
      ? approved
      : checkIn.status == CheckInStatus.rejected
      ? rejected
      : null;
}

class _ApprovalCelebrationState extends ConsumerState<ApprovalCelebration>
    with TickerProviderStateMixin {
  late final _play = AnimationController(vsync: this, value: 1)
    ..addStatusListener((status) {
      if (status.isCompleted && _isPlaying) setState(() => _isPlaying = false);
    });

  bool _isPlaying = false;

  /// Runs while the card catches up after it was covered: its data was paused,
  /// so what arrives then did not happen in front of the user.
  late final _catchingUp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  String? _id;
  _Result? _result;
  bool _isShown = true;

  @override
  void initState() {
    super.initState();
    _remember();
  }

  /// Whether nothing covers the card: no other route, tab or dialog.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isShown =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (isShown == _isShown) return;
    _isShown = isShown;
    if (isShown) {
      _catchingUp.forward(from: 0);
    } else {
      // No news any more when the card comes back.
      _isPlaying = false;
      _play.value = 1;
    }
  }

  @override
  void didUpdateWidget(ApprovalCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (id, before) = (_id, _result);
    _remember();
    final result = _result;
    final isNews = id != null && id == _id && result != before;
    if (!isNews ||
        result == null ||
        !_isShown ||
        _catchingUp.isAnimating ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    // Home and the challenge have a card each. An appeal can turn a rejection
    // into an approval, which is news again.
    final isFirst = ref
        .read(celebratedCheckInsProvider)
        .add(result == _Result.approved ? id : '$id:${result.name}');
    if (!isFirst) return;
    _isPlaying = true;
    _play
      ..duration = result.duration
      ..forward(from: 0);
  }

  void _remember() {
    _id = widget.checkIn?.id;
    _result = _Result.of(widget.checkIn);
  }

  @override
  void dispose() {
    _play.dispose();
    _catchingUp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Alive as long as a card that may add to it.
    ref.watch(celebratedCheckInsProvider);
    final l10n = AppLocalizations.of(context);
    final status = statusColorsOf(context);
    final ticket = TicketColors.of(context);
    final result = _result;
    final isApproved = result == _Result.approved;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        // Only transforms change from frame to frame: the card and the stamp
        // are painted once, in layers of their own.
        AnimatedBuilder(
          animation: _play,
          builder: (_, child) => Transform(
            transform: _shake(result),
            alignment: .center,
            child: child,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.passthrough,
            children: [
              RepaintBoundary(child: widget.child),
              if (result != null && (_isPlaying || widget.keepsStamp))
                Positioned.fill(
                  child: IgnorePointer(
                    child: Flow(
                      clipBehavior: Clip.none,
                      delegate: _Slam(
                        _play,
                        milliseconds: result.duration.inMilliseconds,
                        rests: widget.keepsStamp,
                      ),
                      children: [
                        Stamp(
                          icon: isApproved
                              ? Icons.check_rounded
                              : Icons.close_rounded,
                          label: isApproved
                              ? l10n.stampApproved
                              : l10n.stampRejected,
                          color: isApproved ? status.approved : status.rejected,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_isPlaying && isApproved)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  key: const Key('approval-celebration'),
                  painter: _PaperBits(_play, [
                    ticket.onGround,
                    ticket.invite,
                    ticket.navAccent,
                    status.approved,
                    const Color(0xFFFFD23F),
                  ]),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The blow of an approval, or the "no" of a rejection.
  Matrix4 _shake(_Result? result) {
    final matrix = Matrix4.identity();
    if (!_isPlaying || result == null) return matrix;
    final ms = _play.value * result.duration.inMilliseconds - _impact;
    final isApproved = result == _Result.approved;
    final t = ms / (isApproved ? 340 : 480);
    if (t <= 0 || t >= 1) return matrix;
    // Swings out like a spring.
    final fading = (1 - t) * (1 - t);
    if (isApproved) {
      return matrix
        ..translateByDouble(0, 13 * fading * sin(pi * 3 * t), 0, 1)
        ..rotateZ(0.022 * fading * sin(pi * 4 * t));
    }
    return matrix..translateByDouble(-20 * fading * sin(pi * 6 * t), 0, 0, 1);
  }
}

/// When the stamp hits the paper, in milliseconds.
const _impact = 265;

/// Brings the stamp down on the middle of the card, holds it there and puts it
/// into the corner, or lets it fade. Paints only: the stamp itself stays as it
/// is.
class _Slam extends FlowDelegate {
  new(this.play, {required this.milliseconds, required this.rests})
    : super(repaint: play);

  static const double _tilt = -9 * pi / 180;
  static const _falls = Cubic(0.6, 0, 0.9, 0.6);

  final Animation<double> play;
  final int milliseconds;
  final bool rests;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(Stamp.size);

  @override
  void paintChildren(FlowPaintingContext context) {
    final size = context.size;
    const inset = ApprovalCelebration.stampInset;
    final corner = Offset(
      size.width - inset.dx - Stamp.size.width / 2,
      inset.dy + Stamp.size.height / 2,
    );
    // Above the middle of a tall card, and never larger than the card.
    final middle = Offset(size.width / 2, min(size.height / 2, 130));
    final big = min(
      min(1.8, size.width * 0.8 / Stamp.size.width),
      max(1, size.height / Stamp.size.height * 0.8),
    ).toDouble();
    double part(double from, double to, [Curve curve = Curves.linear]) =>
        curve.transform(
          ((play.value * milliseconds - from) / (to - from)).clamp(0.0, 1.0),
        );
    final fall = part(0, _impact.toDouble(), _falls);
    // Paper gives way a little and comes back.
    final squeeze = sin(pi * part(_impact.toDouble(), _impact + 120)) * 0.07;
    final leave = part(520, 800, Curves.easeInOutCubic);
    final at = Offset.lerp(
      Offset.lerp(middle.translate(0, -30), middle, fall),
      rests ? corner : middle,
      leave,
    )!;
    final scale = rests
        ? _mix(_mix(big * 1.75, big, fall) * (1 - squeeze), 1, leave)
        : _mix(big * 1.75, big, fall) * (1 - squeeze);
    context.paintChild(
      0,
      transform: Matrix4.translationValues(at.dx, at.dy, 0)
        ..rotateZ(_mix(_tilt * 2.9, _tilt, fall))
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(
          -Stamp.size.width / 2,
          -Stamp.size.height / 2,
          0,
          1,
        ),
      opacity: rests
          ? min(1, fall * 1.6)
          : min(1, fall * 1.6) * (1 - part(620, 900)),
    );
  }

  static double _mix(double from, double to, double t) =>
      from + (to - from) * t;

  @override
  bool shouldRepaint(_Slam old) =>
      old.play != play ||
      old.milliseconds != milliseconds ||
      old.rests != rests;

  @override
  bool shouldRelayout(_Slam old) => false;
}

typedef _Bit = ({
  double angle,
  double speed,
  double spin,
  double size,
  double start,
});

/// Bits of paper that jump up from where the stamp hits, turn over and fall.
class _PaperBits extends CustomPainter {
  new(this.play, this.colors) : super(repaint: play);

  static const _count = 28;

  /// The same every time; set up once.
  static final List<_Bit> _bits = () {
    final random = Random(11);
    return [
      for (var i = 0; i < _count; i++)
        (
          angle: -pi / 2 + (random.nextDouble() - 0.5) * pi * 1.25,
          speed: 210 + random.nextDouble() * 260,
          spin: (random.nextDouble() - 0.5) * 16,
          size: 5 + random.nextDouble() * 5,
          start: random.nextDouble() * pi,
        ),
    ];
  }();

  final Animation<double> play;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = _Result.approved.duration.inMilliseconds;
    final seconds = (play.value * total - _impact) / 1000;
    if (seconds <= 0) return;
    final life = seconds * 1000 / (total - _impact);
    final alpha = (1 - (life - 0.6) / 0.4).clamp(0.0, 1.0);
    final from = Offset(size.width / 2, min(size.height / 2, 130));
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      final bit = _bits[i];
      // Air slows it down sideways, and it falls.
      final reach = bit.speed * (1 - exp(-2.2 * seconds)) / 2.2;
      final turned = bit.start + bit.spin * seconds;
      canvas
        ..save()
        ..translate(
          from.dx + cos(bit.angle) * reach * 1.5,
          from.dy + sin(bit.angle) * reach + 260 * seconds * seconds,
        )
        ..rotate(turned)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: bit.size,
            // Turning over makes it look thin.
            height: bit.size * 1.6 * (0.25 + 0.75 * cos(turned * 1.7).abs()),
          ),
          paint..color = colors[i % colors.length].withValues(alpha: alpha),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PaperBits old) => old.play != play;
}
