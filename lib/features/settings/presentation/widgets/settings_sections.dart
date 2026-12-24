import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/profile/presentation/providers/profile_controllers.dart';
import 'package:vow/features/settings/presentation/providers/appearance_providers.dart';

class SettingsHeader extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class NotificationSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs =
        ref.watch(notificationPrefsControllerProvider) ??
        ref.watch(activeUserProvider.select((u) => u?.notificationPrefs));

    Future<void> change(
      NotificationPrefs Function(NotificationPrefs) edit,
    ) async {
      final failure = await ref
          .read(notificationPrefsControllerProvider.notifier)
          .change(edit);
      if (failure != null && context.mounted) {
        showSnack(context, failureMessage(l10n, failure));
      }
    }

    Widget toggle(
      String key,
      String title,
      String subtitle, {
      required bool? value,
      required NotificationPrefs Function(NotificationPrefs, bool) edit,
    }) => SwitchListTile(
      key: Key('pref-$key'),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value ?? true,
      onChanged: value == null ? null : (on) => change((p) => edit(p, on)),
    );

    return Column(
      children: [
        toggle(
          'reminders',
          l10n.prefReminders,
          l10n.prefRemindersBody,
          value: prefs?.reminders,
          edit: (p, on) => p.copyWith(reminders: on),
        ),
        toggle(
          'reviews',
          l10n.prefReviews,
          l10n.prefReviewsBody,
          value: prefs?.reviews,
          edit: (p, on) => p.copyWith(reviews: on),
        ),
        toggle(
          'social',
          l10n.prefSocial,
          l10n.prefSocialBody,
          value: prefs?.social,
          edit: (p, on) => p.copyWith(social: on),
        ),
        toggle(
          'penalties',
          l10n.prefPenalties,
          l10n.prefPenaltiesBody,
          value: prefs?.penalties,
          edit: (p, on) => p.copyWith(penalties: on),
        ),
      ],
    );
  }
}

class AppearanceSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _ChoiceTile<ThemeMode>(
          key: const Key('settings-theme'),
          icon: Icons.palette_rounded,
          title: l10n.themeLabel,
          selected: ref.watch(themeModeSettingProvider),
          options: {
            ThemeMode.system: l10n.themeSystem,
            ThemeMode.light: l10n.themeLight,
            ThemeMode.dark: l10n.themeDark,
          },
          onChosen: ref.read(themeModeSettingProvider.notifier).choose,
        ),
        _ChoiceTile<AppLanguage?>(
          key: const Key('settings-language'),
          icon: Icons.language_rounded,
          title: l10n.languageLabel,
          selected: ref.watch(languageSettingProvider),
          options: {
            null: l10n.languageDevice,
            for (final language in AppLanguage.values)
              language: language.nativeName,
          },
          onChosen: ref.read(languageSettingProvider.notifier).choose,
        ),
      ],
    );
  }
}

/// Shows the current choice and opens the options in a dialog.
class _ChoiceTile<T> extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.selected,
    required this.options,
    required this.onChosen,
    super.key,
  });

  final IconData icon;
  final String title;
  final T selected;
  final Map<T, String> options;
  final Future<void> Function(T) onChosen;

  Future<void> _open(BuildContext context) async {
    // Wrapped, because `null` is itself an option.
    final choice = await showDialog<(T,)>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          for (final MapEntry(key: value, value: label) in options.entries)
            Semantics(
              selected: value == selected,
              child: ListTile(
                title: Text(label),
                trailing: value == selected
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(context).pop((value,)),
              ),
            ),
        ],
      ),
    );
    if (choice != null) await onChosen(choice.$1);
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(options[selected]!),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => _open(context),
  );
}
