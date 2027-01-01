# Prompt 02 — Auth Uygulaması (E-posta/Şifre): Çıktılar, Kabul ve Doğrulama

[← Prompt 02](README.md)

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
