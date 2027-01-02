import 'dart:async';
import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/app/app.dart';
import 'package:vow/app/config/flavor.dart';
import 'package:vow/core/firebase/backend_relay.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/core/storage/preferences_provider.dart';

/// Shared entry point for every flavor (`main_<flavor>.dart`).
Future<void> bootstrap(Flavor flavor, FirebaseOptions firebaseOptions) async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.forFlavor(flavor);

  await Firebase.initializeApp(options: firebaseOptions);

  if (config.useEmulator) {
    await _connectToEmulators(config);
  }

  final onlineHost = config.useEmulator ? config.onlineHost : null;
  FirebaseFirestore.instance.settings = onlineHost == null
      ? const Settings(persistenceEnabled: true)
      : Settings(
          persistenceEnabled: true,
          host: '$onlineHost:443',
          sslEnabled: true,
        );

  await _setUpCrashlytics(config);
  await _activateAppCheck(config);
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const VowApp(),
    ),
  );
}

Future<void> _connectToEmulators(AppConfig config) async {
  final onlineHost = config.onlineHost;
  if (onlineHost != null) {
    await BackendRelay(Uri.https(onlineHost)).start();
  }
  final host = onlineHost != null
      ? '127.0.0.1'
      : config.emulatorHost ?? (Platform.isAndroid ? '10.0.2.2' : 'localhost');
  // The plugins would turn 127.0.0.1 into 10.0.2.2 on Android, which only
  // exists on virtual devices. A phone on USB reaches the emulators through
  // `adb reverse`, where 127.0.0.1 is the right address.
  await FirebaseAuth.instance.useAuthEmulator(
    host,
    9099,
    automaticHostMapping: false,
  );
  // Over the internet Firestore needs TLS, see the settings in [bootstrap].
  if (onlineHost == null) {
    FirebaseFirestore.instance.useFirestoreEmulator(
      host,
      8080,
      automaticHostMapping: false,
    );
  }
  await FirebaseStorage.instance.useStorageEmulator(
    host,
    9199,
    automaticHostMapping: false,
  );
  FirebaseFunctions.instanceFor(region: functionsRegion)
      .useFunctionsEmulator(host, 5001, automaticHostMapping: false);
}

Future<void> _setUpCrashlytics(AppConfig config) async {
  final crashlytics = FirebaseCrashlytics.instance;
  // Nothing is sent from emulator / debug sessions.
  await crashlytics.setCrashlyticsCollectionEnabled(
    !config.useEmulator && !kDebugMode,
  );
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crashlytics.recordError(error, stack, fatal: true));
    return true;
  };
}

Future<void> _activateAppCheck(AppConfig config) async {
  // The emulators do not enforce App Check, and the demo project cannot issue
  // tokens, so App Check is skipped entirely in emulator mode.
  if (config.useEmulator) return;
  final debug = config.flavor == Flavor.dev;
  await FirebaseAppCheck.instance.activate(
    providerAndroid: debug
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: debug
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );
}
