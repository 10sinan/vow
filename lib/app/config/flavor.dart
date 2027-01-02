import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'flavor.g.dart';

enum Flavor { dev, staging, prod }

/// Per-flavor runtime configuration.
@immutable
class AppConfig {
  const new({
    required this.flavor,
    required this.appName,
    required this.useEmulator,
    this.emulatorHost,
    this.onlineHost,
  });

  /// Builds the config for [flavor]. The emulator can be toggled with
  /// `--dart-define=USE_EMULATOR=true|false` (default: on for dev only) and
  /// reached from a phone on USB with `--dart-define=EMULATOR_HOST=127.0.0.1`
  /// after `adb reverse` (see README). `--dart-define=ONLINE_HOST=<name>` uses
  /// the emulators of a computer over the internet instead (prompt 12).
  factory forFlavor(Flavor flavor) {
    const useEmulatorDefine = String.fromEnvironment('USE_EMULATOR');
    const hostDefine = String.fromEnvironment('EMULATOR_HOST');
    const onlineDefine = String.fromEnvironment('ONLINE_HOST');
    return AppConfig(
      flavor: flavor,
      appName: switch (flavor) {
        Flavor.dev => 'Vow Dev',
        Flavor.staging => 'Vow Staging',
        Flavor.prod => 'Vow',
      },
      useEmulator: useEmulatorDefine.isEmpty
          ? flavor == Flavor.dev
          : useEmulatorDefine == 'true',
      emulatorHost: hostDefine.isEmpty ? null : hostDefine,
      onlineHost: onlineDefine.isEmpty ? null : onlineDefine,
    );
  }

  final Flavor flavor;
  final String appName;
  final bool useEmulator;

  /// Overrides the default emulator host (10.0.2.2 on Android, localhost
  /// elsewhere).
  final String? emulatorHost;

  /// Public name of the tunnel to the emulators, without a scheme. Only used
  /// while [useEmulator] is on.
  final String? onlineHost;
}

/// Current [AppConfig]; overridden in `bootstrap` and in tests.
@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) =>
    throw UnimplementedError('appConfigProvider must be overridden');
