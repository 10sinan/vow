# 06 — Kimlik Doğrulama ve Yetkilendirme

## 1. Kimlik Doğrulama (Authentication)

| Konu | Karar |
|---|---|
| Sağlayıcı | Firebase Authentication |
| Yöntemler | E-posta/Şifre (doğrulama zorunlu). Google, Prompt 02b'de eklenecek. Apple MVP dışı: ücretli Apple Developer hesabı gerekir. App Store, Google girişi sunan iOS uygulamalarında Apple girişini zorunlu tutar; iOS yayınında eklenmelidir. |
| Şifre politikası | Min 8 karakter, en az 1 harf + 1 rakam (Firebase password policy) |
| Oturum | Firebase ID token (1 saat), otomatik yenileme |
| Hesap oluşturma sonrası | `onUserCreate` → `users/{uid}`, `users/{uid}/private/data` |
| Çıkış | FCM token silinir, yerel önbellek temizlenir |
| Hesap silme | Yeniden kimlik doğrulama (re-auth) zorunlu → `onUserDelete` temizlik |
| Brute-force | Firebase yerleşik koruma + App Check |

### 1.1 App Check

Firestore, Storage ve Functions için **Firebase App Check** zorunludur (Android: Play Integrity, iOS: App Attest / DeviceCheck). Debug provider yalnızca `dev` ortamında. Emulator'a bağlanırken, internet üzerinden de olsa (docs/03 §6.1), App Check kapalıdır.

## 2. Yetkilendirme Modeli (RBAC)

### 2.1 İki Seviyeli Rol Modeli

| Seviye | Rol | Nerede tutulur | Kim atar |
|---|---|---|---|
| Global | `admin` | Auth Custom Claim `role: "admin"` **ve** `users.globalRole == "admin"`; ikisi birden aranır | Yalnızca mevcut admin (callable `setUserRole`); ilki `grant-admin` betiği |
| Global | `user` | Varsayılan (claim yok) | Sistem |
| Düello | `moderator` | `challengeParticipants/{cid}_{uid}.role` + `challenges.moderatorId` | Düello sahibi (başlamadan önce; hakemin hesabı silindiyse veya yasaklandıysa aktif düelloda da) |
| Düello | `player` | `challengeParticipants/{cid}_{uid}.role` | Katılım (davet kabul / kod) |
| Nitelik | `owner` | `challenges.ownerId` | Oluşturan |

> Neden claim değil? Düello rolleri çok sayıda ve dinamiktir; claim boyutu sınırlıdır (1000 byte) ve token yenilemesi gerektirir. Bu nedenle düello rolleri Firestore'dan `get()` ile okunur.

### 2.2 Yetki Matrisi

Açıklama: ✅ izinli · ❌ yasak · 🔸 koşullu (dipnot)

#### Kullanıcı ve Sosyal

| İşlem | Misafir | User (Player) | Moderator | Admin |
|---|:-:|:-:|:-:|:-:|
| Kayıt / giriş | ✅ | — | — | — |
| Kendi profilini okuma/düzenleme | ❌ | ✅ | ✅ | ✅ |
| Başka kullanıcının public profilini okuma | ❌ | ✅ | ✅ | ✅ |
| Başkasının özel verisini (`private`) okuma | ❌ | ❌ | ❌ | ✅ |
| Arkadaşlık isteği gönder / yanıtla | ❌ | ✅ | ✅ | ✅ |
| İçerik / kullanıcı raporlama | ❌ | ✅ | ✅ | ✅ |
| Kullanıcıyı askıya alma / yasaklama | ❌ | ❌ | ❌ | 🔸¹⁶ |
| Global rol atama | ❌ | ❌ | ❌ | 🔸¹⁶ |

#### Düello

| İşlem | Üye değil | Player | Moderator | Owner | Admin |
|---|:-:|:-:|:-:|:-:|:-:|
| Düello oluşturma | ✅¹ | ✅ | ✅ | — | ✅ |
| Düello detayını okuma | 🔸² | ✅ | ✅ | ✅ | ✅ |
| Düello ayarlarını düzenleme | ❌ | ❌ | ❌ | 🔸³ | ❌ |
| Katılımcı davet / çıkarma | ❌ | ❌ | ❌ | 🔸³ | ❌ |
| Düelloyu iptal etme | ❌ | ❌ | ❌ | 🔸³ | ✅ |
| Düelloyu dondurma | ❌ | ❌ | ❌ | ❌ | ✅ |
| Davet koduyla katılma | 🔸⁴ | — | — | — | — |
| Düellodan ayrılma | — | ✅⁵ | ❌⁵ | 🔸⁵ | — |

#### Check-in, İnceleme ve Ceza

| İşlem | Üye değil | Player | Moderator | Admin |
|---|:-:|:-:|:-:|:-:|
| Check-in oluşturma | ❌ | 🔸⁶ | ❌⁷ | ❌ |
| Check-in düzenleme / silme | ❌ | 🔸⁸ | ❌ | ❌ |
| Check-in ve kanıt medyasını görüntüleme | ❌ | ✅ | ✅ | ✅ |
| Check-in onaylama / reddetme / ek kanıt isteme | ❌ | ❌ | 🔸⁹ | ❌¹⁰ |
| Ret kararına itiraz | ❌ | 🔸¹¹ | ❌ | ❌ |
| Emoji tepkisi verme | ❌ | 🔸¹⁴ | 🔸¹⁴ | ❌¹⁴ |
| Puan / streak / sayaç yazma | ❌ | ❌ | ❌ | ❌ (yalnızca Function) |
| Ceza oluşturma | ❌ | ❌ | ❌ | ❌ (yalnızca Function) |
| Sosyal ceza kanıtı yükleme | ❌ | 🔸¹² | ❌ | ❌ |
| Cezayı tamamlandı / affedildi işaretleme | ❌ | ❌ | 🔸¹³ | 🔸¹³ |
| Yorum yazma | ❌ | 🔸¹⁵ | 🔸¹⁵ | 🔸¹⁵ |
| Silinen veya gizlenen yorumu okuma | ❌ | ❌ | ❌ | ✅ |
| Kendi yorumunu silme | ❌ | ✅ | ✅ | ✅ |
| Başkasının yorumunu gizleme | ❌ | ❌ | ✅ | 🔸¹⁶ |
| Kanıtı kaldırma, gizlenen yorumu geri açma | ❌ | ❌ | ❌ | 🔸¹⁶ |

#### Sistem Verisi

| İşlem | User | Moderator | Admin |
|---|:-:|:-:|:-:|
| Kategori / rozet / rol tanımlarını okuma | ✅ | ✅ | ✅ |
| Kategori / rozet ekleme, düzenleme, kapatma | ❌ | ❌ | ✅ |
| Kategori / rozet silme | ❌ | ❌ | ❌ |
| Rol tanımı CRUD | ❌ | ❌ | ✅ |
| Rozet verme (`userBadges`) | ❌ | ❌ | ❌ (yalnızca Function) |
| Kendi bildirimlerini okuma / okundu işaretleme | ✅ | ✅ | ✅ |
| Bildirim oluşturma | ❌ | ❌ | ❌ (yalnızca Function) |
| Rapor kuyruğunu görme / çözme | ❌ | ❌ | 🔸¹⁶ |
| Moderasyon kayıtlarını okuma | ❌ | ❌ | ✅ |

**Dipnotlar**

1. `status == active` olan her kullanıcı.
2. Yalnızca geçerli davet kodu veya bekleyen davetle önizleme (callable `previewChallenge` üzerinden; doğrudan okuma yok).
3. Yalnızca `status in [draft, pending]` iken. Taslağı istemci yazar; yayınlama, `pending` düelloyu düzenleme, davet ve çıkarma callable ile yapılır. İptal her iki durumda Rules'tan geçer. Tek istisna: hesabı silinen veya yasaklanan hakemin yerine sahip, aktif düelloda `replaceModerator` ile yenisini çağırır.
4. Callable `joinChallengeByCode` ile; doğrudan `challengeParticipants` yazımı yok. Kapasite, durum, engel ve çıkarılmış olma kontrolü sunucuda.
5. Callable `leaveChallenge` ile, düello `pending` veya `active` iken ve son gün geçmeden (modules/leaderboard-penalties BR-11). Hakemliği kabul etmiş kişi ayrılamaz (aynı zamanda oynuyorsa da); sahip başlamadan önce hakemi değiştirebilir. Sahip başlamadan ayrılamaz, iptal eder; başladıktan sonra oyuncuysa ve hakem değilse ayrılabilir.
6. `submitCheckIn` ile: düello `active`, katılımcı `status == active`, `role == player`, bugün düellonun günlerinden biri ve zaman penceresi açık. Hepsi sunucu saatiyle, kesin denetlenir.
7. `allowModeratorAsPlayer == true` ise hakemin katılımcı kaydı `role: player` olur (`{cid}_{uid}` ID'si tek rol tutar); hakemlik yetkisi `challenges.moderatorId`'den gelir. **Kendi** check-in'ini inceleyemez.
8. `updateCheckIn` / `deleteCheckIn` ile: `pending_review`, henüz karar yok (`lastReviewId` boş) ve günün penceresi açık. `needs_more_proof` durumunda 12 saat içinde yalnızca `addExtraProof` ile fotoğraf eklenir; toplam en fazla 6.
9. `reviewCheckIn` ile: `challenges.moderatorId == auth.uid`, `moderatorAccepted == true`, check-in kendisinin değil, durum uygun ve süresi dolmamış.
10. Admin hakem kararı vermez, ikinci ret admin'e taşınmaz (docs/02 FR-RV-06). Kurallara aykırı kanıtı kaldırması ayrı bir işlemdir (dipnot 16).
11. `appealCheckIn` ile: yalnızca kendi check-in'i, `status == rejected`, itiraz hakkı kullanılmamış, gerekçe 10–500 karakter, retten itibaren 24 saat içinde.
12. `submitPenaltyProof` ile: yalnızca kendi cezası, düellodan ayrılmamış, `type in [social, both]`, `status == pending`, düello `active` veya `completed`.
13. `resolvePenalty` ile: kendi cezası olamaz; hakem hakemliği kabul etmiş olmalıdır. Affetme gerekçesi 10–500 karakter. Yalnızca puan cezası (`applied`) düello `active` iken affedilir (modules/leaderboard-penalties §6.3).
14. `reactToCheckIn` ile: aktif üye, düello `active` veya `completed`, kendi kanıtı değil. Admin yalnızca düellonun üyesiyse verebilir (modules/badges-comments BR-11).
15. Düello `active` veya `completed` iken.
16. Yalnızca `moderate` ve `setUserRole` callable'larıyla; istemci bu kayıtları doğrudan yazamaz. Admin kendisi hakkında karar veremez, kendi yetkisini alamaz; başka bir admine hesap işlemi için önce yetkisi alınır (modules/admin BR-02, BR-16).

## 3. Firestore Security Rules Mantığı

### 3.1 Genel Kurallar

1. **Varsayılan reddet:** Eşleşmeyen her yol için `allow read, write: if false;`
2. **Kimlik zorunlu:** Tüm okuma/yazma `request.auth != null` gerektirir.
3. **Aktif kullanıcı:** Okuma ve yazma, admin dahil, kullanıcının `status == active` olmasını gerektirir. İstisna: `users`, `private/data` ve `usernames` okumaları `signedIn` ile yetinir; engelli kullanıcı kendi durumunu görüp `/blocked` ekranına düşebilmelidir. Başkasının `private/data`'sını okuyan admin bu istisnaya girmez, `active` olmalıdır.
4. **Alan beyaz listesi:** Create/update'te `request.resource.data.keys().hasOnly([...])` ve update'te `diff(resource.data).affectedKeys().hasOnly([...])` ile yalnızca izinli alanlar değiştirilebilir.
5. **Sunucu alanları korunur:** `score`, `currentStreak`, `longestStreak`, `*Count`, `pointsAwarded`, `rank`, `globalRole`, `stats` istemci tarafından hiçbir zaman yazılamaz.
6. **Zaman damgası:** Create'te `createdAt` ve `updatedAt`, update'te `updatedAt` için `== request.time` zorunlu; `createdAt` değişmez. `users` ve `private/data` güncellemeleri bu kuralın dışındadır.
7. **Tip ve boyut doğrulama:** string uzunlukları, enum değerleri, liste boyutları kontrol edilir.
8. **Append-only kayıtlar:** `checkInReviews` istemciye tamamen kapalıdır; Function yalnızca ekler.
9. **Snapshot'lar doğrulanır:** İstemcinin yazdığı `authorSnapshot` ve `categorySnapshot` kaynak dokümanla aynı olmalıdır.
10. **Kurallar filtre değildir:** Sorgu, kuralı kanıtlayan koşulu içermelidir. Üyelikle korunan koleksiyonlarda (`dailyCheckIns`, `proofMedia`, `checkInReviews`, `penalties`, `comments`) her sorguda `challengeId ==` filtresi bulunur.
11. **Platform sınırları** ([Firestore](https://firebase.google.com/docs/firestore/security/rules-conditions#access_call_limits), [Storage](https://firebase.google.com/docs/storage/security/rules-conditions)):
    - Firestore: `get()`/`exists()` tek doküman isteğinde ve sorguda en fazla 10; transaction, batch ve çoklu okumada toplam 20. İstek başına en fazla 1000 ifade.
    - Storage: tek değerlendirmede en fazla 2 Firestore dokümanı.
    - Bu erişimler okuma olarak faturalanır.

### 3.2 Yardımcı Fonksiyonlar

Kuralların tamamı `firestore.rules` dosyasındadır. Rol kontrolleri:

```javascript
function isOwner(id)    { return signedIn() && uid() == id; }          // kullanıcının kendi dokümanı
function isActiveUser() { return signedIn() && userDoc().data.status == 'active'; }
function isAdmin()     { return signedIn() && request.auth.token.role == 'admin' && userDoc().data.globalRole == 'admin'; }

function isMember(cid)  { return signedIn() && participant(cid).data.status == 'active'; }
function isModerator(cid)      { return signedIn() && challenge(cid).data.moderatorId == uid(); }
function isAcceptedModerator(cid) { return isModerator(cid) && challenge(cid).data.moderatorAccepted; }  // yetki isteyen yazmalar
function isChallengeOwner(cid) { return signedIn() && challenge(cid).data.ownerId == uid(); }
```

### 3.3 Koleksiyon Bazlı Kural Özeti

`users`, `private/data` ve `usernames` dışındaki her hücre ayrıca `isActiveUser` ister (§3.1 madde 3). Güncellemelerde `updatedAt` her zaman yazılır.

| Koleksiyon | read | create | update | delete |
|---|---|---|---|---|
| `users/{uid}` | signedIn | ❌ (Function) | sahibi; yalnızca `displayName, photoUrl, bio, timezone, locale, notificationPrefs`; değişen `photoUrl` `null` veya kendi avatar dosyasının Storage adresi olmalı | ❌ (Function) |
| `users/{uid}/private/data` | sahibi \| aktif admin | ❌ | sahibi; `fcmTokens` | ❌ |
| `usernames/{name}` | signedIn | ❌ (Function: `completeProfile`, bkz. modules/auth BR-04) | ❌ | ❌ (Function: `onUserDelete`) |
| `roles/*` | aktif kullanıcı | admin | admin; `isSystem` değişmez | admin (`isSystem == false`) |
| `challengeCategories/*` | aktif kullanıcı | admin; `slug` küçük harf, rakam, tire, 2–40 karakter, `new` değil | admin; `slug` değişmez | ❌ (kapatılır) |
| `badges/*` | aktif kullanıcı | admin; aynı `slug` biçimi | admin; `slug` ve `criteria` değişmez | ❌ (kapatılır) |
| `challenges/{cid}` | üye (`memberIds` veya katılımcı kaydı) \| sahip \| atanmış hakem \| admin | `ownerId == uid`, `status == draft`, `moderatorAccepted == false`, hakemle arada engel yok; sunucu alanları gönderilmez | sahip: yalnızca `draft` iken ayarlar ve `draft→cancelled` (hakem değişirse `moderatorAccepted = false`); `pending` iken yalnızca `status` ile `pending→cancelled`. Yayınlama ve `pending` düzenlemesi Function'dadır. Admin: yalnızca `status` (`draft/pending/active/frozen→cancelled`, `active↔frozen`) | ❌ (iptal = status) |
| `challengeParticipants/{id}` | kendi kaydı \| aynı düellonun üyesi, sahibi, hakemi \| admin | ❌ (Function / callable) | ❌ (Function / callable) | ❌ |
| `challengeInvites/{id}` | davet eden \| davetli | ❌ (callable) | ❌ (callable) | ❌ |
| `inviteCodes/{kod}` | ❌ | ❌ (Function) | ❌ | ❌ |
| `dailyCheckIns/{cid_uid_day}` | `isMember(cid)` \| admin; kullanıcı kendi olmayan dokümanını `get` edebilir | ❌ (callable) | ❌ (callable) | ❌ (callable) |
| `proofMedia/{id}` | `isMember(challengeId)` \| admin | ❌ (callable) | ❌ | ❌ |
| `checkInReviews/{id}` | `isMember` \| admin | ❌ (callable) | ❌ | ❌ |
| `penalties/{id}` | `isMember` \| admin | ❌ (Function) | ❌ (callable) | ❌ |
| `streaks/*` | aktif kullanıcı; sorgu `scope == global` içerir | ❌ | ❌ | ❌ |
| `userBadges/*` | aktif kullanıcı | ❌ | ❌ | ❌ |
| `comments/{id}` | üye, yalnızca `status == visible` (sorguda da bulunur) \| admin | üye \| admin, `authorId == uid`, 1–300 karakter, check-in aynı düelloda, düello `active` veya `completed` | yazar: `visible→deleted`; kabul etmiş hakem: `visible→hidden`, `hiddenBy == uid`. Admin `moderate` ile gizler ve geri açar | ❌ |
| `friendships/{a_b}` | `uid in userIds`; taraflar olmayan dokümanı `get` edebilir | `requesterId == uid`, ID = sıralı(a,b), `status == pending`; ilişki yokken `status == blocked` ve `blockedBy == uid` | addressee: `pending → accepted/declined`; iki taraf: `→ blocked`, `blockedBy == uid` (reddedilen istek sahibi hariç) | `pending/accepted`: iki taraf; `declined`: addressee; `blocked`: `blockedBy` |
| `notifications/{id}` | `userId == uid` | ❌ (Function) | alıcı: yalnızca `isRead` | alıcı |
| `reports/{id}` | admin | `reporterId == uid`, `status == open` | ❌ (`moderate`) | ❌ |
| `moderationActions/{id}` | admin | ❌ (Function) | ❌ | ❌ |

**Avatar adresi:** Serbest bir adres, profili açan herkesin IP adresini toplamaya yarar. Bu yüzden yeni `photoUrl` yalnızca sahibin kendi `avatars/{uid}/avatar.jpg` dosyasını gösterebilir; değişmeyen değer yeniden denetlenmez. Kural, bucket'ı `request.auth.token.aud` (proje kimliği) ile sabitler. Bu alan Rules dokümanında geçmediği için ilk gerçek projede doğrulanmalıdır; yoksa yalnızca dosya yolu denetlenir.

### 3.4 Check-in, Hakem Kararı ve Ceza

`dailyCheckIns`, `proofMedia`, `checkInReviews` ve `penalties` istemciye kapalıdır; hepsini callable'lar yazar (modules/checkins-review §8.4, modules/leaderboard-penalties §8.4). Nedenleri:

- Rules'ta saat dilimi hesabı yoktur; gün ve pencere yalnızca Function'da kesin denetlenir.
- Kanıtın durumu ile karar kaydı aynı transaction'da değişir, ret nedeni kullanıcıya anında döner.
- Hakemin kararı, gördüğü içeriğe (`revision`) bağlanır.
- Affetme puanı değiştirir; puanı istemci yazamayacağı için ceza kararı da Function'dadır.

Kimin hangi durumda ne yapabildiği: modules/checkins-review §6.2, modules/leaderboard-penalties §6.3.

## 4. Storage Security Rules Mantığı

| Yol | read | create | update (üzerine yazma) | delete |
|---|---|---|---|---|
| `avatars/{uid}/avatar.jpg` | aktif kullanıcı | sahibi, `image/jpeg`, < 2 MB | sahibi, aynı koşullar | sahibi |
| `proofs/{cid}/{uid}/{checkInId}/{mediaId}.jpg` | düello üyesi \| admin; yalnızca `get`, listelenemez | sahibi, aktif oyuncu, `image/jpeg`, < 5 MB | ❌ | ❌ (Function) |
| `penalties/{cid}/{uid}/{penaltyId}/{mediaId}.jpg` | düello üyesi \| admin; yalnızca `get`, listelenemez | sahibi, kendi `pending` sosyal cezası, `image/jpeg`, < 5 MB | ❌ | ❌ (Function) |
| `badges/{file}` | aktif kullanıcı | admin, PNG/WebP/JPEG, < 2 MB | admin | admin |

- Her satır ayrıca kullanıcının `active` olmasını ister. Üyelik ve durum bilgisi Firestore'dan okunur; değerlendirme başına en fazla 2 doküman okunabilir. Bu yüzden hesap durumu ve admin denetimi tek `get` ile yapılır.
- `badges/` yolu kullanılmıyor (Prompt 10 D9); kuralı durur.
- Kanıt dosyaları bir kez yazılır ve istemci silemez. Silebilseydi, Function dosyayı doğruladıktan sonra yolu boşaltıp yerine başka bir fotoğraf koyabilirdi. Ceza fotoğrafları da böyledir.
- Hiç yüklenmemiş bir dosyanın sonradan yüklenmesini Rules engelleyemez (2 doküman sınırı). Check-in ve ceza callable'ları her dosyanın var olduğunu, türünü ve boyutunu doğrular.
- Bu sınır yüzünden düellonun `active` olması yükleme sırasında denetlenmez; callable denetler. Kaydı olmayan dosya uygulamada gösterilmez.
- Storage kurallarının Firestore'u okuyabilmesi için ilk deploy'da Firebase CLI'ın istediği IAM izni verilmelidir.

## 5. Cloud Functions Yetki Kontrolleri

- Callable Function'lar `context.auth` ve App Check token'ını doğrular.
- Admin denetimi (`setUserRole`, `moderate`, `resolvePenalty`): token'daki `role == admin` claim'i ve transaction içinde okunan `globalRole == admin` birlikte aranır; hesap `active` olmalıdır.
- `setUserRole`: kişi kendi admin yetkisini kaldıramaz (son admin koruması). `moderate`: kişi kendisi hakkında karar veremez, admine hesap işlemi yapılamaz (modules/admin BR-16).
- Düello callable'ları (modules/challenges §8.4): çağıranın e-postası doğrulanmış; `users` dokümanı var, `active` ve profil kurulumu bitmiş. Hepsi yazmayla aynı transaction içinde denetlenir.
- `joinChallengeByCode`: kod geçerli, düello `pending` ve başlangıcı gelmemiş, yer var, kullanıcı zaten üye değil, sahiple arasında engel yok, düellodan çıkarılmamış.
- Check-in callable'ları (modules/checkins-review §8.4) aynı hesap denetimini yapar; düello, katılımcı kaydı ve kanıt yazmayla aynı transaction'da okunur. `reactToCheckIn` de böyledir. `replaceModerator` yalnızca hakemsiz kalmış (hakemin hesabı silinmiş veya yasaklanmış) aktif düelloda, düellodan ayrılmamış sahibe açıktır.
- Ceza callable'ları (modules/leaderboard-penalties §8.4) aynı hesap denetimini yapar. `resolvePenalty`'de admin olmayan çağıran hakem olarak değerlendirilir.
- Trigger Function'lar Admin SDK ile Rules'u bypass eder; bu nedenle her trigger kendi iş kuralı doğrulamasını yapar ve idempotenttir.

## 6. Test Gereksinimleri

Her kural için `@firebase/rules-unit-testing` ile en az şu senaryolar yazılır:

- Misafir hiçbir şey okuyamaz/yazamaz.
- Üye olmayan kullanıcı düello, check-in, kanıt, yorum okuyamaz.
- Hiçbir istemci (oyuncu, hakem, admin) check-in, fotoğraf kaydı, hakem kararı veya ceza yazamaz; kanıt ve ceza dosyasını silemez, klasörü listeleyemez.
- Player `score`, `currentStreak`, `pointsAwarded` alanlarını yazamaz.
- Üye, silinen veya gizlenen yorumu okuyamaz; `status` filtresi olmayan yorum sorgusu reddedilir.
- Hakemliği kabul etmemiş kişi yorum gizleyemez. Ceza affedememesi `resolvePenalty` testlerindedir.
- Admin olmayan kategori/rozet yazamaz; admin de silemez.
- Claim'i olup `globalRole`'u olmayan (ve tersi) admin sayılmaz; yasaklı admin hiçbir şey okuyamaz.
- Hiçbir istemci rapor kapatamaz, `moderationActions` yazamaz.
- Yasaklı kullanıcı yazma yapamaz.

Callable'lar aynı şekilde emulator'da test edilir: başkası adına veya aynı gün ikinci check-in, hakemin kendi kanıtına kararı, gerekçesiz ret.
