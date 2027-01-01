# Prompt 01 — Proje Kurulumu: Sonuç ve Notlar

[← Prompt 01](README.md)

## 7. Sonuç ve Notlar

Çalıştırma tarihi: 2026-12-21. Ortam: Flutter 3.50.1, Dart 3.14, Node 22, Linux (Fedora).

### Onaylanan kararlar

- Bundle id `com.vowapp.vow` (+ `.dev`, `.staging`).
- Firebase proje id'leri `vow-dev` / `vow-staging` / `vow-prod` olarak bırakıldı. Projeler henüz açılmadı. Emulator için ek alias: `demo` → `demo-vow`.
- Lint paketi: `very_good_analysis`.
- Test ortamı: VS Code + Android emülatörü. iPhone şimdilik ertelendi; iOS yalnızca CI'daki macOS job'unda derleniyor.

### Prompt'tan sapmalar (gerekçeleriyle)

- **iOS 13.0 → 15.0.** Güncel Firebase plugin'leri (`firebase_core` 5.x vd.) podspec'te en az iOS 15 istiyor.
- **Android minSdk 23 → 24.** Flutter 3.50'nin alt sınırı 24.
- **`custom_lint` eklenmedi.** `riverpod_lint` 3.2 artık Dart'ın yerleşik analyzer plugin sistemiyle çalışıyor (`analysis_options.yaml` → `plugins:`), ve `custom_lint` güncel riverpod/freezed sürümleriyle birlikte çözümlenemiyor.
- **Material import'u.** Flutter 3.50 şablonu Material'ı `material_ui` paketinden alıyor. Kod `package:material_ui/material_ui.dart` kullanıyor; yerelleştirme delegeleri `GlobalMaterialLocalizations.delegates`.
- **`l10n.yaml`.** `synthetic-package` anahtarı artık etkisiz olduğu için kaldırıldı. Çıktı `lib/app/l10n/gen`.
- **`lib/main.dart` korundu.** docs/03 §3.2 ile uyum için dev flavor'ını başlatan ince bir dosya olarak duruyor. Yeni dosyalar (`main_<flavor>.dart`, `bootstrap.dart`, `app/config/`) docs/03 §3.2'ye geri işlendi.
- **Firebase seçenekleri.** `firebase_options.example.dart`, `demo-vow` proje kimliğiyle sahte değerler içerir. Böylece dev flavor'ı Firebase projesi olmadan, yalnızca emulator'larla çalışır. Her `main_<flavor>.dart` kendi seçenek dosyasını `bootstrap(flavor, options)` fonksiyonuna verir.
- **App Check.** Emulator modunda tamamen atlanıyor: emulator'lar App Check zorlamaz, demo projesi de token üretemez. Emulator dışındaki dev'de debug provider, staging/prod'da Play Integrity / App Attest kullanılır.
- **Crashlytics.** Hata yakalayıcıları her zaman kurulur, ancak emulator ve debug oturumlarında veri toplama kapalıdır. Crashlytics Gradle eklentisi uygulanmadığı için `AndroidManifest.xml`'e `com.crashlytics.RequireBuildId=false` eklendi; bu olmadan Crashlytics SDK'sı açılışta istisna fırlatır. dev flavor'ında manifest ile `firebase_crashlytics_collection_enabled=false` ayarlandı. Böylece Crashlytics, sahte seçeneklerle Google sunucularına istek atmaz; önceden çıkan "valid API key" ve "Settings request failed" log'ları kayboldu.
- **google-services / Crashlytics Gradle eklentileri eklenmedi.** Seçenekler Dart tarafından (`DefaultFirebaseOptions`) verildiği için zorunlu değiller. Bu sayede `google-services.json` olmadan da derleme yapılabiliyor. `flutterfire configure` çalıştırılınca eklenebilirler.
- **Emulator ağ ayarları.** `dev` flavor'ına, emulator'a cleartext HTTP izni veren bir `network_security_config` eklendi (10.0.2.2, localhost). Emulator'lar varsayılan olarak localhost'a bağlanır. Android telefon USB ile `adb reverse` ve `--dart-define=EMULATOR_HOST=127.0.0.1` kullanarak bağlanır (README, 2026-12-26). Bunun için Firebase eklentilerinin `127.0.0.1`'i `10.0.2.2`'ye çevirmesi `bootstrap.dart`'ta kapatıldı.
- **Java sürümleri.** Gradle/AGP JDK 21 ile çalışıyor (`flutter config --jdk-dir`). Güncel `firebase-tools` ise emulator'lar için Java 25+ istiyor.
- **§6 emulator komutu.** `--project dev` yerine `--project demo-vow` olarak güncellendi. Böylece placeholder seçeneklerle çalışan uygulamayla aynı emulator projesi kullanılır.
- **Functions testleri.** Henüz test olmadığı için `jest --passWithNoTests` kullanılıyor.
- **CI.** Ayrıca Android prod APK job'u ve her flavor için `flutter build ios --no-codesign` çalıştıran bir macOS matrisi eklendi.
- **Ek dosyalar.** `.vscode/launch.json` (3 flavor için F5) ve `.vscode/extensions.json`.

### Doğrulama sonuçları

Kontroller Linux'ta, temiz bir klonda CI adımları birebir tekrarlanarak yapıldı.

- ✅ `flutter pub get`, `build_runner build`, `flutter gen-l10n`
- ✅ `dart format --set-exit-if-changed .`: değişiklik yok
- ✅ `flutter analyze`: hata/uyarı yok
- ✅ `flutter test`: 16/16 geçti (mapper, Result, AppErrorView, AppEmptyView, DelayedLoading, /splash smoke testi)
- ✅ `flutter build apk --flavor prod -t lib/main_prod.dart --debug`
- ✅ `flutter build apk --flavor dev -t lib/main_dev.dart --debug`: paket `com.vowapp.vow.dev`, etiket "Vow Dev"
- ✅ `functions/`: `npm ci && npm run lint && npm run build && npm test`
- ✅ `firebase emulators:start --project demo-vow`: auth, firestore, storage hazır
- ✅ Gizli dosya kontrolü: `git ls-files | grep …` boş döndü
- ✅ `lib/features/*/domain` içinde Flutter/Firebase import'u yok
- ✅ **`flutter run --flavor dev -t lib/main_dev.dart`:** Android emulator'da (API 35) Firebase emulator'larına bağlanıp açıldı ve placeholder ekranı gösterdi. Bu doğrulama geliştiricinin masaüstü oturumunda yapıldı. Not: emulator, arka plan oturumundan başlatıldığında `qemu` SIGSEGV ile çöküyordu (`AdbVsockPipe`); masaüstünden başlatıldığında sorun çıkmadı.
- ✅ **iOS:** Linux'ta Xcode olmadığı için iOS, CI'daki macOS job'unda derlendi. `flutter build ios --no-codesign` dev, staging ve prod flavor'larının üçünde de başarılı oldu (PR #2). Fiziksel cihazda henüz denenmedi.
