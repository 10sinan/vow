# Modül: Admin Paneli ve Moderasyon

| Alan | Değer |
|---|---|
| Durum | ✅ Uygulandı (Prompt 10). §15 Prompt 10b'de |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-29 |
| İlgili gereksinimler | FR-AD-01 … FR-AD-05, FR-BD-01, FR-SOC-04 (rapor kuyruğu) |
| İlgili koleksiyonlar | `reports`, `users`, `users/{uid}/private/data`, `challengeCategories`, `badges`, `comments`, `dailyCheckIns`, `moderationActions` *(yeni)* |
| İlgili ekranlar | S23, S24, S25; ayrıca `/blocked`, S21, S22 |
| İlgili prompt'lar | [10](../prompts/10-admin/README.md), 10b (yazılmadı; §15) |

> "D1" gibi işaretler [Prompt 10 §2.3](../prompts/10-admin/baglam.md)'teki kararlardır; hepsi 2026-12-29'da onaylandı.

---

## 1. Amaç

Adminin kategori ve rozetleri nasıl yönettiğini, bildirilen içeriği nasıl incelediğini, bir hesabı nasıl uyardığını, askıya aldığını veya yasakladığını ve admin yetkisinin nasıl verildiğini tanımlar.

## 2. Kapsam

### 2.1 Dahil
- Uygulama içinde `/admin` paneli (D2).
- Admin yetkisi verme ve alma; ilk admini oluşturma.
- Rapor kuyruğu: içeriği kaldırma, hesabı uyarma, askıya alma, yasaklama, raporu kapatma.
- Hakemin gizlediği yorumu geri açma.
- Askı ve yasağın düellolara etkisi; `/blocked` ekranında neden ve bitiş tarihi.
- Kategori ve rozet ekleme, düzenleme, kapatma.
- Moderasyon işlemlerinin kaydı.

### 2.2 Hariç
- **Düello dondurma, iptal ve adminin düello ekranı (FR-AD-04).** Prompt 10b (D1). Notları: §15.
- **İkinci retten sonra admin'e başvuru (FR-RV-06).** Yapılmaz (D3).
- **Rozet görseli yükleme.** Yapılmaz, ikon listesi yeterlidir (D9).
- **Rol tanımlarını (`roles`) düzenleme.** Yetki buradan okunmaz, ekranı gerekmez.
- **Push.** Prompt 09b.
- **Web paneli.**

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Admin | Bildirilen içeriği görüp karar vermek istiyorum. | Kuyrukta en eski rapor üstte; içerik ve neden aynı ekranda. |
| US-02 | Admin | Uygunsuz içeriği kaldırmak istiyorum. | İçerik üyelerde kaybolur, rapor kapanır. |
| US-03 | Admin | Kural ihlal eden hesabı durdurmak istiyorum. | Kişi açık oturumunda bile hemen `/blocked` ekranına düşer. |
| US-04 | Admin | Yanlış kararımı düzeltmek istiyorum. | Askı veya yasak kalkar, gizlenen yorum geri açılır. |
| US-05 | Admin | Bir hesabın geçmişini görmek istiyorum. | Kullanıcı sayfasında önceki uyarı ve cezalar listelenir. |
| US-06 | Admin | Kategori ve rozetleri yönetmek istiyorum. | Ekler, düzenler, kapatırım; değişiklik uygulamaya yansır. |
| US-07 | Admin | Bir başkasını admin yapmak istiyorum. | Onaydan sonra kişinin Ayarlar'ında panel belirir. |
| US-08 | Kullanıcı | Neden engellendiğimi bilmek istiyorum. | `/blocked` ekranında neden ve askının bitiş tarihi yazar. |
| US-09 | Kullanıcı | Bildirdiğim şeyin incelendiğini bilmek istiyorum. | Bildirim gelir; verilen ceza yazmaz. |

## 4. İş Kuralları

**Admin yetkisi**

- **BR-01 İki koşul (D11):** Kişi, token'ında `role == admin` **ve** `users.globalRole == admin` ise ve hesabı `active` ise admindir. Token bir saate kadar eski kalabilir; yalnızca ona bakılsaydı yetkisi alınan kişi bu süre boyunca admin kalırdı.
- **BR-02 Verme ve alma (FR-AD-05):** Yalnızca admin, `setUserRole` ile yapar. Yetki, e-postası doğrulanmış, profili tamam ve `active` hesaba verilir. Kimse kendi yetkisini alamaz; böylece bu yolla her zaman en az bir admin kalır.
- **BR-03 Sıra:** Verirken önce claim, sonra `globalRole` yazılır; alırken önce `globalRole`, sonra claim. İki koşul birden arandığı için yarıda kalan işlem yetki vermez. İşlem yinelenince claim adımı, kayıt zaten yazılmış olsa da yeniden çalışır; yoksa yetkisi alınan kişinin claim'i kalırdı. Claim yazıldıktan sonra rol yeniden okunur ve ikisi eşitlenene kadar yinelenir: aynı anda verilen ve alınan yetki ayrı düşmez.
- **BR-04 İlk admin (D14):** `npm run grant-admin` betiğiyle atanır. Son admin hesabını silerse kurtarma yolu da budur.

**Raporlar**

- **BR-05 Kuyruk (FR-AD-03):** Açık raporlar en eskiden yeniye sıralanır. Aynı hedefin başka açık raporları varsa ayrıntıda sayısı yazar.
- **BR-06 Karar:** Admin iki şeyi birlikte seçebilir: içerik işlemi ve hesap işlemi. İkisi de yoksa rapor "geçersiz" kapanır (`dismissed`), en az biri varsa `resolved` olur. İşlem varsa 10–500 karakter gerekçe zorunludur.
- **BR-07 Birlikte kapanma:** Karar, aynı hedefin adminin ekranında gördüğü bütün açık raporlarını kapatır. Karar verilirken gelen yeni rapor açık kalır.
- **BR-08 Hedef yok:** İçerik silinmişse "Bu içerik artık yok" yazar. Rapor kapatılabilir, hesap işlemi yine yapılabilir. Yazanın sildiği yorumun metnini admin yine okur.
- **BR-09 Hedef değişmiş:** Kanıt silinip aynı gün yeniden yüklenince ID'si aynı kalır. Düzenleme ve ek kanıt da fotoğrafı değiştirebilir. Kanıtın fotoğraflarından biri (`proofMedia.createdAt`) rapordan yeniyse ekran "Bildirimden sonra fotoğraf değişti" der. Kaldırma, adminin gördüğü içeriğe (`revision`) bağlıdır; içerik değiştiyse reddedilir.
- **BR-10 Gizlilik:** Bildirilen kişi raporu ve bildireni görmez. İşlemi yapan adminin kimliği, üyelerin okuyabildiği hiçbir kayda yazılmaz. Tek istisna bildirilen kişinin admin olmasıdır: kuyruğu okuyabildiği için kendi raporunu görür, ama karar veremez (BR-16).
- **BR-11 Bildirene haber (D8):** Bir admin raporu kapatınca bildirene "Bildirimini inceledik" gider. Sonuç yazılmaz. Hesap silme yüzünden kendiliğinden kapanan rapor için gitmez.

**İçerik kaldırma**

- **BR-12 Yorum:** `visible → hidden`. Admin `hidden` yorumu, hakem gizlemiş olsa da geri açabilir; `deleted` olanı açamaz. Gizlenmiş yorumlar yazanın kullanıcı sayfasında listelenir; hakemin gizlediğinin raporu olmayabilir. Ait olduğu kanıt silinip yeniden yüklendiyse geri açılamaz, yoksa yeni kanıtın altında belirirdi.
- **BR-13 Kanıt (D6):** Fotoğraf dosyaları, not ve itiraz gerekçesi (karar geçmişindeki dahil) **kalıcı silinir**, geri alınamaz. `proofMedia` kayıtları kalır: aynı fotoğraf ID'si yeniden kullanılamamalıdır.
  - Düello `active` veya `frozen` ise kanıt kesin ret olur, itiraz edilemez; puan ve ceza leaderboard-penalties kurallarıyla yeniden hesaplanır. Yoksa süresi dolan fotoğrafsız kanıt otomatik onaylanıp puan kazandırırdı.
  - Düello bitmiş veya iptalse yalnızca içerik silinir; puan, sıra ve kazanan değişmez.
  - Genel seri ve kazanılmış rozet geri alınmaz (badges-comments BR-17).
  - Kaçırılan günün (`missed`) içeriği yoktur, kaldırılamaz.
- **BR-14 Profil (D7):** Avatar ve biyografi silinir, görünen ad kullanıcı adına döner. Askıdaki kişi profilini düzenleyemediği için uygunsuz avatarı bu olmadan görünür kalırdı.

**Hesap işlemleri**

- **BR-15 Türler (D4):**

| İşlem | Hangi durumdan | Sonuç |
|---|---|---|
| Uyar | `active` | Durum değişmez; gerekçe kişiye bildirim olarak gider |
| Askıya al | `active`, `suspended` | 1, 7 veya 30 gün `suspended`; yeniden askı, süreyi o andan başlatır |
| Yasakla | `active`, `suspended` | `banned`, süresiz |
| Engeli kaldır | `suspended`, `banned` | `active` |

- **BR-16 Sınır:** Admin kendi hesabı, kanıtı veya yorumu hakkında karar veremez; raporunu kapatmak dahil. Başka bir admin bakar. Başka bir admine yapmak için önce yetkisi alınır.
- **BR-17 Askının bitişi:** `suspendedUntil` geçince zamanlayıcı hesabı `active` yapar; en fazla 15 dakika gecikir. Ekranda bu yüzden "… tarihinden sonra" yazar.
- **BR-18 Neden:** Gerekçe ve tarih `private/data` içinde tutulur, `/blocked` ekranı oradan okur. `users` dokümanını giriş yapmış herkes okuyabildiği için oraya yazılmaz.
- **BR-19 Düellolara etkisi (D5):**

| Durum | Askı | Yasak |
|---|---|---|
| Bekleyen düellonun sahibi | Değişmez; başlangıçta hesabı hâlâ kapalıysa mevcut başlatma kuralı işler | Düello iptal olur |
| Bekleyen düellonun oyuncusu | Değişmez | Kaydı silinir, yeri boşalır |
| Bekleyen düellonun hakemi | Değişmez; aynı kural | Hakemlik düşer; sahip yenisini seçer |
| Aktif veya dondurulmuş düellonun oyuncusu | Üye kalır, yükleyemediği günler kaçırılmış sayılır | "Ayrıldı" olur; sonrası için kaçırma ve ceza yazılmaz (leaderboard-penalties BR-11) |
| Aktif veya dondurulmuş düellonun hakemi | 48 saat kuralı işler | Hakemlik düşer; sahip `replaceModerator` ile yenisini çağırır |
| Bekleyen davetler | Değişmez | Aldığı ve gönderdiği davetler silinir |
| Taslaklar, biten düellolar, arkadaşlıklar | Değişmez | Değişmez |

- **BR-20 Yasak kalkınca** düello üyelikleri geri gelmez. Üyelere yasak bildirilmez; kişi yalnızca "ayrıldı" görünür. Bekleyen düellonun iptalinde "Yönetim tarafından iptal edildi" yazar.
- **BR-21 Kayıt (D13):** Her moderasyon ve yetki işlemi `moderationActions`'a eklenir, değiştirilmez ve yalnızca adminler okur. Kategori ve rozet düzenlemeleri kaydedilmez.

**Kategori ve rozet**

- **BR-22 Silinmez, kapatılır (D9):** Kayıt silinmez, `isActive: false` olur. Silinen başlangıç kaydını seed betiği geri getirirdi, taslaklar da kategoriye bağlıdır. Kapalı kategori seçilemez; onu kullanan taslak, kategorisi değişmeden yayınlanamaz (`category-inactive`). Yayınlanmış düellolar etkilenmez. Kapalı rozet dağıtılmaz ve alınmamışsa vitrinde görünmez; kazananlarda kalır.
- **BR-23 Sabit alanlar:** `slug` oluşturulunca değişmez: küçük harf, rakam ve tire, 2–40 karakter. Rozetin koşulu (`criteria`) da değişmez: türü veya eşiği değişen rozet, tekrar kuralını (badges-comments BR-15) değiştirip aynı kişiye ikinci kez verilebilirdi. Farklı koşul için yeni rozet açılır.
- **BR-24 Alanlar:** Ad iki dilde zorunludur; rozette açıklama da. İkon, uygulamanın bildiği adlardan seçilir. Kategori rengi hazır paletten seçilir. `suggestedRules` hiçbir ekranda okunmaz; formda yer almaz, düzenlemede korunur.

**Hesap silme**

- **BR-25 (D10):** Kişinin gönderdiği raporlarda `reporterId` `null` olur, metin kalır. Kişinin kendisi hakkındaki açık raporlar `dismissed` olur. `moderationActions` satırları kalır, `reason` `null` olur; ad ve e-posta zaten yazılmaz.

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.1, §3.4, §3.11, §3.16. Aşağıda yalnızca değişenler vardır.

| Koleksiyon | Alan | Değişiklik |
|---|---|---|
| `users` | `suspendedUntil` | timestamp?. Yalnızca `suspended` iken dolu. Yalnızca Function yazar |
| `users/{uid}/private/data` | `moderation` | map?: `{ status, reason, until, at }`. Yalnızca Function yazar; engel kalkınca silinir |
| `reports` | `reporterId` | Hesap silinince `null` |
| `reports` | `resolvedBy`, `actionId` | Yalnızca Function yazar. `actionId`, `moderationActions` ID'sidir ve serbest metin `action` alanının yerini alır |
| `challenges` | `cancelReason` | Yeni değer: `moderation` |
| `checkInReviews` | `decision` | Yeni değer: `remove`. Kaydı bütün üyeler okur; bu yüzden `reviewerId` sabit `admin`, `reason` `null` olur ve arayüz "Yönetim" yazar. Kimin neden kaldırdığı yalnızca `moderationActions`'tadır |

**`moderationActions/{actionId}`** — ID'yi istemci üretir (§8.4):

| Alan | Tip | Açıklama |
|---|---|---|
| `adminId` | string | İşlemi yapan; betikte `system` |
| `subjectId` | string? | Etkilenen hesap |
| `targetType`, `targetId` | string | `user` \| `checkin` \| `comment` ve ID'si |
| `content` | string | `none` \| `remove` \| `restore` |
| `account` | string | `none` \| `warn` \| `suspend` \| `ban` \| `reinstate` \| `grant_admin` \| `revoke_admin` |
| `days` | int? | Askı süresi |
| `reason` | string? | 10–500 karakter; hesap silinince `null` |
| `reportCount` | int | Birlikte kapanan rapor sayısı |

**Sorgular:**

| Sorgu | Bileşik indeks |
|---|---|
| Kuyruk: `reports`, `status == open`, `orderBy createdAt asc` | **yeni:** `status ASC, createdAt ASC` |
| Aynı hedefin açık raporları: `targetType ==`, `targetId ==`, `status ==` | gerekmez |
| Hesabın geçmişi: `moderationActions`, `subjectId ==`, `orderBy createdAt desc` | **yeni:** `subjectId ASC, createdAt DESC` |
| Kişinin gizlenmiş yorumları: `comments`, `authorId ==`, `status == hidden` | gerekmez |
| Biten askılar: `users`, `status == suspended`, `suspendedUntil <=` | **yeni:** `status ASC, suspendedUntil ASC` |
| Özet sayıları: `count()`; açık rapor, askıdaki ve yasaklı hesap, aktif düello | gerekmez |

Emulator eksik bileşik indeksi bildirmez; üçü de ilk gerçek projede denenmelidir.

## 6. Akış / Durum Diyagramı

### 6.1 Rapor

```
 open ──işlem yapıldı──────────────────────────► resolved
   └────işlem yok / hesap silindi──────────────► dismissed
```

### 6.2 Hesap

```
            askıya al                 yasakla
 active ───────────────► suspended ───────────► banned
   ▲ │                      │                      ▲ │
   │ └──────────────────────┼───── yasakla ────────┘ │
   └── süre doldu / engeli kaldır ───────────────────┘
```

### 6.3 Karar

```
 Rapor ayrıntısı ─► içerik işlemi + hesap işlemi + gerekçe ─► onay ─► moderate
   tek transaction: içerik · hesap durumu · raporlar · moderationActions
   sonra, yeniden denenen trigger'larla: dosyaların silinmesi · düellolardan çıkarma (yasak) · bildirimler
```

Yasak önce hesabın durumunu değiştirir; o andan sonra kişi hiçbir şey yazamaz. Düellolar yeniden denenebilen trigger'da tek tek işlenir.

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3.

| İşlem | Kullanıcı | Hakem | Admin | Yol |
|---|:-:|:-:|:-:|---|
| Rapor kuyruğunu ve geçmişi okuma | ❌ | ❌ | ✅ | Rules |
| Rapor kapatma, içerik kaldırma, hesap işlemi | ❌ | ❌ | ✅ | `moderate` |
| Yorum gizleme | ❌ | kendi düellosunda | ✅ | hakem: Rules, admin: `moderate` |
| Gizlenen yorumu geri açma | ❌ | ❌ | ✅ | `moderate` |
| Admin yetkisi verme ve alma | ❌ | ❌ | ✅, kendisi hariç | `setUserRole` |
| Kategori ve rozet ekleme, düzenleme | ❌ | ❌ | ✅ | Rules |
| Kategori ve rozet silme | ❌ | ❌ | ❌ | — |
| Kendi engelinin nedenini okuma | ✅ | ✅ | ✅ | Rules (`private/data`) |

**Kural değişiklikleri:**
- `isAdmin()` `globalRole`'u da arar (BR-01). Okunan doküman `isActiveUser`'ın okuduğuyla aynıdır. Storage'da değerlendirme başına iki doküman sınırı olduğu için iki denetim tek `get` ile yapılır.
- `private/data` okumasında admin için `isActiveUser` da aranır. Bugün yasaklı bir admin e-postaları okuyabiliyor.
- `reports` güncellemesi ve adminin yorum gizlemesi istemciye kapanır; yoksa işlem kaydı atlanabilir.
- Kategori ve rozet silme kapanır; rozet `criteria`'sı sabitlenir; `slug` biçimi denetlenir.
- `moderationActions`: yalnızca admin okur, kimse yazamaz.

## 8. Katman Tasarımı

### 8.1 Domain (`features/admin/domain`)
- `Report`, `ReportTarget` (sealed: kullanıcı, kanıt, yorum, yok), `ModerationDecision`, `ModerationAction`, `SuspensionLength` (1, 7, 30 gün).
- `accountActions(subject, me)` (BR-15, BR-16) ve `contentActions(target)` (BR-12–BR-14). Düğmeler yalnızca bunlardan öğrenir.
- `CategoryDraft`, `BadgeDraft` ve alan doğrulaması (BR-23, BR-24).
- `ModerationRepository`, `CatalogRepository`, `RoleRepository`.
- `features/auth`: `AppUser.suspendedUntil`; `authRedirect`'e admin rotası kuralı.

### 8.2 Data
- Kategori ve rozet yazmaları `onlineWrite` ile, çevrimdışı kuyruğa girmeden.
- `moderate` ve `setUserRole` çağrıları `actionId`'yi ekran açılınca üretir. Yanıtı kaybolan işlem aynı ID ile yinelenir; kesin bir yanıttan (başarı veya kural reddi) sonra yeni ID üretilir. Yoksa aynı ekrandan verilen ikinci uyarı yineleme sayılırdı.
- **Token yenileme:** `globalRole` `admin` olduğu hâlde token'da claim yoksa token zorla yenilenir. Panel bunu beklerken yükleniyor gösterir.
- Var olan veri kaynakları kullanılır: kullanıcı arama, kanıt ve fotoğraf okuma. Yorum, üyelerin `status == visible` sorgusuyla değil doğrudan ID ile okunur.

### 8.3 Presentation

| Ekran | Rota | İçerik |
|---|---|---|
| Panel (S23) | `/admin` | Dört sayı; Raporlar, Kullanıcılar, Kategoriler, Rozetler girişleri |
| Raporlar (S23) | `/admin/reports` | Açık raporlar, en eski üstte, 20'şerli |
| Rapor ayrıntısı (S23) | `/admin/reports/:id` | Neden, içerik (fotoğraf, not veya yorum metni), yazan kişi, aynı hedefin rapor sayısı, karar formu |
| Kullanıcılar (S25) | `/admin/users` | Kullanıcı adıyla arama |
| Kullanıcı (S25) | `/admin/users/:uid` | Profil, durum, rol, geçmiş, gizlenmiş yorumları (geri açma); hesap işlemleri, profili temizleme, yetki verme ve alma |
| Kategoriler (S24) | `/admin/categories`, `/admin/categories/:slug` | Liste (kapalılar soluk) ve form |
| Rozetler (S24) | `/admin/badges`, `/admin/badges/:slug` | Liste (kapalılar soluk) ve form |
| Engellendi | `/blocked` | Neden, askıda bitiş tarihi |

- Giriş: Ayarlar'da, yalnızca adminlere görünen "Yönetim" satırı. Admin olmayan `/admin/**` rotasında ana sayfaya döner ve bilgi görür (docs/05 §4.2).
- Yetki ekran açıkken alınırsa kişi ana sayfaya döner. Guard yalnızca en alttaki rotayı gördüğü için yönlendirici `globalRole` değişimini ayrıca dinler.
- Yeni kayıt rotası `/admin/categories/new` ve `/admin/badges/new`'dur; bu yüzden `new` slug olarak kabul edilmez.
- Bildirilen fotoğraf, üstüne dokununca açılana kadar bulanık gösterilir.

### 8.4 Cloud Functions

| Function | Girdi | Görev |
|---|---|---|
| `setUserRole` *(yeni)* | `userId`, `role` (`admin` \| `user`), `actionId` | BR-01–BR-03. Çağıran ve hedef aynı transaction'da okunur; iki admin aynı anda birbirinin yetkisini alırsa biri reddedilir |
| `moderate` *(yeni)* | `actionId`, `targetType`, `targetId`, `content`, `account`, `days?`, `reason?`, `revision?`, `reportsUntil?` | BR-06–BR-18, BR-21. Tek transaction |
| `dailyChallengeTick` *(genişler)* | — | İlk adım: biten askılar (BR-17). Önce çalışır ki aynı turda başlayan düello hesabı açık görsün |
| `onUserUpdate` *(genişler)* | trigger | `status` `banned` olunca BR-19. Güncel durumu transaction içinde yeniden okur; yasak bu arada kalktıysa dokunmaz |
| `onReportWrite` *(yeni)* | trigger | BR-11 |
| `onModerationActionCreate` *(yeni)* | trigger | Uyarı bildirimi; kaldırılan kanıtın dosyalarını klasörüyle, temizlenen profilin avatarını silme. Kişi bu arada yeni avatar yüklediyse ona dokunmaz |
| `onUserDelete` *(genişler)* | trigger | BR-25 |
| `resolvePenalty` *(değişir)* | — | Admin denetimi ortak yardımcıya geçer (BR-01) |

- **Yinelenen istek:** `moderationActions/{actionId}` varsa ve aynı admininse işlem yapılmış demektir, hatasız döner. Yanıtı kaybolan uyarı iki kez gitmez. Aynı ID ile farklı bir karar gelirse `state-changed` döner: ilk işlem yapılmıştır, admin güncel durumu görüp yeniden karar verir.
- **`requireAdmin`:** `data/accounts.ts`'te, `requireCaller`'ın yanında. Claim'i ve transaction'da okunan `globalRole`'u birlikte arar.
- **Kanıt kaldırma** `applyDecision`'dan geçer: yeni `remove` kararı → `rejected`, süre `null`. Puan, ceza ve bildirim var olan yoldan gelir. Biten düelloda `applyDecision` çağrılmaz.
- **`grant-admin` betiği:** `functions/scripts/grant-admin.mjs --uid <uid> [--project <id>]`. `seed.mjs` gibi emulator'da çalışır, gerçek proje için `--project` ister.

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Panel | Sayıların yerinde skeleton; girişler hemen kullanılır | Sayının yerinde "—" ve Tekrar dene | — |
| Raporlar | Skeleton satırlar | Mesaj + Tekrar dene | "Bekleyen rapor yok" |
| Rapor ayrıntısı | Skeleton; neden ve içerik ayrı yüklenir | Bölüm içinde mesaj + Tekrar dene | "Bu içerik artık yok" (BR-08) |
| Kullanıcı | Skeleton | Mesaj + Tekrar dene | Geçmiş yoksa "Kayıt yok"; hesap yoksa "Kullanıcı bulunamadı" |
| Kategoriler, rozetler | Skeleton | Mesaj + Tekrar dene | "Henüz kayıt yok" + ekle düğmesi |
| Karar gönderme | Düğmede spinner, form kapalı | Formun altında mesaj; metin korunur | — |
| `/blocked` | Neden yüklenirken yalnızca durum metni | Neden gösterilmez, durum metni kalır | — |

Onay isteyen eylemler: içerik kaldırma, askı, yasak, engeli kaldırma, yetki verme ve alma. Onay metni sonucu açıkça söyler; kanıtta "Fotoğraflar kalıcı silinir" yazar.

## 10. Bildirim ve Analitik Olayları

| Tür | Ne zaman | Alıcı | Metin | Açılan ekran |
|---|---|---|---|---|
| `warning` | Uyarı verildi | Uyarılan | "Yönetimden uyarı: …" ve gerekçe | — (listede kalır) |
| `report_reviewed` | Rapor kapandı | Bildiren | "Bildirimini inceledik. Teşekkürler" | — |

- ID: `warning_{actionId}`, `report_{reportId}`. `source` yoktur, `actorId` her zaman `null`'dır (BR-10).
- Uyarının gerekçesi `params.reason`'dadır (D15). Kayıtta serbest metin bulunmaması kuralının (Prompt 09) tek istisnasıdır: metni admin alıcıya yazmıştır.
- Kaldırılan kanıt, var olan `checkin_rejected` satırını yeniler; metni "Kanıtın kurallara aykırı olduğu için kaldırıldı" olur, itirazdan söz etmez.
- Yasakla iptal olan bekleyen düelloda üyelere var olan `challenge_cancelled` gider.
- Geri açılan yorumun bildirimi yeniden oluşur.
- Admin işlemleri analitiğe gönderilmez; kaydı `moderationActions`'tadır.

## 11. Hata Senaryoları ve Uç Durumlar

| Hata | Ne zaman | Kullanıcıya |
|---|---|---|
| `not-allowed` | Admin değil, yetkisi alınmış veya kendisi hakkında karar | "Bu işlem için yetkin yok" |
| `target-not-found` | İçerik veya hesap silinmiş | "Bu içerik artık yok" |
| `content-changed` | `revision` tutmuyor | "İçerik değişti, yeniden incele"; ekran yenilenir |
| `target-is-admin` | Admine hesap işlemi | "Önce admin yetkisini al" |
| `state-changed` | Hesap veya yorum artık beklenen durumda değil | "Durum değişti"; ekran yenilenir |
| `invalid-content` | Gerekçe, süre veya bileşim geçersiz | Alanın altında |

- **İki admin aynı raporu açtı.** İlk karar geçer. İkincisi yalnızca raporu kapatacaksa hatasız döner; başka işlem seçtiyse `state-changed` alır ve yeni durumu görür.
- **Karar verilirken oyuncu kanıtı sildi.** `target-not-found`; hiçbir şey yazılmaz, rapor açık kalır.
- **Hakem ile admin aynı anda.** İkisi de kanıtı transaction'da okur. Hakemin onayından sonra gelen kaldırma onu kesin rede çevirir.
- **Dosya silinemedi.** Kayıt zaten boşalmıştır, fotoğraf hiçbir ekranda görünmez. Trigger silinene kadar yeniden dener.
- **Askı bitmeden zamanlayıcı durdu.** Hesap, zamanlayıcı çalışana kadar askıda kalır.
- **Yasak, düello başlarken geldi.** Zamanlayıcı ve trigger aynı düelloyu transaction ile yazar; trigger düellonun o anki durumuna göre davranır.
- **Yasaklı kişinin açık kanıtları** incelenmeye devam eder (checkins-review BR-16).
- **Askıdaki veya yasaklı kişinin önceki raporları** geçerlidir; yenisini gönderemez.
- **Çok raporlu hedef.** Bir karar en çok 400 rapor kapatır; kalanı kuyrukta durur ve sonraki kararla kapanır.

## 12. Test Planı

- [x] **Birim (TS):** hesap ve içerik işlemlerinin bütün durumları (BR-12–BR-16), askı bitişi.
- [x] **Birim (Dart):** `accountActions`, `contentActions`, `CategoryDraft`, `BadgeDraft`, `authRedirect` (admin, admin değil, yetkisi alınmış).
- [x] **Data:** DTO'lar, sorgular, hata kodları, yeniden denemede aynı `actionId`, token yenileme.
- [x] **Widget:** §9'daki her ekran için dört durum; onay diyalogları; %200 yazı boyutu; admin olmayana Ayarlar'da satır görünmemesi.
- [x] **Security Rules:** claim'i olup `globalRole`'u olmayan ve tersi; yasaklı admin; kapanan yazma yolları; `moderationActions`; Storage okumaları.
- [x] **Functions (emulator):** `moderate`'in her bileşimi ve ret nedeni; yinelenen istek; BR-19'un her hücresi; iki adminin aynı anda işlemi; hakemle çakışma; BR-25.
- [x] **Uçtan uca:** `test:e2e`: bildir → kaldır → rapor kapandı → bildirim; askı → giriş engeli → süre doldu; yasak → düellodan çıktı; yetki verme ve alma. Prompt 10 §5'teki manuel akış henüz yapılmadı.

## 13. Açık Sorular

- [ ] Yasaklı kişi hesabını silebilmeli mi? Bugün `/blocked` ekranında yalnızca çıkış var. KVKK silme hakkı ile yasağın aynı e-postayla aşılması birbiriyle çelişiyor; yayından önce karar verilmeli.
- [ ] Tek admin varken onun hakkındaki rapora kim bakacak? BR-16 yüzünden kuyrukta kalır; ikinci admin gerekir.
- [ ] Üst üste asılsız rapor gönderene sınır gerekir mi? Şimdilik admin hesabı uyarır.
- [ ] Yasaya aykırı içerik silinmeden önce delil olarak saklanmalı mı? D6 kalıcı siler; hukuki görüş gerekir.
- [ ] Ceza kanıtı fotoğrafı bildirilebilmeli mi? Bugün bildirilemiyor.

## 14. İlgili Prompt'lar

- [`docs/prompts/10-admin/`](../prompts/10-admin/README.md): bu modülün uygulanması
- [`docs/prompts/03-database-rules/`](../prompts/03-database-rules/README.md): mevcut admin ve rapor kuralları
- [`docs/prompts/08-badges-comments/sonuc.md`](../prompts/08-badges-comments/sonuc.md) §7: bu modüle bırakılanlar
- 10b (yazılmadı): düello dondurma ve iptal

## 15. Prompt 10b İçin Notlar

Burada karar yoktur; kodu incelerken bulunanlar kaybolmasın diye yazılmıştır. Kararlar 10b yazılırken sorulacaktır.

- **Dondurma anı kaydedilemiyor:** `adminStatusChange` kuralı yalnızca `status` ve `updatedAt`'e izin verir. Dondurma, açma ve iptal callable'a taşınmalı, kural kapanmalıdır.
- **Telafi seçenekleri:** Dondurulan günleri saymamak (bitiş tarihi sabit) ya da bitişi ertelemek. İlkinde günlük puanlama değişmez, `missedDays` değişir; haftalık hedef hem `closing.ts` hem `scoring.ts` içinde o günler kadar azalır.
- **Süreler:** Açılırken dolu bütün `statusDeadline` değerleri, itiraz süresi dahil, aynı transaction'da donma süresi kadar ileri alınmalıdır. Yoksa ilk zamanlayıcı turu hepsini birden sonuçlandırır. Süre değişince hakemin kuyruk bildirimi yenilenir (`onCheckInWrite`).
- **Aktif düellonun iptali:** Bugün kimseye bildirim gitmez (`newsOf`), bekleyen hakem daveti kapanmaz (`closesInvites`). Açık kanıtların süresi dolu kalırsa zamanlayıcı onları her turda yeniden okur. Süreler `null` yapılırsa `syncReviewQueue`, düellonun durumuna bakmadığı için hata verir.
- **Sahipsiz cezalar:** Sunucu ve Dart'taki `penaltyActions` admini zaten kabul ediyor; eksik olan, adminin düelloya ve cezalarına ulaşacağı ekrandır. `resolvedBy` adminin kimliğini üyelere gösterir; BR-10'a göre düzeltilmelidir. Aktif düellonun hakemi yoksa ve bitmişse açık sosyal cezalar burada kapanır.
