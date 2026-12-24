# 06 — Kimlik Doğrulama ve Yetkilendirme

## 1. Kimlik Doğrulama (Authentication)

| Konu | Karar |
|---|---|
| Sağlayıcı | Firebase Authentication |
| Yöntemler | E-posta/Şifre (doğrulama zorunlu), Google. Apple MVP dışı: ücretli Apple Developer hesabı gerekir. App Store, Google girişi sunan iOS uygulamalarında Apple girişini zorunlu tutar; iOS yayınında eklenmelidir. |
| Şifre politikası | Min 8 karakter, en az 1 harf + 1 rakam (Firebase password policy) |
| Oturum | Firebase ID token (1 saat), otomatik yenileme |
| Hesap oluşturma sonrası | `onUserCreate` → `users/{uid}`, `users/{uid}/private/data` |
| Çıkış | FCM token silinir, yerel önbellek temizlenir |
| Hesap silme | Yeniden kimlik doğrulama (re-auth) zorunlu → `onUserDelete` temizlik |
| Brute-force | Firebase yerleşik koruma + App Check |

### 1.1 App Check

Firestore, Storage ve Functions için **Firebase App Check** zorunludur (Android: Play Integrity, iOS: App Attest / DeviceCheck). Debug provider yalnızca `dev` ortamında.

## 2. Yetkilendirme Modeli (RBAC)

### 2.1 İki Seviyeli Rol Modeli

| Seviye | Rol | Nerede tutulur | Kim atar |
|---|---|---|---|
| Global | `admin` | Auth Custom Claim `role: "admin"` (+ `users.globalRole` aynası) | Yalnızca mevcut admin (callable `setUserRole`) |
| Global | `user` | Varsayılan (claim yok) | Sistem |
| Düello | `moderator` | `challengeParticipants/{cid}_{uid}.role` + `challenges.moderatorId` | Düello sahibi (başlamadan önce) |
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
| Kullanıcıyı askıya alma / yasaklama | ❌ | ❌ | ❌ | ✅ |
| Global rol atama | ❌ | ❌ | ❌ | ✅ |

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
| Emoji tepkisi (`reactions`) yazma | ❌ | ❌¹⁴ | ❌¹⁴ | ❌¹⁴ |
| Puan / streak / sayaç yazma | ❌ | ❌ | ❌ | ❌ (yalnızca Function) |
| Ceza oluşturma | ❌ | ❌ | ❌ | ❌ (yalnızca Function) |
| Sosyal ceza kanıtı yükleme | ❌ | 🔸¹² | ❌ | ❌ |
| Cezayı tamamlandı / affedildi işaretleme | ❌ | ❌ | 🔸¹³ | 🔸¹³ |
| Yorum yazma | ❌ | ✅ | ✅ | ✅ |
| Kendi yorumunu silme | ❌ | ✅ | ✅ | ✅ |
| Başkasının yorumunu gizleme | ❌ | ❌ | ✅ | ✅ |

#### Sistem Verisi

| İşlem | User | Moderator | Admin |
|---|:-:|:-:|:-:|
| Kategori / rozet / rol tanımlarını okuma | ✅ | ✅ | ✅ |
| Kategori / rozet / rol CRUD | ❌ | ❌ | ✅ |
| Rozet verme (`userBadges`) | ❌ | ❌ | ❌ (yalnızca Function) |
| Kendi bildirimlerini okuma / okundu işaretleme | ✅ | ✅ | ✅ |
| Bildirim oluşturma | ❌ | ❌ | ❌ (yalnızca Function) |
| Rapor kuyruğunu görme / çözme | ❌ | ❌ | ✅ |

**Dipnotlar**

1. `status == active` olan her kullanıcı.
2. Yalnızca geçerli davet kodu veya bekleyen davetle önizleme (callable `previewChallenge` üzerinden; doğrudan okuma yok).
3. Yalnızca `status in [draft, pending]` iken. Taslağı istemci yazar; yayınlama, `pending` düelloyu düzenleme, davet ve çıkarma callable ile yapılır. İptal her iki durumda Rules'tan geçer.
4. Callable `joinChallengeByCode` ile; doğrudan `challengeParticipants` yazımı yok. Kapasite, durum, engel ve çıkarılmış olma kontrolü sunucuda.
5. Callable `leaveChallenge` ile, düello `pending` veya `active` iken. Hakemliği kabul etmiş kişi ayrılamaz (aynı zamanda oynuyorsa da); sahip başlamadan önce hakemi değiştirebilir. Sahip başlamadan ayrılamaz, iptal eder; başladıktan sonra oyuncuysa ve hakem değilse ayrılabilir.
6. Düello `active`, katılımcı `status == active`, `role == player`, doküman ID'si `{cid}_{uid}_{dayKey}` ile eşleşiyor ve `dayKey` bugünün anahtarı. Rules günü kabaca, `onCheckInCreate` kesin olarak denetler (§3.4).
7. `allowModeratorAsPlayer == true` ise hakemin katılımcı kaydı `role: player` olur (`{cid}_{uid}` ID'si tek rol tutar); hakemlik yetkisi `challenges.moderatorId`'den gelir. **Kendi** check-in'ini inceleyemez.
8. Yalnızca `status == submitted | pending_review` henüz hakem kararı yokken (`lastReviewId` boş ve `checkInReviews/{checkInId}` yok) ve check-in'in günü geçmemişken (§3.4'teki kaba gün denetimiyle). `needs_more_proof` durumunda, kararın üzerinden 12 saat geçmeden, yalnızca `mediaIds` listesinin sonuna ekleme yapılır; toplam en fazla 6.
9. Yalnızca `challenges.moderatorId == auth.uid`, `playerId != auth.uid` ve check-in durumu uygun olduğunda.
10. Admin hakem kararını doğrudan vermez; eskalasyon (P2) callable Function üzerinden yapılır.
11. Yalnızca kendi check-in'i, `status == rejected`, itiraz hakkı kullanılmamış, `appealReason` 10–500 karakter, ret kararından (`lastReviewId`) itibaren 24 saat içinde.
12. Yalnızca kendi cezası, `type in [social, both]` ve `status == pending`.
13. Kendi cezası olamaz. Affetme gerekçesi 10–500 karakter.
14. İstemciye kapalı; yazma yöntemi Prompt 08'de belirlenir.

## 3. Firestore Security Rules Mantığı

### 3.1 Genel Kurallar

1. **Varsayılan reddet:** Eşleşmeyen her yol için `allow read, write: if false;`
2. **Kimlik zorunlu:** Tüm okuma/yazma `request.auth != null` gerektirir.
3. **Aktif kullanıcı:** Okuma ve yazma, admin dahil, kullanıcının `status == active` olmasını gerektirir. İstisna: `users`, `private/data` ve `usernames` okumaları `signedIn` ile yetinir; engelli kullanıcı kendi durumunu görüp `/blocked` ekranına düşebilmelidir.
4. **Alan beyaz listesi:** Create/update'te `request.resource.data.keys().hasOnly([...])` ve update'te `diff(resource.data).affectedKeys().hasOnly([...])` ile yalnızca izinli alanlar değiştirilebilir.
5. **Sunucu alanları korunur:** `score`, `currentStreak`, `longestStreak`, `*Count`, `pointsAwarded`, `rank`, `globalRole`, `stats` istemci tarafından hiçbir zaman yazılamaz.
6. **Zaman damgası:** Create'te `createdAt` ve `updatedAt`, update'te `updatedAt` için `== request.time` zorunlu; `createdAt` değişmez. `users` ve `private/data` güncellemeleri bu kuralın dışındadır.
7. **Tip ve boyut doğrulama:** string uzunlukları, enum değerleri, liste boyutları kontrol edilir.
8. **Append-only kayıtlar:** `checkInReviews` için `update, delete: if false`.
9. **Snapshot'lar doğrulanır:** İstemcinin yazdığı `userSnapshot`, `authorSnapshot` ve `categorySnapshot` kaynak dokümanla aynı olmalıdır.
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

function isMember(cid)  { return signedIn() && participant(cid).data.status == 'active'; }
function isPlayer(cid)  { return isMember(cid) && participant(cid).data.role == 'player'; }
function isModerator(cid)      { return signedIn() && challenge(cid).data.moderatorId == uid(); }
function isChallengeOwner(cid) { return signedIn() && challenge(cid).data.ownerId == uid(); }
```

### 3.3 Koleksiyon Bazlı Kural Özeti

`users`, `private/data` ve `usernames` dışındaki her hücre ayrıca `isActiveUser` ister (§3.1 madde 3). Güncellemelerde `updatedAt` her zaman yazılır.

| Koleksiyon | read | create | update | delete |
|---|---|---|---|---|
| `users/{uid}` | signedIn | ❌ (Function) | sahibi; yalnızca `displayName, photoUrl, bio, timezone, locale, notificationPrefs`; değişen `photoUrl` `null` veya kendi avatar dosyasının Storage adresi olmalı | ❌ (Function) |
| `users/{uid}/private/data` | sahibi \| admin | ❌ | sahibi; `fcmTokens` | ❌ |
| `usernames/{name}` | signedIn | ❌ (Function: `completeProfile`, bkz. modules/auth BR-04) | ❌ | ❌ (Function: `onUserDelete`) |
| `roles/*` | aktif kullanıcı | admin | admin; `isSystem` değişmez | admin (`isSystem == false`) |
| `challengeCategories/*` | aktif kullanıcı | admin | admin | admin |
| `badges/*` | aktif kullanıcı | admin | admin | admin |
| `challenges/{cid}` | üye (`memberIds` veya katılımcı kaydı) \| sahip \| atanmış hakem \| admin | `ownerId == uid`, `status == draft`, `moderatorAccepted == false`, hakemle arada engel yok; sunucu alanları gönderilmez | sahip: yalnızca `draft` iken ayarlar ve `draft→cancelled` (hakem değişirse `moderatorAccepted = false`); `pending` iken yalnızca `status` ile `pending→cancelled`. Yayınlama ve `pending` düzenlemesi Function'dadır. Admin: yalnızca `status` (`draft/pending/active/frozen→cancelled`, `active↔frozen`) | ❌ (iptal = status) |
| `challengeParticipants/{id}` | kendi kaydı \| aynı düellonun üyesi, sahibi, hakemi \| admin | ❌ (Function / callable) | ❌ (Function / callable) | ❌ |
| `challengeInvites/{id}` | davet eden \| davetli | ❌ (callable) | ❌ (callable) | ❌ |
| `inviteCodes/{kod}` | ❌ | ❌ (Function) | ❌ | ❌ |
| `dailyCheckIns/{cid_uid_day}` | `isMember(cid)` \| admin; kullanıcı kendi olmayan dokümanını `get` edebilir | §3.4 | sahibi, düello `active`: düzenleme ve ek kanıt (dipnot 8), itiraz (dipnot 11) | sahibi, dipnot 8'deki düzenleme koşullarıyla |
| `proofMedia/{id}` | `isMember(challengeId)` \| admin | `ownerId == uid`, `isPlayer`, düello `active` (ceza kanıtında `active/completed`), `storagePath` docs/03 §4.3 ile aynı; check-in yok ya da karara bağlanmamış (ek kanıtta `needs_more_proof`, ceza kanıtında ceza `pending`) | ❌ | sahibi; check-in yok, ya da karara bağlanmamış ve fotoğraf artık `mediaIds` içinde değil; ceza kanıtında ceza `pending` |
| `checkInReviews/{id}` | `isMember` \| admin | §3.5 | ❌ | ❌ |
| `penalties/{id}` | `isMember` \| admin | ❌ (Function) | oyuncu: `proofMediaIds` (1–3), `pending→proof_submitted`; hakem/admin (kendi cezası değilse): `→ completed/waived`, `resolvedBy`, `resolvedAt`, `waiveReason` | ❌ |
| `streaks/*` | `scope == global`: aktif kullanıcı; `scope == challenge`: sahibi \| üye \| admin | ❌ | ❌ | ❌ |
| `userBadges/*` | aktif kullanıcı | ❌ | ❌ | ❌ |
| `comments/{id}` | `isMember(challengeId)` \| admin | üye \| admin, `authorId == uid`, 1–300 karakter, check-in aynı düelloda | yazar: `visible→deleted`; hakem/admin: `visible→hidden`, `hiddenBy == uid` | ❌ |
| `friendships/{a_b}` | `uid in userIds`; taraflar olmayan dokümanı `get` edebilir | `requesterId == uid`, ID = sıralı(a,b), `status == pending`; ilişki yokken `status == blocked` ve `blockedBy == uid` | addressee: `pending → accepted/declined`; iki taraf: `→ blocked`, `blockedBy == uid` (reddedilen istek sahibi hariç) | `pending/accepted`: iki taraf; `declined`: addressee; `blocked`: `blockedBy` |
| `notifications/{id}` | `userId == uid` | ❌ (Function) | alıcı: yalnızca `isRead` | alıcı |
| `reports/{id}` | admin | `reporterId == uid`, `status == open` | admin: `open→resolved/dismissed`, `resolvedBy`, `action` | ❌ |

**Avatar adresi:** Serbest bir adres, profili açan herkesin IP adresini toplamaya yarar. Bu yüzden yeni `photoUrl` yalnızca sahibin kendi `avatars/{uid}/avatar.jpg` dosyasını gösterebilir; değişmeyen değer yeniden denetlenmez. Kural, bucket'ı `request.auth.token.aud` (proje kimliği) ile sabitler. Bu alan Rules dokümanında geçmediği için ilk gerçek projede doğrulanmalıdır; yoksa yalnızca dosya yolu denetlenir.

### 3.4 Check-in Oluşturma Kuralı

Check-in'i istemci oluşturur (docs/04 §5). Kural şunları denetler:

- Yazan aktif oyuncudur, düello `active`'dir ve doküman ID'si `{cid}_{uid}_{dayKey}` ile aynıdır.
- `status == submitted`; `submittedAt`, `createdAt` ve `updatedAt` sunucu zamanıdır.
- Fotoğraf sayısı ve not zorunluluğu düellonun `proofRequirements` ayarına uyar.
- Her fotoğraf farklıdır ve `proofMedia` kaydı bu oyuncuya ve bu check-in'e aittir.
- `userSnapshot` kullanıcının kendi profiliyle aynıdır.
- `dayKey` geçerli bir tarihtir ve UTC−12 ile UTC+14 arasındaki bir saat diliminde "bugün" olabilir.

> Rules'ta saat dilimi hesabı yoktur. Kesin gün, düello tarih aralığı ve `checkInWindow` kontrolünü `onCheckInCreate` yapar; geçersiz check-in'i siler (Prompt 06).

### 3.5 Hakem Kararı Kuralı

```javascript
allow create: if isActiveUser()
  && incoming().reviewerId == uid()
  && isModerator(incoming().challengeId)
  && challengeIsActive(incoming().challengeId)
  && incoming().processed == false
  && matchesCheckIn(get(checkInPath(incoming().checkInId)).data)
  && hasExpectedId(get(checkInPath(incoming().checkInId)).data)
  && validDecision();
allow update, delete: if false;
```

- `matchesCheckIn`: `challengeId`, `playerId` ve `previousStatus` gerçek check-in ile aynı olmalı, check-in hakemin kendisine ait olmamalıdır. İstemcinin gönderdiği `playerId`'ye tek başına güvenilmez; aksi halde hakem kendi check-in'ini başka bir adla onaylayabilir.
- `validDecision`: karar ile durum eşleşir. `pending_review` için `approve→approved`, `reject→rejected`, `request_more_proof→needs_more_proof`; `appealed` için `appeal_approve→approved`, `appeal_reject→rejected`.
- `hasExpectedId`: ilk kararın doküman ID'si check-in ID'sidir; sonraki kararlar (`lastReviewId` dolu) otomatik ID kullanır.
- Ret kararlarında `reason` 10–500 karakterdir.

## 4. Storage Security Rules Mantığı

| Yol | read | create | update (üzerine yazma) | delete |
|---|---|---|---|---|
| `avatars/{uid}/avatar.jpg` | aktif kullanıcı | sahibi, `image/jpeg`, < 2 MB | sahibi, aynı koşullar | sahibi |
| `proofs/{cid}/{uid}/{checkInId}/{mediaId}.jpg` | düello üyesi \| admin | sahibi, aktif oyuncu, `image/jpeg`, < 5 MB | ❌ | sahibi; check-in yok, ya da karara bağlanmamış ve fotoğraf artık `mediaIds` içinde değil |
| `penalties/{cid}/{uid}/{penaltyId}/{mediaId}.jpg` | düello üyesi \| admin | sahibi, kendi `pending` sosyal cezası, `image/jpeg`, < 5 MB | ❌ | sahibi; ceza `pending` |
| `badges/{file}` | aktif kullanıcı | admin, PNG/WebP/JPEG, < 2 MB | admin | admin |

- Her satır ayrıca kullanıcının `active` olmasını ister. Üyelik ve durum bilgisi Firestore'dan okunur; değerlendirme başına en fazla 2 doküman okunabilir.
- Kanıt dosyaları bir kez yazılır. Kullanımdaki fotoğraf silinemez; istemci önce onu `mediaIds`'ten çıkarır ya da check-in'i siler. Böylece aynı yola sonradan başka bir fotoğraf konamaz.
- Hiç yüklenmemiş bir dosyanın sonradan yüklenmesini Rules engelleyemez (2 doküman sınırı). Check-in Function'ları her `storagePath`'in var olduğunu doğrular (Prompt 06).
- Bu sınır yüzünden düellonun `active` olması yükleme sırasında denetlenmez; `proofMedia` kuralı denetler. `proofMedia` kaydı olmayan dosya uygulamada gösterilmez.
- Storage kurallarının Firestore'u okuyabilmesi için ilk deploy'da Firebase CLI'ın istediği IAM izni verilmelidir.

## 5. Cloud Functions Yetki Kontrolleri

- Callable Function'lar `context.auth` ve App Check token'ını doğrular.
- `setUserRole`: çağıranın `role == admin` claim'i olmalı; kendi admin yetkisini kaldıramaz (son admin koruması).
- Düello callable'ları (modules/challenges §8.4): çağıranın e-postası doğrulanmış; `users` dokümanı var, `active` ve profil kurulumu bitmiş. Hepsi yazmayla aynı transaction içinde denetlenir.
- `joinChallengeByCode`: kod geçerli, düello `pending` ve başlangıcı gelmemiş, yer var, kullanıcı zaten üye değil, sahiple arasında engel yok, düellodan çıkarılmamış.
- Trigger Function'lar Admin SDK ile Rules'u bypass eder; bu nedenle her trigger kendi iş kuralı doğrulamasını yapar ve idempotenttir.

## 6. Test Gereksinimleri

Her kural için `@firebase/rules-unit-testing` ile en az şu senaryolar yazılır:

- Misafir hiçbir şey okuyamaz/yazamaz.
- Üye olmayan kullanıcı düello, check-in, kanıt, yorum okuyamaz.
- Player başkası adına check-in oluşturamaz; aynı gün ikinci check-in oluşturamaz.
- Player `score`, `currentStreak`, `pointsAwarded` alanlarını yazamaz.
- Hakem kendi check-in'ini onaylayamaz; gerekçesiz ret yapamaz.
- `checkInReviews` güncellenemez/silinemez.
- Admin olmayan kategori/rozet yazamaz.
- Yasaklı kullanıcı yazma yapamaz.
