# Prompt 09 — Uygulama İçi Bildirimler: Çıktılar, Kabul ve Doğrulama

[← Prompt 09](README.md)

## 4. Beklenen Çıktılar

- [x] `functions/src/domain/notification.ts`, `functions/src/data/notificationStore.ts`
- [x] Yeni trigger'lar: `onFriendshipWrite`, `onInviteWrite`, `onCheckInWrite`, `onPenaltyWrite`, `onUserBadgeCreate`; genişletilmiş `onChallengeStatusChange`, `onCommentWrite`, `onUserDelete`
- [x] `firestore.indexes.json`: liste indeksi ve TTL
- [x] `lib/features/notifications/`: domain, data, zil ve liste ekranı
- [x] `/notifications` rotası, dört sekmede zil
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (§2.4 ve madde 8)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] `firestore.rules` değişmedi
- [x] Her trigger iki kez çalışınca ikinci çalıştırma hiçbir şeyi değiştirmiyor; okunmuş bildirim okunmuş kalıyor
- [x] Bildirim yazılamasa da karar, puan, düello başlangıcı ve bitişi etkilenmiyor
- [x] Kayıtlarda ad, yorum metni, gerekçe veya ceza görevi yok
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. A sahip-oyuncu, B oyuncu, H hakem; A ile H baştan arkadaştır:
  1. B, A'ya istek gönderir: A'nın zilinde 1 görünür. B geri çeker: kaybolur. Yeniden gönderir, A kabul eder: A'nınki silinir, B'ye kabul bildirimi gelir
  2. A düello açıp B'yi ve H'yi davet eder: ikisi de bildirimden daveti açıp kabul eder, davet bildirimi kaybolur
  3. A kural metnini değiştirir: B'ye ve H'ye "şartlar değişti" gelir, A'ya gelmez
  4. Düello başlar: üçüne de bildirim gelir
  5. A ve B kanıt gönderir: H'de tek satır, "2 kanıt". H birini onaylar: sayı 1 olur. Diğerinden ek kanıt ister: satır kaybolur, B'ye bildirim gelir
  6. B ek kanıt yükler: B'nin "ek fotoğraf istendi" satırı kaybolur, H'de satır yeniden, okunmamış görünür. H reddeder, B itiraz eder, H itirazı reddeder: B'de tek satır kalır, iki rette de yenilenir
  7. B'ye ceza bildirimi gelir; H affeder: satır "affedildi" olur
  8. B, A'nın kanıtına yorum yazar: A'ya gelir. H yorumu gizler: A'nın listesinden kaybolur
  9. Düello biter: üyelere bitiş, kazanana rozet bildirimi gelir; rozet bildirimi Profil sekmesini açar
  10. "Tümünü okundu yap" sayıyı sıfırlar. Uygulama dili değişince eski bildirimler de yeni dilde görünür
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

# Kurallar, gizli dosya ve domain saflığı
git diff --stat main -- firestore.rules
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayan: liste indeksi ve TTL. İlk gerçek projede denenmelidir.
