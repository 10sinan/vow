import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/services/check_in_limits.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';

/// An error below the field it belongs to.
class PhotoErrorText extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

/// The photos of a form as tiles, with the button that adds one.
class PhotoGrid extends StatelessWidget {
  const new({
    required this.photos,
    required this.isPreparing,
    required this.isLocked,
    required this.pathOf,
    required this.onRemove,
    required this.onAdd,
    this.isRoomy = false,
    super.key,
  });

  static const _size = 104.0;
  static const _roomyHeight = 168.0;

  final List<ProofPhoto> photos;
  final bool isPreparing;

  /// While the photos are on their way nothing is taken out or added.
  final bool isLocked;

  /// Where a photo that is stored already is found.
  final String Function(String mediaId) pathOf;
  final ValueChanged<String> onRemove;
  final VoidCallback onAdd;

  /// Whether the place for the first photo takes the whole width.
  final bool isRoomy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final count = photos.length;
    if (isRoomy && photos.isEmpty) {
      return isPreparing
          ? Semantics(
              label: l10n.photoPreparing,
              child: const Skeleton(
                key: Key('photo-preparing'),
                height: _roomyHeight,
                radius: AppRadius.card,
              ),
            )
          : _FirstPhoto(onAdd: isLocked ? null : onAdd);
    }
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (i, photo) in photos.indexed)
          SizedBox.square(
            dimension: _size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  image: true,
                  label: l10n.photoIndex(i + 1, count),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    child: switch (photo) {
                      NewPhoto(:final photo) => Image.memory(
                        photo.jpeg,
                        fit: BoxFit.cover,
                        cacheWidth: 320,
                        excludeFromSemantics: true,
                      ),
                      SavedPhoto(:final mediaId) => ProofImage(
                        pathOf(mediaId),
                        isSmall: true,
                      ),
                    },
                  ),
                ),
                if (!isLocked)
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: IconButton.filledTonal(
                      key: Key('photo-remove-${photo.mediaId}'),
                      tooltip: l10n.photoRemove,
                      onPressed: () => onRemove(photo.mediaId),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
              ],
            ),
          ),
        if (isPreparing)
          Semantics(
            label: l10n.photoPreparing,
            child: const Skeleton(
              key: Key('photo-preparing'),
              height: _size,
              width: _size,
              radius: AppRadius.button,
            ),
          )
        else if (count < CheckInLimits.maxPhotos)
          SizedBox.square(
            dimension: _size,
            child: OutlinedButton(
              key: const Key('photo-add'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
              ),
              onPressed: isLocked ? null : onAdd,
              child: Icon(
                Icons.add_a_photo_rounded,
                size: 32,
                color: scheme.primary,
                semanticLabel: l10n.photoAdd,
              ),
            ),
          ),
      ],
    );
  }
}

/// The place for the first photo.
class _FirstPhoto extends StatelessWidget {
  const new({required this.onAdd});

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = TicketColors.of(context);
    final theme = Theme.of(context);
    return OutlinedButton(
      key: const Key('photo-add'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(PhotoGrid._roomyHeight),
        padding: const EdgeInsets.all(AppSpacing.md),
        backgroundColor: colors.secondPaper,
        side: BorderSide(color: colors.perforation, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      onPressed: onAdd,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Icon(
            Icons.add_a_photo_rounded,
            size: 48,
            color: theme.colorScheme.primary,
          ),
          Text(
            AppLocalizations.of(context).photoAdd,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}

/// The progress of an upload, with the way to stop it.
class UploadProgress extends StatelessWidget {
  const new({required this.progress, required this.onCancel, super.key});

  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        LinearProgressIndicator(value: progress),
        Semantics(
          liveRegion: true,
          child: Text(l10n.photoUploading((progress * 100).round())),
        ),
        OutlinedButton(
          key: const Key('upload-cancel'),
          onPressed: onCancel,
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

/// Camera or gallery; `null` if the user backs out.
Future<ProofSource?> askProofSource(BuildContext context) =>
    showModalBottomSheet<ProofSource>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (source, icon, label) in [
                  (
                    ProofSource.camera,
                    Icons.photo_camera_rounded,
                    l10n.photoCamera,
                  ),
                  (
                    ProofSource.gallery,
                    Icons.photo_library_rounded,
                    l10n.photoGallery,
                  ),
                ])
                  ListTile(
                    key: Key('photo-${source.name}'),
                    leading: Icon(icon),
                    title: Text(label),
                    onTap: () => Navigator.of(context).pop(source),
                  ),
              ],
            ),
          ),
        );
      },
    );
