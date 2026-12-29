import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_router.dart';
import 'package:vow/app/router/root_messenger.dart';
import 'package:vow/app/theme/app_theme.dart';
import 'package:vow/features/profile/presentation/providers/avatar_controller.dart';
import 'package:vow/features/settings/presentation/providers/appearance_providers.dart';

/// Root widget. Must sit under a `ProviderScope` (see `bootstrap`).
class VowApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..listen(languageSyncProvider, (_, _) {})
      // Android hands a photo over only once, right after a restart.
      ..listen(lostAvatarProvider, (_, _) {});
    final language = ref.watch(languageSettingProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeSettingProvider),
      locale: language == null ? null : Locale(language.name),
      routerConfig: ref.watch(appRouterProvider),
      scaffoldMessengerKey: ref.watch(rootMessengerKeyProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      // Chosen language, or the device language if supported, otherwise Turkish (docs/05 §7).
      localeResolutionCallback: (locale, supported) => supported.firstWhere(
        (l) => l.languageCode == locale?.languageCode,
        orElse: () => const Locale('tr'),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
