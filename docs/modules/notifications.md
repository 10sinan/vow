# Modül: Bildirimler (Notifications)

| Alan | Değer |
|---|---|
| Durum | ✅ Uygulandı (Prompt 09) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-29 |
| İlgili gereksinimler | FR-NT-01 … FR-NT-03, FR-NT-05 … FR-NT-11 (uygulama içi). FR-NT-04, FR-CI-08 ve push: Prompt 09b |
| İlgili koleksiyonlar | `notifications` |
| İlgili ekranlar | S21; S07, S08, S18 ve S20'nin üst çubuğu |
| İlgili prompt'lar | [09](../prompts/09-notifications/README.md), 09b (yazılmadı) |

> D1–D14 kararlarının gerekçeleri: [Prompt 09 §2.3](../prompts/09-notifications/baglam.md).

---

## 1. Amaç

Kullanıcıyı ilgilendiren olayların uygulama içinde nasıl bildirildiğini tanımlar: hangi olay kime bildirilir, bildirim ne zaman kaybolur, zil ve liste nasıl çalışır.

## 2. Kapsam

### 2.1 Dahil
- Zil ikonu ve okunmamış sayısı.
- Bildirim listesi (S21), okundu işaretleme, bildirimden ilgili ekrana geçiş.
- Bildirimleri üreten ve geçersiz kalınca kaldıran Function'lar.
- 90 günlük saklama ve hesap silinince temizlik.

### 2.2 Hariç
- **Push, bildirim izni, cihaz token'ları, günlük hatırlatma (FR-NT-04, FR-CI-08), hakeme gruplanmış push.** Prompt 09b. Gerçek Firebase projesi gerektirir.
- **Bildirim tercihleri.** Anahtarlar yalnızca push'u kapatır (D10); 09b'ye kadar etkileri yoktur.
- **Bildirimi elle silme.** Gereksinimlerde yoktur.
- **Dondurma bildirimleri.** Prompt 10b.

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Kullanıcı | Yeni bir şey olup olmadığını hemen görmek istiyorum. | Zilde okunmamış sayısı kendiliğinden güncellenir. |
| US-02 | Kullanıcı | Bildirimden ilgili yere gitmek istiyorum. | Dokununca doğru ekran açılır, bildirim okundu olur. |
| US-03 | Kullanıcı | Hepsini birden okundu yapmak istiyorum. | "Tümünü okundu yap" zildeki sayıyı sıfırlar. |
| US-04 | Oyuncu | Kanıtımın sonucunu öğrenmek istiyorum. | Onay, ret ve ek kanıt isteği listede görünür. |
| US-05 | Hakem | İncelemem gereken kanıtları bilmek istiyorum. | Düello başına tek satırda bekleyen sayısı görünür; kuyruk boşalınca satır kaybolur. |

## 4. İş Kuralları

**Genel**

- **BR-01 Tek satır:** Her konunun (bir davet, bir kanıtın kararı, bir düellonun inceleme kuyruğu) kişi başına tek bildirimi olur. Konu değişince aynı kayıt yenilenir: okunmamış olur ve en üste çıkar.
- **BR-02 Kayıtlardan üretim:** Bildirimi olayın kendisi değil, kaydın o anki hâli belirler. Trigger geç, iki kez veya ters sırada çalışsa da sonuç aynıdır. Trigger'ın yeniden çalışması okunmuş bildirimi okunmamış yapmaz.
- **BR-03 Geçersiz bildirim silinir:** Yanıtlanan veya geri çekilen istek ve davet, incelenen kanıt, silinen veya gizlenen yorum listede kalmaz.
- **BR-04 Ayrı işlem (D2):** Bildirim, asıl işlemin transaction'ında yazılmaz. Bildirimdeki hata kararı, puanı veya düellonun başlamasını durdurmaz; trigger yeniden dener.
- **BR-05 Kendi eylemi:** Kimseye kendi yaptığı iş bildirilmez.
- **BR-06 Kim alır:** Alıcının hesabı var olmalıdır. Düelloyla ilgili bildirimi yalnızca aktif üyeler alır; davet bunun dışındadır.
- **BR-07 Kişisel veri (D3, D4):** Kayıtta ad, avatar, yorum metni, ret gerekçesi veya ceza görevi tutulmaz. Tek istisna uyarıdır: yönetimin gerekçesi `params.reason`'da durur, çünkü alıcıya yazılmıştır (Prompt 10 D15). Kişinin `actorId`'si durur, ad ve avatar profilden canlı okunur.
- **BR-08 Metin (D3):** Kayıtta hazır metin yoktur. Uygulama metni `type` ve `params`'tan, seçili dilde kurar.
- **BR-09 Saklama:** Bildirim oluşmasından veya yenilenmesinden 90 gün sonra silinir. Hesap silinince kişinin bütün bildirimleri silinir.
- **BR-10 Geriye dönük üretim yoktur:** Bu modülden önceki olaylar için bildirim oluşturulmaz.

**Bildirimler**

- **BR-11 Türler:**

| `type` | Ne zaman | Alıcı | Örnek metin | Açılan ekran |
|---|---|---|---|---|
| `friend_request` | Arkadaşlık isteği geldi | İstenen | "Ayşe sana arkadaşlık isteği gönderdi" | `/users/:uid` |
| `friend_accepted` | İstek kabul edildi | İsteyen | "Ayşe arkadaşlık isteğini kabul etti" | `/users/:uid` |
| `challenge_invite` | Oyuncu daveti | Davetli | "Ayşe seni Sabah Koşusu düellosuna davet etti" | `/invites/:id` |
| `moderator_invite` | Hakemlik daveti, rol değişince yeniden sorulması dahil | Davetli | "Ayşe, Sabah Koşusu için hakem olmanı istiyor" | `/invites/:id` |
| `challenge_started` | `pending → active` | Aktif üyeler | "Sabah Koşusu başladı" | `/challenges/:id` |
| `challenge_ended` | `active → completed` | Aktif üyeler | "Sabah Koşusu bitti, sonuçlara bak" | `/challenges/:id/leaderboard` |
| `challenge_cancelled` (D5) | `pending → cancelled` | Aktif üyeler; sahip kendisi iptal ettiyse sahip hariç | "Sabah Koşusu iptal edildi" ve nedeni | `/challenges/:id` |
| `terms_changed` (D5) | Bekleyen düellonun şartları değişti | Eski sürümü kabul etmiş üyeler | "Sabah Koşusu düellosunun şartları değişti" | `/challenges/:id` |
| `review_pending` | İnceleme bekleyen kanıt veya itiraz var | Kabul etmiş hakem | "Sabah Koşusu: 3 kanıt incelemeni bekliyor" | `/challenges/:id/review` |
| `checkin_approved` | Onay, itirazın kabulü, süreyle onay | Oyuncu | "12 Ocak kanıtın onaylandı" | `/check-ins/:id` |
| `checkin_rejected` | Ret, itirazın reddi, süreyle ret | Oyuncu | "12 Ocak kanıtın reddedildi. İtiraz edebilirsin" | `/check-ins/:id` |
| `more_proof_requested` | Hakem ek kanıt istedi | Oyuncu | "12 Ocak kanıtın için ek fotoğraf istendi" | `/check-ins/:id` |
| `penalty_created` | Ceza oluştu | Oyuncu | "Sabah Koşusu: 12 Ocak için ceza aldın (−5 puan)" | `/challenges/:id/penalties` |
| `penalty_waived` | Hakem affetti | Oyuncu | "Sabah Koşusu: 12 Ocak cezan affedildi" | `/challenges/:id/penalties` |
| `comment` | Kanıta yorum geldi | Kanıtın sahibi | "Ayşe kanıtına yorum yaptı" | `/check-ins/:id` |
| `badge_awarded` | Rozet kazanıldı | Kazanan | "Şampiyon rozetini kazandın" | `/profile` |
| `warning` | Yönetim uyardı | Uyarılan | "Yönetimden uyarı: …" ve gerekçe | — |
| `report_reviewed` | Kişinin bildirimi incelendi | Bildiren | "Bildirimini inceledik. Teşekkürler" | — |

- **BR-12 Arkadaşlık:** İstek `pending` olduğu sürece bildirimi durur; yanıtlanınca veya geri çekilince silinir. Arkadaşlık bitince ya da taraflardan biri engelleyince ikilinin arkadaşlık bildirimleri silinir. İstek geri çekilip yeniden gönderilirse yine tek satır görünür.
- **BR-13 Davet:** Davet `pending` olduğu sürece bildirimi durur. Bekleyen davetteki düello başlığı veya tarihi değişince bildirim yenilenmez. Oyuncu daveti hakem davetine dönerse yenilenir.
- **BR-14 İnceleme kuyruğu (D6):** Düello başına tek satırdır. Sayı, `pending_review` ve `appealed` kanıtlardan her seferinde baştan bulunur; oynayan hakemin kendi kanıtları sayılmaz. Yeni kanıt, ek kanıt veya itiraz gelince satır yenilenir. Kanıt azalınca yalnızca sayı düşer. Sıfır olunca satır silinir. Aktif düelloda hakemliği devralan kişi bekleyen kuyruğu hemen görür.
- **BR-15 Karar:** Kanıt başına tek satırdır ve son kararı gösterir. Kalan süre yazılmaz, zamanla yanlış olurdu; süre kanıt ekranındadır. Ek kanıt yüklenince "ek fotoğraf istendi" satırı silinir; itiraz edilince ret satırı bir sonraki karara kadar durur. Metin `decision`'a göre değişir: süreyle verilen onay ve ret bunu söyler; itirazın reddinde "kesin" yazar, itiraz hakkından söz edilmez. Yönetimin kaldırdığı kanıtta (`remove`) "kurallara aykırı olduğu için kaldırıldı" yazar.
- **BR-16 Ceza:** Ceza başına tek satırdır; affedilince yenilenir. Hakemin sosyal cezayı tamamlandı sayması bildirilmez.
- **BR-17 Yorum (D7):** Yorum başına bir satırdır. Kişi kendi kanıtına yazınca oluşmaz. Aralarında engel bulunan kişinin yorumu kanıtta görünür (badges-comments BR-06), bildirimi oluşmaz.
- **BR-18 Şartlar ve iptal:**
  - Şartlar birkaç kez değişirse tek satır yenilenir. Sahip bildirim almaz. Hakemlik daveti bekleyen kişi de almaz; ona zaten davet gider.
  - Zamanlayıcının iptalinde `cancelReason` doludur ve sahip de bildirim alır. Sahibin kendi iptalinde alan boştur.

**Zil ve liste**

- **BR-19 Zil:** Dört sekmenin üst çubuğundadır, okunmamış sayısını gösterir. 99'dan fazlası "99+" yazar.
- **BR-20 Okundu:** Bildirime dokununca ekran hemen açılır ve bildirim okundu olur; okundu yazımının başarısızlığı geçişi engellemez. Yalnızca kullanıcının gördüğü hâl okundu olur: bildirim bu arada yenilendiyse okunmamış kalır. Listeyi açmak tek başına okundu yapmaz.
- **BR-21 Tanınmayan tür:** Uygulamanın bilmediği tür listede ve sayıda atlanır. Yeni sürümün eklediği tür eski uygulamayı bozmaz.
- **BR-22 Yönetim bildirimleri:** `warning` ve `report_reviewed` bir ekran açmaz; dokununca yalnızca okundu olur. `actorId` her zaman `null`'dır, işlemi yapan admin gösterilmez. `report_reviewed` sonucu söylemez; hesap silme yüzünden kapanan rapor için oluşmaz (admin BR-10, BR-11).

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.15.

`notifications/{id}`:

| Alan | Tip | Açıklama |
|---|---|---|
| `userId` | string | Alıcı |
| `type` | string | BR-11 |
| `actorId` | string? | Eylemi yapan; yalnızca `friend_*`, `*_invite`, `comment` |
| `challengeId`, `checkInId` | string? | Açılacak ekran için |
| `params` | map | Metnin değişkenleri (aşağıda) |
| `source` | string? | Bildirimin hangi hâle ait olduğu (BR-02). Aynıysa kayıt yenilenmez |
| `isRead` | bool | Alıcı günceller |
| `expiresAt` | timestamp | `createdAt` + 90 gün; TTL alanı |
| `createdAt`, `updatedAt` | timestamp | Yenilenince `createdAt` da yenilenir |

`title`, `body`, `data.route` ve `sentPush` yoktur (D3). Push için gerekenleri 09b ekler.

**ID, `source` ve `params`:**

| Tür | ID | `source` | `params` |
|---|---|---|---|
| `friend_request`, `friend_accepted` | `{type}_{alıcı}_{diğer}` | — | — |
| `challenge_invite`, `moderator_invite` | `invite_{challengeId}_{alıcı}` | rol | `challengeTitle` |
| `challenge_started`, `challenge_ended`, `challenge_cancelled` | `{type}_{challengeId}_{alıcı}` | — | `challengeTitle`; iptalde `cancelReason` |
| `terms_changed` | `{type}_{challengeId}_{alıcı}` | `termsVersion` | `challengeTitle` |
| `review_pending` | `{type}_{challengeId}_{alıcı}` | görülen en geç `statusDeadline` | `challengeTitle`, `count` |
| `checkin_*`, `more_proof_requested` | `decision_{checkInId}` | `lastReviewId` | `challengeTitle`, `dayKey`, `decision` |
| `penalty_*` | `penalty_{penaltyId}` | `created` veya `waived` | `challengeTitle`, `dayKey`, `points`, `hasTask` |
| `comment` | `comment_{commentId}` | — | `challengeTitle` |
| `badge_awarded` | `badge_{userBadgeId}` | — | `badgeName: { tr, en }`, `icon` |
| `warning` | `warning_{actionId}` | — | `reason` |
| `report_reviewed` | `report_{reportId}` | — | — |

- **`review_pending` neden `statusDeadline`'a bakar:** Gönderim, ek kanıt ve itirazın hepsi 48 saatlik yeni süre başlatır, düzenleme başlatmaz. Kayıtlı değerden geç bir süre, yeni iş geldiği anlamına gelir. Kanıt silinip aynı gün yeniden yüklenince ID aynı kalsa da yeni süre fark edilir. Kayıtlı değer hiç küçülmez.
- **Sayı artınca da yenilenir:** Aynı anda gönderilen iki kanıtın trigger'ları ters sırada çalışabilir. Bu durumda süre yeni görünmese de artan sayı yeni iş demektir.
- **Kaynakta bulunmayan `params` alanı `null` yazılır.** Eksik bir başlık yüzünden trigger günlerce yeniden denenmez; uygulama böyle bir bildirimi atlar (BR-21).

| İşlem | Kim |
|---|---|
| Okuma, `isRead` | Alıcı (mevcut kural). Kural alıcının silmesine de izin verir, arayüzü yoktur |
| Oluşturma, yenileme, geçersizi silme | Yalnızca Function |

**Sorgular:**

| Sorgu | Bileşik indeks |
|---|---|
| Liste: `userId ==`, `orderBy createdAt desc`, `limit` | **yeni:** `userId ASC, createdAt DESC` |
| Zil: `userId ==`, `isRead == false`, `limit 100` | gerekmez (yalnızca eşitlik) |
| Kuyruk sayımı (Function): `challengeId ==`, `status in [pending_review, appealed]`, `orderBy statusDeadline` | mevcut |
| Hesap silme: `userId ==` | gerekmez |

**TTL:** `firestore.indexes.json` → `fieldOverrides`: `{ "collectionGroup": "notifications", "fieldPath": "expiresAt", "ttl": true, "indexes": [] }`. Silme genellikle süre dolduktan sonraki 24 saat içinde olur. Emulator ne TTL'i ne de eksik indeksi gösterir; ikisi de ilk gerçek projede denenmelidir.

## 6. Akış / Durum Diyagramı

```
 kayıt değişti ─► trigger ─► kaydı ve alıcıyı yeniden oku (tek transaction)
                                     │
        bildirilecek bir şey yok ────┼──► varsa bildirimi sil
        var, bildirim yok ───────────┼──► oluştur (okunmamış)
        var, `source` farklı ────────┼──► yenile (okunmamış, en üste)
        var, `source` aynı ──────────┴──► dokunma (kuyrukta yalnızca sayı)
```

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3. Kurallar Prompt 03'te yazıldı, değişmez.

| İşlem | Alıcı | Başkası | Admin | Yol |
|---|:-:|:-:|:-:|---|
| Bildirimi okuma | ✅ | ❌ | ❌ | Rules |
| `isRead` değiştirme | ✅ | ❌ | ❌ | Rules; `updatedAt` ile birlikte |
| Silme | ✅ | ❌ | ❌ | Rules; arayüzü yok |
| Oluşturma, içeriğini değiştirme | ❌ | ❌ | ❌ | Yalnızca Function |

## 8. Katman Tasarımı

### 8.1 Domain
- **`features/notifications/domain`:** `AppNotification` (sealed: her türün kendi alanları), `ReviewDecision` (metin için), `NotificationRepository`: `watch(uid, limit)`, `watchUnreadCount(uid)`, `markRead(notification)`, `markAllRead(uid, upTo)`.

### 8.2 Data
- `NotificationDto`, `NotificationFirestoreDataSource`. Bilinmeyen tür veya eksik alan taşıyan kayıt atlanır, akışı düşürmez.
- `markRead`, `onlineWrite` ile kaydı okur ve yalnızca `createdAt` kullanıcının gördüğüyle aynıysa yazar (BR-20). Ekran geçişi onu beklemez; çevrimdışıyken yazılmaz, bildirim okunmamış kalır. Silinmiş bildirimi kurallar okutmaz; bu hata kullanıcıya gösterilmez.
- `markAllRead` okunmamışları 100'erli gruplarla, aynı denetimle transaction içinde yazar ve sonucu bildirir. `upTo`, ekrandaki en yeni bildirimin `createdAt` değeridir; ondan sonra gelen veya yenilenen bildirim okunmamış kalır. Arada silinen bir kayıt grubu düşürürse kalanlarla yeniden denenir (en çok üç kez). Süre sınırı her okuma için ayrıdır (`onlineWriteAll`).

### 8.3 Presentation

| Yer | İçerik |
|---|---|
| Zil (`NotificationBell`) | S07, S08, S18 ve S20'nin üst çubuğunda tek ortak widget. Sayı yüklenemezse zil sayısız görünür |
| Bildirimler (S21), `/notifications` | Tam ekran. En yeni üstte; 30'arlı, "Daha eski bildirimler" düğmesiyle; liste canlıdır. Üst çubukta "Tümünü okundu yap" (okunmamış yoksa pasif) |

- **Satır:** Türün ikonu (kişi varsa avatarı), metin, geçen süre. Okunmamış satır nokta ve kalın yazıyla ayrılır, yalnızca renkle değil.
- **Hedef:** `notificationLocation(notification)` saf fonksiyonu, BR-11'deki rotayı verir; ekranı olmayan türde `null` döner (BR-22). `/profile` sekme olduğu için `go`, diğerleri `push` ile açılır. 09b aynı fonksiyonu push için kullanır.
- **Kişi:** `userProfileProvider(actorId)`. Hesap yoksa veya aktif değilse "Kullanılamayan kullanıcı" yazar.
- **Erişilebilirlik:** Zil "Bildirimler, 3 okunmamış", satır "Okunmadı. Ayşe kanıtına yorum yaptı, 5 dakika önce" diye okunur. Dokunma alanı en az 44×44'tür.

### 8.4 Cloud Functions

| Function | Dinlediği | Görev |
|---|---|---|
| `onFriendshipWrite` *(yeni)* | `friendships/{id}` | BR-12 |
| `onInviteWrite` *(yeni)* | `challengeInvites/{id}`: `status` veya `role` değişince | BR-13 |
| `onCheckInWrite` *(yeni)* | `dailyCheckIns/{id}`. Kuyruk: `status` veya `statusDeadline` değişmiş **ve** önceki ya da yeni durum `pending_review` veya `appealed`. Karar: `lastReviewId` değişmiş ya da `needs_more_proof → pending_review` | BR-14, BR-15 |
| `onPenaltyWrite` *(yeni)* | `penalties/{id}`: oluşunca veya `waived` olunca | BR-16 |
| `onUserBadgeCreate` *(yeni)* | `userBadges/{id}` | `badge_awarded` |
| `onCommentWrite` *(genişler)* | — | Yorum sayımının yanında BR-17 |
| `onChallengeStatusChange` *(genişler)* | — | Başladı, bitti, iptal; `termsVersion` artınca BR-18; `moderatorAccepted` `true` olunca BR-14 |
| `onReportWrite`, `onModerationActionCreate` *(Prompt 10)* | `reports/{id}` kapanınca; `moderationActions/{id}` oluşunca | BR-22 |
| `onUserDelete` *(genişler)* | — | BR-09; `users/{uid}` silindikten sonra |

- **Saf mantık:** `functions/src/domain/notification.ts` — ID'ler, karar → tür eşlemesi, "yenilensin mi" kararı.
- **Yazma:** `functions/src/data/notificationStore.ts` — §6'daki tek transaction. Alıcının `users` dokümanı aynı transaction'da okunur; yoksa yazılmaz.
- Aynı trigger'daki bağımsız adımlar `runAll` ile çalışır; biri başarısızsa diğerleri sürer, Function yine hata verir ve yeniden denenir (`retry: true`).
- `onCheckInWrite` tepki, yorum sayısı ve puan yazımlarında, `missed` kaydı oluşunca da hiçbir okuma yapmadan çıkar.

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Bildirimler (S21) | Skeleton satırlar | `AppErrorView` + Tekrar dene | "Her şey sessiz" |
| Zil | Sayısız zil | Sayısız zil | Sayısız zil |
| Tümünü okundu yap | Düğme pasif | Snackbar | Düğme pasif |

## 10. Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `notification_opened` | Bildirime dokunuldu | `type` |
| `notifications_all_read` | Tümü okundu yapıldı | — |

Parametrelerde kimlik, ad veya başlık gönderilmez.

## 11. Hata Senaryoları ve Uç Durumlar

- **Trigger geç kaldı, istek bu arada geri çekildi.** Kayıt yeniden okunduğu için bildirim oluşmaz.
- **Bildirim okunduktan sonra trigger yeniden çalıştı.** `source` aynıdır, okunmuş kalır.
- **Kullanıcı dokunduğu anda bildirim yenilendi.** Eski hâl için verilen okundu yazımı uygulanmaz; yeni olay gözden kaçmaz.
- **Aynı anda birden çok kanıt geldi.** Her trigger kuyruğu baştan sayar; son çalışan doğru sayıyı yazar.
- **Kişi düellodan ayrıldı.** Yeni bildirim almaz. Eskiler durur; dokununca ekran "Bu içeriğe erişimin yok" der.
- **Hakem hesabını sildi.** Bildirimleri silinir. Yeni hakem daveti kabul edince kuyruk satırı onda oluşur.
- **Zil ile sekme rozetleri.** Bekleyen istek ve davet hem zilde hem sekmesinde sayılır. Sekme rozeti iş bitince, zil okununca azalır.
- **Hesap silinirken gelen olay.** Kullanıcı dokümanı önce silinir; ondan sonra bildirim yazılmaz.
- **Düello bittiği anda birçok bildirim.** Bitiş, rozet ve son karar ayrı satırlardır; birleştirilmez.

## 12. Test Planı

- [x] **Birim (TS):** ID'ler, karar eşlemesi (sekiz karar), yenileme kararı, trigger'ların erken çıkışları.
- [x] **Birim (Dart):** her türün rotası; bilinmeyen tür ve eksik alan.
- [x] **Data:** DTO'lar, sayfalama, `markAllRead`'in 100'den fazla kayıtta gruplaması; dokunma ile yazma arasında yenilenen bildirimin okunmamış kalması.
- [x] **Widget:** S21'in dört durumu; her türün TR ve EN metni; zil 0, 1 ve 99+; %200 yazı boyutu; okundu yazımı başarısızken geçiş.
- [x] **Functions (emulator):** BR-11'in her satırı; BR-12–18; her üreticinin iki kez ve ters sırada çalışması; yedi kanıtın aynı anda gelmesi; bildirim hatasında rozet, davet kapatma ve yorum sayımının sürmesi; BR-09.
- [x] **Security Rules:** mevcut testler, yeni alanlarla.
- [x] **Uçtan uca:** `test:e2e`, trigger'ların gerçekten bağlı olduğunu gösterir.
- [x] **Manuel akış:** Prompt 09 §5, gerçek telefonda.

## 13. Açık Sorular

- [ ] Hakeme, sosyal ceza kanıtı gelince de bildirim gitsin mi? FR-NT'de yok.
- [ ] Sahibe, davetinin kabul veya reddi bildirilsin mi? FR-NT'de yok.
- [ ] İstek geri çekilip yeniden gönderilerek art arda push yaratılabilir. Uygulama içinde tek satır kaldığı için sorun yok; sınır 09b'de konur.

## 14. İlgili Prompt'lar

- [`docs/prompts/09-notifications/`](../prompts/09-notifications/README.md): bu modülün uygulama içi bölümü
- Prompt 09b: push ve hatırlatmalar (yazılmadı)
