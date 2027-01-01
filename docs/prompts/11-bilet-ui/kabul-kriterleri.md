# Prompt 11 — Bilet Arayüzü: Çıktılar, Kabul ve Doğrulama

[← Prompt 11](README.md)

## 4. Beklenen Çıktılar

- [x] Yeni açık ve koyu tema, `StatusColors`, `assets/fonts/` ve lisans metni
- [x] Ortak bilet, delikli çizgi ve mühür widget'ları
- [x] Yeni ana sayfa ve alt çubuk (A)
- [x] Kupon takvim, akış kartları, liderlik tablosu (B)
- [x] Bilet biçimli kanıt formu ve yırtılma (C)
- [x] TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (§2.5)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] §2.6 dışında var olan hiçbir testin beklentisi değişmedi
- [x] `functions/`, `rules-tests/`, `firestore.rules`, `storage.rules` ve `data` katmanları değişmedi
- [x] Kontrast testi iki temada geçiyor
- [x] 320 dp, %200 yazı, TR/EN, açık/koyu testlerinde taşma yok
- [x] Azaltılmış harekette hiçbir hareket oynamıyor, her içerik görünür
- [x] Onay kutlaması ≤ 1,5 sn ve kanıt başına bir kez
- [x] Gerçek Android telefonda manuel akış, açık ve koyu temada (açıkta görülmeyenler §7.4'te):
  1. Ana sayfa açılır: bilet iner, koşucu bugünün gününde durur
  2. İki aktif düelloda süresi en az kalan, kanıt bekleyen büyük bilettir (D4)
  3. Kanıt gönderilir: koçan yırtılır, ana sayfada "Hakem incelemesi bekleniyor" görünür
  4. İnternet kapalıyken gönderilir: koçan yırtılmaz, fotoğraf ve not kalır
  5. Hakem onaylar, ana sayfa açıkken: mühür vurur, puan ve sıra değişir; yeniden açınca hareket tekrarlanmaz
  6. Hakem başka bir kanıtı reddeder: mühür ve itiraz süresi görünür, puan değişmez
  7. Takvimde bir güne dokununca o kanıt açılır
  8. Liderlikte sıra değişir: satır kayar
  9. Hareketler takılmaz (`flutter run --profile`)

## 6. Doğrulama Adımları

```bash
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --flavor dev -t lib/main_dev.dart --debug

# Sunucu ve kurallar değişmedi
git diff --stat main -- functions rules-tests firestore.rules storage.rules firestore.indexes.json
git diff --stat main -- 'lib/features/*/data'
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"

# Manuel (telefon bağlantısı için README "Başlarken")
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1
```
