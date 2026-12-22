// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appearance_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Theme choice, kept on the device (BR-11).

@ProviderFor(ThemeModeSetting)
final themeModeSettingProvider = ThemeModeSettingProvider._();

/// Theme choice, kept on the device (BR-11).
final class ThemeModeSettingProvider
    extends $NotifierProvider<ThemeModeSetting, ThemeMode> {
  /// Theme choice, kept on the device (BR-11).
  ThemeModeSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeSettingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeSettingHash();

  @$internal
  @override
  ThemeModeSetting create() => ThemeModeSetting();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$themeModeSettingHash() => r'ecf6fd54240d2bb29f0dbb92ee736bdb36f23557';

/// Theme choice, kept on the device (BR-11).

abstract class _$ThemeModeSetting extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Language choice, kept on the device; `null` follows the device (BR-11).

@ProviderFor(LanguageSetting)
final languageSettingProvider = LanguageSettingProvider._();

/// Language choice, kept on the device; `null` follows the device (BR-11).
final class LanguageSettingProvider
    extends $NotifierProvider<LanguageSetting, AppLanguage?> {
  /// Language choice, kept on the device; `null` follows the device (BR-11).
  LanguageSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'languageSettingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$languageSettingHash();

  @$internal
  @override
  LanguageSetting create() => LanguageSetting();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLanguage? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLanguage?>(value),
    );
  }
}

String _$languageSettingHash() => r'01373d6abfdb0e073ffb0c650cb6072c3b278e24';

/// Language choice, kept on the device; `null` follows the device (BR-11).

abstract class _$LanguageSetting extends $Notifier<AppLanguage?> {
  AppLanguage? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLanguage?, AppLanguage?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLanguage?, AppLanguage?>,
              AppLanguage?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The device language if supported, otherwise Turkish (docs/05 §7).

@ProviderFor(deviceLanguage)
final deviceLanguageProvider = DeviceLanguageProvider._();

/// The device language if supported, otherwise Turkish (docs/05 §7).

final class DeviceLanguageProvider
    extends $FunctionalProvider<AppLanguage, AppLanguage, AppLanguage>
    with $Provider<AppLanguage> {
  /// The device language if supported, otherwise Turkish (docs/05 §7).
  DeviceLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLanguageHash();

  @$internal
  @override
  $ProviderElement<AppLanguage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLanguage create(Ref ref) {
    return deviceLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLanguage>(value),
    );
  }
}

String _$deviceLanguageHash() => r'239d7cba40926b3df1971c2947b6113ed0a54ff2';

/// Tells the server which language to send notifications in (BR-11).
///
/// Runs when a session starts and when the language is changed here, not when
/// `users.locale` changes: two devices with different languages would keep
/// overwriting each other. If the write fails, the next start repeats it.

@ProviderFor(LanguageSync)
final languageSyncProvider = LanguageSyncProvider._();

/// Tells the server which language to send notifications in (BR-11).
///
/// Runs when a session starts and when the language is changed here, not when
/// `users.locale` changes: two devices with different languages would keep
/// overwriting each other. If the write fails, the next start repeats it.
final class LanguageSyncProvider extends $NotifierProvider<LanguageSync, void> {
  /// Tells the server which language to send notifications in (BR-11).
  ///
  /// Runs when a session starts and when the language is changed here, not when
  /// `users.locale` changes: two devices with different languages would keep
  /// overwriting each other. If the write fails, the next start repeats it.
  LanguageSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'languageSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$languageSyncHash();

  @$internal
  @override
  LanguageSync create() => LanguageSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$languageSyncHash() => r'bf282713f0774ae637b3270880c43beb854aecb6';

/// Tells the server which language to send notifications in (BR-11).
///
/// Runs when a session starts and when the language is changed here, not when
/// `users.locale` changes: two devices with different languages would keep
/// overwriting each other. If the write fails, the next start repeats it.

abstract class _$LanguageSync extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
