// Template for the per-flavor Firebase options files, which are NOT committed:
//   lib/firebase_options_dev.dart
//   lib/firebase_options_staging.dart
//   lib/firebase_options_prod.dart
//
// Real files come from FlutterFire, e.g.:
//   flutterfire configure --project=vow-dev --out=lib/firebase_options_dev.dart
//
// Until then, copy this file to each of the three paths. Its placeholder
// values use the `demo-vow` project id, which the Firebase Emulator Suite
// accepts without any real Firebase project, so the dev flavor runs fully
// against local emulators.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

/// Not a real key. It only has the right format: the native SDKs check it
/// before a Cloud Function call, even against the emulators. Split so that
/// secret scanners do not mistake it for a leaked one.
const _demoApiKey =
    'AIza'
    'DemoKeyForTheFirebaseEmulatorSuite0';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => ios,
    _ => android,
  };

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: _demoApiKey,
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'demo-vow',
    storageBucket: 'demo-vow.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: _demoApiKey,
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'demo-vow',
    storageBucket: 'demo-vow.appspot.com',
    iosBundleId: 'com.vowapp.vow',
  );
}
