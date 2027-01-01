# Prompt 06 — Check-in ve Hakem İncelemesi: Çıktılar, Kabul ve Doğrulama

[← Prompt 06](README.md)

## 4. Beklenen Çıktılar

- [x] `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `functions/src/domain/checkIn.ts`, 7 yeni callable (D4 onaylanmazsa 6), genişletilmiş `dailyChallengeTick` ve `onUserDelete`
- [x] `functions/scripts/`: `start-now`, genişletilmiş `backend-e2e.mjs`
- [x] `lib/features/checkins/` ve `lib/features/reviews/`
- [x] Ana Sayfa kartları, düelloda Özet ve Akış, S12–S15, yeni rotalar
- [x] Sihirbazda boş kategori mesajı
- [x] TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (madde 1 ve 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Modül §6.2, BR-13, BR-17, BR-18 ve §9.1'in her satırı test edilmiş
- [x] İstemci `dailyCheckIns` ve `checkInReviews`'a hiçbir şey yazamıyor; gönderilmiş bir fotoğrafı silemiyor veya değiştiremiyor
- [x] Hakem ile zamanlayıcı aynı kanıta aynı anda karar verince tam bir kayıt oluşuyor
- [x] Yüklenen fotoğrafın uzun kenarı en çok 1920 piksel, konum bilgisi yok
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. Hesaplar: A sahip-oyuncu, B oyuncu, H hakem, Y düelloda olmayan. B, H ve Y, A'nın arkadaşı:
  1. A düelloyu kurar, B ve H kabul eder; `start-now` ile düello bugün başlar, Ana Sayfa'da "Kanıt yükle" kartı belirir
  2. A kamerayla bir, galeriden bir fotoğraf ve not gönderir; ilerleme görünür, kart "inceleme bekleniyor" olur
  3. A notu düzenler; sonra kanıtı silip yenisini gönderir
  4. `adb reverse --remove-all` ile bağlantı kesilir (USB'de uçak modu yetmez). B göndermeyi dener: ağ hatası görür, fotoğraf ve not durur; portlar yeniden bağlanınca gönderir
  5. H kuyrukta ikisini görür; A'dan ek kanıt ister, B'yi gerekçeyle reddeder
  6. A ek kanıt ekler, kanıt kuyruğa döner; H onaylar
  7. B gerekçeyi okur, itiraz eder; H itirazı reddeder; B'de yeniden itiraz düğmesi yoktur
  8. Akışta, takvimde ve karar geçmişinde sonuçlar doğru görünür
  9. "Yalnızca kamera" ve "not zorunlu" ikinci düello (A, B, H) `start-now` ile başlar; galeri görünmez, notsuz gönderilemez. A bir kanıt gönderir, karar verilmez
  10. `tick` 49 saat sonrasıyla çalıştırılır: A'nın kanıtı "otomatik onaylandı" olur
  11. Aynı düelloda B kanıt gönderir; H hesabını siler; A, Y'yi hakemliğe çağırır; Y kabul edip B'nin kanıtını kuyrukta görür (D4 onaylandıysa)
  12. B hesabını siler; akışta sonuçlanmış kanıtı "Silinmiş kullanıcı" ve fotoğrafsız görünür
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
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at <49 saat sonrası>)

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayanlar: zamanlayıcının gerçekten 15 dakikada bir çalışması, bileşik indeksler ve Functions'ın Storage'a gerçek projedeki erişim izni. Üçü de ilk gerçek projede denenmelidir. iOS'ta kamera yalnızca bir Mac'le denenebilir.
