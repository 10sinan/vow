# Modül: Check-in ve Hakem İncelemesi

| Alan | Değer |
|---|---|
| Durum | ✅ Onaylandı (D1–D15, 2026-12-26) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-26 |
| İlgili gereksinimler | FR-CI-01 … FR-CI-07, FR-RV-01 … FR-RV-08 |
| İlgili koleksiyonlar | `dailyCheckIns`, `proofMedia`, `checkInReviews`; hakem değişikliği için `challenges`, `challengeParticipants`, `challengeInvites` |
| İlgili ekranlar | S07, S10 (Özet ve Akış), S12–S15 |
| İlgili prompt'lar | [06](../prompts/06-checkins-review/README.md) |

> D1–D15 kararlarının gerekçeleri: [Prompt 06 §2.3](../prompts/06-checkins-review/baglam.md).

---

## 1. Amaç

Aktif düelloda günlük kanıtın yüklenmesini, hakemin kararını, ek kanıtı, itirazı ve süresi dolan adımların kendiliğinden sonuçlanmasını tanımlar. Puan, seri ve ceza bu modülün dışındadır.

## 2. Kapsam

### 2.1 Dahil
- Fotoğraf seçme, sıkıştırma, yükleme; notla birlikte gönderme, düzenleme, silme.
- İnceleme kuyruğu ve karar: onay, gerekçeli ret, ek kanıt isteme.
- Ek kanıt yükleme, bir kez itiraz, itirazın karara bağlanması.
- Süresi dolan incelemenin, ek kanıtın ve itirazın kendiliğinden sonuçlanması.
- Karar geçmişi.
- Düelloda akış ve kişinin kendi ilerleme takvimi; Ana Sayfa'da bugünkü kanıt, yanıt bekleyenler ve bekleyen incelemeler.
- Uygunsuz kanıtı bildirme (FR-SOC-04; modules/profile-friends §2.2 buraya bıraktı).
- Hesabı silinen hakemin yerine yenisini atama.
- Hesap silinince kanıtların temizlenmesi.

### 2.2 Hariç
- **`missed`, puan, seri, ceza, düellonun bitişi.** Prompt 07.
- **Yorum ve tepki (FR-CM-01 … 03).** [badges-comments](badges-comments.md) modülü (Prompt 08). Silinen kanıtın yorumları da orada (BR-07).
- **Kuyruk ve karar bildirimleri (FR-NT-05, FR-NT-06).** [notifications](notifications.md) modülü (Prompt 09). **Hatırlatma (FR-CI-08, FR-NT-04).** Prompt 09b.
- **Uygunsuz kanıtın kaldırılması, yasaklanan hakem.** [`admin.md`](admin.md) (Prompt 10). İkinci retten sonra admin'e başvuru yoktur.
- **Dondurulmuş düello.** Prompt 10b.
- **Konum ve EXIF bilgisi (FR-CI-09, P2).** Yeniden kodlanan fotoğrafta üst veri kalmaz.
- **Küçük resim üretimi** (D14).
- **Onay animasyonu** (docs/05 §6). Seri alevi ile birlikte Prompt 07.

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Oyuncu | Bugünkü kanıtımı yüklemek istiyorum. | 1–3 fotoğraf ve not gönderilir; ilerleme yüzdesi görünür; sonunda "hakem incelemesi bekleniyor" yazar. |
| US-02 | Oyuncu | Yanlış yüklediğim kanıtı düzeltmek istiyorum. | Pencere açık ve karar yokken düzenler veya silerim. |
| US-03 | Oyuncu | Bugün nerede ne yüklemem gerektiğini görmek istiyorum. | Ana Sayfa'da her aktif düello için durum ve kalan süre görünür. |
| US-04 | Hakem | Bekleyen kanıtları görmek istiyorum. | Kuyrukta süresi en yakın olan üsttedir; kendi kanıtım listede yoktur. |
| US-05 | Hakem | Kanıtı onaylamak, reddetmek veya ek kanıt istemek istiyorum. | Karar anında oyuncuda görünür; ret gerekçesiz verilemez. |
| US-06 | Oyuncu | İstenen ek kanıtı yüklemek istiyorum. | 12 saat içinde 1–3 fotoğraf eklerim, kanıt yeniden incelemeye döner. |
| US-07 | Oyuncu | Haksız bulduğum redde itiraz etmek istiyorum. | 24 saat içinde bir kez, gerekçeyle. |
| US-08 | Üye | Düelloda kimin ne yüklediğini görmek istiyorum. | Akış günlere göre gruplanır; ayrıntıda karar geçmişi vardır. |
| US-09 | Sahip | Hakem hesabını silerse düelloya yeni hakem bulmak istiyorum. | Bir arkadaşımı çağırırım; kabul edince bekleyen kanıtları görür. |

## 4. İş Kuralları

**Gönderme**

- **BR-01 Kim, ne zaman?** Düello `active`, kişi `active` oyuncu, bugün düellonun günlerinden biri ve pencere açık olmalıdır. Gün ve saat, düellonun saat diliminde **sunucu saatiyle** hesaplanır.
- **BR-02 Pencere:** Duvar saatindeki dakika `startMinute ≤ şimdi ≤ endMinute` ise açıktır. Son dakika dahildir: 23:59 bitişi 23:59:59'a kadar açıktır. Ölçü, isteğin sunucuya vardığı andır; yükleme pencere kapanınca biterse kanıt kabul edilmez.
- **BR-03 Günde bir:** Doküman ID'si `{challengeId}_{userId}_{dayKey}`'dir. Silinen kanıtın yerine, pencere açıksa yenisi gönderilebilir.
- **BR-04 İçerik:** 1–3 farklı fotoğraf; not en fazla 500 karakter, düello isterse zorunlu. "Yalnızca kamera" seçiliyse galeri sunulmaz ve sunucu `source: camera` ister. Kaynağı istemci bildirir, kesin kanıt değildir.
- **BR-05 Haftalık düello (D9):** Haftalar ilk günden sayılır (modules/challenges BR-03). O haftanın `rejected` dışındaki kanıtları hedefe ulaştıysa yenisi alınmaz. Reddedilen kanıt yer açar. İtirazı sonradan kabul edilirse hafta hedefi bir aşabilir; Prompt 07 hedeften fazlasını saymaz.
- **BR-06 Fotoğraf:** En uzun kenar en çok 1920 piksel, JPEG, yaklaşık %80 kalite, 5 MB'tan küçük (FR-CI-04). Fotoğraf yeniden kodlanır, konum dahil üst veri kalmaz. `capturedAt` yalnızca kamerayla çekilende, cihaz saatiyle yazılır. Galeriden seçilen fotoğraf hakeme "Galeriden" etiketiyle gösterilir.
- **BR-07 Düzenleme ve silme (D7):** Yalnızca kişinin kendi kanıtı, durum `pending_review`, hiç karar verilmemiş ve pencere hâlâ açıkken. Düzenleme inceleme süresini uzatmaz.
- **BR-08 Çevrimdışı (D6):** Gönderim sıraya alınmaz, ağ hatası verir. Not ve fotoğraflar ekran açık kaldıkça durur; uygulama kapanırsa saklanmaz.

**İnceleme**

- **BR-09 Hakem:** `challenges.moderatorId` olan, hakemliği kabul etmiş (`moderatorAccepted`) ve hesabı aktif kişi. Kendi kanıtına karar veremez (FR-RV-07); oyuncu-hakemin kanıtları BR-13 ile sonuçlanır.
- **BR-10 Karar:** `pending_review` durumunda onay, ret (gerekçe 10–500 karakter) veya ek kanıt isteme (açıklama isteğe bağlı, en fazla 500). `appealed` durumunda itirazı kabul veya ret (gerekçe zorunlu). Verilen karar geri alınamaz.
- **BR-11 Görülen içerik:** Her içerik değişikliği `revision` alanına yeni, rastgele bir değer yazar. Hakem kararı gördüğü `revision` ile gönderir; kanıt bu arada değiştiyse veya silinip yeniden yüklendiyse karar reddedilir ve ekran yenilenir.
- **BR-12 Ek kanıt (D2, D8):** Bir kanıt için bir kez istenir. Oyuncu 12 saat içinde 1–3 fotoğraf ekler; önceki fotoğraflar değişmez, toplam en fazla 6 olur. Saat penceresi burada aranmaz. Eklenince kanıt `pending_review`'a döner ve inceleme süresi yeniden başlar.
- **BR-13 Süreler:** Her adımın son anı `statusDeadline` alanındadır. Süre geçince ilgili kişi işlem yapamaz; `dailyChallengeTick` en geç 15 dakika içinde sonuçlandırır:

| Durum | Süre | Dolunca | Kayıt |
|---|---|---|---|
| `pending_review` | Gönderimden veya ek kanıttan sonra 48 saat (D1) | `auto_approved` | `auto_approve` |
| `needs_more_proof` | İstekten sonra 12 saat (FR-CI-07) | `rejected`; oyuncu itiraz edebilir (D2) | `auto_reject` |
| `appealed` | İtirazdan sonra 48 saat (D3) | `auto_approved` | `auto_approve` |
| `rejected`, itiraz edilebilir | Retten sonra 24 saat (FR-RV-05) | Ret kesinleşir: `statusDeadline` `null` olur, durum değişmez (leaderboard-penalties BR-07) | — |

- **BR-14 İtiraz:** Yalnızca `rejected` kanıta, bir kez, 10–500 karakter gerekçeyle. İkinci ret kesindir (D5).
- **BR-15 Kayıt:** Her karar, itiraz ve otomatik sonuç `checkInReviews`'a eklenir, değiştirilmez (FR-RV-08). Kanıtın durumu ve kaydı aynı transaction'da yazılır. Kanıtın silinmesi yalnızca karar yokken mümkün olduğu için kayıt sahipsiz kalmaz. Hesap silme (BR-18) ve yönetimin kaldırması (BR-20) istisnadır.
- **BR-16 Düellodan ayrılan oyuncu:** Açık kanıtları incelenmeye devam eder veya süreyle sonuçlanır. Ayrılan kişi düzenleyemez, ek kanıt yükleyemez, itiraz edemez.

**Hakem ve hesap**

- **BR-17 Hakemin hesabı silinirse veya yasaklanırsa (D4, admin BR-19):**
  - Düello `active` veya `frozen` ise `moderatorAccepted` `false` olur; kanıtlar 48 saat kuralıyla sonuçlanmaya devam eder.
  - Sahip `replaceModerator` ile bir arkadaşını çağırır. Yalnızca `moderatorAccepted == false` iken; yoksa yeni kabul etmiş bir hakem fark edilmeden değişebilir. Sahibin kaydı `active` olmalıdır: düellodan ayrılan sahip düelloyu listelerinde görmez, atama da yapamaz. Aday, düelloda katılımcı kaydı **hiç olmayan** biri olmalıdır: oyuncu hakemliğe geçerse kendi kanıtları ortada kalır, ayrılan da geri dönemez (modules/challenges BR-16).
  - Yeni hakem oynamaz: `allowModeratorAsPlayer` `false` olur, kabul edince kaydı `role: moderator` olur. Şart sürümü ve var olan katılımcı kayıtları değişmez.
  - Çağırmak ve kabul etmek, düello `active` ve son günü geçmemişken mümkündür. Bekleyen davet her zaman reddedilebilir; yoksa rozeti kalıcı olur. Reddedilirse veya yanıt gelmezse sahip başka birini çağırabilir; önceki davet `expired` olur. Davet sınırları aynıdır (modules/challenges BR-11).
  - Kabul edene kadar çağrılan kişinin hakem yetkisi yoktur. `isModerator` kuralı bugün yalnızca `moderatorId`'ye bakar; ceza affetme ve yorum gizleme için `moderatorAccepted` da istenmelidir.
  - Sahip ayrılmış veya hesabını silmişse yeni hakem atanamaz, 48 saat kuralı işler.
- **BR-18 Hesap silme (D11):**

| Kayıt | Sonuç |
|---|---|
| Fotoğraf dosyaları (sahipsizler dahil) ve `proofMedia` | Silinir. Yol düelloyla başladığı için her düelloda ayrı ayrı: `proofs/{cid}/{uid}/` |
| Sonuçlanmamış kanıtlar (`pending_review`, `needs_more_proof`, `appealed`) | Kayıtlarıyla birlikte silinir |
| Sonuçlanmış kanıtlar | Kalır; `note`, `appealReason` `null`, `mediaIds` `[]` olur |
| Kişinin itiraz kaydı | Kalır; `reason` `null` olur |

  Ad ve avatar kanıtta tutulmadığı için ayrıca silinecek bir şey yoktur (BR-19).
- **BR-19 Adlar (D13):** Kanıtta ad ve avatar kopyası yoktur. Ekranlar bunları katılımcı kaydından okur; o kayıt zaten güncel tutulur ve hesap silinince anonimleşir (modules/challenges BR-19, BR-20). Kayıtlar ayrılan oyuncular için de durur.
- **BR-20 Yönetimin kaldırdığı kanıt:** Fotoğraflar, not ve itiraz gerekçesi kalıcı silinir. Düello `active` veya `frozen` ise kanıt kesin ret olur: `remove` kararı yazılır, süre `null` olur, itiraz edilemez. Kayıtta `reviewerId` sabit `admin`, `reason` `null`'dır. Biten veya iptal olan düelloda yalnızca içerik silinir (admin BR-13).

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.6–3.8. Aşağıda yalnızca değişenler vardır.

| Koleksiyon | Okuma | Yazma |
|---|---|---|
| `dailyCheckIns/{cid}_{uid}_{dayKey}` | üye, admin; kişi kendi olmayan dokümanını `get` edebilir | Yalnızca Function (D12) |
| `proofMedia/{mediaId}` | üye, admin | Yalnızca Function. Ceza kanıtı: leaderboard-penalties §5 |
| `checkInReviews/{id}` | üye, admin | Yalnızca Function |
| Storage `proofs/…` | üye, admin; yalnızca `get`, klasör listelenemez | Oyuncu bir kez yükler, silemez; silme yalnızca Function'dadır. İstemci silebilseydi, dosya kontrolü ile kayıt arasında dosyayı silip aynı yola sonradan (karardan sonra bile) başka bir fotoğraf koyabilirdi |

**`dailyCheckIns` değişiklikleri:**

| Alan | Değişiklik |
|---|---|
| `status` | `submitted` artık yazılmaz; kanıt doğrudan `pending_review` başlar. `missed` Prompt 07'de |
| `statusDeadline` | `reviewDeadline` yerine: bulunulan adımın son anı (BR-13). Sonuç kesinse `null` |
| `revision` | string, rastgele. İçerik her değiştiğinde yenilenir (BR-11) |
| `extraProofUsed` | bool. Ek kanıt bir kez istendi mi (BR-12) |
| `lastReviewId` | Son hakem veya sistem kararı. İtiraz kaydı bunu değiştirmez |
| `userSnapshot` | Kaldırılır (BR-19) |

**`checkInReviews` değişiklikleri:** `decision` listesine `auto_reject` ve `remove` (BR-20) eklenir. `appeal` kaydında `reviewerId` oyuncunun kendisidir, otomatik kararlarda `system`. `processed` kaldırılır: durum aynı transaction'da değişir. İlk kararın ID'si kanıtın ID'si, sonrakiler otomatiktir. Otomatik kararlarda `reason` `null`'dır, metni uygulama yazar.

**`proofMedia`:** `mediaId`'yi istemci üretir (rastgele, `^[A-Za-z0-9_-]{16,64}$`), kaydı Function yalnızca `create` ile yazar. Var olan ID kabul edilmez; başkasının kaydı böylece ezilemez. Silinen veya çıkarılan fotoğrafın dosyası silinir, kaydı `removedAt` ile kalır: ID ve yolu yeniden kullanılamaz. Ekranlar yalnızca `mediaIds` içindeki kayıtları gösterir. `thumbnailPath` yazılmaz (D14). `width`, `height`, `source`, `capturedAt` istemciden gelir; `sizeBytes` dosyadan okunur.

**Sorgular:**

| Sorgu | Bileşik indeks (`dailyCheckIns`) |
|---|---|
| Kendi kanıtlarım: `challengeId ==`, `userId ==`, `orderBy dayKey`. Takvim hepsini, Ana Sayfa son 14 günü okur | `challengeId ASC, userId ASC, dayKey ASC` |
| Haftadaki kanıtlar (Function, BR-05): aynı alanlar, `dayKey` aralığı | aynı |
| Akış: `challengeId ==`, `orderBy dayKey desc`, 20'şer | `challengeId ASC, dayKey DESC` |
| Kuyruk: `challengeId ==`, `status in [pending_review, appealed]`, `orderBy statusDeadline` | `challengeId ASC, status ASC, statusDeadline ASC` |
| Süresi dolanlar (tick): `status in [pending_review, needs_more_proof, appealed]`, `statusDeadline <= now` | `status ASC, statusDeadline ASC` |
| Fotoğraf bilgisi (`proofMedia`; S13 ve S15'te "Galeriden" etiketi): `challengeId ==`, `checkInId ==` | gerekmez |
| Karar geçmişi (`checkInReviews`): `challengeId ==`, `checkInId ==` | gerekmez; sıralama istemcide |
| Hesap silme (Function): `userId ==` | gerekmez |

- İstemcinin her sorgusunda `challengeId ==` bulunur (docs/06 §3.1). Bu yüzden Ana Sayfa, aktif düello başına bir akış açar; hakem olunan düelloda bir de kuyruk akışı.
- Hakemin kendi kanıtı sorgudan çıkarılamaz, listede ve sayıda istemci eler.
- İnceleme, ek kanıt ve itiraz süreleri üst üste binince bir haftayı bulabildiği için Ana Sayfa 14 gün geriye bakar.
- Fotoğrafın yolu `challengeId`, `userId`, kanıt ID'si ve `mediaId`'den bulunur; akış `proofMedia` okumaz.

## 6. Akış / Durum Diyagramı

### 6.1 Durumlar

```
                  ┌──── ek kanıt yüklendi ────┐
                  ▼                           │
 gönder ──► pending_review ──ek kanıt iste──► needs_more_proof
              │   │    │                      │
        onay  │   │    └─ ret ─► rejected ◄───┘ 12 saat doldu
              │   │                 │
              ▼   │ 48 saat         └─ itiraz (24 saat içinde, bir kez)
         approved │                                │
              ▲   ▼                                ▼
              │  auto_approved ◄──── 48 saat ─── appealed
              └──────────── itiraz kabul ──────────┤
                                                   └─ itiraz ret ─► rejected (kesin)
```

### 6.2 İzin verilen eylemler

Bu tablo hem arayüzün hem Function'ların tek kaynağıdır. Bildirme dışındaki her satır, düellonun `active` olmasını da ister. "Süre" `statusDeadline`'dır.

| Eylem | Kim | Durum | Ek koşul |
|---|---|---|---|
| Kanıt gönder | Aktif oyuncu | Bugünün kanıtı yok | BR-01, BR-05 |
| Düzenle, sil | Kanıtın sahibi, aktif oyuncu | `pending_review` | Hiç karar yok (`lastReviewId` boş), bugünün kanıtı, pencere açık |
| Onayla, reddet | Hakem, kendi kanıtı değil | `pending_review` | Süre dolmamış, `revision` aynı |
| Ek kanıt iste | Hakem, kendi kanıtı değil | `pending_review` | Yukarıdakiler ve `extraProofUsed == false` |
| Ek kanıt yükle | Kanıtın sahibi, aktif oyuncu | `needs_more_proof` | Süre dolmamış |
| İtiraz et | Kanıtın sahibi, aktif oyuncu | `rejected` | `statusDeadline` dolu ve geçmemiş, `appealUsed == false`. `null` süre, reddin kesinleştiğini gösterir (leaderboard-penalties BR-07) |
| İtirazı karara bağla | Hakem, kendi kanıtı değil | `appealed` | Süre dolmamış, `revision` aynı |
| Bildir | Üye, kendi kanıtı değil | `missed` dışında hepsi | Düello durumu aranmaz |
| Yeni hakem çağır | Sahip, `active` kaydı var | — | `moderatorAccepted == false`, son gün geçmemiş (BR-17); değilse `not-allowed` |

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3–3.5, §4. Matriste kimin ne yapabildiği yalnızca düzenleme süresinde değişir (D7); gerisinde yazma yolu değişir (D12).

| İşlem | Üye değil | Player | Moderator | Owner | Admin | Yol |
|---|:-:|:-:|:-:|:-:|:-:|---|
| Kanıtı ve kararları görme | ❌ | ✅ | ✅ | üyeyse | ✅ | Rules |
| Gönderme, düzenleme, silme, ek kanıt, itiraz | ❌ | kendi | oynuyorsa kendi | oynuyorsa kendi | ❌ | callable |
| Karar verme | ❌ | ❌ | başkasınınki | hakemse | ❌ | `reviewCheckIn` |
| Kanıt bildirme | ❌ | ✅ | ✅ | üyeyse | ✅ | Rules (`reports`, mevcut) |
| Yeni hakem çağırma | ❌ | ❌ | ❌ | BR-17 | ❌ | `replaceModerator` |

## 8. Katman Tasarımı

### 8.1 Domain
- **`features/checkins/domain`:** `CheckIn`, `CheckInStatus`, `CheckInReview`, `ProofPhoto` (seçilen, yüklenen veya kayıtlı fotoğraf), `ProofSource`.
- **Saf fonksiyonlar:** `checkInActions(checkIn, challenge, {me, now})` (§6.2), `windowState(settings, now)` (açılmadı / açık / kapandı ve sıradaki an), `weekProgress(settings, checkIns, day)` (BR-05), `calendarDays(challenge, checkIns, now)`, `todayCard(...)` (§9.1).
- **Repository:** `CheckInRepository` (akışlar, callable'lar), `ProofPhotoRepository` (yükleme, okuma). `features/reviews/domain`: `ReviewRepository` (kuyruk, geçmiş, karar).
- Gün hesabı `features/challenges`'taki `CalendarDay` ve `ChallengeSchedule` ile yapılır, yenisi yazılmaz.

### 8.2 Data
- **Data source:** `CheckInFirestoreDataSource`, `CheckInFunctionsDataSource`, `ProofStorageDataSource`. DTO'lar `freezed` ile.
- **Fotoğraf hazırlama:** `ProofPhotoProcessor` hedef boyutu fotoğrafın gerçek boyutundan hesaplar. Sıkıştırma paketinin `minWidth`/`minHeight` değerleri **kısa** kenarı sınırlar: 4000×3000 fotoğraf 1920/1920 ile 2560×1920 olur.
- **Fotoğraf gösterme (D15):** `getData` ile okunur ve bellekte sınırlı sayıda tutulur. `getDownloadURL` kullanılmaz: o adresi bilen herkes, üyelikten çıksa da fotoğrafı açabilir.
- **Hata:** Function mesajları `CheckInErrorCode`'a çevrilir ve `Failure.checkIn(code)` olarak taşınır. Prompt 05'in ortak callable çeviricisi genişletilir.

### 8.3 Presentation

| Ekran | Rota | İçerik |
|---|---|---|
| Ana Sayfa (S07) | `/home` | Bugün kartları (§9.1), "Yanıtını bekleyenler" (ek kanıt, itiraz edilebilir ret), hakem olunan düellolarda bekleyen inceleme sayısı |
| Düello (S10) | `/challenges/:id` | `active`, `frozen` ve `completed` düelloda **Özet** (takvim, bugün kartı, kanıt saatleri + hakem + ceza bileti, mevcut özet) ve **Akış**; üçüncü sekme Liderlik'tir (leaderboard-penalties §8.3) |
| Kanıt yükle (S12) | `/challenges/:id/check-in`, `/check-ins/:id/edit` | Bilet biçimli form: gövdede kalan süre, kamera / galeri, önizleme ve not; koçanda ilerleme, iptal ve gönder. Sunucu kabul edince koçan yırtılır, ekran kapanır. İlk rota yalnızca bugünün yeni kanıtı içindir. Düzenleme ve ek kanıt ikinci rotadadır; ek kanıt çoğu zaman önceki bir güne istenir, bu yüzden rota kanıtın ID'sini taşır |
| Kanıt detayı (S13) | `/check-ins/:id` | Fotoğraflar (büyütülebilir), not, durum ve süre, karar geçmişi, §6.2'ye göre eylemler; "Bildir" mevcut bildirme penceresini açar |
| İnceleme kuyruğu (S14) | `/challenges/:id/review` | Süresi en yakın üstte. Dokununca S15 açılır; kaydırarak karar yoktur (D10) |
| Karar (S15) | `/check-ins/:id/review` | Tam ekran kanıt; Onayla / Reddet / Ek kanıt iste ya da itiraz gerekçesi ve İtirazı kabul et / reddet. Not ve itiraz gerekçesi fotoğrafın üstündedir; altta kalırsa hakem görmeden karar verebilir. Karardan sonra sıradaki kanıt açılır |
| Yeni hakem (S10) | — | Uyarı kartı ve arkadaş seçimi (BR-17). Davet mevcut `/invites/:challengeId` ekranında yanıtlanır |

- **Provider'lar:** `myCheckInsProvider(challengeId)`, `todayCardsProvider`, `needsMyAnswerProvider`, `reviewQueueProvider(challengeId)`, `pendingReviewCountProvider`, `checkInProvider(id)`, `reviewHistoryProvider(id)`, `feedProvider(challengeId)` (sayfalı), `proofMediaProvider(checkInId)`, `proofImageProvider(path)`. Hepsi oturumdaki uid'e bağlıdır.
- **Gün değişimi:** "Bugün" düellonun saat dilimindedir ve uygulama açıkken değişir. Açık ekranlar dakikada bir ve uygulama öne gelince yeniden hesaplanır (`minuteClockProvider`); kalan süreler, pencere ve gün böylece aynı saatten okunur.
- **Saatler:** Düello saat diliminde, farklıysa yanında yerel karşılığıyla (docs/05 §6).
- **Erişilebilirlik:** Fotoğraf açıklaması "X kullanıcısının 12 Aralık kanıtı, 1 / 3". Durum yalnızca renkle anlatılmaz.

### 8.4 Cloud Functions

| Function | Girdi | Görev |
|---|---|---|
| `submitCheckIn` | `challengeId`, `dayKey`, `note`, `photos` | BR-01–06 |
| `updateCheckIn` | `checkInId`, `revision`, `note`, `photos` (kalan ve yeni) | BR-07. Kalan fotoğraflar kanıtın `mediaIds` listesinde olmalıdır; çıkarılanların dosyası silinir |
| `deleteCheckIn` | `checkInId`, `revision` | BR-07. Kanıtı ve dosyaları siler |
| `addExtraProof` | `checkInId`, `photos` | BR-12 |
| `appealCheckIn` | `checkInId`, `reason` | BR-14 |
| `reviewCheckIn` | `checkInId`, `revision`, `decision` (`approve`, `reject`, `request_more_proof`, `appeal_approve`, `appeal_reject`), `reason` | BR-09–12. Karar o anki duruma uymuyorsa `check-in-closed`; itiraz beklerken gelen `reject`, `appeal_reject` sayılmaz |
| `replaceModerator` | `challengeId`, `moderatorId` | BR-17 |
| `leaveChallenge` *(genişler)* | — | Başlamamış düellodan ayrılınca katılımcı kaydı silinir; kişinin oraya yüklenmiş dosyaları da silinir, çünkü hesap silme o düelloyu artık bulamaz (BR-18) |
| `respondToInvite`, `previewChallenge` *(genişler)* | — | Aktif düellodaki hakem davetini de kabul eder (BR-17) |
| `dailyChallengeTick` *(genişler)* | 15 dakikada bir | BR-13. Başlatma adımından bağımsızdır; birinin hatası diğerini durdurmaz |
| `onUserDelete` *(genişler)* | trigger | BR-17 (`moderatorAccepted: false`), BR-18 |

- `photos` öğesi: `{ mediaId, width, height, source, capturedAt? }`. Yolu Function kurar, istemciden almaz.
- **Dosya denetimi:** Function, transaction'dan önce her yeni dosyanın var, `image/jpeg` ve 5 MB'tan küçük olduğunu Storage'dan okur.
- **Transaction içinde** çağıranın hesabı, düello, katılımcı kaydı ve kanıt yeniden okunur. Bütün katılımcıları okuyan `loadChallenge` burada kullanılmaz; aynı düellodaki gönderimler birbirini beklememelidir.
- **Tek karar adımı:** Hakem kararı da otomatik sonuç da aynı `applyDecision` fonksiyonundan geçer. Prompt 07 puan ve seriyi buraya ekler. Bu yüzden docs/03'teki `onCheckInCreate` ve `onReviewCreate` trigger'ları yazılmaz.
- **Saf mantık** `functions/src/domain/checkIn.ts`'tedir: §6.2, süreler, BR-05. `calendar.ts`'e gün içi dakikayı veren bir yardımcı eklenir.
- Bölge, App Check ve hesap denetimi diğer callable'lar gibidir (modules/challenges §8.4). Bütün anlar Function'a verilen `now` değerinden hesaplanır.

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Ana Sayfa kartları | Skeleton kart | Kartın içinde mesaj + Tekrar dene; diğer kartlar etkilenmez | Aktif düello yoksa bölüm gösterilmez |
| Akış | Skeleton; sonda sayfa göstergesi | `AppErrorView`; sayfa hatası satır içi | "Henüz kanıt yok" + pencere açıksa "Kanıt yükle" |
| Takvim | Skeleton | Satır içi mesaj + Tekrar dene | — (günler her zaman vardır) |
| Kanıt yükle | Fotoğraf hazırlanırken yer tutucu; gönderirken yüzde ve İptal | Fotoğrafın üstünde veya alan altında; girilenler korunur | "İlk fotoğrafını ekle" |
| Kanıt detayı | Skeleton | `AppErrorView`; silinmiş veya erişim yoksa "Bu kanıt artık yok" | — |
| Kuyruk | Skeleton satırlar | `AppErrorView` | "Bekleyen kanıt yok 🎉" + düelloya dön |
| Karar | Skeleton | `AppErrorView`; fotoğraf açılmazsa yerinde Tekrar dene | Sırada kanıt kalmadıysa kuyruğun boş durumu |

Onay isteyen eylemler: kanıtı silme, ret, itirazı reddetme, gönderilmemiş değişiklik varken çıkma.

### 9.1 Bugün kartı

Kart yalnızca aktif oyuncuya, düello `active` iken ve düellonun günlerinde gösterilir. Son günden sonra, dondurulmuş düelloda, ayrılmış oyuncuda ve oynamayan hakemde kart yoktur; açık kalan ek kanıt ve itirazlar "Yanıtını bekleyenler"dedir. Bugünün kanıtı varsa kart onun durumunu gösterir; yoksa önce haftalık hedefe, sonra pencereye bakılır.

**Ana sayfada büyük bilet ve yığın (Prompt 11, D4).** Birden çok düellonun kartı varsa yalnızca biri büyük bilettir:

1. Kanıt bekleyenler (pencere açık ve kanıt yok, ya da ek kanıt istendi): süresi en az kalan; eşitse erken başlayan.
2. Kanıt bekleyen yoksa erken başlayan. İnceleme, onay ve ret bu sırayı değiştirmez, böylece karar geldiğinde büyük bilet yerinde kalır.

Diğerleri altındaki yığındadır: durumları orada da yazar, dokununca düello açılır. Kart gösterilecek düello yoksa büyük bilet ve gün şeridi de yoktur.

| Durum | Kart |
|---|---|
| Pencere açılmadı | "07:00'de açılıyor" |
| Pencere açık, kanıt yok | "Kanıt yükle" + kalan süre |
| Haftalık hedef doldu | "Bu haftanın hedefi tamam" |
| `pending_review` | "Hakem incelemesi bekleniyor" |
| `needs_more_proof` | "Ek kanıt istendi" + kalan süre |
| `approved`, `auto_approved` | "Onaylandı" |
| `rejected` | "Reddedildi" + itiraz edilebiliyorsa kalan süre |
| `appealed` | "İtirazın inceleniyor" |
| Pencere kapandı, kanıt yok | "Bugünün süresi doldu" |

### 9.2 Takvim

Her gün: gelecek, bugün, incelemede (ek kanıt ve itiraz dahil), onaylı, reddedildi veya **kanıt yok**. "Kaçırıldı" yalnızca `missed` kaydı olan gündür (leaderboard-penalties BR-09); kaydı olmayan geçmiş boş gün nötr gösterilir.

Günler yedişerli sıralarda kupon gibi durur, düellonun ilk günüyle başlar. Beş haftadan uzun düelloda önce bugünün çevresindeki dört hafta görünür; "Bütün günler" hepsini açar (Prompt 11).

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `checkin_submitted` | Kanıt gönderildi | `photo_count`, `has_note`, `source: camera\|gallery\|mixed` |
| `checkin_edited`, `checkin_deleted` | Düzenlendi, silindi | — |
| `extra_proof_submitted` | Ek kanıt yüklendi | `photo_count` |
| `checkin_appealed` | İtiraz edildi | — |
| `checkin_reviewed` | Hakem karar verdi | `decision` |
| `moderator_replaced` | Yeni hakem çağrıldı | — |
| `checkin_reported` | Kanıt bildirildi | — |

Parametrelerde kimlik, not, gerekçe veya dosya yolu gönderilmez. Bildirim gönderimi Prompt 09'dadır.

## 11. Hata Senaryoları ve Uç Durumlar

| Function hatası | Kullanıcıya |
|---|---|
| `window-closed` | "Kanıt saatleri 05:00–23:59"; açılmadıysa ne zaman açılacağı |
| `day-changed` (istemcinin günü sunucununki değil) | "Gün değişti"; ekran yeni günle yenilenir |
| `challenge-not-active` | "Bu düello şu an kanıt kabul etmiyor" |
| `already-submitted` | Mesaj yok, var olan kanıt açılır |
| `week-complete` | "Bu haftanın hedefini tamamladın" |
| `photo-missing` (dosya yok veya geçersiz) | "Fotoğraf yüklenemedi, yeniden dene"; o fotoğraf yeniden yüklenir |
| `camera-required`, `note-required`, `invalid-content` | İlgili alanın altında |
| `check-in-not-found` | "Bu kanıt artık yok" |
| `check-in-changed` (`revision` farklı) | Hakeme: "Oyuncu kanıtı değiştirdi, yeniden bak" |
| `check-in-closed` (durum bu eyleme uygun değil) | "Bu kanıt sonuçlandı veya artık değiştirilemez"; ekran yenilenir |
| `deadline-passed` | "Süre doldu" |
| `not-allowed` | "Bunun için yetkin yok" |

`replaceModerator` düello hatalarını kullanır: `not-allowed`, `challenge-not-open`, `not-friends`, `invite-declined`, `invite-limit`, `moderator-unavailable`.

- **Yanıt kayboldu.** Yinelenen istek zarar vermez; durum, `revision`, süre ve pencere denetimlerinden önce tanınır:
  - Gönderim, düzenleme: kanıtın notu ve `mediaIds` listesi zaten istekteki gibiyse hatasız döner.
  - Ek kanıt: istekteki ID'ler `mediaIds` listesinin son öğeleriyse hatasız döner.
  - Karar: `lastReviewId` kaydı aynı hakemin aynı `decision`'ıysa hatasız döner. Araya itiraz girmiş olsa da eski ret yeniden işlenmez.
  - İtiraz: `appealUsed` ve gerekçe aynıysa hatasız döner.
  - Silme: kanıt yoksa hatasız döner. Yerine yenisi gönderildiyse `revision` tutmaz, `check-in-changed` döner ve yenisi silinmez.
- **Yükleme yarıda kaldı.** Dosyalar bir kez yazılır, aynı yola ikinci yükleme reddedilir. Yüklendiği bilinen fotoğraf yeniden yüklenmez; sonucu bilinmeyen için yeni `mediaId` üretilir.
- **Fotoğraflar yüklendi, gönderim yapılmadı.** Dosya sahipsiz kalır: hiçbir ekranda görünmez, klasör listelenemediği için rastgele ID'si de öğrenilemez, hesap silinince silinir (§13). Bunu azaltmak için yükleme, fotoğraf seçilince değil "Gönder"e basınca başlar.
- **Kamera açıkken Android uygulamayı kapattı.** Android fotoğrafı bir kez, kimin istediğini söylemeden verir. Bugün `lostAvatarProvider` onu açılışta alıp avatar sayıyor; özel bir kanıt böylece herkese açık profil fotoğrafı olabilir. Bu yüzden kamera veya galeri açılmadan önce amaç (avatar ya da kanıt), kullanıcı ve hedef ekran cihazda saklanır. Tek bir ortak okuyucu fotoğrafı amacına göre verir: kanıtsa aynı hedefin S12 ekranı açılınca eklenir. Amaç bilinmiyorsa veya kullanıcı değiştiyse fotoğraf atılır. Not ve diğer fotoğraflar bu durumda kaybolur (BR-08).
- **Hakem bakarken oyuncu kanıtı sildi.** `check-in-not-found`; kuyruktan sıradakine geçilir.
- **Hakem ile zamanlayıcı aynı anda.** İkisi de transaction içinde durumu ve süreyi yeniden okur, biri kazanır. Oyuncunun ek kanıtı ile zamanlayıcı da böyledir.
- **Zamanlayıcı gecikti.** Süresi geçmiş kanıta hakem karar veremez; sonuç bir sonraki turda gelir. Ekran "Sonuçlanıyor" yazar.
- **Düello donduruldu.** Bütün eylemler kapanır, zamanlayıcı dokunmaz. Sürelerin uzatılması Prompt 10b'dedir.
- **Son günün kanıtı.** İnceleme düello bittikten sonra da sürer. Bu modülde düello `active` kaldığı için sorun yoktur; Prompt 07 düelloyu, açık kanıt varken bitirmemelidir.
- **Yaz saati geçişi.** Pencere duvar saatiyle ölçülür; o gün daha kısa veya uzun sürebilir.
- **Cihaz saati yanlış.** Arayüz yanlış kalan süre gösterebilir; karar her zaman sunucunundur.
- **Aynı fotoğraf iki istekte.** `proofMedia` kaydı `create` ile yazıldığı ve silinince de durduğu için bir ID yalnızca bir kez kullanılır. İkinci istek `photo-missing` alır, uygulama yeni ID ile yeniden yükler.
- **Üyelik biterken ekran açık.** Akış `permission-denied` verir; "Bu kanıt artık yok" gösterilir, uygulama çökmez.

## 12. Test Planı

- [x] **Birim (Dart):** `checkInActions` (§6.2'nin her satırı ve her durum), `windowState` (sınır dakikalar, yaz saati), `weekProgress`, `calendarDays`, §9.1'in her satırı, hedef boyut hesabı (yatay, dikey, panorama, küçük).
- [x] **Birim (TS):** `checkIn.ts` aynı durumlarla, süreler, gün içi dakika.
- [x] **Data:** DTO'lar, sorgular, hata kodları, yeniden denemede `mediaId` davranışı.
- [x] **Widget:** §9'daki her ekran için loading, error, empty ve data; onay diyalogları; ilerleme ve iptal; gün değişince kartın yenilenmesi; %200 yazı boyutu.
- [x] **Security Rules:** kapanan yazma yolları (oyuncu, hakem, admin); bütün istemci sorguları için izin ve ret; ceza kanıtı kuralının değişmediği.
- [x] **Functions (emulator):** her callable için başarı ve bütün ret nedenleri; yinelenen istekler; hakem ile zamanlayıcının çakışması; içerik değişirken karar; BR-13, BR-17 ve BR-18'in her satırı.
- [x] **Fotoğraf güvenliği:** başkasının veya silinmiş bir `mediaId` ile gönderim; dosya silme ve klasör listeleme reddi; kamera kapanınca fotoğrafın amacına göre verilmesi (kanıt asla avatara gitmez, kullanıcı değiştiyse atılır).
- [x] **Bildirme:** başkasının kanıtını bildirme (kural ve widget); kendi kanıtında seçenek yok.
- [x] **Uçtan uca:** `test:e2e` içinde gönder → ek kanıt iste → ekle → reddet → itiraz → kabul; ardından Prompt 06 §5'teki manuel akış, gerçek telefonda.

## 13. Açık Sorular

- [x] Yasaklanan hakemin yerine sahip yenisini çağırır (BR-17, admin BR-19, 2026-12-29).
- [ ] Gönderilmeden bırakılan fotoğraf dosyaları düzenli temizlenmeli mi? Şimdilik hesap silinene kadar kalır.
- [ ] Akış büyüyünce küçük resim gerekir mi? Gerçek kullanımda indirilen veri ölçülmeli (D14).

## 14. İlgili Prompt'lar

- [`docs/prompts/06-checkins-review/`](../prompts/06-checkins-review/README.md): bu modülün uygulanması
- [`docs/prompts/03-database-rules/sonuc.md`](../prompts/03-database-rules/sonuc.md): mevcut kanıt kuralları ve bu prompt'a bırakılanlar (§7)
- [`docs/prompts/05-challenges/`](../prompts/05-challenges/README.md): düello, davet ve zamanlayıcı
