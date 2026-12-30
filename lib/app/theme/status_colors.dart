import 'package:material_ui/material_ui.dart';

/// Check-in / penalty status colours (docs/05 §2). Always pair these with an
/// icon and a label: colour alone must not carry meaning (docs/05 §1.3).
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const new({
    required this.approved,
    required this.pending,
    required this.rejected,
    required this.missed,
    required this.penalty,
  });

  static const light = StatusColors(
    approved: Color(0xFF0C6B47),
    pending: Color(0xFF85520A),
    rejected: Color(0xFFA50F3C),
    missed: Color(0xFF6A6478),
    penalty: Color(0xFF9F3A0C),
  );

  static const dark = StatusColors(
    approved: Color(0xFF6EE0AA),
    pending: Color(0xFFFFCB66),
    rejected: Color(0xFFFFA3B8),
    missed: Color(0xFFC9B3BC),
    penalty: Color(0xFFFFB07A),
  );

  final Color approved;
  final Color pending;
  final Color rejected;
  final Color missed;
  final Color penalty;

  @override
  StatusColors copyWith({
    Color? approved,
    Color? pending,
    Color? rejected,
    Color? missed,
    Color? penalty,
  }) => StatusColors(
    approved: approved ?? this.approved,
    pending: pending ?? this.pending,
    rejected: rejected ?? this.rejected,
    missed: missed ?? this.missed,
    penalty: penalty ?? this.penalty,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      approved: Color.lerp(approved, other.approved, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      rejected: Color.lerp(rejected, other.rejected, t)!,
      missed: Color.lerp(missed, other.missed, t)!,
      penalty: Color.lerp(penalty, other.penalty, t)!,
    );
  }
}
