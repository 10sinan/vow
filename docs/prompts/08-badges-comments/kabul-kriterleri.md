# Prompt 08 — Rozetler, Yorumlar ve Tepkiler: Çıktılar, Kabul ve Doğrulama

[← Prompt 08](README.md)

## 4. Beklenen Çıktılar

- [x] `functions/src/domain/`: `badge.ts`, `reaction.ts`; `functions/src/data/badgeStore.ts`
- [x] Yeni Function'lar: `reactToCheckIn`, `onCommentWrite`, `onStreakWrite`; genişletilmiş `onChallengeStatusChange`, `deleteCheckIn`, `onUserDelete`
- [x] `seed:badges` betiği ve altı rozet tanımı
- [x] `firestore.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `lib/features/comments/` ve `lib/features/badges/`
- [x] S13'te yorum ve tepkiler, akış kartında sayılar, S19 ve S20'de vitrin
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (madde 9)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Üye, silinen veya gizlenen yorumu ne tek tek ne listeyle okuyabiliyor
- [x] Yorum veya tepki geldikten sonra hakemin açık ekrandaki kararı geçiyor
- [x] Silinip aynı gün yeniden yüklenen kanıt yorumsuz ve tepkisiz başlıyor
- [x] Rozet trigger'ları iki kez çalışınca ikinci çalıştırma hiçbir şeyi değiştirmiyor
- [x] İstemci tepki, yorum sayısı ve rozet yazamıyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. A sahip-oyuncu, B oyuncu, H hakem; 3 günlük, her gün düello. `tick` anları Prompt 07 §5'teki gibidir:
  1. `seed:badges` çalıştırılır; A kendi profilinde altı soluk rozet görür, B'nin profilini açınca rozet bölümü görmez
  2. A kanıt gönderir. B 🔥 verir, sonra 👏'ye geçer: sayı 1 kalır. A kendi kanıtına tepki veremez
  3. B yorum yazar; A'nın açık ekranında belirir. Akış yenilenince kartta tepki ve yorum sayısı görünür
  4. H, 3. adımdan önce açtığı inceleme ekranından onaylar: karar geçer
  5. A yorum yazar ve siler; H, B'nin yorumunu gizler; B'nin ekranında ikisi de kaybolur
  6. B kanıt gönderir, A yorum yazar, B kanıtı silip yeniden yükler: yeni kanıt yorumsuzdur
  7. A, B'nin bir yorumunu bildirir: rapor `targetType: comment` ile oluşur
  8. Üç günün üçünde de A'nın kanıtı onaylanır, B sonraki günleri kaçırır; son `tick` ile düello biter. A İlk Düello, Kusursuz Düello ve Şampiyon'u; B, bir onayı varsa yalnızca İlk Düello'yu alır
  9. A ikinci bir düelloyu kazanır (kayıtlar betikle hazırlanabilir): Şampiyon "×2", İlk Düello tek görünür
  10. Bağlantı kesikken yazılan yorum hata verir, metin alanda kalır; bağlantı gelince kendiliğinden gönderilmez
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
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories)
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:badges)
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayan: yorumların bileşik indeksi. İlk gerçek projede denenmelidir.
