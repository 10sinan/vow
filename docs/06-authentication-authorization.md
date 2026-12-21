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
| Düellodan ayrılma | — | ✅ | ❌⁵ | — | — |

#### Check-in, İnceleme ve Ceza

| İşlem | Üye değil | Player | Moderator | Admin |
|---|:-:|:-:|:-:|:-:|
| Check-in oluşturma | ❌ | 🔸⁶ | ❌⁷ | ❌ |
| Check-in düzenleme / silme | ❌ | 🔸⁸ | ❌ | ❌ |
| Check-in ve kanıt medyasını görüntüleme | ❌ | ✅ | ✅ | ✅ |
| Check-in onaylama / reddetme / ek kanıt isteme | ❌ | ❌ | 🔸⁹ | ❌¹⁰ |
| Ret kararına itiraz | ❌ | 🔸¹¹ | ❌ | ❌ |
| Puan / streak / sayaç yazma | ❌ | ❌ | ❌ | ❌ (yalnızca Function) |
| Ceza oluşturma | ❌ | ❌ | ❌ | ❌ (yalnızca Function) |
| Sosyal ceza kanıtı yükleme | ❌ | 🔸¹² | ❌ | ❌ |
| Cezayı tamamlandı / affedildi işaretleme | ❌ | ❌ | ✅ | ✅ |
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
2. Yalnızca geçerli davet kodu ile önizleme (callable `previewChallengeByCode` üzerinden; doğrudan okuma yok).
3. Yalnızca `status in [draft, pending]` iken.
4. Callable `joinChallengeByCode` ile; doğrudan `challengeParticipants` yazımı yok. Kapasite ve durum kontrolü sunucuda.
5. Hakem düello aktifken ayrılamaz; sahip başlamadan önce hakemi değiştirebilir.
6. Düello `active`, katılımcı `status == active`, `role == player`, doküman ID'si `{cid}_{uid}_{dayKey}` ile eşleşiyor ve gün `dayKey` bugünün anahtarı.
7. `allowModeratorAsPlayer == true` ise hakem aynı zamanda player kaydına sahip olur; ancak **kendi** check-in'ini inceleyemez.
8. Yalnızca `status == submitted | pending_review` ve henüz inceleme kaydı yokken; `needs_more_proof` durumunda yalnızca `mediaIds` eklenebilir.
9. Yalnızca `challenges.moderatorId == auth.uid`, `playerId != auth.uid` ve check-in durumu uygun olduğunda.
10. Admin hakem kararını doğrudan vermez; eskalasyon (P2) callable Function üzerinden yapılır.
11. Yalnızca kendi check-in'i, `status == rejected`, `appealUsed == false`, ret kararından itibaren 24 saat içinde.
12. Yalnızca kendi cezası ve `status == pending`.

## 3. Firestore Security Rules Mantığı

### 3.1 Genel Kurallar

1. **Varsayılan reddet:** Eşleşmeyen her yol için `allow read, write: if false;`
2. **Kimlik zorunlu:** Tüm okuma/yazma `request.auth != null` gerektirir.
3. **Aktif kullanıcı:** Yazma işlemleri için kullanıcının `status == active` olması gerekir (yasaklılar salt okunur bile değildir).
4. **Alan beyaz listesi:** Create/update'te `request.resource.data.keys().hasOnly([...])` ve update'te `diff(resource.data).affectedKeys().hasOnly([...])` ile yalnızca izinli alanlar değiştirilebilir.
5. **Sunucu alanları korunur:** `score`, `currentStreak`, `longestStreak`, `*Count`, `pointsAwarded`, `rank`, `globalRole`, `stats` istemci tarafından hiçbir zaman yazılamaz.
6. **Zaman damgası:** `createdAt == request.time` zorunlu.
7. **Tip ve boyut doğrulama:** string uzunlukları, enum değerleri, liste boyutları kontrol edilir.
8. **Append-only kayıtlar:** `checkInReviews` için `update, delete: if false`.

### 3.2 Yardımcı Fonksiyonlar (Taslak)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn()      { return request.auth != null; }
    function uid()           { return request.auth.uid; }
    function isAdmin()       { return signedIn() && request.auth.token.role == 'admin'; }
    function userDoc()       { return get(/databases/$(database)/documents/users/$(uid())); }
    function isActiveUser()  { return signedIn() && userDoc().data.status == 'active'; }

    function challenge(cid)  { return get(/databases/$(database)/documents/challenges/$(cid)); }
    function participant(cid) {
      return get(/databases/$(database)/documents/challengeParticipants/$(cid + '_' + uid()));
    }
    function isMember(cid) {
      return exists(/databases/$(database)/documents/challengeParticipants/$(cid + '_' + uid()))
        && participant(cid).data.status == 'active';
    }
    function isPlayer(cid)    { return isMember(cid) && participant(cid).data.role == 'player'; }
    function isModerator(cid) { return signedIn() && challenge(cid).data.moderatorId == uid(); }
    function isOwner(cid)     { return signedIn() && challenge(cid).data.ownerId == uid(); }

    function onlyChanges(fields) {
      return request.resource.data.diff(resource.data).affectedKeys().hasOnly(fields);
    }

    // ... koleksiyon kuralları (bkz. 3.3)

    match /{document=**} { allow read, write: if false; }
  }
}
```

### 3.3 Koleksiyon Bazlı Kural Özeti

| Koleksiyon | read | create | update | delete |
|---|---|---|---|---|
| `users/{uid}` | signedIn | ❌ (Function) | sahibi; yalnızca `displayName, photoUrl, bio, timezone, locale, notificationPrefs` | ❌ (Function) |
| `users/{uid}/private/data` | sahibi \| admin | ❌ | sahibi; `fcmTokens` | ❌ |
| `usernames/{name}` | signedIn | ❌ (Function: `completeProfile`, bkz. modules/auth BR-04) | ❌ | ❌ (Function: `onUserDelete`) |
| `roles/*` | signedIn | admin | admin | admin (`isSystem == false`) |
| `challengeCategories/*` | signedIn | admin | admin | admin |
| `badges/*` | signedIn | admin | admin | admin |
| `challenges/{cid}` | üye \| admin | isActiveUser, `ownerId == uid`, `status == draft` | owner & status∈{draft,pending} & sunucu alanları hariç; admin yalnızca `status` | ❌ (iptal = status) |
| `challengeParticipants/{id}` | aynı düellonun üyesi \| admin | ❌ (Function / callable) | kendisi: yalnızca `status: active→left` | ❌ |
| `challengeInvites/{id}` | davet eden \| davetli | owner, düello `draft/pending` | davetli: yalnızca `status` | owner |
| `dailyCheckIns/{cid_uid_day}` | `isMember(cid)` \| admin | `isPlayer(cid)`, ID eşleşmesi, `userId == uid`, `status == submitted`, düello `active` | sahibi: dipnot 8; sahibi: itiraz (`status: rejected→appealed`, `appealUsed: true`) | sahibi, `status == submitted` |
| `proofMedia/{id}` | `isMember(challengeId)` | `ownerId == uid`, `isPlayer` | ❌ | sahibi, bağlı check-in `submitted` |
| `checkInReviews/{id}` | `isMember` \| admin | `isModerator(cid)`, `playerId != uid`, `reviewerId == uid`, karar enum, ret ise `reason.size() >= 10` | ❌ | ❌ |
| `penalties/{id}` | `isMember` \| admin | ❌ (Function) | oyuncu: `proofMediaIds, status: pending→proof_submitted`; hakem: `status → completed/waived`, `waiveReason`, `resolvedBy` | ❌ |
| `streaks/*` | signedIn | ❌ | ❌ | ❌ |
| `userBadges/*` | signedIn | ❌ | ❌ | ❌ |
| `comments/{id}` | `isMember(challengeId)` | `isMember`, `authorId == uid`, 1–300 karakter | yazar: `status → deleted`; hakem/admin: `status → hidden` | ❌ |
| `friendships/{a_b}` | `uid in userIds` | `requesterId == uid`, ID = sıralı(a,b), `status == pending` | addressee: `pending → accepted/declined`; her iki taraf: `blocked` | taraflardan biri |
| `notifications/{id}` | `userId == uid` | ❌ (Function) | alıcı: yalnızca `isRead` | alıcı |
| `reports/{id}` | admin | isActiveUser, `reporterId == uid` | admin | ❌ |

### 3.4 Örnek: Check-in Oluşturma Kuralı

```javascript
match /dailyCheckIns/{checkInId} {
  allow create: if isActiveUser()
    && request.resource.data.userId == uid()
    && checkInId == request.resource.data.challengeId + '_' + uid() + '_' + request.resource.data.dayKey
    && isPlayer(request.resource.data.challengeId)
    && challenge(request.resource.data.challengeId).data.status == 'active'
    && request.resource.data.status == 'submitted'
    && request.resource.data.mediaIds.size() >= 1
    && request.resource.data.mediaIds.size() <= 3
    && (!('note' in request.resource.data) || request.resource.data.note.size() <= 500)
    && request.resource.data.submittedAt == request.time
    && request.resource.data.keys().hasOnly(
         ['challengeId','userId','dayKey','note','mediaIds','status',
          'submittedAt','createdAt','updatedAt','userSnapshot']);
}
```

> `dayKey`'in "bugün" olduğu ve zaman penceresine uyduğu Rules'ta (TZ hesabı olmadığından) kesin doğrulanamaz. Bu nedenle `onCheckInCreate` Function'ı pencere dışı check-in'i `invalid` olarak işaretler ve siler. Alternatif: check-in oluşturmayı callable Function'a taşımak (açık karar — bkz. `prompts/03-database-rules.md`).

### 3.5 Örnek: Hakem Kararı Kuralı

```javascript
match /checkInReviews/{reviewId} {
  allow read: if isAdmin() || isMember(resource.data.challengeId);
  allow create: if isActiveUser()
    && isModerator(request.resource.data.challengeId)
    && request.resource.data.reviewerId == uid()
    && request.resource.data.playerId != uid()
    && request.resource.data.decision in ['approve','reject','request_more_proof','appeal_approve','appeal_reject']
    && (request.resource.data.decision in ['approve','request_more_proof','appeal_approve']
        || request.resource.data.reason.size() >= 10)
    && get(/databases/$(database)/documents/dailyCheckIns/$(request.resource.data.checkInId))
         .data.status in ['pending_review','appealed'];
  allow update, delete: if false;
}
```

## 4. Storage Security Rules Mantığı

| Yol | read | write |
|---|---|---|
| `avatars/{uid}/*` | signedIn | `uid == auth.uid`, `image/*`, < 2 MB |
| `proofs/{cid}/{uid}/{checkInId}/*` | düello üyesi (Firestore `get()` ile `challengeParticipants`) | `uid == auth.uid`, player, `image/*`, < 5 MB |
| `penalties/{cid}/{uid}/{penaltyId}/*` | düello üyesi | `uid == auth.uid`, `image/*`, < 5 MB |
| `badges/*` | signedIn | admin claim |

## 5. Cloud Functions Yetki Kontrolleri

- Callable Function'lar `context.auth` ve App Check token'ını doğrular.
- `setUserRole`: çağıranın `role == admin` claim'i olmalı; kendi admin yetkisini kaldıramaz (son admin koruması).
- `joinChallengeByCode`: kod geçerli, düello `pending`, kapasite dolu değil, kullanıcı zaten üye değil, engellenmiş değil.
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
