# Prompt 03 — Firestore & Storage Security Rules: Bağlam ve Kararlar

[← Prompt 03](README.md)

## 2. Bağlam

### 2.1 Mevcut durum

- `firestore.rules`: auth koleksiyonları açık, geri kalan her şey reddediliyor. `signedIn`, `uid`, `isAdmin`, `isOwner(id)`, `userDoc`, `isActiveUser`, `onlyChanges`, `isNullOrString` yardımcıları var.
- `storage.rules`: her şeyi reddeden bir yer tutucu.
- `rules-tests/`: 28 test, tek dosya (`test/auth-collections.test.ts`). Sonundaki "everything else (until Prompt 03)" bloğu `challenges`'ın reddedildiğini varsayıyor; bu prompt'la geçersiz kalır.
- `npm run test:emulator` yalnızca Firestore emulator'ını başlatıyor. CI'daki `rules` job'u bu komutu Java 25 ile çalıştırıyor.

### 2.2 Dikkat edilecek noktalar

- **İsim çakışması:** Koddaki `isOwner(id)` "bu uid benim mi" demektir. docs/06 §3.2 taslağındaki `isOwner(cid)` ise düello sahibini sorar. Düello için `isChallengeOwner(cid)` kullanılır.
- **Yazma sırası:** docs/04 §5'e göre önce Storage'a yükleme, sonra `proofMedia`, en son `dailyCheckIns` yazılır. Medya oluşturulurken check-in dokümanı henüz yoktur; kurallar onun varlığını şart koşamaz.
- **Kurallar filtre değildir:** Bir liste sorgusu, ancak sorgudaki koşullar kuralı kanıtlıyorsa geçer. Tek doküman okuması geçen bir kural listede reddedilebilir.
- **Olmayan doküman:** `resource` null iken `resource.data` erişimi hata verir ve okuma reddedilir.
- **Erişim limitleri:** Kurallardaki `get()`/`exists()` çağrılarının istek başına üst sınırı vardır; Storage kurallarından Firestore'a erişimde sınır daha düşüktür. Yardımcı fonksiyonlar tasarlanmadan önce güncel sınırlar resmi dokümandan doğrulanır.
- **Function'lar henüz yok:** Kurallar yalnızca istemciyi sınırlar. Function'ların yazacağı veriler testlerde `withSecurityRulesDisabled` ile hazırlanır.

### 2.3 Kararlar (2026-12-22'de önerildiği gibi onaylandı)

docs/04 ve docs/06 bu konularda eksik, çelişkili ya da güvenlik açığı bırakıyor. **Öneri** sütunu varsayılandır; prompt başlatılmadan önce onaylanır veya değiştirilir. Onaylanan karar, eski doküman metninin yerine geçer.

**Ürün davranışını etkileyenler**

| # | Konu | Sorun | Öneri |
|---|---|---|---|
| K1 | Check-in oluşturma | docs/06 §3.4 kararı bu prompt'a bırakmış: istemci mi, callable mı? | **İstemci yazar.** Rules, `dayKey`'in olası saat dilimlerine göre "bugün" olabileceğini kabaca denetler; kesin gün ve pencere kontrolünü `onCheckInCreate` yapar (Prompt 06). docs/04 §5 akışı değişmez. |
| K2 | Yasaklı/askıdaki kullanıcının okuması | docs/06 §3.1(3) okuyamaz diyor, §3.3 tablosu `signedIn` diyor | Bu prompt'taki tüm koleksiyonlarda okuma da `isActiveUser()` ister. `users` kuralları aynı kalır, `/blocked` ekranı çalışmaya devam eder. |
| K3 | Check-in silme | Tablo yalnızca `submitted`, dipnot 8 `submitted \| pending_review` diyor | **Dipnot 8 geçerli:** iki durumda da, hakem kararı yokken (`lastReviewId` boş) düzenlenir ve silinir. |
| K4 | İtiraz gerekçesi | Gerekçe zorunlu ama yazılacağı alan yok; oyuncu `checkInReviews`'a yazamıyor | `dailyCheckIns.appealReason` alanı eklenir (10–500 karakter). |
| K5 | Ek kanıt | En fazla 3 fotoğraf sınırı, 3 fotoğrafla gelen oyuncunun ek kanıt yüklemesini engelliyor | `needs_more_proof` durumunda toplam sınır 6 olur; eski `mediaIds` korunur, yalnızca ekleme yapılır. |
| K6 | Oyuncu-hakem | `{cid}_{uid}` ID'si tek rol tutabiliyor | Kayıt `role: player` olur; hakemlik yetkisi `challenges.moderatorId`'den gelir. Kendi check-in'ini inceleyemez, **kendi cezasını da** kapatamaz veya affedemez. |
| K7 | Reddedilen arkadaşlık isteği | İstek sahibi kaydı silip tekrar tekrar istek atabilir | `declined` kaydı yalnızca isteği reddeden (addressee) silebilir. |

**Güvenlik ve teknik**

| # | Konu | Sorun | Öneri |
|---|---|---|---|
| K8 | Hakem kararı sahteciliği | §3.5 örneği `playerId` ve `challengeId`'yi check-in ile karşılaştırmıyor; hakem `playerId`'yi değiştirip kendi check-in'ini onaylayabilir | İkisi de gerçek check-in'den doğrulanır. `appeal_*` kararları yalnızca `appealed`, diğerleri yalnızca `pending_review` durumunda verilir. |
| K9 | Engeli kaldırma | "Taraflardan biri" silebildiği için engellenen kişi engeli silebilir | `blocked` kaydı yalnızca `blockedBy` değiştirebilir veya silebilir. |
| K10 | Kanıtın sonradan değiştirilmesi | Storage `write` izni, onaylanmış fotoğrafın üzerine yazmaya izin verir | Kanıt dosyaları yalnızca oluşturulur; üzerine yazılamaz. Silme, check-in hâlâ silinebilirken (K3) veya hiç oluşmamışken mümkündür. |
| K11 | Taslak düelloyu okuma | Katılımcı kaydını Function yazdığı için sahip kendi taslağını okuyamıyor | `challenges` okuması sahip ve atanmış hakeme de açılır. |
| K12 | "Düellolarım" sorgusu | `userId` ile yapılan sorguda üyelik kanıtlanamıyor | Kullanıcı kendi `challengeParticipants` kayıtlarını her durumda okur. |
| K13 | Düellonun sunucu alanları | `inviteCode` zorunlu ama benzersizliğini istemci garanti edemez | `inviteCode`, `participantCount`, `winnerIds` istemciye kapalıdır; Function yazar (Prompt 05). Sahip `moderatorAccepted`'ı `true` yapamaz; hakem değişirse değer `false` olmalıdır. |
| K14 | Snapshot alanları | İstemci başkasının adını ve avatarını yazabilir | İstemcinin yazdığı `userSnapshot`, `authorSnapshot` ve `categorySnapshot` kaynak dokümanla karşılaştırılır. |
| K15 | `updatedAt` | docs/04 her dokümanda istiyor, §3.3'teki alan listelerinde yok | Bu prompt'taki koleksiyonlarda her istemci güncellemesi `updatedAt == request.time` yazar. `users` kuralları değişmez. |
| K16 | Admin erişimi | §2.2 matrisi ile §3.3 tablosu uyuşmuyor | Matris geçerli: admin kanıt medyasını ve yorumları okur, yorum yazar, cezayı kapatır veya affeder. |
| K17 | Emoji tepkileri | `reactions` sayacının yazma kuralı tanımsız | İstemciye kapalı kalır; yöntem Prompt 08'de belirlenir. |
