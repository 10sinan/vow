import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/providers/proof_image_providers.dart';

/// A stored photo, filling the space it is given. Offers a retry in its place
/// if it does not open.
class ProofImage extends ConsumerWidget {
  const new(
    this.path, {
    this.label,
    this.fit = BoxFit.cover,
    this.isSmall = false,
    super.key,
  });

  final String path;

  /// For screen readers; without one the photo is left out.
  final String? label;
  final BoxFit fit;

  /// Decoded for a thumbnail, and without a text if it does not open.
  final bool isSmall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photo = ref.watch(proofImageProvider(path));
    void retry() => ref.invalidate(proofImageProvider(path));
    final failed = Center(
      child: isSmall
          ? IconButton(
              tooltip: l10n.retry,
              onPressed: retry,
              icon: const Icon(Icons.broken_image_rounded),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.broken_image_rounded),
                Text(l10n.photoFailed, textAlign: TextAlign.center),
                TextButton(onPressed: retry, child: Text(l10n.retry)),
              ],
            ),
    );
    final bytes = photo.value;
    if (bytes == null) {
      return photo.isLoading
          ? const Skeleton(height: double.infinity, radius: 0)
          : failed;
    }
    return Image.memory(
      bytes,
      fit: fit,
      cacheWidth: isSmall ? 320 : null,
      gaplessPlayback: true,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      errorBuilder: (_, _, _) => failed,
    );
  }
}

/// The photos of a check-in to swipe through; a tap enlarges one.
class ProofGallery extends ConsumerStatefulWidget {
  const new({
    required this.checkIn,
    required this.name,
    required this.day,
    super.key,
  });

  final CheckIn checkIn;

  /// Whose and which day, for screen readers.
  final String name;
  final String day;

  @override
  ConsumerState<ProofGallery> createState() => _ProofGalleryState();
}

class _ProofGalleryState extends ConsumerState<ProofGallery> {
  int _shown = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = widget.checkIn;
    final media = ref.watch(proofMediaProvider(c.challengeId, c.id)).value;
    final count = c.mediaIds.length;
    if (count == 0) return const SizedBox.shrink();
    // The player may have taken photos out meanwhile.
    final shown = _shown < count ? _shown : count - 1;
    final fromGallery = media?.any(
      (m) => m.id == c.mediaIds[shown] && m.source == ProofSource.gallery,
    );
    String label(int i) =>
        l10n.photoLabel(widget.name, widget.day, i + 1, count);
    // Not more than most of the screen, so that the text below is seen.
    final height = MediaQuery.sizeOf(context).height * 0.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: SizedBox(
              height: height,
              child: PageView.builder(
                key: const Key('proof-gallery'),
                itemCount: count,
                onPageChanged: (i) => setState(() => _shown = i),
                itemBuilder: (context, i) {
                  final path = c.photoPath(c.mediaIds[i]);
                  return Semantics(
                    button: true,
                    onTapHint: l10n.photoEnlarge,
                    child: GestureDetector(
                      key: Key('photo-${c.mediaIds[i]}'),
                      onTap: () => unawaited(_enlarge(context, path, label(i))),
                      child: ProofImage(
                        path,
                        label: label(i),
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxs),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (count > 1) Text(l10n.photoIndex(shown + 1, count)),
              if (fromGallery ?? false)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xxs,
                  children: [
                    const Icon(Icons.photo_library_rounded, size: 18),
                    Flexible(child: Text(l10n.photoFromGallery)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _enlarge(BuildContext context, String path, String label) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => Scaffold(
            key: const Key('photo-large'),
            appBar: AppBar(),
            body: InteractiveViewer(
              maxScale: 6,
              child: SizedBox.expand(
                child: ProofImage(path, label: label, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      );
}
