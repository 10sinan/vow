# Prompt 01 — Proje Kurulumu

| Alan | Değer |
|---|---|
| Durum | ✅ Çalıştırıldı (2026-12-21) |
| Tarih | 2026-12-21 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | — |
| Referans dokümanlar | `README.md`, `docs/03-technical-architecture.md`, `docs/05-ui-ux-guidelines.md` |

---

## 1. Hedef

Boş repoda, `docs/03-technical-architecture.md` dosyasındaki mimariye uygun, **derlenen ve çalışan** bir Flutter + Firebase proje iskeleti kurmak:

- Flutter projesi (yalnızca iOS + Android), `dev` / `staging` / `prod` flavor'ları
- Feature-first katmanlı klasör yapısı (içi boş modüller)
- Paket bağımlılıkları, sıkı lint, kod üretimi (`build_runner`) yapılandırması
- Tema, lokalizasyon (TR + EN), `go_router` iskeleti, ortak Loading/Error/Empty widget'ları
- Firebase başlatma (flavor bazlı), Emulator Suite yapılandırması, `functions/` TypeScript iskeleti
- Varsayılan-reddet Firestore/Storage kuralları (gerçek kurallar Prompt 03'te)
- GitHub Actions CI

**Kapsam dışı:** Auth ekranları ve akışı (Prompt 02), gerçek Security Rules (Prompt 03), herhangi bir iş özelliği ekranı.

## 2. Bağlam

- Repo şu an yalnızca `README.md`, `.gitignore` ve `docs/` içeriyor.
- Mimari kararlar `docs/03-technical-architecture.md` dosyasındadır ve **tek doğruluk kaynağıdır**; prompt ile doküman çelişirse doküman geçerlidir.
- Firebase platform yapılandırma dosyaları (`google-services.json`, `GoogleService-Info.plist`, `lib/firebase_options*.dart`) `.gitignore` ile dışlanmıştır; repoya eklenmez.
- Firebase projeleri (`vow-dev`, `vow-staging`, `vow-prod`) Firebase konsolunda geliştirici tarafından oluşturulur. Bu prompt, projeler yoksa bile `dev` flavor'ının **emulator** ile çalışabilmesini sağlamalıdır.
- Kod ve tanımlayıcılar İngilizce, kullanıcıya görünen metinler ARB dosyalarında (TR varsayılan).

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" adlı sosyal alışkanlık
düellosu uygulamasıdır ve PDD (Prompt Driven Development) ile geliştirilir. Önce şu dosyaları
oku ve tek doğruluk kaynağı olarak kabul et:
  - README.md
  - docs/03-technical-architecture.md
  - docs/05-ui-ux-guidelines.md (yalnızca tema, rota ve state kuralları için)

GÖREV: Çalışan bir proje iskeleti kur. İş özelliği / ekran YAZMA.

1) Flutter projesi
   - Repo kökünde oluştur:
     flutter create --org com.vowapp --project-name vow --platforms android,ios .
   - Mevcut README.md, .gitignore ve docs/ dosyalarının üzerine YAZMA.
   - Varsayılan sayaç (counter) örneğini ve test/widget_test.dart'ı kaldır.
   - Min SDK: Android minSdk 23, iOS 13.0.

2) Flavor'lar (dev, staging, prod)
   - Android: productFlavors; applicationIdSuffix ".dev" / ".staging", uygulama adı
     "Vow Dev" / "Vow Staging" / "Vow".
   - iOS: her flavor için scheme + Debug/Release/Profile build configuration, bundle id
     com.vowapp.vow(.dev|.staging).
   - Giriş noktaları: lib/main_dev.dart, lib/main_staging.dart, lib/main_prod.dart.
     Hepsi ortak lib/bootstrap.dart içindeki bootstrap(Flavor) fonksiyonunu çağırır.
   - lib/app/config/flavor.dart: enum Flavor { dev, staging, prod } ve AppConfig
     (flavor, appName, useEmulator).

3) Bağımlılıklar (pubspec.yaml) — güncel stabil sürümler, `flutter pub add` ile ekle:
   runtime: flutter_riverpod, riverpod_annotation, go_router, freezed_annotation,
     json_annotation, firebase_core, firebase_auth, cloud_firestore, firebase_storage,
     firebase_messaging, firebase_crashlytics, firebase_analytics, firebase_app_check,
     intl, flutter_localizations (sdk). Eşitlik için equatable değil freezed kullan.
   dev: build_runner, freezed, json_serializable, riverpod_generator, riverpod_lint,
     custom_lint, very_good_analysis, mocktail, fake_cloud_firestore.
   Auth sağlayıcı paketleri (google_sign_in, sign_in_with_apple) ve medya paketleri
   EKLEME; ilgili prompt'larda eklenecek.

4) Analiz ve kod üretimi
   - analysis_options.yaml: very_good_analysis'i include et, custom_lint eklentisini aç,
     *.g.dart ve *.freezed.dart dosyalarını analizden hariç tut.
     public_member_api_docs kuralını kapat.
   - build.yaml: json_serializable için explicit_to_json: true; field_rename
     kullanma (Firestore alanları camelCase, docs/04 ile aynı).

5) Klasör yapısı (docs/03 §3.2 ile birebir)
   lib/
     main_dev.dart, main_staging.dart, main_prod.dart, bootstrap.dart
     app/   app.dart, config/, router/, theme/, l10n/
     core/  errors/, result/, utils/, widgets/, firebase/
     features/ auth, profile, friends, challenges, checkins, reviews, leaderboard,
               penalties, badges, comments, notifications, admin
       -> her feature altında data/, domain/, presentation/ klasörleri; boş klasörlerde
          yalnızca .gitkeep olsun (README veya örnek kod ekleme).

6) Core katmanı
   - core/errors/failure.dart: freezed sealed class Failure { network, permission,
     notFound, validation, unknown } (+ mesaj alanı).
   - core/errors/firebase_failure_mapper.dart: FirebaseException / FirebaseAuthException
     kodlarını Failure'a çeviren fonksiyon (permission-denied, unavailable, not-found,
     varsayılan unknown).
   - core/result/result.dart: sealed class Result<T> { Success<T>, Err<T>(Failure) }.
   - core/firebase/firebase_providers.dart: FirebaseAuth, FirebaseFirestore,
     FirebaseStorage instance'ları için Riverpod provider'ları (test için override
     edilebilir).
   - core/widgets/: AppLoadingView (skeleton/shimmer yerine şimdilik basit
     placeholder kart listesi), AppErrorView (ikon + mesaj + "Tekrar dene" callback),
     AppEmptyView (ikon + başlık + açıklama + opsiyonel CTA), OfflineBanner.
     docs/05 §5'teki L1–L5, E1–E7, M1–M2 kurallarına uygun API tasarla;
     300 ms altı yüklemede loading göstermeyen DelayedLoading sarmalayıcısını ekle.

7) Uygulama kabuğu
   - app/theme/: Material 3, ColorScheme.fromSeed, açık + koyu tema, docs/05 §2'deki
     spacing (AppSpacing), köşe yarıçapı (AppRadius) ve durum renkleri
     (StatusColors: approved, pending, rejected, missed, penalty) ThemeExtension olarak.
   - app/l10n/: app_tr.arb (şablon), app_en.arb; l10n.yaml ile gen-l10n
     (synthetic-package: false, output-dir: lib/app/l10n/gen). Başlangıç anahtarları:
     appTitle, retry, genericError, offlineBanner, emptyDefaultTitle.
   - app/router/app_router.dart: go_router provider'ı; rotalar şimdilik yalnızca
     /splash ve /home (ikisi de basit placeholder Scaffold). docs/05 §4.2'deki
     redirect kuralları için boş bir redirect fonksiyonu ve TODO(prompt-02) yorumu.
   - app/app.dart: ProviderScope altında MaterialApp.router, tema, lokalizasyon.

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

9) Cloud Functions iskeleti
   - functions/: TypeScript, Node LTS, firebase-functions v2 + firebase-admin, eslint,
     jest. docs/03 §3.2'deki src/triggers, src/scheduled, src/callable, src/domain
     klasörleri. src/index.ts yalnızca admin.initializeApp() içersin; Function yazma.
   - functions/.gitignore: node_modules, lib.

10) CI — .github/workflows/ci.yml
    - push ve pull_request'te: flutter pub get, build_runner build, flutter gen-l10n,
      dart format --set-exit-if-changed, flutter analyze, flutter test.
    - Ayrı job: functions için npm ci, npm run lint, npm run build, npm test.
    - Firebase gizli dosyaları olmadan çalışmalı (firebase_options.example.dart'ı
      kopyalayan bir adım ekle).

11) Testler
    - test/core/: firebase_failure_mapper ve Result için birim testleri.
    - test/core/widgets/: AppErrorView'da "Tekrar dene" callback'inin çağrıldığını,
      AppEmptyView'da CTA'nın göründüğünü doğrulayan widget testleri.
    - test/app/: uygulamanın ProviderScope içinde override'larla açılıp /splash
      gösterdiğini doğrulayan smoke test (Firebase'i başlatmadan).

12) Dokümantasyon
    - README.md "Başlarken" bölümünü gerçek kurulum adımlarıyla güncelle
      (flutterfire configure, emulator başlatma, flavor ile çalıştırma komutları).
    - Bu dosyanın (docs/prompts/01-project-setup.md) "7. Sonuç ve Notlar" bölümüne
      aldığın kararları ve sapmaları yaz.

KURALLAR
- docs/ ile çelişen bir karar gerekiyorsa uygulamadan önce bana sor.
- Gizli/yapılandırma dosyalarını (google-services.json, GoogleService-Info.plist,
  firebase_options*.dart) commit'leme.
- Her adımdan sonra kodun derlendiğinden emin ol; sonunda Doğrulama Adımları'nı çalıştır
  ve çıktıları raporla.
```

## 4. Beklenen Çıktılar

- [ ] `pubspec.yaml`, `analysis_options.yaml`, `build.yaml`, `l10n.yaml`
- [ ] `lib/main_{dev,staging,prod}.dart`, `lib/bootstrap.dart`
- [ ] `lib/app/` — `app.dart`, `config/flavor.dart`, `router/app_router.dart`, `theme/`, `l10n/*.arb`
- [ ] `lib/core/` — `errors/`, `result/`, `firebase/firebase_providers.dart`, `widgets/` (Loading/Error/Empty/Offline)
- [ ] `lib/features/<12 modül>/{data,domain,presentation}/.gitkeep`
- [ ] `lib/firebase_options.example.dart`
- [ ] Android ve iOS flavor yapılandırması
- [ ] `firebase.json`, `.firebaserc`, `firestore.rules`, `storage.rules`, `firestore.indexes.json`
- [ ] `functions/` TypeScript iskeleti
- [ ] `.github/workflows/ci.yml`
- [ ] `test/` altında birim, widget ve smoke testleri
- [ ] Güncellenmiş `README.md` "Başlarken" bölümü

## 5. Kabul Kriterleri

- [ ] `flutter analyze` sıfır uyarı/hata
- [ ] `dart format --set-exit-if-changed .` temiz
- [ ] `flutter test` tüm testler geçiyor
- [ ] `flutter run --flavor dev -t lib/main_dev.dart` Android emulator'da açılıyor ve placeholder ana ekranı gösteriyor (Firebase emulator'ları çalışırken)
- [ ] `flutter build apk --flavor prod -t lib/main_prod.dart --debug` başarılı
- [ ] `functions/` içinde `npm run lint && npm run build && npm test` başarılı
- [ ] Klasör yapısı `docs/03-technical-architecture.md` §3.2 ile birebir aynı
- [ ] Domain katmanında Flutter/Firebase import'u yok
- [ ] Repoda gizli Firebase yapılandırma dosyası yok (`git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_'` boş döner)
- [ ] Uygulama metinlerinin tamamı ARB dosyalarından geliyor

## 6. Doğrulama Adımları

```bash
# Bağımlılıklar ve kod üretimi
flutter pub get
dart run build_runner build
flutter gen-l10n

# Statik kontroller ve testler
dart format --set-exit-if-changed .
flutter analyze
flutter test

# Derleme
flutter build apk --flavor dev -t lib/main_dev.dart --debug
flutter build apk --flavor prod -t lib/main_prod.dart --debug

# Cloud Functions
(cd functions && npm ci && npm run lint && npm run build && npm test)

# Emulator ile çalıştırma
firebase emulators:start --project demo-vow   # gerçek dev projesiyle: --project dev
flutter run --flavor dev -t lib/main_dev.dart

# Gizli dosya kontrolü
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
```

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

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-21 | İlk sürüm: proje kurulum prompt'u yazıldı |
| 2026-12-21 | Prompt çalıştırıldı; sonuçlar ve sapmalar §7'ye işlendi |
| 2026-12-21 | §6: `build_runner`'ın artık desteklemediği `--delete-conflicting-outputs` bayrağı kaldırıldı |
