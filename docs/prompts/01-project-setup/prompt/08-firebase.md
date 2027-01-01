# Prompt 01.8 — Firebase

[Prompt 01](../README.md) · ← [Uygulama kabuğu](07-uygulama-kabugu.md) · [Cloud Functions iskeleti](09-cloud-functions-iskeleti.md) →

```text
8) Firebase
   - bootstrap.dart: WidgetsFlutterBinding, Firebase.initializeApp(options: flavor'a
     göre DefaultFirebaseOptions), Crashlytics hata yakalayıcıları
     (FlutterError.onError, PlatformDispatcher.onError), App Check (dev'de debug
     provider), Firestore offline persistence açık, runApp(ProviderScope(...)).
   - AppConfig.useEmulator true ise (varsayılan: dev'de true) Auth 9099, Firestore 8080,
     Storage 9199 emulator'larına bağlan; Android emulator için host 10.0.2.2.
   - firebase_options dosyaları yoksa derleme kırılmasın diye:
     lib/firebase_options_dev.dart vb. için repoya lib/firebase_options.example.dart
     şablonu ekle; gerçek dosyalar `flutterfire configure` ile üretilir (README'ye yaz).
   - Repo köküne: firebase.json (emulators: auth, firestore, storage, functions, ui;
     firestore rules/indexes ve storage rules yolları), .firebaserc (dev/staging/prod
     alias'ları, proje id'leri vow-dev / vow-staging / vow-prod),
     firestore.rules ve storage.rules (yalnızca varsayılan-reddet + "TODO: Prompt 03"),
     firestore.indexes.json (boş).
```
