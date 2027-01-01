# Prompt 04 — Profil ve Arkadaşlık: Çıktılar, Kabul ve Doğrulama

[← Prompt 04](README.md)

## 4. Beklenen Çıktılar

- [x] `lib/features/{profile,friends,reports}/{domain,data,presentation}/`
- [x] `lib/features/auth/`: genişletilmiş `AppUser`, S06'da avatar
- [x] `lib/features/settings/`: bildirim, görünüm, dil, engellenenler
- [x] `lib/app/router/`: alt çubuk ve yeni rotalar; `lib/app/app.dart`: tema ve dil seçimi
- [x] `lib/core/widgets/`: `UserAvatar`, skeleton
- [x] `firestore.rules` (D1, D2) ve `rules-tests/`
- [x] `functions/src/triggers/onUserDelete.ts`, emulator ve uçtan uca testleri
- [x] iOS ve Android izin tanımları; TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (madde 1 ve 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` ve `rules-tests/` testlerinin tamamı geçiyor
- [x] İlişki tablosunun sekiz durumu birim ve widget testleriyle doğrulanmış
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Emulator'da iki kullanıcıyla (A ve B) manuel akış çalışıyor:
  1. A, avatarla kayıt olur; B avatarsız kayıt olur
  2. A, B'yi kullanıcı adıyla bulur ve istek gönderir; B'de rozet görünür
  3. B kabul eder; ikisinin listesi de güncellenir
  4. A adını ve fotoğrafını değiştirir; B'nin listesinde yenilenir
  5. B, A'yı engeller; A aramada B'yi bulamaz
  6. B engeli kaldırır; A yeniden istek gönderir, B reddeder, A yeniden gönderemez
  7. A çevrimdışıyken istek göndermeyi dener: ağ hatası görür, bağlantı gelince istek **gitmez**
  8. A temayı ve dili değiştirir, uygulamayı yeniden açar; seçimler korunur
  9. A hesabını siler; B'nin listesinden ve Storage'dan silinir
- [x] CI'daki tüm job'lar geçiyor

## 6. Doğrulama Adımları

```bash
# Flutter
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --flavor dev -t lib/main_dev.dart --debug

# Security Rules ve Functions (Java 25+)
(cd rules-tests && npm ci && npx tsc --noEmit -p . && npm run test:emulator)
(cd functions && npm ci && npm run lint && npm run build && npm test && npm run test:emulator && npm run test:e2e)

# Uçtan uca (manuel): iki emulator veya bir emulator + bir cihaz
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

iOS derlemesi yalnızca CI'da doğrulanır; kamera izni metinleri gerçek cihazda ayrıca denenmelidir.
