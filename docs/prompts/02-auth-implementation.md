# Prompt 02 — Auth Uygulaması (E-posta/Şifre)

| Alan | Değer |
|---|---|
| Durum | 🔵 Çalıştırıldı; CI geçti, emulator'da manuel uçtan uca test bekleniyor |
| Tarih | 2026-12-21 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 01 |
| Referans dokümanlar | `docs/modules/auth.md` (birincil), `docs/06-authentication-authorization.md`, `docs/05-ui-ux-guidelines.md` §3–5, `docs/04-database-design.md` §3.1 |

---

## 1. Hedef

Firebase Emulator ile uçtan uca çalışan e-posta/şifre kimlik doğrulama modülünü kurmak:

- Kayıt (KVKK onayıyla), giriş, e-posta doğrulama, şifre sıfırlama
- İlk profil kurulumu: kullanıcı adı, görünen ad, saat dilimi
- Oturum durumuna göre go_router yönlendirmeleri: oturum yok, doğrulanmamış, engelli, profil eksik
- Çıkış ve hesap silme (re-auth ile)
- Cloud Functions: `onUserCreate`, `completeProfile`, `onUserDelete`
- `users`, `users/{uid}/private/data` ve `usernames` için Security Rules ve testleri

**Kapsam dışı:**
- Google ile giriş (Prompt 02b)
- Apple ile giriş (MVP dışı)
- Avatar yükleme ve profil düzenleme (Prompt 04)
- Diğer koleksiyonların kuralları (Prompt 03)
- FCM token işlemleri (Prompt 09)

## 2. Bağlam

- **Tek doğruluk kaynağı:** İş kuralları (BR-01…10), akış, katman tasarımı ve test planı `docs/modules/auth.md` dosyasındadır. Prompt ile doküman çelişirse doküman geçerlidir.
- **Prompt 01'in kurduğu temel ve gerçekleri:**
  - Material `package:material_ui/material_ui.dart` üzerinden import edilir.
  - Riverpod kod üretimiyle (`@riverpod`) kullanılır; `riverpod_lint` analyzer plugin olarak açıktır.
  - Hata altyapısı: `core/errors/failure.dart` (freezed `Failure`), `core/errors/firebase_failure_mapper.dart`, `core/result/result.dart`.
  - Firebase instance'ları `core/firebase/firebase_providers.dart` üzerinden alınır.
  - Ortak widget'lar: `AppLoadingView`, `AppErrorView`, `AppEmptyView`, `OfflineBanner`, `DelayedLoading`. Tema sabitleri: `AppSpacing`, `AppRadius`, `StatusColors`.
  - `app/router/app_router.dart` içinde `/splash` ve `/home` placeholder'ları ile boş bir `_redirect` ve `TODO(prompt-02)` var.
  - `dev` flavor'ı `demo-vow` emulator'larına bağlanır (Auth 9099, Firestore 8080, Storage 9199). Functions emulator portu 5001; `bootstrap.dart`'a eklenmesi gerekiyor.
  - iOS en düşük sürümü 15, Android minSdk 24.
  - Emulator'lar Java 25 ister; Gradle JDK 21 ile çalışır.
- **Mevcut kurallar:** `firestore.rules` şu an her şeyi reddediyor. Bu prompt yalnızca auth koleksiyonlarının kurallarını açar; geri kalan her şey reddedilmeye devam eder.
- **Auth trigger'ları:** firebase-functions v2'de `onCreate`/`onDelete` auth trigger'ı yok; Identity Platform gerektirmeyen tek yol v1 API'si (`firebase-functions/v1`). Callable'lar v2 `onCall` ile yazılır.
- **Kurallar:** `AGENTS.md` (kod kuralları, doğrulama komutları, git akışı).

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku; bunlar tek doğruluk kaynağıdır:
  - AGENTS.md
  - docs/modules/auth.md            (birincil: BR-01…10, akış, katman tasarımı, test planı)
  - docs/06-authentication-authorization.md  (§1, §2.2 "Kullanıcı ve Sosyal", §3.2, §3.3)
  - docs/05-ui-ux-guidelines.md     (§3 S01–S06, §4.2, §5, §6, §7)
  - docs/04-database-design.md      (§3.1 Users, usernames)
  - docs/prompts/01-project-setup.md §7 (mevcut altyapı ve sapmalar)

GÖREV: docs/modules/auth.md'de tanımlanan e-posta/şifre auth modülünü uçtan uca uygula.
Google/Apple girişi, avatar yükleme ve profil düzenleme YAZMA.

1) Bağımlılıklar
   - `flutter pub add cloud_functions`.
   - functions/: `firebase-functions-test` (dev). Rules testleri için kök dizinde
     ayrı bir `rules-tests/` npm paketi: `@firebase/rules-unit-testing`, jest, ts-jest.

2) Bootstrap
   - Emulator modunda `FirebaseFunctions.instance.useFunctionsEmulator(host, 5001)`.
   - `firebaseFunctionsProvider`'ı `core/firebase/firebase_providers.dart`'a ekle.
     Functions bölgesi sabit: `europe-west1`. Bu bölgeyi docs/03'e de işle.

3) Domain — lib/features/auth/domain (saf Dart; Flutter/Firebase import YOK)
   - entities/: AuthUser, AppUser, UserStatus (active|suspended|banned).
   - value_objects/: Username (BR-03 regex ^[a-z][a-z0-9_]{2,19}$), Password (BR-01).
     Her biri geçersiz girdide ValidationFailure döndürür.
   - repositories/: AuthRepository, UserRepository (metotlar auth.md §8.1'deki gibi;
     işlemler Result<T>, akışlar Stream<T>).
   - Ek Failure gerekirse core'daki Failure'ı değiştirme; auth'a özel durumlar için
     domain'de `AuthFailure` (freezed sealed) tanımla: invalidCredentials, emailInUse,
     weakPassword, tooManyRequests, requiresRecentLogin, usernameTaken, network, unknown.

4) Data — lib/features/auth/data
   - datasources/: FirebaseAuthDataSource, UserFirestoreDataSource,
     ProfileFunctionsDataSource (`completeProfile` callable).
   - models/: AppUserDto (freezed + json_serializable, Timestamp dönüştürücü),
     toDomain() eşlemesi.
   - repositories/: AuthRepositoryImpl, UserRepositoryImpl. FirebaseAuthException
     kodlarını AuthFailure'a çevir (BR-10: wrong-password, user-not-found ve
     invalid-credential aynı invalidCredentials'a gider).

5) Presentation — lib/features/auth/presentation
   - providers: authStateProvider, currentAppUserProvider, ekran controller'ları
     (AsyncNotifier). Çift gönderimi engelle (L2).
   - Ekranlar:
     - SplashScreen (S01)
     - OnboardingScreen (S02, 3 sayfa; görüldüğü bilgisi shared_preferences'ta)
     - LoginScreen (S03)
     - RegisterScreen (S04: e-posta, şifre, şifre tekrar, KVKK onay kutusu)
     - ForgotPasswordScreen (S05: BR-03 hesap varlığını sızdırma)
     - VerifyEmailScreen (tekrar gönder 60 sn bekleme, "Doğruladım", çıkış)
     - SetupProfileScreen (S06: kullanıcı adı, görünen ad, saat dilimi; varsayılan saat
       dilimi cihazdan alınır: `flutter_timezone` paketi)
     - BlockedScreen
     - Settings'e "Hesap" bölümü: çıkış + hesabı sil (re-auth diyaloğu + onay diyaloğu, docs/05 §6)
   - /home placeholder'ı korunur; yalnızca üst çubuğa Ayarlar'a giden ikon eklenir.
   - Formlar: alan altı hatalar, gönderimde ilk hatalı alana odak (E3).
   - Tüm metinler app_tr.arb + app_en.arb (yeni anahtarlar). Sabit metin YOK.
   - Her ekran docs/05 §5 kurallarına ve auth.md §9 tablosuna uyar.

6) Router — lib/app/router
   - Rotalar: /splash, /onboarding, /login, /register, /forgot-password, /verify-email,
     /setup-profile, /blocked, /home, /settings.
   - redirect'i saf, test edilebilir bir fonksiyon olarak yaz:
     `String? authRedirect({required AuthSnapshot state, required Uri location})`
     Öncelik sırası auth.md §6'daki gibi. Oturum yoksa korumalı rotadan
     `/login?from=<rota>`'ya; giriş sonrası `from`'a geri dön.
   - Auth ve kullanıcı dokümanı akışlarını `refreshListenable` ile router'a bağla.
   - users/{uid} henüz yoksa (onUserCreate gecikmesi) splash'te bekle;
     10 sn'de gelmezse AppErrorView + Tekrar dene.

7) Cloud Functions — functions/src
   - domain/username.ts: isValidUsername() (BR-03), normalize (trim + lowercase).
   - triggers/onUserCreate.ts: firebase-functions/v1 auth.user().onCreate → users/{uid}
     ve users/{uid}/private/data, BR-05 varsayılanlarıyla. Idempotent olsun (doküman
     varsa üzerine yazma).
   - triggers/onUserDelete.ts: users/{uid}, private/data, usernames/{username} silinir.
     Diğer koleksiyonlar için `// TODO(prompt-NN)` notu bırak.
   - callable/completeProfile.ts: v2 onCall, region europe-west1.
     - request.auth yoksa → unauthenticated.
     - email_verified false ise → failed-precondition.
     - Kullanıcı adı geçersizse → invalid-argument.
     - Transaction: usernames/{name} varsa → already-exists; users/{uid}.username zaten
       doluysa → failed-precondition. Aksi halde ikisini yaz.
     - displayName 1–40 karakter, timezone geçerli bir IANA adı olmalı.
   - index.ts'te hepsini export et.

8) Security Rules
   - firestore.rules: docs/06 §3.2'deki yardımcı fonksiyonlardan gerekenleri ekle.
     users, users/{uid}/private/data, usernames kurallarını docs/06 §3.3 + auth.md §5'e
     göre yaz. Diğer her şey reddedilmeye devam eder.
   - rules-tests/: her kural için sahibi / başka kullanıcı / misafir / izin verilmeyen
     alan senaryoları. CI'a `rules` job'u ekle: firebase emulators:exec + jest.
     Bu job Java 25 kullansın.

9) Testler (auth.md §12)
   - test/features/auth/domain: Username, Password.
   - test/features/auth/data: repository'ler (mocktail + fake_cloud_firestore), hata eşlemesi.
   - test/app/router: authRedirect için tüm durum kombinasyonları (tablo testi).
   - test/features/auth/presentation: Login, Register, ForgotPassword, VerifyEmail,
     SetupProfile, Blocked ekranları için widget testleri (loading, error, başarı).
   - functions: username.ts birim testleri; completeProfile için
     firebase-functions-test ile testler (başarılı, alınmış ad, doğrulanmamış,
     ikinci çağrı).
   - Mevcut smoke testi güncelle: oturum yokken /splash → /onboarding.

10) Dokümantasyon
   - Bu dosyanın §7 bölümünü doldur; Durum alanını güncelle.
   - docs/prompts/README.md'de 02 durumunu güncelle.
   - docs/modules/auth.md'den sapma olduysa auth.md'ye geri işle.
   - README "Başlarken": emulator'da doğrulama linkinin nerede bulunacağını yaz
     (Emulator UI → Authentication veya emulator log'u).

KURALLAR
- docs/ ile çelişen bir karar gerekiyorsa uygulamadan önce bana sor.
- Domain katmanında Flutter/Firebase import'u olmayacak.
- Kullanıcıya hiçbir zaman ham Firebase hata kodu gösterilmeyecek.
- Her adımdan sonra kod derlenmeli; sonunda Doğrulama Adımları'nı çalıştır ve
  çıktıları raporla. Doğrulayamadığın bir şeyi "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [ ] `lib/features/auth/{domain,data,presentation}/` (auth.md §8'deki dosyalar)
- [ ] `lib/app/router/`: yeni rotalar, `authRedirect` saf fonksiyonu, `refreshListenable`
- [ ] `lib/bootstrap.dart`: Functions emulator bağlantısı; `firebaseFunctionsProvider`
- [ ] ARB dosyalarında yeni anahtarlar (TR + EN)
- [ ] `functions/src/{domain/username.ts, triggers/onUserCreate.ts, triggers/onUserDelete.ts, callable/completeProfile.ts}` + testleri
- [ ] `firestore.rules`: users, private/data, usernames
- [ ] `rules-tests/` paketi ve CI'da `rules` job'u
- [ ] `test/` altında domain, data, router ve presentation testleri
- [ ] Güncellenmiş `README.md`, `docs/modules/auth.md` (gerekirse), `docs/prompts/README.md`

## 5. Kabul Kriterleri

- [ ] `flutter analyze` sıfır sorun, `dart format --set-exit-if-changed .` temiz
- [ ] `flutter test` tüm testler geçiyor; `authRedirect` için tüm durum kombinasyonları test edilmiş
- [ ] `functions/`: `npm run lint && npm run build && npm test` başarılı
- [ ] `rules-tests/`: tüm kural testleri geçiyor
- [ ] Emulator'da manuel uçtan uca akış çalışıyor:
  1. Kayıt
  2. Doğrulama ekranı
  3. Doğrulama linki (Emulator UI'dan)
  4. "Doğruladım"
  5. Profil kurulumu
  6. Home
  7. Çıkış
  8. Giriş
  9. Hesabı sil
  10. Kullanıcı ve `usernames` dokümanları silindi
- [ ] Alınmış kullanıcı adı "alınmış" mesajı veriyor; yanlış şifre "E-posta veya şifre hatalı" diyor
- [ ] Emulator UI'dan `status: "banned"` yapılan kullanıcı anında `/blocked` ekranına düşüyor
- [ ] Domain katmanında Flutter/Firebase import'u yok
- [ ] Kullanıcıya görünen tüm metinler ARB dosyalarından geliyor
- [ ] CI'daki tüm job'lar geçiyor (Flutter, Android, iOS, Functions, Rules)

## 6. Doğrulama Adımları

```bash
# Kod üretimi ve statik kontroller
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test

# Cloud Functions
(cd functions && npm ci && npm run lint && npm run build && npm test)

# Security Rules (Java 25 ile)
(cd rules-tests && npm ci && npx firebase-tools emulators:exec --only firestore --project demo-vow "npm test")

# Uçtan uca (manuel)
(cd functions && npm run build)
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart
# Doğrulama linki: http://127.0.0.1:4000/auth veya emulator terminal log'u

# Gizli dosya ve domain saflığı kontrolü
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

## 7. Sonuç ve Notlar

Çalıştırma tarihi: 2026-12-22. Ortam: Flutter 3.50.1, Dart 3.14, Node 22, Java 25 (emulator'lar), Linux (Fedora). Dal: `feat/prompt-02-auth`.

### Üretilen çıktı

- **Flutter:** `lib/features/auth/{domain,data,presentation}`, `lib/app/router/{app_routes,auth_redirect,app_router}.dart`, `lib/features/home` (placeholder + Ayarlar ikonu), `lib/features/settings` (Hesap bölümü), `core/analytics`, `core/storage/preferences_provider.dart`, `core/firebase/timestamp_converter.dart`, `core/errors/{auth_error_code,failure_message}.dart`. TR ve EN ARB dosyalarına 82 anahtar eklendi.
- **Functions:** `src/config.ts`, `src/paths.ts`, `src/domain/{username,profile}.ts`, `src/triggers/{onUserCreate,onUserDelete}.ts`, `src/callable/completeProfile.ts`; birim testleri, Firestore emulator testleri (`npm run test:emulator`) ve emülatörlerin tamamıyla çalışan backend uçtan uca betiği (`scripts/backend-e2e.mjs`, `npm run test:e2e`).
- **Rules:** `firestore.rules` (users, private/data, usernames; geri kalanı reddediliyor) ve `rules-tests/` paketi.
- **CI:** Functions job'una Java 25 ile `test:emulator` ve `test:e2e`; yeni `rules` job'u.

### Prompt'tan sapmalar (gerekçeleriyle)

- **`AuthFailure` core'da.** Prompt, core `Failure`'ı değiştirmeden domain'de ayrı bir `AuthFailure` istiyordu. Ancak `Result<T>` yalnızca core `Failure` taşıyor ve `Failure` sealed; ayrı bir tip `Result` ile döndürülemezdi. Bunun yerine `Failure`'a tek bir `auth(AuthErrorCode code)` durumu eklendi; mevcut durumlar değişmedi. auth.md §8.2 zaten core mapper'ın genişletilmesini öngörüyordu. auth.md §8.1'e işlendi.
- **`network` ve `unknown` için ayrı auth kodu yok.** Bunlar mevcut `Failure.network` / `Failure.unknown` ile taşınıyor. Listeye `invalidEmail`, `userDisabled`, `emailNotVerified`, `profileAlreadyCompleted` eklendi.
- **`authStateChanges` = `userChanges()` + reload yayını.** `reload()` her platformda akışı tetiklemediği için `reloadUser()` sonucu da akışa veriliyor ve ID token yenileniyor (aksi halde `completeProfile` eski `email_verified=false` claim'ini görürdü).
- **App Check.** `completeProfile` emulator dışında `enforceAppCheck: true`; emulator'da kapalı, çünkü uygulama emulator modunda App Check'i hiç başlatmıyor (Prompt 01).
- **`completeProfile` engelli kullanıcıyı reddediyor** (`permission-denied`) ve `users/{uid}` yoksa `not-found` dönüyor. Prompt'ta yoktu; BR-07 ile tutarlı.
- **Görünen ad uzunluğu** Rules'ta da (1–40) kontrol ediliyor; `bio` ≤ 160, `locale` ∈ {tr, en}, `fcmTokens` ≤ 10. docs/06 §3.1 "tip ve boyut doğrulama" maddesinin uygulaması.
- **Analitik olayları** (auth.md §10: `sign_up`, `login`, `profile_completed`, `account_deleted`) prompt'ta yoktu ama modül dokümanında olduğu için eklendi; testlerde sahte `Analytics` kullanılıyor.
- **Jest ve `jose`.** `firebase-admin` → `jwks-rsa` → `jose` zinciri yalnızca ESM; Jest Node 22'de yükleyemiyor. Emulator testlerinde `jwks-rsa` için bir stub kullanılıyor (`functions/test-stubs/`); testler gerçek token doğrulamıyor.
- **TypeScript 6.** `types` artık otomatik dahil edilmediği için `functions/tsconfig.json`'a `"types": ["node", "jest"]` ve `isolatedModules` eklendi; `@types/node` açık bağımlılık oldu.
- **Sunucu kaynaklı alan hataları** (`ServerFieldError`, `widgets/validators.dart`) `forceErrorText` yerine validator üzerinden gösteriliyor. `forceErrorText` dolu kaldıkça `FormState.validate()` false döndüğü için yanlış şifreden sonra re-auth diyaloğu kilitleniyordu; gözden geçirmede bulundu, regresyon testleri eklendi.
- **Hesap silme mesajı.** Silme oturumu kapattığında route guard Ayarlar'ı ve diyaloğu kaldırıyor; "Hesabın silindi" mesajı bu yüzden kök `ScaffoldMessenger` üzerinden gösteriliyor. Gerçek router'la test edildi.
- **`private/data` güncellemesi** docs/06 §3.1(3) gereği `isActiveUser()` da istiyor.
- **Ek test kapsamı.** Splash (10 sn zaman aşımı + tekrar dene) ve Ayarlar > Hesap (re-auth → onay → silme) için widget testleri; gerçek router ve guard ile tam uygulama testleri (onboarding, giriş → doküman bekleme → home, doğrulama → profil kurulumu, oturum açıkken yasaklanma).

### Doğrulama sonuçları

- ✅ `flutter pub get`, `dart run build_runner build`, `flutter gen-l10n`
- ✅ `dart format --set-exit-if-changed .`: değişiklik yok
- ✅ `flutter analyze`: sorun yok
- ✅ `flutter test`: 174/174 geçti (domain, data, router tablo testi, 8 ekran, gerçek router'la uygulama testleri). Komutlar CI sırasıyla çalıştırıldı (`build_runner` → `gen-l10n` → `format` → `analyze` → `test`); sonrasında çalışma ağacı temiz.
- ✅ `functions/`: `npm run lint && npm run build && npm test` (27 birim testi)
- ✅ `functions/`: `npm run test:emulator` (17 test: `completeProfile` başarılı / alınmış ad / eşzamanlı iki çağrı / doğrulanmamış / ikinci çağrı / geçersiz girdi / engelli; `firebase-functions-test` ile sarılmış gerçek callable; `onUserCreate` idempotent; `onUserDelete`)
- ✅ `functions/`: `npm run test:e2e` (repodaki npm betiğiyle, exit 0): Auth + Firestore + Functions emulator'larında kayıt → `onUserCreate` → doğrulanmadan çağrı reddi → doğrulama linki → `completeProfile` → ikinci çağrı reddi → başka kullanıcıya alınmış ad → kimliksiz çağrı → hesap silme → `onUserDelete` temizliği. Tüm kontroller geçti.
- ✅ `rules-tests/`: 28/28 geçti (`npm run test:emulator`)
- ✅ Gizli dosya kontrolü: `git ls-files | grep …` boş döndü
- ✅ `lib/features/*/domain` içinde Flutter/Firebase import'u yok
- ✅ `flutter build apk --flavor dev -t lib/main_dev.dart --debug`: yeni plugin'lerle (`cloud_functions`, `flutter_timezone`, `shared_preferences`) derlendi
- ⏳ **Manuel uçtan uca akış (§5 madde 1–10) doğrulanmadı.** Android emulator'da uygulamanın arayüzle denenmesi geliştiricinin masaüstü oturumunda yapılmalı (Prompt 01'deki `qemu` notu). Backend tarafı yukarıdaki otomatik E2E ile doğrulandı. Özellikle dikkat: **çıkış → tekrar giriş (adım 7→8)**. Çıkışta Firestore `terminate()` + `clearPersistence()` çağrılıyor; `cloud_firestore` 7.3.0 kaynağına göre Android ve iOS önbellekteki instance'ı atıp bir sonraki çağrıda Dart'taki ayarlarla (emulator host'u dahil) yenisini kuruyor, ama bu çalışma anında denenmedi.
- ✅ **CI** (PR #7): Flutter, Android prod APK, iOS dev/staging/prod, Functions (birim + emulator + E2E) ve Rules job'larının hepsi geçti.

**Prompt yazılırken alınan kararlar (2026-12-21):**
- **Apple ile giriş MVP dışı.** Ücretli Apple Developer hesabı gerektiriyor. docs/02, 03, 05, 06 ve README güncellendi.
- **Google ile giriş ayrı prompt'a (02b) taşındı.** Gerçek Firebase projesi ve SHA-1 parmak izi gerektiriyor; emulator ile test edilemiyor.
- **Profil kurulumu (S06), çıkış ve hesap silme 02'ye alındı.** Yol haritasındaki 04, profil düzenleme ve arkadaşlık olarak daraltıldı.
- **Kullanıcı adı yalnızca `completeProfile` Function'ı ile yazılır.** İşlem atomik bir transaction olmalı ve ad değiştirilemez kalmalı; docs/06 §3.3 buna göre güncellendi.
- **02, yalnızca auth koleksiyonlarının Security Rules'unu yazar.** Aksi halde emulator'da bile Firestore yazmaları reddedilirdi. Kalan koleksiyonlar 03'te.

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-21 | İlk sürüm: kapsam kararlarıyla birlikte yazıldı |
| 2026-12-22 | Çalıştırıldı; §7 sonuçları işlendi |
