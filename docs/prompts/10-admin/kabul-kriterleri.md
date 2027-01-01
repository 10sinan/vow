# Prompt 10 — Admin Paneli ve Moderasyon: Çıktılar, Kabul ve Doğrulama

[← Prompt 10](README.md)

## 4. Beklenen Çıktılar

- [x] `firestore.rules`, `storage.rules`, `firestore.indexes.json` ve testleri
- [x] `setUserRole`, `moderate`, `onReportWrite`, `onModerationActionCreate`; genişletilmiş `dailyChallengeTick`, `onUserUpdate`, `onUserDelete`
- [x] `functions/scripts/grant-admin.mjs` ve `npm run grant-admin`
- [x] `lib/features/admin/`: domain, data ve modül §8.3'teki ekranlar
- [x] Ayarlar'da "Yönetim" satırı, `/admin/**` guard'ı, yenilenen `/blocked`
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (§2.4 ve madde 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] §2.5 dışında var olan hiçbir testin beklentisi değişmedi
- [x] Yetkisi alınan admin, token'ı yenilenmeden de hiçbir admin işlemi yapamıyor
- [x] Her moderasyon işlemi `moderationActions`'ta; istemciden rapor kapatan veya kayıt atlayan yol yok. Bilinen istisna: `adminStatusChange` kuralı 10b'ye kadar açık kalır, arayüzü yoktur
- [x] Yinelenen `moderate` çağrısı ikinci uyarı, ikinci askı veya ikinci kayıt oluşturmuyor
- [x] Kaldırılan fotoğraf Storage'da yok; biten düellonun puanı ve sırası değişmiyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. M admin; A sahip-oyuncu, B oyuncu, H hakem:
  1. `grant-admin` M'yi admin yapar: Ayarlar'da "Yönetim" belirir. A'da satır yoktur, `/admin` açılmaz
  2. M yeni kategori ekler: A'nın sihirbazında görünür. Kapatır: kaybolur
  3. M yeni rozet ekler: A'nın vitrininde soluk görünür. Kapatır: kaybolur
  4. A, B'nin yorumunu bildirir: M'nin kuyruğunda görünür. M kaldırır ve B'yi uyarır: yorum A'da kaybolur, B'ye gerekçeli uyarı, A'ya "inceledik" gelir
  5. M, B'nin sayfasında geçmişi görür ve yorumu geri açar: yorum yeniden görünür
  6. H, B'nin kanıtını bildirir. M fotoğrafı bulanık görür, açar ve kaldırır: kanıt reddedilmiş görünür, puan ve ceza değişir, itiraz düğmesi yoktur
  7. M, B'yi 1 gün askıya alır: B'nin açık ekranı `/blocked` olur, neden ve tarih yazar. M engeli kaldırır: B uygulamaya döner ve düellodadır
  8. M, H'yi yasaklar: A'nın düellosunda hakem düşer, A yeni hakem çağırabilir
  9. M, A'ya admin yetkisi verir: A'da panel açılır. M yetkiyi A panelin içindeyken alır: A ana sayfaya döner
  10. M kendi yetkisini alamaz ve kendisini yasaklayamaz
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

# Uçtan uca (manuel; telefon bağlantısı için README "Başlarken")
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1

# Değişen testler, gizli dosya ve domain saflığı
git diff --stat main -- rules-tests functions/src/penalties.emulator.test.ts
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayan: üç bileşik indeks ve Storage kuralının iki doküman sınırı. İlk gerçek projede denenmelidir.
