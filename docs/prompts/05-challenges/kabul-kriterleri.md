# Prompt 05 — Düellolar: Çıktılar, Kabul ve Doğrulama

[← Prompt 05](README.md)

## 4. Beklenen Çıktılar

- [x] `firestore.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `functions/src/{domain,callable,triggers,scheduled}/`: 9 callable, 2 yeni trigger, `dailyChallengeTick`, genişletilmiş `onUserDelete`
- [x] `functions/scripts/`: `seed-categories`, `run-tick`, genişletilmiş `backend-e2e.mjs`
- [x] `lib/features/challenges/{domain,data,presentation}/`
- [x] `lib/app/router/`: beş öğeli alt çubuk ve yeni rotalar; `lib/features/home/`; S19'da ortak düellolar
- [x] TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (madde 1 ve 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Modül §6.2 ve §6.3'ün her satırı test edilmiş
- [x] İstemci `challengeParticipants` ve `challengeInvites`'a hiçbir şey yazamıyor; yayınlanmış düelloda yalnızca iptal yapabiliyor
- [x] Son yer için paralel katılımda tam bir kişi kabul ediliyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Emulator'da üç arkadaş hesabıyla (A sahip, B oyuncu, H hakem) ve A ile arkadaş olmayan C ile manuel akış çalışıyor:
  1. A dört adımı doldurur, taslak kaydeder; taslak yalnızca A'da görünür
  2. A taslağı açar, B'yi davetli olarak seçip yayınlar; B ve H'de davet rozeti belirir
  3. B önizlemeyi açar; o sırada A cezayı değiştirir; B kabul edince uyarı alır, yeni şartları görüp kabul eder
  4. A cezayı yeniden değiştirir; B'de "Şartlar değişti" bandı görünür
  5. H reddeder; A'da "Yeni hakem seç" uyarısı çıkar; A kendini oyuncu-hakem yapar
  6. C kodla katılır; A, C'yi çıkarır; C aynı kodla dönemez. H aynı kodla oyuncu olarak katılır
  7. `run-tick` başlangıç anıyla çalıştırılır; düello Aktif sekmesine geçer, Düzenle ve İptal kaybolur, kod çalışmaz
  8. Tek oyunculu ikinci düello aynı yolla iptal olur ve nedeni görünür
  9. B adını değiştirir; A'daki oyuncu listesinde yenilenir. B ayrılır; listede "ayrıldı" görünür
  10. A çevrimdışıyken yayınlamayı dener: ağ hatası görür, girilenler durur; bağlantı gelince yayınlar, H kodla katılır
  11. A hesabını siler; H'de bekleyen düello iptal olmuş görünür, aktif düelloda "Silinmiş kullanıcı" yazar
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

# Uçtan uca (manuel)
npx firebase-tools emulators:start --project demo-vow
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories)
flutter run --flavor dev -t lib/main_dev.dart
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at <başlangıç anı>)

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayanlar: zamanlayıcının gerçekten 15 dakikada bir çalışması ve bileşik indeksler. İkisi de ilk gerçek projede denenmelidir.
