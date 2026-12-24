import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';
import 'package:vow/features/profile/presentation/providers/avatar_controller.dart';

enum _Choice { camera, gallery, remove }

/// The avatar with everything needed to change it (BR-02). See
/// [AvatarController] for [attach].
class AvatarEditor extends ConsumerStatefulWidget {
  const new({
    required this.name,
    required this.attach,
    this.photoUrl,
    this.enabled = true,
    super.key,
  });

  final String name;
  final bool attach;
  final String? photoUrl;
  final bool enabled;

  @override
  ConsumerState<AvatarEditor> createState() => _AvatarEditorState();
}

class _AvatarEditorState extends ConsumerState<AvatarEditor> {
  AvatarControllerProvider get _provider =>
      avatarControllerProvider(attach: widget.attach);

  @override
  void initState() {
    super.initState();
    unawaited(_recoverPhoto());
  }

  Future<void> _recoverPhoto() async {
    final photo = await ref.read(lostAvatarProvider.notifier).take();
    if (photo != null && mounted) {
      await ref.read(_provider.notifier).use(photo);
    }
  }

  Future<void> _change({required bool canRemove}) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<_Choice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (choice, icon, label) in [
                (_Choice.camera, Icons.photo_camera_rounded, l10n.photoCamera),
                (
                  _Choice.gallery,
                  Icons.photo_library_rounded,
                  l10n.photoGallery,
                ),
                if (canRemove)
                  (_Choice.remove, Icons.delete_rounded, l10n.photoRemove),
              ])
                ListTile(
                  key: Key('photo-${choice.name}'),
                  leading: Icon(icon),
                  title: Text(label),
                  onTap: () => Navigator.of(context).pop(choice),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final controller = ref.read(_provider.notifier);
    switch (choice) {
      case _Choice.camera:
        await controller.pick(AvatarSource.camera);
      case _Choice.gallery:
        await controller.pick(AvatarSource.gallery);
      case _Choice.remove:
        final confirmed = await confirmDestructive(
          context,
          title: l10n.photoRemoveTitle,
          body: l10n.photoRemoveBody,
          action: l10n.photoRemove,
        );
        if (confirmed) await controller.remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(_provider);
    final hasPhoto = state.photo != null || widget.photoUrl != null;
    final failure = state.failure;
    final percent = (state.progress * 100).round();
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            UserAvatar(
              name: widget.name,
              photo: state.photo,
              photoUrl: widget.photoUrl,
              radius: 48,
            ),
            if (state.isBusy)
              SizedBox.square(
                dimension: 104,
                child: CircularProgressIndicator(
                  value: state.phase == AvatarPhase.uploading
                      ? state.progress
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (state.isBusy) ...[
          Semantics(
            liveRegion: true,
            child: Text(switch (state.phase) {
              AvatarPhase.uploading => l10n.photoUploading(percent),
              AvatarPhase.saving => l10n.photoSaving,
              _ => l10n.photoPreparing,
            }),
          ),
          if (state.phase == AvatarPhase.uploading)
            TextButton(
              key: const Key('photo-cancel'),
              onPressed: () => ref.read(_provider.notifier).cancel(),
              child: Text(l10n.cancel),
            ),
        ] else ...[
          if (failure != null)
            Text(
              failure is ValidationFailure
                  ? l10n.photoInvalid
                  : failureMessage(l10n, failure),
              key: const Key('photo-error'),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error),
            ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              if (state.canRetry)
                TextButton(
                  key: const Key('photo-retry'),
                  onPressed: widget.enabled
                      ? () => ref.read(_provider.notifier).retry()
                      : null,
                  child: Text(l10n.retry),
                ),
              TextButton.icon(
                key: const Key('photo-change'),
                onPressed: widget.enabled
                    ? () => _change(canRemove: hasPhoto)
                    : null,
                icon: const Icon(Icons.photo_camera_rounded),
                label: Text(hasPhoto ? l10n.photoChange : l10n.photoAdd),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
