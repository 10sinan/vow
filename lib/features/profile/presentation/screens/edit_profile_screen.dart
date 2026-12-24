import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/value_objects/display_name.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/timezone_picker.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/profile/domain/value_objects/bio.dart';
import 'package:vow/features/profile/presentation/providers/profile_controllers.dart';
import 'package:vow/features/profile/presentation/widgets/avatar_editor.dart';
import 'package:vow/features/profile/presentation/widgets/profile_header.dart';

/// Edits the photo (saved right away) and the profile fields (saved together).
class EditProfileScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(activeUserProvider);
    return Scaffold(
      key: const Key('edit-profile'),
      appBar: AppBar(title: Text(AppLocalizations.of(context).profileEdit)),
      body: user == null ? const ProfileSkeleton() : _Form(user: user),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const new({required this.user});

  final AppUser user;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.displayName);
  late final _bio = TextEditingController(text: widget.user.bio);
  final _nameFocus = FocusNode();
  final _bioFocus = FocusNode();
  late String _timezone = widget.user.timezone;
  late final AppUser _original;

  @override
  void initState() {
    super.initState();
    _original = widget.user;
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _nameFocus.dispose();
    _bioFocus.dispose();
    super.dispose();
  }

  String? _validateBio(AppLocalizations l10n, String? value) =>
      Bio.isValid(value) ? null : l10n.validationBioLength;

  Future<void> _pickTimezone() async {
    final picked = await showTimezonePicker(context, selected: _timezone);
    if (picked != null && mounted) setState(() => _timezone = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final valid = validateAndFocus(_form, [
      (_nameFocus, () => AuthValidators.displayName(l10n, _name.text)),
      (_bioFocus, () => _validateBio(l10n, _bio.text)),
    ]);
    if (!valid) return;
    final saved = await ref
        .read(editProfileControllerProvider.notifier)
        .save(
          original: _original,
          displayName: _name.text,
          bio: _bio.text,
          timezone: _timezone,
        );
    if (!mounted || !saved) return;
    showSnack(context, l10n.profileSaved);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(editProfileControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSnack(context, failureMessage(l10n, error));
      }
    });
    final loading = ref.watch(editProfileControllerProvider).isLoading;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AvatarEditor(
          name: widget.user.displayName,
          photoUrl: widget.user.photoUrl,
          attach: true,
        ),
        const SizedBox(height: AppSpacing.md),
        Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                key: const Key('edit-display-name'),
                controller: _name,
                focusNode: _nameFocus,
                enabled: !loading,
                maxLength: DisplayName.maxLength,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.displayNameLabel),
                validator: (v) => AuthValidators.displayName(l10n, v),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('edit-bio'),
                controller: _bio,
                focusNode: _bioFocus,
                enabled: !loading,
                maxLength: Bio.maxLength,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.bioLabel),
                validator: (v) => _validateBio(l10n, v),
              ),
            ],
          ),
        ),
        ListTile(
          key: const Key('edit-timezone'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.public_rounded),
          title: Text(l10n.timezoneLabel),
          subtitle: Text(_timezone),
          trailing: const Icon(Icons.chevron_right_rounded),
          enabled: !loading,
          onTap: _pickTimezone,
        ),
        const SizedBox(height: AppSpacing.lg),
        SubmitButton(
          key: const Key('edit-save'),
          label: l10n.save,
          loading: loading,
          onPressed: _save,
        ),
      ],
    );
  }
}
