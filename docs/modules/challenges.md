# Modül: Düellolar (Challenges)

| Alan | Değer |
|---|---|
| Durum | ✅ Onaylandı (v1) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-24 |
| İlgili gereksinimler | FR-CH-01 … FR-CH-11 (FR-CH-12 hariç) |
| İlgili koleksiyonlar | `challenges`, `challengeCategories`, `challengeParticipants`, `challengeInvites`, `inviteCodes` *(yeni)* |
| İlgili ekranlar | S07 (yalnızca düello bölümü), S08, S09, S10 (yalnızca özet), S11, S19 (ortak düellolar) |
| İlgili prompt'lar | [05](../prompts/05-challenges/README.md) |

---

## 1. Amaç

Düellonun kurulmasını, davetle veya kodla katılımı, hakem atamasını ve düellonun başlamasını tanımlar. Check-in, puan ve bitiş bu modülün dışındadır.

## 2. Kapsam

### 2.1 Dahil
- Dört adımlı oluşturma sihirbazı; taslak kaydetme, yayınlama.
- Yayınlanmış düelloyu başlamadan önce düzenleme ve iptal etme.
- Hakem atama ve değiştirme; oyuncu-hakem modu.
- Arkadaş daveti, davet yanıtlama, 6 haneli kodla katılma, katılmadan önce önizleme.
- Oyuncunun ayrılması, sahibin oyuncu çıkarması.
- Düellonun başlangıç anında otomatik başlaması veya iptal olması.
- Düellolarım listesi, düello özeti, Ana Sayfa'da düello bölümü, başka kullanıcının profilinde ortak düellolar.
- Alt çubuğa Düellolar sekmesi ve (+) butonu.
- Katılımcı kayıtlarındaki ad ve avatarın güncel tutulması; hesap silinince düello kayıtlarının temizlenmesi.
- Başlangıç kategorilerini ekleyen betik.

### 2.2 Hariç
- **Check-in, akış, ilerleme takvimi; aktif düelloda hesabı silinen hakemin yerine yenisi.** [`checkins-review.md`](checkins-review.md).
- **Düellonun bitişi (`completed`), puan, liderlik, ceza.** Prompt 07.
- **Davet ve başlangıç bildirimleri (FR-NT-02, FR-NT-03), iptal ve şart değişikliği (FR-NT-10, FR-NT-11).** [notifications](notifications.md) modülü (Prompt 09). O zamana kadar davetler Düellolar sekmesindeki rozetle görünür.
- **Kategori yönetimi.** [`admin.md`](admin.md) (Prompt 10).
- **Dondurma ve admin iptali.** Prompt 10b. Kurallar hazır; bu modül `frozen` ve `cancelled` durumlarını yalnızca gösterir.
- **Şablondan oluşturma (FR-CH-12, P2)** ve **ceza katlanması (FR-SC-04, P2).** `escalation` her zaman `false` yazılır, arayüzde gösterilmez.
- **Deep link** (D11).

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Kullanıcı | Düello kurmak istiyorum. | Dört adım doldurulur, son adımda "Yayınla" ile davetler gider ve davet kodu görünür. |
| US-02 | Sahip | Hazır olmadığım düelloyu saklamak istiyorum. | "Taslak olarak kaydet" ile Bekleyen sekmesinde yalnızca bana görünür. |
| US-03 | Sahip | Başlamadan önce ayarları değiştirmek istiyorum. | Değişiklik kaydedilir; daha önce katılanlar şartların değiştiğini görür. |
| US-04 | Sahip | Arkadaşlarımı davet etmek ve kodu paylaşmak istiyorum. | Davet arkadaşta anında görünür; kod paylaşım menüsüyle gönderilir. |
| US-05 | Davetli | Kabul etmeden önce neye katıldığımı görmek istiyorum. | Kurallar, tarih, ceza, hakem ve katılımcı sayısı kabulden önce görünür. |
| US-06 | Kullanıcı | Bana verilen kodla katılmak istiyorum. | Kod girilir, önizleme açılır, onaylayınca düello listeme eklenir. |
| US-07 | Hakem | Hakemlik davetini yanıtlamak istiyorum. | Kabul edince düellonun hakemi olurum; etmezsem düello başlamaz. |
| US-08 | Oyuncu | Düellodan ayrılmak istiyorum. | Onay istenir. Başlamadan önce kaydım silinir, başladıktan sonra "ayrıldı" görünürüm. |
| US-09 | Sahip | İstemediğim oyuncuyu başlamadan çıkarmak istiyorum. | Çıkarılan kişi kodla geri dönemez. |
| US-10 | Üye | Düellonun neden başlamadığını bilmek istiyorum. | Eksik koşullar özet ekranında listelenir; iptal olursa nedeni yazar. |

## 4. İş Kuralları

**Oluşturma**

- **BR-01 Ayar sınırları:**
  - `title` 3–60, `description` ≤ 500, `rules` 1–1000 karakter; `maxParticipants` 2–20. Baştaki ve sondaki boşluk kırpılır.
  - Zaman penceresi aynı gün içindedir (`startMinute < endMinute`). Varsayılan 05:00–23:59.
  - Ceza türü `social` ise `points` 0 yazılır. `social` ve `both` için `socialText` (1–200) zorunludur.
  - Kanıt ayarında yalnızca "yalnızca kamera" ve "not zorunlu" seçilir; fotoğraf sayısı 1–3 sabittir.
- **BR-02 Tarih (D4):**
  - `startDate`, ilk günün; `endDate`, **son günün ertesinin** başlangıç anıdır (düellonun saat diliminde). `endDate` düelloya dahil değildir. Arayüz son günü gösterir.
  - Gün sayısı takvim günü farkıdır, saat farkı değildir: 3–90 gün. Yaz saati geçişinde bir gün 23 veya 25 saat sürer.
  - İlk gün en erken yarın, en geç 90 gün sonradır.
  - "Günün başlangıcı" her zaman 00:00 değildir: bazı bölgelerde (ör. Şili, Mısır) saat gece yarısı ileri alınır.
- **BR-03 Sıklık (D10):** "Her gün" veya "haftada X gün" (1–6). Haftalık düelloda süre tam haftalardır (7, 14 … 84 gün) ve haftalar ilk günden sayılır.
- **BR-04 Saat dilimi:** Varsayılan, sahibin profilindeki saat dilimidir. Değiştirilirse seçilen takvim günleri aynı kalır, anlar yeniden hesaplanır.
- **BR-05 Taslak:** Taslağı yalnızca sahibi görür (atanan hakem teknik olarak okuyabilir, K11). Güvenlik kuralları eksik alanlı kayıt kabul etmediği için taslak, bütün adımlar geçerliyse kaydedilebilir. Yarım kalan sihirbaz saklanmaz, çıkarken onay istenir. Seçilen davetliler taslakta tutulmaz (kural ek alan kabul etmez); taslak açılınca yeniden seçilir ve ekran bunu söyler.

**Yayınlama ve üyelik**

- **BR-06 Yazma yolu (D1):** Taslağı istemci yazar. Yayınlama ve sonrasındaki üyelik, davet ve ayar değişiklikleri yalnızca Cloud Functions ile yapılır; hepsi tek transaction'dır. Tek istisna: sahip, bekleyen düelloyu doğrudan iptal eder.
- **BR-07 Yayınlama:** Taslak `pending` olur; davet kodu, sahibin katılımcı kaydı ve davetler aynı anda oluşur. Kategori hâlâ aktif, tarihler geçerli, hakem ve davetliler uygun olmalıdır. Biri uygun değilse hiçbir şey yazılmaz. Kurallar BR-01–04'ten daha gevşek olduğu için `publishChallenge` taslağın **bütün** ayarlarını yeniden doğrular (`escalation: false`, fotoğraf 1–3, `social` için puan 0, geçerli saat dilimi dahil) ve `categorySnapshot`'ı kendisi yazar.
- **BR-08 Kim oynar? (D8):**
  - Sahip oyuncudur. Kendini hakem yaptıysa yalnızca oyuncu-hakem modunda oynar.
  - `participantCount` ve `maxParticipants` yalnızca **oynayan** aktif katılımcıları sayar; oynamayan hakem sayılmaz.
  - Bekleyen davet yer ayırmaz. Son yeri ilk kabul eden alır, sonraki "Düello dolu" görür.
- **BR-09 Hakem:**
  - Hakem, sahibin kendisi veya bir arkadaşıdır (D5).
  - Sahip hakemse kabul gerekmez. Değilse hakem daveti gider; kabul edilene kadar `moderatorAccepted` `false` kalır.
  - `moderatorId` veya `allowModeratorAsPlayer` değişirse, sahibin kendisi olmayan hakemin yeniden kabul etmesi gerekir. Kayıtların durumu §6.3'tedir.
  - Bunlar başlamadan önceki düello içindir. Aktif düelloda hakem yalnızca hesabını silmişse veya yasaklanmışsa ve yalnızca `replaceModerator` ile değişir (checkins-review BR-17).
- **BR-10 Oyuncu-hakem (D9):** Hakem de oynar, kaydı `role: player` olur (docs/06 dipnot 7). Kendi kanıtını inceleyemediği için bu kanıtlar 48 saat sonra otomatik onaylanır (FR-RV-04). Sihirbaz bunu açıkça yazar.
- **BR-11 Davet (D5, D6):**
  - Yalnızca arkadaşlar davet edilir. Kişi başına düelloda tek davet kaydı vardır.
  - Reddedilen davet aynı rol için yeniden gönderilemez. Geri çekilen davet yeniden gönderilebilir; bir kişiye toplam en fazla 3 kez davet gider.
  - Atanan hakem ayrıca oyuncu olarak davet edilemez; yoksa tek kayıttaki hakem daveti ezilir.
  - Düelloda en fazla 50 davet kaydı olur.
  - Daveti reddeden veya hiç davet almayan kişi kodla katılabilir.
- **BR-12 Davet kodu (D11):**
  - 6 karakter, büyük harf ve rakam; karışan `I`, `O`, `0`, `1` yoktur (32⁶ ≈ 1 milyar olasılık). Girişte küçük harf ve boşluk düzeltilir.
  - Benzersizlik `inviteCodes/{kod}` kaydıyla sağlanır. Düello başlayınca veya iptal olunca kod serbest kalır.
  - Kodu bütün üyeler görür ve paylaşabilir. Kodu tahmin etmek, olasılık sayısı ve App Check nedeniyle pratik değildir; ayrıca deneme sınırı yoktur.
- **BR-13 Kodla katılma:** Düello `pending`, başlangıç anı gelmemiş ve yer olmalıdır. Sahibin çıkardığı kişi kodla dönemez. Hakem daveti `pending` olan kişi kodla değil davetiyle katılır; hakemliği reddeden kişi kodla oyuncu olabilir. Kodla katılınca kişinin bekleyen oyuncu daveti aynı transaction'da `accepted` olur; açık kalsaydı çıkarılan kişi onunla dönebilirdi.
- **BR-14 Engel:** Sahiple arasında engel olan kişi davet edilemez ve kodla katılamaz; "Kod geçersiz" görür, engellendiği söylenmez. Engel davetten sonra konduysa davet kabul edilemez ve önizlenemez (`invite-not-found`), reddetmek serbesttir. Yalnızca arkadaşlığın bitmesi bekleyen daveti geçersiz kılmaz. Diğer üyelerle arasındaki engel katılmaya mani değildir. Zaten aynı düellodayken konan engel üyeliği değiştirmez.
- **BR-15 Değişen şartlar (D7):**
  - Yayınlandıktan sonra başlangıca kadar bütün ayarlar değişebilir. `maxParticipants`, mevcut oyuncu sayısının altına inemez.
  - Başlık, açıklama, kategori ve katılımcı sınırı dışındaki bir ayar değişirse `termsVersion` bir artar.
  - Katılan kişi hangi sürümü kabul ettiyse kaydında o durur. Sürüm eskiyse özet ekranında "Şartlar değişti" bandı görünür; kişi serbestçe ayrılabilir. Yeniden onay istenmez. Sahibin kaydı her değişiklikte yeni sürüme yükseltilir.
  - Önizleme açıkken şartlar değişirse kabul reddedilir ve önizleme yenilenir.
- **BR-16 Ayrılma ve çıkarma (D8):**
  - Başlamadan önce ayrılanın kaydı silinir; kodla yeniden katılabilir. Başladıktan sonra kayıt `left` olur ve geri dönülmez. Son gün geçtikten sonra ayrılınamaz (leaderboard-penalties BR-11).
  - Çıkarma yalnızca başlamadan önce yapılır, kayıt `removed` olur. Sahip isterse yeniden davet edebilir (BR-11 sınırıyla). Atanan hakem çıkarılamaz, önce hakem değiştirilir; aksi hâlde düello, üyeliği olmayan bir hakemle başlayabilirdi.
  - Sahip başlamadan önce ayrılamaz, düelloyu iptal eder. Başladıktan sonra oyuncu olarak ayrılabilir. Hakemliği kabul etmiş kişi hiçbir zaman ayrılamaz. Henüz kabul etmemiş veya reddetmiş oyuncu ayrılabilir; bekleyen hakem daveti `declined` olur.
  - Yalnızca `active` kaydı olan ayrılabilir; `removed` kaydı silinmez.

**Başlama**

- **BR-17 Başlangıç (D3):** `dailyChallengeTick` 15 dakikada bir, başlangıcı gelen `pending` düellolara bakar:
  - Hakem kabul etmişse, hakemin hesabı aktifse ve hesabı aktif en az 2 oyuncu varsa → `active`, `startedAt` yazılır, oyuncuların `stats.challengesJoined` sayısı 1 artar.
  - Değilse → `cancelled` ve `cancelReason`.
  - Başlangıç anı geçmiş ama henüz işlenmemiş düelloda katılma, davet ve düzenleme kapalıdır.
- **BR-18 Sonuçlanan davetler:** Düello `pending` durumundan çıkınca bekleyen davetler `expired` olur ve kod silinir. Bunu durum değişikliğini dinleyen bir trigger yapar; iptali kimin yaptığı fark etmez. Düello bitince de bekleyen hakem daveti `expired` olur (leaderboard-penalties BR-17).

**Kişisel veri**

- **BR-19 Ad ve avatar:** `users` dokümanında ad, kullanıcı adı veya avatar değişince `onUserUpdate` kişinin bütün `challengeParticipants.userSnapshot` alanlarını günceller.
- **BR-20 Hesap silme (D14):**

| Kayıt | Sonuç |
|---|---|
| Kendi taslakları (sildiği, `cancelled` görünenler dahil) | Doküman silinir |
| Sahibi olduğu bekleyen düello | `cancelled`, `cancelReason: owner_deleted` |
| Üyesi olduğu bekleyen düello | Katılımcı kaydı silinir. Hakemse `moderatorAccepted: false`; sahip yeni hakem seçer, seçmezse düello başlamaz |
| Aktif veya dondurulmuş düello | Kaydı `left` olur ve anonimleşir. Hakemse `moderatorAccepted: false` olur ve düello sürer: kanıtlar 48 saat kuralıyla onaylanır, sahip yeni hakem çağırabilir (checkins-review BR-17) |
| Biten veya iptal olan düello | Kaydı anonimleşir |
| Gönderdiği ve aldığı davetler | Silinir |

  Anonim kayıt: `userSnapshot = { username: null, displayName: "", photoUrl: null }`. Arayüz bunu "Silinmiş kullanıcı" olarak, uygulamanın dilinde yazar.
- **BR-21 Yasaklanan üye:** Bekleyen düellonun sahibiyse düello `cancelled`, `cancelReason: moderation` olur; oyuncusuysa kaydı silinir; hakemiyse `moderatorAccepted: false` olur. Aktif veya dondurulmuş düelloda kaydı `left` olur. Ad ve avatarı anonimleşmez, taslakları durur. Askı hiçbir şeyi değiştirmez. Tablonun tamamı: admin BR-19.

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.3–3.5, §3.16. Aşağıda yalnızca eklenen ve kesinleşen alanlar vardır.

| Koleksiyon | Okuma | Yazma | Not |
|---|---|---|---|
| `challenges/{cid}` | üye, sahip, atanan hakem, admin | Taslak: sahip. Sonrası: Function; sahip yalnızca iptal eder | — |
| `challengeParticipants/{cid}_{uid}` | kendi kaydı, üyeler, sahip, hakem, admin | Yalnızca Function | İstemcinin "ayrıl" izni kaldırılır |
| `challengeInvites/{cid}_{inviteeUid}` | davet eden, davetli | Yalnızca Function | ID artık otomatik değil |
| `inviteCodes/{kod}` | ❌ | Yalnızca Function | `{ challengeId, createdAt }` |

**Yeni alanlar (hepsini Function yazar):**

| Alan | Tip | Açıklama |
|---|---|---|
| `challenges.memberIds` | array<string> | Aktif katılımcılar: oyuncular ve kabul etmiş hakem. Katılma, ayrılma, çıkarma, hakem değişikliği ve hesap silme ile aynı transaction'da güncellenir. Taslakta yoktur (D2) |
| `challenges.termsVersion` | int | Yayınlanınca 1 (BR-15) |
| `challenges.startedAt` | timestamp? | Gerçek başlama anı |
| `challenges.cancelReason` | string? | `moderator_missing` \| `not_enough_players` \| `owner_deleted` \| `moderation` (BR-21). Sahip iptal ettiyse alan yoktur |
| `challengeParticipants.acceptedTermsVersion` | int | BR-15 |
| `challengeInvites.challengeSnapshot` | map | `{ title, categorySnapshot, startDate, endDate, timezone }`. Ayar değişince bekleyen davetlerde yenilenir. Davet edenin adı kopyalanmaz, `users`'tan okunur |
| `challengeInvites.sendCount` | int | 1–3 (BR-11) |
| `challengeInvites.declinedRoles` | array<string> | Reddedilen roller; kayıt başka rol için yeniden kullanılınca silinmez (BR-11) |

**Sorgular:**

| Sorgu | Bileşik indeks |
|---|---|
| Aktif / Bekleyen: `memberIds array-contains uid`, `status in [...]`, `orderBy startDate` | `memberIds CONTAINS, status ASC, startDate ASC` |
| Biten: `memberIds array-contains uid`, `status in [completed, cancelled]`, `orderBy endDate desc`, 20'şer | `memberIds CONTAINS, status ASC, endDate DESC` |
| Taslaklarım: `ownerId == uid`, `status == draft` | gerekmez; sıralama istemcide |
| Bekleyen davetlerim: `inviteeId == uid`, `status == pending` | gerekmez; sıralama istemcide |
| Düellonun davetleri (sahip): `challengeId == cid`, **`inviterId == uid`** | gerekmez. `inviterId` olmadan kural sorguyu reddeder |
| Düellonun katılımcıları: `challengeId == cid` | gerekmez; sıralama istemcide |
| Başlayacaklar (Function): `status == pending`, `startDate <= now` | `status ASC, startDate ASC` |

- Aktif ve Bekleyen tek canlı akıştır, sayfalanmaz; Biten sayfalanır.
- Ortak düellolar için ayrı sorgu yoktur: kendi listemdeki `memberIds` içinde karşı tarafın uid'i aranır.
- Emulator eksik indeksi bildirmez; `firestore.indexes.json` bu tabloyla elle karşılaştırılır.

## 6. Akış / Durum Diyagramı

### 6.1 Yaşam döngüsü (bu modülün kısmı)

```
 sihirbaz ──► draft ──yayınla──► pending ──başlangıç anı──► active ──► (Prompt 07)
                │                   │            │
                └─ sahip siler      │            └─ koşul eksik
                       │      sahip iptal eder          │
                       ▼            ▼                   ▼
                    cancelled ◄─────┴───────────────────┘
```

Silinen taslak `cancelled` olur ve hiçbir listede görünmez.

### 6.2 İzin verilen eylemler

Bu tablo hem arayüzün hem Function'ların tek kaynağıdır. "Oyuncu", katılımcı kaydı `active` ve `role: player` olan, sahip olmayan kişidir. "Davetli", daveti `pending` olan kişidir.

| Eylem | `draft` | `pending` | `active` | Diğer durumlar |
|---|---|---|---|---|
| Düzenle | Sahip | Sahip | — | — |
| Yayınla | Sahip | — | — | — |
| Taslağı sil / İptal et | Sahip | Sahip | — | — |
| Davet et, daveti geri çek | — | Sahip | — (yalnızca yeni hakem çağırma: checkins-review §6.2) | — |
| Oyuncu çıkar | — | Sahip (atanan hakem hariç) | — | — |
| Kodu paylaş | — | Bütün üyeler | — | — |
| Daveti yanıtla | — | Davetli | Yalnızca hakem daveti | Hakem davetini yalnızca reddetme |
| Kodla katıl | — | Üye olmayan (BR-13, BR-14) | — | — |
| Ayrıl | — | Hakemliği kabul etmemiş oyuncu | Hakem olmayan oyuncu; sahip de oynuyorsa. Son gün geçmeden | — |

`pending` sütunundaki eylemler, başlangıç anı geçtiyse kapalıdır (iptal ve ayrılma hariç).

### 6.3 Hakem değişince kayıtlar

| Durum | Sonuç |
|---|---|
| Yeni hakem sahibin kendisi | Hemen kabul edilmiş sayılır. Sahibin rolü oyuncu-hakem modunda `player`, değilse `moderator` |
| Yeni hakem başkası | `moderatorAccepted: false`, hakem daveti gider. Sahip hakemlikten çıktıysa `player` olur (yer yoksa değişiklik reddedilir) |
| Davet edilen hakem zaten oyuncu | Kabul edene kadar oyuncu kalır. Kabul edince mod kapalıysa rolü `moderator` olur ve oyuncu sayısı azalır |
| Hakem aynı, yalnızca oyuncu-hakem modu değişti | Hakem sahipse rolü hemen değişir (yer yoksa değişiklik reddedilir). Değilse `moderatorAccepted: false` olur ve davet yeniden `pending` olur (3 sınırına sayılmaz); kaydı ve `memberIds` yanıta kadar değişmez. Kabulde rol yeni moda göre yazılır, yer yoksa `challenge-full`. Reddederse oynamıyorsa kaydı silinir, oynuyorsa oyuncu kalır. Hakemliği zaten reddetmişse davet yenilenmez |
| Eski hakem oynamıyordu | Kaydı silinir, `memberIds`'ten çıkar |
| Eski hakem aynı zamanda oynuyordu | Oyuncu olarak kalır |
| Eski hakemin yanıtlanmamış daveti | `expired` |
| Hakem daveti reddetti | Düello `pending` kalır, sahibe "Yeni hakem seç" uyarısı görünür |

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3, §5. Matriste yalnızca "Düellodan ayrılma" satırı değişir (D8); gerisinde yalnızca yazma yolu değişir (D1).

| İşlem | Üye değil | Player | Moderator | Owner | Admin | Yol |
|---|:-:|:-:|:-:|:-:|:-:|---|
| Taslak oluşturma, düzenleme | ✅ kendi | — | — | ✅ | — | Rules |
| Yayınlama | ❌ | ❌ | ❌ | ✅ | ❌ | `publishChallenge` |
| Bekleyen düelloyu düzenleme | ❌ | ❌ | ❌ | ✅ | ❌ | `updateChallenge` |
| İptal | ❌ | ❌ | ❌ | başlamadan | ✅ | Rules |
| Davet, geri çekme, çıkarma | ❌ | ❌ | ❌ | başlamadan | ❌ | callable |
| Hesabı silinen hakemin yerine çağırma | ❌ | ❌ | ❌ | aktifken | ❌ | `replaceModerator` |
| Önizleme | kod veya davetle | ✅ | ✅ | ✅ | ❌ | `previewChallenge` |
| Katılma, yanıtlama, ayrılma | ✅ | ✅ | yalnızca yanıtlama | ✅ | — | callable |

## 8. Katman Tasarımı

### 8.1 Domain (`features/challenges/domain`)
- **Entity:** `Challenge`, `ChallengeSettings` (sihirbazın ve düzenlemenin ortak modeli), `ChallengeParticipant`, `ChallengeInvite`, `ChallengePreview`, `ChallengeCategory`, `ChallengeStatus`.
- **Value object:** `CalendarDay` (saatsiz gün), `ChallengeSchedule` (ilk gün, son gün, saat dilimi → `startDate`/`endDate`, gün sayısı), `InviteCode` (normalleştirme ve biçim).
- **Saf fonksiyonlar:** `allowedActions(challenge, {me, participant, invite, now})` (§6.2; düello dokümanı tek başına yetmez), `startBlockers(challenge, participants)` (BR-17), `validateSettings` (BR-01–03; adım adım da çağrılır).
- **Repository:** `ChallengeRepository` (akışlar, taslak yazma, iptal, callable'lar), `ChallengeCategoryRepository`.

### 8.2 Data
- **Data source:** `ChallengeFirestoreDataSource`, `ChallengeFunctionsDataSource`, `CategoryFirestoreDataSource`. DTO'lar `freezed` ile.
- **Yazma:** Taslak ve iptal `onlineWrite` ile (modules/profile-friends BR-08); diğerleri callable. Henüz olmayan düelloyu okumak reddedildiği için ilk kayıtta okunan doküman `users/{uid}`'dir (§11).
- **Hata:** Function'ların sabit hata mesajları `ChallengeErrorCode`'a çevrilir ve `Failure.challenge(code)` olarak taşınır; varsa reddedilen alan veya kişi de eklenir (§11).

### 8.3 Presentation
- **Provider'lar:** `myChallengesProvider` (aktif ve bekleyen akışı), `myDraftsProvider`, `pendingInvitesProvider`, `finishedChallengesProvider` (sayfalı), `challengeProvider(id)`, `participantsProvider(id)`, `sharedChallengesProvider(uid)`, `categoriesProvider`. Hepsi oturumdaki uid'e bağlıdır.
- **Ekranlar:**

| Ekran | Rota | İçerik |
|---|---|---|
| Düellolarım (S08) | `/challenges` | Sekmeler: Aktif (`active`, `frozen`) · Bekleyen (davetler, taslaklar, `pending`) · Biten |
| Oluştur / düzenle (S09) | `/challenges/new`, `/challenges/:id/edit` | Aynı dört adım: Temel bilgi → Takvim ve pencere → Kurallar ve ceza → Hakem ve davet. Davet bölümü yalnızca `pending` düzenlemede yoktur (BR-05); taslak bu ekrandan yayınlanır |
| Düello özeti (S10) | `/challenges/:id` | Durum, tarih, kurallar, ceza, hakem, oyuncular, başlama koşulları, eylemler (§6.2) |
| Arkadaş davet et | `/challenges/:id/invite` | Arkadaş listesi, davet durumu, kod paylaşma |
| Kodla katıl (S11) | `/join`, `/join/:code` | Kod girişi, önizleme, katıl |
| Davet | `/invites/:challengeId` | Aynı önizleme; kabul et / reddet |

- **Ana Sayfa (S07):** bekleyen davet sayısı, aktif ve en yakın bekleyen düellolar. Bugünkü kanıt kartları ve bekleyen incelemeler: checkins-review §8.3.
- **Alt çubuk:** Ana Sayfa, Düellolar, (+), Arkadaşlar, Profil. (+) bir sekme değildir; "Düello Oluştur" / "Kodla Katıl" alt sayfasını açar. Düellolar'da bekleyen davet sayısı rozet olur.
- **Saatler:** Pencere ve başlangıç, düellonun saat diliminde gösterilir; kullanıcınınki farklıysa yanında yerel karşılığı da yazar (docs/05 §6). Yerel karşılık bugüne göre (düello başlamadıysa ilk güne göre) hesaplanır; yaz saati geçişinde değişebilir.
- **Kategori ikonu:** Flutter ikonu adından bulamaz. Desteklenen adlar için sabit bir eşleme tutulur, bilinmeyen ad genel ikona düşer.

### 8.4 Cloud Functions

| Function | Girdi | Görev |
|---|---|---|
| `publishChallenge` | `challengeId`, `inviteeIds` (≤ 20) | BR-07 |
| `updateChallenge` | `challengeId`, `settings` (günler `yyyyMMdd`, docs/04 §1) | BR-15, §6.3. Bütün ayarları yeniden doğrular, anları kendisi hesaplar |
| `inviteToChallenge` | `challengeId`, `inviteeIds` | BR-11; kişi başına sonuç döner |
| `withdrawInvite` | `challengeId`, `inviteeId` | Davet `expired` olur. Hakem daveti geri çekilemez, hakem değiştirilir |
| `respondToInvite` | `challengeId`, `accept`; kabulde `termsVersion`, retde `role` (kişinin gördüğü davetin rolü) | BR-08, BR-09, BR-14, BR-15 |
| `previewChallenge` | `code` veya `challengeId` (davetle) | Yalnızca önizleme alanları ve çağıranın durumu (üye mi, daveti var mı); üyelerin uid'leri dönmez |
| `joinChallengeByCode` | `code`, `termsVersion` | BR-13, BR-14 |
| `replaceModerator` | `challengeId`, `moderatorId` | checkins-review BR-17 |
| `leaveChallenge` | `challengeId` | BR-16. Başlamamış düelloda kişinin yüklediği kanıt dosyalarını da siler (checkins-review §8.4) |
| `removeParticipant` | `challengeId`, `userId` | BR-16 |
| `onChallengeStatusChange` | trigger | BR-18 |
| `onUserUpdate` | trigger | BR-19 |
| `dailyChallengeTick` | 15 dakikada bir | BR-17; süresi dolan kanıtlar (checkins-review BR-13). Prompt 07 yeni adımlar ekler |
| `onUserDelete` *(genişler)* | trigger | BR-20 |

- Ortak saf mantık `functions/src/domain/` altındadır: `calendar.ts` (gün başlangıcı, gün anahtarı; `Intl` ile, ek paket yok), `challengeSettings.ts` (BR-01–04; Rules'taki `validSettings`'ten gevşek olamaz), `membership.ts` (sayım, `memberIds`, §6.3), `inviteCode.ts`.
- Her callable; oturumu, doğrulanmış e-postayı, `users` dokümanının var, `active` ve kurulumu bitmiş olduğunu transaction **içinde** denetler. Hesap silinirken önce `users` silindiği için arkasından yeni kayıt oluşamaz.

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Düellolarım – Aktif | Skeleton kartlar | `AppErrorView` + Tekrar dene | "Henüz bir düellon yok" + "Düello Oluştur" / "Kodla Katıl" |
| Düellolarım – Bekleyen | Skeleton kartlar | `AppErrorView` | "Bekleyen düello yok" + aynı iki eylem |
| Düellolarım – Biten | Skeleton; sonda sayfa göstergesi | `AppErrorView`; sayfa hatası satır içi | "Henüz biten düellon yok" |
| Sihirbaz | Kategoriler skeleton; gönderirken buton içinde | Alan altı; gönderimde snackbar, girilenler korunur | Kategori yoksa "Henüz kategori yok" (yükleme hatasından ayrı); arkadaş yoksa "Arkadaş Bul" ve "Hakem ben olayım" |
| Düello özeti | Skeleton | `AppErrorView`; erişim yoksa "Bu düelloya erişimin yok" | Tek oyuncu varsa davet çağrısı |
| Arkadaş davet et | Skeleton satırlar | `AppErrorView` | "Davet edecek arkadaşın kalmadı" + kod paylaşma |
| Önizleme | Skeleton | Kod geçersiz, düello dolu veya kapalı: neden + geri dön | — |
| Ana Sayfa | Skeleton kartlar | `AppErrorView` | "İlk düellonu kur" + iki eylem |

Onay isteyen eylemler: iptal, taslağı silme, ayrılma, oyuncu çıkarma, daveti reddetme, değişiklik varken sihirbazdan çıkma.

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `challenge_draft_saved` | Taslak kaydedildi | — |
| `challenge_published` | Yayınlandı | `days`, `frequency`, `penalty_type`, `invite_count` |
| `challenge_joined` | Katılım | `method: invite\|code`, `role: player\|moderator` |
| `challenge_invite_declined` | Davet reddedildi | `role` |
| `challenge_left` | Ayrıldı | `status` |
| `challenge_cancelled` | Sahip iptal etti | — |

Parametrelerde kimlik, kod, başlık veya serbest metin gönderilmez. Bildirim gönderimi Prompt 09'dadır.

## 11. Hata Senaryoları ve Uç Durumlar

| Function hatası | Kullanıcıya |
|---|---|
| `invalid-code` (yok, süresi geçmiş veya engelli) | "Kod geçersiz" |
| `challenge-full` | "Düello dolu" |
| `challenge-not-open` | "Bu düello artık katılıma veya değişikliğe açık değil" |
| `already-member` | Mesaj yok, düello özeti açılır |
| `removed-from-challenge` | "Bu düelloya yeniden katılamazsın" |
| `use-moderator-invite` | Hakem davetinin önizlemesi açılır |
| `invite-not-found` (geri çekilmiş, sonuçlanmış veya engel nedeniyle geçersiz) | "Bu davet artık geçerli değil" |
| `terms-changed` | "Şartlar değişti, yeniden incele"; önizleme yenilenir |
| `not-friends`, `invite-declined`, `invite-limit` | Kişinin satırında neden |
| `invalid-dates`, `invalid-settings`, `category-inactive` | İlgili adıma dönülür |
| `moderator-unavailable` | "Bu kişi hakem olamıyor, başka birini seç" |

`invalid-settings` hatası `details.field` ile ayarın adını, kişiyle ilgili hatalar `details.userId` ile kişiyi taşır.

- **Taslak yazıldı, yayınlama başarısız oldu.** Sihirbaz düello ID'sini baştan üretir, bu yüzden ikinci düello oluşmaz. "Tekrar dene" önce düelloyu okur:
  - `permission-denied`: taslak hiç yazılmamış, oluşturulur.
  - `draft`: `createdAt` değiştirilmeden güncellenir, sonra yayınlanır.
  - `pending`: önceki yayınlama başarılı olmuş; taslak yazılmaz, yalnızca `publishChallenge` çağrılır. İlk denemeden sonra bir şey değiştirildiyse uygulama "yayınlandı" demez; değişikliklerin kaydedilmediğini söyler ve özeti açar.
- **Callable yanıtı kayboldu.** Tekrar edilen çağrı zararsızdır: yayınlanmış düelloyu sahibi yeniden yayınlarsa aynı kod döner; üye olan `already-member` alır. Reddedilmiş daveti yeniden reddetmek ve ayrılmış düellodan yeniden ayrılmak hatasız döner. Ret, kişinin gördüğü rolü taşır: aynı kayıt bu arada başka rol için yenilendiyse o davet reddedilmiş olmaz, `terms-changed` döner ve önizleme yenilenir.
- **İki kişi son yeri aynı anda ister.** Transaction yalnızca birini kabul eder.
- **Sahip düzenlerken düello başlar.** `challenge-not-open` döner; canlı akış yeni durumu gösterir.
- **Üyelik biterken ekran açık.** Çıkarılan kişinin akışı `permission-denied` verir; "Bu düelloya erişimin yok" gösterilir, uygulama çökmez.
- **Sunucu sihirbazın bir alanını reddeder.** Neden alanın altında gösterilir ama ilerlemeyi engellemez: çözüm başka bir adımda olabilir. Hakem değişikliği yüzünden dönen `challenge-full` hakem adımında gösterilir.
- **Davet için seçilen kişi arkadaşlıktan çıkar.** Listeden düşer ve davet edilmez.
- **Olmayan düello.** Kural onu da `permission-denied` ile reddeder; iki durum aynı mesajı alır.
- **Zamanlayıcı gecikir.** Düello geç başlar. `startedAt`, Prompt 07'de kaçırılan günlerin haksız yazılmamasını sağlar.
- **Bir düellonun başlatılması hata verir.** Diğerleri etkilenmez; Function hatayı bildirir ve sonraki turda yeniden dener.
- **Cihazın bildirdiği saat dilimi pakette yok.** Listede gösterilmez; varsayılan `Europe/Istanbul` kullanılır. Sunucu da yalnızca uygulamanın veri setindeki adları kabul eder (`functions/src/domain/timezones.json`; bir Dart testi iki listeyi karşılaştırır).
- **Aynı profil art arda değişir.** `onUserUpdate`, olaydaki veriyi değil güncel `users` dokümanını transaction içinde okur; geç gelen olay eski adı geri yazmaz.

## 12. Test Planı

- [x] **Birim (Dart):** `allowedActions` (§6.2'nin her hücresi), `startBlockers`, `validateSettings` sınırları, `ChallengeSchedule` (yaz saati geçişi, gece yarısı atlayan bölge, 3/90/91 gün, tam hafta), `InviteCode`.
- [x] **Birim (TS):** `calendar` aynı bölge ve tarihlerle, `challengeSettings`, `membership` (§6.3'ün her satırı), kod üretimi.
- [x] **Data:** DTO'lar, taslağın yazdığı alanların tam kümesi, sorgular, her hata kodunun eşlenmesi.
- [x] **Widget:** §9'daki her ekran için loading, error, empty ve data; sihirbazın adımları; onay diyalogları; %200 yazı boyutu.
- [x] **Uygulama:** beş öğeli alt çubukta doğru sekme, (+) alt sayfası, sekme durumunun korunması, çıkışta düello akışlarının kapanması.
- [x] **Security Rules:** kapanan yazma yolları, `memberIds` okuması ve sorguları, taslak dışında düzenleme reddi, `inviteCodes`.
- [x] **Functions (emulator):** her callable için başarı ve bütün ret nedenleri; son yer için eşzamanlı katılım; tick'in iki kez çalışması; BR-20'nin her satırı.
- [x] **Uçtan uca:** `test:e2e` içinde yayınla → davet → kabul → kodla katıl → başlat; Prompt 05 §5'teki manuel akış.

## 13. Açık Sorular

- [x] Aktif düelloda hakemin hesabı silinirse sahip yeni hakem çağırır (checkins-review BR-17, 2026-12-26).
- [x] Aktif düelloda hakem yasaklanırsa hakemliği düşer, sahip yenisini çağırır (BR-21, 2026-12-29).
- [x] Oyuncu sayısı düello sürerken 1'e düşerse düello son güne kadar sürer (leaderboard-penalties BR-13, 2026-12-27).
- [x] Yasaklanan üye düellodan çıkar, yasak kalkınca geri dönmez (BR-21, admin BR-20, 2026-12-29).

## 14. İlgili Prompt'lar

- [`docs/prompts/05-challenges/`](../prompts/05-challenges/README.md): bu modülün uygulanması
- [`docs/prompts/03-database-rules/sonuc.md`](../prompts/03-database-rules/sonuc.md): mevcut düello kuralları ve bu prompt'a bırakılanlar (§7)
