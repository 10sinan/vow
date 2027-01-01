# Prompt 07 — Puan, Seri, Ceza ve Liderlik: Çıktılar, Kabul ve Doğrulama

[← Prompt 07](README.md)

## 4. Beklenen Çıktılar

- [x] `functions/src/domain/`: `scoring.ts`, `closing.ts`, `globalStreak.ts`, `result.ts`, `penalty.ts`
- [x] `functions/src/data/standingStore.ts`; genişletilmiş `applyDecision`, `dailyChallengeTick`, `onChallengeStatusChange`, `onUserDelete`
- [x] 2 yeni callable: `submitPenaltyProof`, `resolvePenalty`
- [x] `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `lib/features/leaderboard/` ve `lib/features/penalties/`
- [x] Liderlik sekmesi, sonuç kartı, S17, kaçırılan gün, onay animasyonu, profilde genel seri; yeni rotalar
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (madde 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Modül BR-02–BR-06, BR-09, BR-12, BR-15 ve §6.3'ün her satırı test edilmiş
- [x] Zamanlayıcının her adımı iki kez çalışınca ikinci çalıştırma hiçbir şeyi değiştirmiyor
- [x] Geç gelen ret sonraki günlerin puanını düzeltiyor; kesinleşen redde itiraz edilemiyor
- [x] İstemci puan, seri, ceza ve ceza fotoğrafı kaydı yazamıyor; ceza dosyasını silemiyor
- [x] Bitmiş düelloda hiçbir işlem puanı, sırayı veya kazananı değiştirmiyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. Bir gün bitiminden 5 dakika sonra kapandığı için `tick` anları düellonun saat diliminde ertesi gün 00:10'dur. Hesaplar: A sahip-oyuncu, B oyuncu, H hakem. Düello 3 günlük, her gün, ceza "ikisi birden": 5 puan ve "Gruba kahve ısmarla":
  1. A düelloyu kurar, B ve H kabul eder; `start-now` ile bugün başlar. Liderlik sekmesinde herkes 0 puandır
  2. A kanıt gönderir, ekranı açık bırakır; H'nin onayı bilgisayardan, H'nin oturumuyla emulator'daki `reviewCheckIn` çağrılarak verilir. A'da animasyon oynar, puanı 11 olur, profilinde genel seri 1 görünür
  3. B kanıt gönderir, H reddeder. B'nin puanı değişmez
  4. `tick`, ikinci günün 00:10'uyla çalıştırılır: kaçırma yazılmaz (iki oyuncunun da kanıtı var)
  5. `tick`, üçüncü günün 00:10'uyla çalıştırılır: B'nin reddi kesinleşir; A ve B'nin ikinci günü "Kaçırıldı" olur. A 1, B −20 puandır; A'nın bir, B'nin iki cezası vardır
  6. A ceza kanıtı yükler; H tamamlandı der. A'nın puanı değişmez
  7. H, B'nin bir cezasını gerekçeyle affeder: B −15 olur
  8. `tick`, son günün ertesinin 00:10'uyla çalıştırılır: düello biter. A −9, B −25 puandır; A kazanan görünür, profilinde kazandığı düello 1 olur
  9. H, B'nin kalan cezalarından birini affeder: ceza kapanır; puan, ceza sayısı ve sıra değişmez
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
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run start-now -- --challenge <düello ID>)
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at <§5'teki an>)

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayanlar: zamanlayıcının gerçekten 15 dakikada bir çalışması ve bileşik indeksler. İkisi de ilk gerçek projede denenmelidir.
