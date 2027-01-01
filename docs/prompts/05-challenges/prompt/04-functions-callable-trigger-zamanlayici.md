# Prompt 05.4 — Functions: callable, trigger, zamanlayıcı

[Prompt 05](../README.md) · ← [Functions: ortak mantık](03-functions-ortak-mantik.md) · [Betikler](05-betikler.md) →

```text
4) Functions: callable, trigger, zamanlayıcı — modül §8.4, §11
   - Hepsi europe-west1, App Check completeProfile'daki gibi. Handler'lar (db, auth, data, now)
     alır; böylece emulator testinden doğrudan çağrılır.
   - Çağıranın hesabı transaction içinde denetlenir. Hata mesajları modül §11'deki sabit adlar.
   - Kapasite, participantCount alanına değil transaction içinde okunan katılımcılara göre
     denetlenir; participantCount ve memberIds aynı transaction'da yazılır.
   - publishChallenge ve updateChallenge bütün ayarları yeniden doğrular; istemciye güvenme.
   - Kod çakışırsa yeniden üretilir (en fazla 5 deneme).
   - previewChallenge yalnızca izin verilen alanları döner; engelli, olmayan ve kapanmış kod
     aynı hatayı verir.
   - dailyChallengeTick: her 15 dakikada; BR-17. Düello başına bir transaction, durum yeniden
     okunur; biri hata verirse diğerleri sürer ve Function sonunda hata bildirir. İki kez
     çalışması challengesJoined'ı iki kez artırmaz.
   - onChallengeStatusChange: BR-18. onUserUpdate: BR-19; yalnızca ad, kullanıcı adı veya avatar
     değiştiyse çalışır.
   - onUserDelete: BR-20. TODO(prompt-05)'i kaldır, diğerlerini bırak. Mevcut "bir adımın hatası
     diğerlerini durdurmaz" düzenini koru.
   - firestore.indexes.json: modül §5'teki üç bileşik indeks.
```
