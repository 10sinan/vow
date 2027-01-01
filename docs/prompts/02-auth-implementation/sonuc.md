# Prompt 02 — Auth Uygulaması (E-posta/Şifre): Sonuç ve Notlar

[← Prompt 02](README.md)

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
- ✅ **Manuel uçtan uca akış (§5 madde 1–10):** geliştirici tarafından Android emulator'da (Firebase emulator'larına bağlı `dev` flavor) denendi ve çalıştı (2026-12-22). Çıkış → tekrar giriş adımı da (Firestore `terminate()` + `clearPersistence()` sonrası) sorunsuz.
- ✅ **CI** (PR #7): Flutter, Android prod APK, iOS dev/staging/prod, Functions (birim + emulator + E2E) ve Rules job'larının hepsi geçti.

**Prompt yazılırken alınan kararlar (2026-12-21):**
- **Apple ile giriş MVP dışı.** Ücretli Apple Developer hesabı gerektiriyor. docs/02, 03, 05, 06 ve README güncellendi.
- **Google ile giriş ayrı prompt'a (02b) taşındı.** Gerçek Firebase projesi ve SHA-1 parmak izi gerektiriyor; emulator ile test edilemiyor.
- **Profil kurulumu (S06), çıkış ve hesap silme 02'ye alındı.** Yol haritasındaki 04, profil düzenleme ve arkadaşlık olarak daraltıldı.
- **Kullanıcı adı yalnızca `completeProfile` Function'ı ile yazılır.** İşlem atomik bir transaction olmalı ve ad değiştirilemez kalmalı; docs/06 §3.3 buna göre güncellendi.
- **02, yalnızca auth koleksiyonlarının Security Rules'unu yazar.** Aksi halde emulator'da bile Firestore yazmaları reddedilirdi. Kalan koleksiyonlar 03'te.
