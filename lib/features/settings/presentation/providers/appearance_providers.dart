import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/storage/preferences_provider.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/profile/data/profile_data_providers.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';

part 'appearance_providers.g.dart';

/// The app's languages; also the values `users.locale` accepts.
enum AppLanguage {
  tr('Türkçe'),
  en('English');

  new(this.nativeName);

  /// Always shown in the language itself.
  final String nativeName;

  static AppLanguage? parse(String? code) => values.asNameMap()[code];
}

/// Theme choice, kept on the device (BR-11).
@Riverpod(keepAlive: true)
class ThemeModeSetting extends _$ThemeModeSetting {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() =>
      ThemeMode.values.asNameMap()[ref
          .watch(sharedPreferencesProvider)
          .getString(_key)] ??
      ThemeMode.system;

  Future<void> choose(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

/// Language choice, kept on the device; `null` follows the device (BR-11).
@Riverpod(keepAlive: true)
class LanguageSetting extends _$LanguageSetting {
  static const _key = 'language';

  @override
  AppLanguage? build() =>
      AppLanguage.parse(ref.watch(sharedPreferencesProvider).getString(_key));

  Future<void> choose(AppLanguage? language) async {
    state = language;
    final preferences = ref.read(sharedPreferencesProvider);
    language == null
        ? await preferences.remove(_key)
        : await preferences.setString(_key, language.name);
  }
}

/// The device language if supported, otherwise Turkish (docs/05 §7).
@Riverpod(keepAlive: true)
AppLanguage deviceLanguage(Ref ref) =>
    AppLanguage.parse(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    ) ??
    AppLanguage.tr;

/// Tells the server which language to send notifications in (BR-11).
///
/// Runs when a session starts and when the language is changed here, not when
/// `users.locale` changes: two devices with different languages would keep
/// overwriting each other. If the write fails, the next start repeats it.
@Riverpod(keepAlive: true)
class LanguageSync extends _$LanguageSync {
  Future<void> _queue = Future.value();

  /// The user and the language last sent; `users.locale` lags behind it.
  (String, String)? _sent;

  @override
  void build() {
    final uid = ref.watch(activeUidProvider);
    final chosen = ref.watch(languageSettingProvider);
    if (uid == null) {
      _sent = null;
      return;
    }
    final language = chosen?.name ?? ref.read(deviceLanguageProvider).name;
    final sent = _sent;
    final current = sent != null && sent.$1 == uid
        ? sent.$2
        : ref.read(activeUserProvider)?.locale;
    if (current == language) return;
    final next = _sent = (uid, language);
    final repository = ref.read(profileRepositoryProvider);
    // In order, so that the latest choice is the one that stays.
    _queue = _queue.then((_) async {
      final result = await repository.updateProfile(
        uid,
        ProfileUpdate(locale: language),
      );
      if (!result.isSuccess && _sent == next) _sent = null;
    });
  }
}
