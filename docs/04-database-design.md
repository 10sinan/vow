# 04 — Veritabanı Tasarımı (Cloud Firestore)

## 1. Tasarım İlkeleri

1. **Üst seviye koleksiyonlar:** Sorgu ve Security Rules sadeliği için tüm ana varlıklar üst seviye koleksiyondur. İlişkiler ID referanslarıyla kurulur.
2. **Deterministik ID'ler:** Benzersizlik gerektiren kayıtlarda bileşik ID kullanılır (ör. bir oyuncu bir günde tek check-in → `{challengeId}_{userId}_{yyyyMMdd}`). Böylece kopya kayıt Rules seviyesinde engellenir.
3. **Kontrollü denormalizasyon:** Liste ekranlarında okuma sayısını azaltmak için görünen ad, avatar, başlık gibi alanlar kopyalanır (`*Snapshot` alanları). Güncellemeleri Function'lar yayar.
4. **Sunucu sahipli alanlar:** `score`, `currentStreak`, `status` (bazıları), sayaçlar yalnızca Cloud Functions (Admin SDK) tarafından yazılır.
5. **Zaman:** Tüm zaman alanları `Timestamp` (UTC). Gün anahtarı (`dayKey`, `yyyyMMdd`) düellonun `timezone` alanına göre hesaplanır.
6. **Ortak alanlar:** Her dokümanda `createdAt`, `updatedAt` (serverTimestamp) bulunur; tablolarda tekrar edilmemiştir. İstemci güncellemeleri `updatedAt`'i de yazar (`users` hariç, bkz. docs/06 §3.1).
7. **Adlandırma:** Mantıksal ad PascalCase (doküman dili), Firestore yolu camelCase'dir.

## 2. Koleksiyon Özeti

| # | Mantıksal ad | Firestore yolu | Doküman ID | Yazan |
|---|---|---|---|---|
| 1 | Users | `users` | Auth `uid` | Kullanıcı (kısıtlı) + Function |
| 2 | Roles | `roles` | `admin`, `moderator`, `player` | Yalnızca Admin |
| 3 | Challenges | `challenges` | auto | Sahip + Function |
| 4 | ChallengeCategories | `challengeCategories` | slug | Yalnızca Admin |
| 5 | ChallengeParticipants | `challengeParticipants` | `{challengeId}_{userId}` | Yalnızca Function |
| 6 | DailyCheckIns | `dailyCheckIns` | `{challengeId}_{userId}_{dayKey}` | Yalnızca Function |
| 7 | ProofMedia | `proofMedia` | istemcinin ürettiği rastgele ID | Yalnızca Function |
| 8 | CheckInReviews | `checkInReviews` | ilk karar: `{checkInId}`; sonrakiler auto | Yalnızca Function (append-only) |
| 9 | Penalties | `penalties` | kaynak check-in'in ID'si | Yalnızca Function |
| 10 | Streaks | `streaks` | `global_{userId}` | Yalnızca Function |
| 11 | Badges | `badges` | slug | Yalnızca Admin |
| 12 | UserBadges | `userBadges` | `{userId}_{badgeId}[_{challengeId}]` | Yalnızca Function |
| 13 | Comments | `comments` | auto | Düello üyeleri; temizlik Function |
| 14 | Friendships | `friendships` | `{uidA}_{uidB}` (alfabetik) | İlgili kullanıcılar |
| 15 | Notifications | `notifications` | tür ve konudan (§3.15) | Yalnızca Function |
| 16 | Reports *(ek)* | `reports` | auto | Kullanıcı (create), Function |
| 17 | ChallengeInvites *(ek)* | `challengeInvites` | `{challengeId}_{inviteeUid}` | Yalnızca Function |
| 18 | InviteCodes *(ek)* | `inviteCodes` | davet kodu | Yalnızca Function; istemciye kapalı |
| 19 | ModerationActions *(ek)* | `moderationActions` | istemcinin ürettiği rastgele ID | Yalnızca Function (append-only); yalnızca admin okur |

## 3. Koleksiyon Detayları

### 3.1 Users — `users/{uid}`

| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `uid` | string | ✓ | Auth UID |
| `username` | string | ✓ | Benzersiz, küçük harf, 3–20 karakter |
| `displayName` | string | ✓ | Görünen ad |
| `email` | string | ✓ | Yalnızca sahibi ve admin okur (bkz. not) |
| `photoUrl` | string? | | Avatar URL |
| `bio` | string? | | Max 160 karakter |
| `globalRole` | string | ✓ | `user` \| `admin` (claim'in aynası, Function yazar) |
| `status` | string | ✓ | `active` \| `suspended` \| `banned`. Function yazar |
| `suspendedUntil` | timestamp? | | Function. Yalnızca `suspended` iken dolu |
| `timezone` | string | ✓ | IANA, ör. `Europe/Istanbul` |
| `locale` | string | ✓ | `tr` \| `en` |
| `fcmTokens` | array<string> | | Cihaz token'ları |
| `notificationPrefs` | map | ✓ | `{ reminders: bool, reviews: bool, social: bool, penalties: bool }` |
| `stats` | map | ✓ | `{ challengesJoined, challengesWon, totalApproved, totalScore }` — Function. İlki düello başlayınca, diğerleri bitince artar |
| `lastActiveAt` | timestamp | | |

> Not: Firestore alan bazlı okuma kısıtı desteklemediği için `email` ve `fcmTokens` gibi özel alanlar `users/{uid}/private/profile` alt dokümanına taşınabilir. **Karar:** MVP'de `users/{uid}/private/data` alt dokümanı kullanılır.
>
> **Engelin nedeni** de `private/data` içindedir: `moderation: { status, reason, until, at }`. `users` dokümanını giriş yapmış herkes okuyabildiği için oraya yazılmaz. Yalnızca Function yazar; engel kalkınca silinir (modules/admin BR-18).
>
> İndeks: `status ASC, suspendedUntil ASC` (biten askılar).

Benzersiz kullanıcı adı için yardımcı koleksiyon: `usernames/{username} → { uid }` (transaction ile oluşturulur).

### 3.2 Roles — `roles/{roleId}`

Sistemdeki rollerin ve izinlerinin **referans tanımı**dır. Yetki kontrolünün kaynağı değil, dokümantasyon/yönetim ekranı içindir; gerçek kontrol Custom Claims + `challengeParticipants.role` üzerindendir.

| Alan | Tip | Açıklama |
|---|---|---|
| `id` | string | `admin` \| `moderator` \| `player` |
| `scope` | string | `global` \| `challenge` |
| `name` | map | `{ tr, en }` |
| `description` | map | `{ tr, en }` |
| `permissions` | array<string> | ör. `["checkin.review", "penalty.waive"]` |
| `isSystem` | bool | Silinemez |

### 3.3 Challenges — `challenges/{challengeId}`

| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `title` | string | ✓ | 3–60 karakter |
| `description` | string | | Max 500 |
| `categoryId` | string | ✓ | → `challengeCategories` |
| `rules` | string | ✓ | Kanıtın neyi göstermesi gerektiği |
| `ownerId` | string | ✓ | → `users` |
| `moderatorId` | string | ✓ | → `users` |
| `moderatorAccepted` | bool | ✓ | Hakem daveti kabul edildi mi |
| `allowModeratorAsPlayer` | bool | ✓ | Varsayılan `false` |
| `status` | string | ✓ | `draft` \| `pending` \| `active` \| `completed` \| `cancelled` \| `frozen`. Taslağı sahip yazar; sonrası Function (sahip yalnızca iptal eder) |
| `startDate` | timestamp | ✓ | İlk günün başlangıcı (düello TZ) |
| `endDate` | timestamp | ✓ | Son günün **ertesinin** başlangıcı (düello TZ); düelloya dahil değildir |
| `timezone` | string | ✓ | IANA |
| `frequency` | map | ✓ | `{ type: "daily" \| "weekly", timesPerWeek?: int }` |
| `checkInWindow` | map | ✓ | `{ startMinute: 300, endMinute: 1439 }` (gün içi dakika) |
| `proofRequirements` | map | ✓ | `{ minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false }` |
| `penaltyRule` | map | ✓ | `{ type: "points"\|"social"\|"both", points: 5, socialText?: string, escalation: bool }` |
| `scoring` | map | ✓ | `{ approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 }` |
| `maxParticipants` | int | ✓ | 2–20; yalnızca oynayanlar |
| `participantCount` | int | ✓ | Aktif oyuncu sayısı (oynamayan hakem hariç). Function; istemci oluştururken göndermez |
| `memberIds` | array<string> | | Aktif katılımcılar: oyuncular ve kabul etmiş hakem. Function; taslakta yoktur |
| `inviteCode` | string | ✓ | 6 karakter (harf ve rakam; `I`, `O`, `0`, `1` yok), benzersiz. Yayınlanınca Function üretir; istemci göndermez |
| `termsVersion` | int | | Function. Yayınlanınca 1, şartlar değişince artar (modules/challenges BR-15) |
| `startedAt` | timestamp? | | Function. Gerçek başlama anı |
| `cancelReason` | string? | | Function. `moderator_missing` \| `not_enough_players` \| `owner_deleted` \| `moderation` (sahibi yasaklandı); sahip iptal ettiyse yoktur |
| `visibility` | string | ✓ | `private` (MVP) |
| `winnerIds` | array<string> | | Düello bitince Function. Beraberlikte birden çok; kazanan yoksa boş |
| `closedThrough` | string? | | Function. Bütün oyuncular için kapanan son gün; yalnızca zamanlayıcı kullanır |
| `categorySnapshot` | map | | `{ name, icon }` |

> **ID:** Yalnızca harf ve rakam (Firestore otomatik ID'si). ID; bileşik ID'lerin, Storage yollarının ve kural desenlerinin parçasıdır.
>
> **`penaltyRule` sınırları:** `points` 0–100, `socialText` 1–200 karakter (`social` ve `both` için zorunlu). `rules` en fazla 1000 karakterdir. `scoring` sabittir (docs/02 §6.1).
>
> **İndeksler:** `memberIds CONTAINS, status ASC, startDate ASC` (aktif ve bekleyen), `memberIds CONTAINS, status ASC, endDate DESC` (biten), `status ASC, startDate ASC` (başlatılacaklar, günü kapanacaklar), `status ASC, endDate ASC` (bitecekler).

### 3.4 ChallengeCategories — `challengeCategories/{slug}`

| Alan | Tip | Açıklama |
|---|---|---|
| `slug` | string | ör. `fitness`, `reading`, `early-rise` |
| `name` | map | `{ tr, en }` |
| `icon` | string | Material ikon adı; uygulamanın bildiği adlardan biri |
| `color` | string | Hex |
| `suggestedRules` | array<string> | Şablon kurallar |
| `order` | int | Sıralama |
| `isActive` | bool | |

### 3.5 ChallengeParticipants — `challengeParticipants/{challengeId}_{userId}`

| Alan | Tip | Açıklama |
|---|---|---|
| `challengeId` | string | → `challenges` |
| `userId` | string | → `users` |
| `role` | string | `player` \| `moderator`. Aynı zamanda oynayan hakemde `player`; hakemlik yetkisi `challenges.moderatorId`'den gelir |
| `status` | string | `invited` \| `active` \| `left` \| `removed` |
| `joinedAt` | timestamp | |
| `score` | int | Function. Her değişiklikte baştan hesaplanır (modules/leaderboard-penalties BR-01) |
| `currentStreak` | int | Function |
| `longestStreak` | int | Function |
| `approvedCount` | int | Function |
| `rejectedCount` | int | Function. Kesinleşmiş retler |
| `missedCount` | int | Function |
| `penaltyCount` | int | Function. Affedilenler hariç; bitişten sonra değişmez |
| `perfectBonus` | int | Function. Bitişte kusursuz düello bonusu; yoksa 0 |
| `rank` | int? | Function. Yalnızca bitişte yazılır; düello sürerken ekran sıralar |
| `closedThrough` | string? | Function. Bu oyuncu için kapanan son gün (`dayKey`) |
| `acceptedTermsVersion` | int | Kişinin kabul ettiği `termsVersion` |
| `userSnapshot` | map | `{ username, displayName, photoUrl }`. `onUserUpdate` güncel tutar; hesap silinince `{ null, "", null }` |

İndeks gerekmez: liderlik, düellonun katılımcılarından istemcide sıralanır (en çok 20 oyuncu). Kullanıcının düelloları `challenges.memberIds` ile listelenir.

### 3.6 DailyCheckIns — `dailyCheckIns/{challengeId}_{userId}_{dayKey}`

| Alan | Tip | Açıklama |
|---|---|---|
| `challengeId` | string | |
| `userId` | string | |
| `dayKey` | string | `yyyyMMdd` (düello TZ) |
| `note` | string? | Max 500 |
| `mediaIds` | array<string> | → `proofMedia` (1–3; ek kanıtla birlikte en fazla 6). `missed` kaydında boş |
| `status` | string | `pending_review` \| `needs_more_proof` \| `approved` \| `auto_approved` \| `rejected` \| `appealed` \| `missed` |
| `submittedAt` | timestamp? | Sunucu zamanı. `missed` kaydında `null` |
| `statusDeadline` | timestamp? | Bulunulan adımın son anı: inceleme ve itiraz 48, ek kanıt 12, itiraz hakkı 24 saat. Sonuç kesinse `null`; `rejected` ile `null` birlikte kesin ret demektir |
| `revision` | string | Rastgele; not veya fotoğraflar değişince yenilenir. Hakem kararı gördüğü değerle gönderir |
| `extraProofUsed` | bool | Ek kanıt bir kez istendi mi |
| `lastReviewId` | string? | → `checkInReviews`; son hakem veya sistem kararı. İtiraz kaydı değiştirmez |
| `appealUsed` | bool | |
| `appealReason` | string? | İtiraz gerekçesi, 10–500 karakter |
| `pointsAwarded` | int? | Function. Onayda puan ve bonus, kaçırma ve kesin rette −5; sonuç kesin değilse 0 veya yok |
| `commentCount` | int? | Function. Görünür yorum sayısı; alan yoksa 0 |
| `reactions` | map<string,string>? | `{ uid: "fire" }`: `fire` \| `clap` \| `strong` \| `laugh` \| `wow`. Kişi başı bir tane. Yalnızca `reactToCheckIn` yazar; alan ilk tepkiyle oluşur |

İndeks: `challengeId ASC, status ASC, statusDeadline ASC` (hakem kuyruğu), `challengeId ASC, dayKey DESC` (akış), `challengeId ASC, userId ASC, dayKey ASC` (kişinin kanıtları), `status ASC, statusDeadline ASC` (süresi dolanlar).

Ad ve avatar kopyası tutulmaz; ekranlar katılımcı kaydından okur.

### 3.7 ProofMedia — `proofMedia/{mediaId}`

| Alan | Tip | Açıklama |
|---|---|---|
| `checkInId` | string? | → `dailyCheckIns`; `purpose` `checkin` veya `extra_proof` ise |
| `penaltyId` | string? | → `penalties`; `purpose == penalty_proof` ise `checkInId` yerine |
| `challengeId` | string | Rules üyelik kontrolü için |
| `ownerId` | string | |
| `type` | string | `image` (MVP) |
| `storagePath` | string | `proofs/{challengeId}/{userId}/{checkInId}/{mediaId}.jpg`; ceza kanıtında `penalties/{challengeId}/{userId}/{penaltyId}/{mediaId}.jpg` |
| `removedAt` | timestamp? | Fotoğraf kanıttan çıkarıldı veya kanıt silindi. Dosya silinir, kayıt durur: ID ve yol yeniden kullanılamaz |
| `width`, `height` | int | |
| `sizeBytes` | int | ≤ 5 MB; Function dosyadan okur |
| `capturedAt` | timestamp? | EXIF / cihaz |
| `source` | string | `camera` \| `gallery` |
| `purpose` | string | `checkin` \| `extra_proof` \| `penalty_proof` |

### 3.8 CheckInReviews — `checkInReviews/{reviewId}` *(append-only)*

Bir check-in'in ilk kararı check-in ile aynı ID'yi alır (otomatik onay dahil). Böylece karar verilir verilmez check-in kilitlenir ve ikinci bir ilk karar yazılamaz. Ek kanıt ve itiraz sonrası kararlar otomatik ID kullanır.

| Alan | Tip | Açıklama |
|---|---|---|
| `checkInId` | string | |
| `challengeId` | string | |
| `playerId` | string | Check-in sahibi |
| `reviewerId` | string | Hakem UID, `system`, itirazda oyuncu UID; `remove` kararında sabit `admin` |
| `decision` | string | `approve` \| `reject` \| `request_more_proof` \| `auto_approve` \| `auto_reject` \| `appeal` \| `appeal_approve` \| `appeal_reject` \| `remove` (yönetim kaldırdı) |
| `reason` | string? | Ret ve itirazda zorunlu (10–500 karakter), ek kanıt isteğinde isteğe bağlı. Otomatik kararda ve `remove` kararında `null` |
| `previousStatus` | string | |
| `newStatus` | string | |

### 3.9 Penalties — `penalties/{checkInId}`

ID, cezaya yol açan check-in'in ID'sidir; bir kaçırma veya ret için ikinci ceza oluşamaz.

| Alan | Tip | Açıklama |
|---|---|---|
| `challengeId` | string | |
| `userId` | string | Cezalı oyuncu |
| `checkInId` | string | Kaynak check-in (doküman ID'si ile aynı) |
| `reason` | string | `missed` \| `rejected` \| `escalation` |
| `type` | string | `points` \| `social` \| `both` |
| `points` | int | Düşülen puan; `social` türünde 0. Ceza oluşunca düşer |
| `socialText` | string? | |
| `status` | string | `applied` \| `pending` \| `proof_submitted` \| `completed` \| `waived`. `points` türü `applied`, diğerleri `pending` başlar |
| `proofMediaIds` | array<string> | Sosyal ceza kanıtı |
| `resolvedBy` | string? | Hakem veya admin UID |
| `resolvedAt` | timestamp? | |
| `waiveReason` | string? | |

### 3.10 Streaks — `streaks/global_{userId}`

İlk onaylı kanıtla oluşur; hiç onayı olmayan kullanıcının kaydı yoktur.

| Alan | Tip | Açıklama |
|---|---|---|
| `userId` | string | |
| `scope` | string | `global` |
| `current` | int | `lastDayKey` ile biten serinin uzunluğu |
| `longest` | int | |
| `lastDayKey` | string | Son onaylı gün |
| `runs` | array<map> | Onaylı gün aralıkları `{ first, last }`, son 30 gün. Geç gelen onay için; yalnızca Function okur |

> **Okuma:** Tüm aktif kullanıcılara açıktır. Profil, `userId ==` ve `scope == global` sorgusuyla okur; olmayan dokümanın yolla okunmasını kural reddeder.

> Düello serisi ayrı bir kayıtta tutulmaz; `challengeParticipants.currentStreak` ve `longestStreak` alanlarındadır.

### 3.11 Badges — `badges/{slug}`

| Alan | Tip | Açıklama |
|---|---|---|
| `slug` | string | ör. `streak-7` |
| `name` | map | `{ tr, en }` |
| `description` | map | |
| `icon` | string | Material ikon adı; uygulamanın bildiği adlardan biri. Görsel yüklenmez (Prompt 10 D9) |
| `criteria` | map | `{ type: "streak"\|"challenges_completed"\|"perfect_challenge"\|"wins"\|"moderated", threshold: int }`. Oluşturulunca değişmez (modules/admin BR-23) |
| `tier` | string | `bronze` \| `silver` \| `gold` |
| `isActive` | bool | |

### 3.12 UserBadges — `userBadges/{userId}_{badgeId}[_{challengeId}]`

| Alan | Tip | Açıklama |
|---|---|---|
| `userId` | string | |
| `badgeId` | string | |
| `challengeId` | string? | Rozeti kazandıran düello; her düelloda yeniden kazanılan rozetlerde |
| `awardedAt` | timestamp | |
| `badgeSnapshot` | map | `{ name, icon, tier }` |

ID'ye `challengeId`, yalnızca türü `wins` veya `perfect_challenge` ve eşiği 1 olan rozette girer; bunlar her düelloda yeniden kazanılır (modules/badges-comments BR-15).

### 3.13 Comments — `comments/{commentId}`

| Alan | Tip | Açıklama |
|---|---|---|
| `challengeId` | string | Rules üyelik kontrolü |
| `checkInId` | string | |
| `authorId` | string | |
| `text` | string | 1–300 karakter |
| `status` | string | `visible` \| `hidden` \| `deleted`. Üyeler yalnızca `visible` olanı okur |
| `hiddenBy` | string? | Gizleyen hakem veya admin; yorum geri açılınca `null` |
| `authorSnapshot` | map | `{ username, displayName, photoUrl }`. Güncellenmez; ekran adı katılımcı kaydından okur, kaydı olmayan yazarda bunu kullanır |

İndeks: `challengeId ASC, checkInId ASC, status ASC, createdAt DESC` (`challengeId` ve `status` filtrelerini Rules ister, docs/06 §3.1).

### 3.14 Friendships — `friendships/{uidA}_{uidB}`

ID, iki UID'nin alfabetik sıralı birleşimidir → aynı çift için tek doküman.

| Alan | Tip | Açıklama |
|---|---|---|
| `userIds` | array<string> | `[uidA, uidB]` (`array-contains` sorgusu için) |
| `requesterId` | string | |
| `addresseeId` | string | |
| `status` | string | `pending` \| `accepted` \| `declined` \| `blocked` |
| `blockedBy` | string? | Engeli yalnızca bu kullanıcı, dokümanı silerek kaldırır |
| `respondedAt` | timestamp? | |

### 3.15 Notifications — `notifications/{notificationId}`

| Alan | Tip | Açıklama |
|---|---|---|
| `userId` | string | Alıcı |
| `type` | string | `friend_request`, `friend_accepted`, `challenge_invite`, `moderator_invite`, `challenge_started`, `challenge_ended`, `challenge_cancelled`, `terms_changed`, `review_pending`, `checkin_approved`, `checkin_rejected`, `more_proof_requested`, `penalty_created`, `penalty_waived`, `comment`, `badge_awarded`, `warning`, `report_reviewed` |
| `actorId` | string? | Eylemi yapan kişi. Adı kopyalanmaz, profilden okunur |
| `challengeId`, `checkInId` | string? | Açılacak ekran için |
| `params` | map | Metnin değişkenleri; metni uygulama seçili dilde kurar |
| `source` | string? | Bildirimin ait olduğu hâl; aynıysa kayıt yenilenmez |
| `isRead` | bool | Alıcı günceller |
| `expiresAt` | timestamp | `createdAt` + 90 gün; TTL alanı |

ID türden ve konudan kurulur, konu başına tek kayıt olur; konu değişince kayıt yerinde yenilenir (`createdAt` ve `expiresAt` dahil). ID, `source` ve `params` ayrıntısı: modules/notifications §5. Hatırlatma türünü ve push alanlarını Prompt 09b ekler.

İndeks: `userId ASC, createdAt DESC`.

### 3.16 Ek Koleksiyonlar

- **Reports** — `reports/{id}`: `{ reporterId?, targetType: "user"|"checkin"|"comment", targetId, challengeId?, reason, status: "open"|"resolved"|"dismissed", resolvedBy, actionId }`. Bildirenin hesabı silinince `reporterId` `null` olur. `actionId` → `moderationActions`. İndeks: `status ASC, createdAt ASC`
- **ModerationActions** — `moderationActions/{actionId}`: `{ adminId, subjectId?, targetType, targetId, content: "none"|"remove"|"restore", account: "none"|"warn"|"suspend"|"ban"|"reinstate"|"grant_admin"|"revoke_admin", days?, reason?, reportCount }`. Alanların anlamı: modules/admin §5. İndeks: `subjectId ASC, createdAt DESC`
- **ChallengeInvites** — `challengeInvites/{challengeId}_{inviteeUid}`: `{ challengeId, inviterId, inviteeId, role: "player"|"moderator", status: "pending"|"accepted"|"declined"|"expired", sendCount, declinedRoles, challengeSnapshot: { title, categorySnapshot, startDate, endDate, timezone } }`. Alanların anlamı: modules/challenges §5
- **InviteCodes** — `inviteCodes/{kod}`: `{ challengeId }`. Düello `pending`'den çıkınca silinir
- **Usernames** — `usernames/{username}`: `{ uid }`

## 4. İlişki Diyagramı

```
                    ┌──────────────┐
                    │    Roles     │ (referans)
                    └──────────────┘
┌────────────┐  1..*  ┌───────────────────────┐  *..1  ┌──────────────────────┐
│   Users    │───────►│ ChallengeParticipants │◄───────│      Challenges      │
└────────────┘        │ (role: player|mod)    │        └──────────┬───────────┘
   │  │  │  │         └───────────────────────┘           *..1    │
   │  │  │  │                                     ┌───────────────▼──────┐
   │  │  │  │                                     │ ChallengeCategories  │
   │  │  │  │                                     └──────────────────────┘
   │  │  │  │   1..*  ┌───────────────┐ 1..*  ┌────────────┐
   │  │  │  └────────►│ DailyCheckIns │──────►│ ProofMedia │
   │  │  │            └──┬─────┬──────┘       └────────────┘
   │  │  │          1..* │     │ 1..*
   │  │  │   ┌───────────▼┐   ┌▼─────────┐   ┌────────────┐
   │  │  │   │CheckInRevws│   │ Comments │   │ Penalties  │◄── DailyCheckIns (0..1)
   │  │  │   └────────────┘   └──────────┘   └────────────┘
   │  │  │
   │  │  └──► Streaks (global)
   │  └─────► UserBadges ◄──── Badges
   └────────► Friendships (Users ⟷ Users)  ·  Notifications (1..*)
```

| İlişki | Kardinalite | Bağlantı alanı |
|---|---|---|
| Users ↔ Challenges | N:M | `challengeParticipants` |
| Challenges → ChallengeCategories | N:1 | `categoryId` |
| Challenges → Users (owner, moderator) | N:1 | `ownerId`, `moderatorId` |
| DailyCheckIns → Challenges, Users | N:1 | `challengeId`, `userId` |
| DailyCheckIns → ProofMedia | 1:N | `mediaIds` / `checkInId` |
| DailyCheckIns → CheckInReviews | 1:N | `checkInId` |
| DailyCheckIns → Penalties | 1:0..1 | `checkInId` |
| DailyCheckIns → Comments | 1:N | `checkInId` |
| Users → Streaks | 1:0..1 | `userId` |
| Users ↔ Badges | N:M | `userBadges` |
| Users ↔ Users | N:M | `friendships` |
| Users → Notifications | 1:N | `userId` |

## 5. Kritik Akışlarda Yazma Sırası

**Check-in yükleme:**
1. İstemci fotoğrafları Storage'a yükler. → 2. `submitCheckIn` çağırır.
3. Function dosyaları, günü, pencereyi ve düello ayarlarını doğrular; tek transaction'da `proofMedia` kayıtlarını ve `dailyCheckIns/{cid}_{uid}_{dayKey}` dokümanını (`status: pending_review`) oluşturur.

**Hakem kararı ve otomatik sonuç:**
1. Hakem `reviewCheckIn` çağırır ya da `dailyChallengeTick` süresi dolan kanıtı bulur.
2. Aynı transaction'da check-in durumu değişir, `checkInReviews` kaydı eklenir ve oyuncunun puanı baştan hesaplanır: değişen `pointsAwarded` değerleri, katılımcı kaydındaki sayaçlar, `streaks` ve kesin rette `penalties`.

**Kaçırılan gün:** `dailyChallengeTick` her oyuncu için tek transaction'da `missed` check-in'lerini, cezaları, puanı ve `closedThrough`'u yazar.

**Düellonun bitişi:** Tek transaction'da `challenges` (`status`, `winnerIds`), katılımcılar (`score`, `perfectBonus`, `rank`) ve `users.stats` yazılır.

## 6. Veri Saklama ve Silme

- Hesap silindiğinde: `users`, `private`, `friendships`, `notifications`, `userBadges`, Storage medyaları silinir; düello geçmişindeki kayıtlar `userSnapshot = { username: null, displayName: "", photoUrl: null }` ile anonimleştirilir, arayüz "Silinmiş kullanıcı" yazar.
- Silinen hesabın düelloları: kendi taslakları silinir, sahibi olduğu bekleyen düello iptal olur, aktif düello sürer. Bütün satırlar: modules/challenges BR-20.
- Silinen hesabın kanıtları: fotoğraflar ve `proofMedia` silinir; sonuçlanmamış check-in'ler kayıtlarıyla silinir; sonuçlanmışların durumu kalır, notu ve itiraz gerekçesi silinir (modules/checkins-review BR-18).
- Silinen hesabın cezaları: fotoğraflar silinir, ceza kaydı `proofMediaIds: []` ile kalır. `streaks/global_{uid}` silinir (modules/leaderboard-penalties BR-25).
- Silinen hesabın yorumları ve tepkileri silinir. Silinen kanıtın yorumları `deleted` olur; aynı gün yüklenen kanıt aynı ID'yi aldığı için bu, silmeyle aynı transaction'dadır (modules/badges-comments BR-07, BR-19).
- Silinen hesabın gönderdiği raporlarda `reporterId` `null` olur, metin kalır; hakkındaki açık raporlar `dismissed` olur; `moderationActions` satırları `reason: null` ile kalır (modules/admin BR-25).
- Yönetimin kaldırdığı kanıtın fotoğrafları, notu ve itiraz gerekçesi kalıcı silinir; `proofMedia` kayıtları `removedAt` ile kalır (modules/admin BR-13).
- `notifications`, `expiresAt` alanındaki TTL politikası ile, oluşmasından veya yenilenmesinden 90 gün sonra silinir.
