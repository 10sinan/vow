# Modül: Yorumlar, Tepkiler ve Rozetler

| Alan | Değer |
|---|---|
| Durum | ✅ Uygulandı (Prompt 08) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-28 |
| İlgili gereksinimler | FR-CM-01 … FR-CM-03, FR-BD-02, FR-BD-03, FR-SOC-04 (yorum bildirme) |
| İlgili koleksiyonlar | `comments`, `dailyCheckIns` (`commentCount`, `reactions`), `badges`, `userBadges`, `reports` |
| İlgili ekranlar | S10 (Akış), S13, S19, S20 |
| İlgili prompt'lar | [08](../prompts/08-badges-comments/README.md) |

> D1–D14 kararlarının gerekçeleri: [Prompt 08 §2.3](../prompts/08-badges-comments/baglam.md).

---

## 1. Amaç

Düello üyelerinin kanıtların altında nasıl konuştuğunu ve tepki verdiğini, rozetlerin ne zaman kazanıldığını ve profilde nasıl göründüğünü tanımlar.

## 2. Kapsam

### 2.1 Dahil
- Kanıta yorum yazma, kendi yorumunu silme, hakemin yorumu gizlemesi, yorumu bildirme.
- Kanıta emoji tepkisi.
- Altı başlangıç rozeti, otomatik dağıtımları ve profildeki vitrin.
- Kanıt veya hesap silinince yorum, tepki ve rozetlerin temizlenmesi.

### 2.2 Hariç
- **Yorum ve rozet bildirimleri (FR-NT-08, FR-NT-09).** Prompt 09.
- **Rozet yönetimi (FR-BD-01), rapor kuyruğu, gizlenen yorumu geri açma.** [`admin.md`](admin.md) (Prompt 10). Rozet görseli yüklenmez.
- **Yorumu düzenleme, yanıtlama, etiketleme (@).** Gereksinimlerde yoktur.

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Üye | Arkadaşımın kanıtına yorum yazmak istiyorum. | Yorum kanıt detayında en üstte belirir, diğer üyelerde kendiliğinden görünür. |
| US-02 | Üye | Yazdığım yorumu silmek istiyorum. | Onaydan sonra herkeste kaybolur. |
| US-03 | Hakem | Uygunsuz yorumu gizlemek istiyorum. | Onaydan sonra bütün üyelerde kaybolur. |
| US-04 | Üye | Uygunsuz yorumu bildirmek istiyorum. | Gerekçeyle rapor oluşur; yazan haberdar edilmez. |
| US-05 | Üye | Kanıta hızlıca tepki vermek istiyorum. | Emojiye dokununca sayı artar; aynısına yeniden dokununca tepkim kalkar. |
| US-06 | Kullanıcı | Başarılarımın rozetle görünmesini istiyorum. | Koşul sağlanınca rozet profilimde belirir. |
| US-07 | Kullanıcı | Hangi rozetleri nasıl kazanacağımı bilmek istiyorum. | Kendi profilimde alınmamış rozetler soluk ve koşuluyla görünür. |

## 4. İş Kuralları

**Yorumlar**

- **BR-01 Yazma (FR-CM-01):** Düellonun aktif üyeleri (oyuncu, kabul etmiş hakem) ve admin yazar. Metin 1–300 karakterdir; yalnızca boşluk olamaz. Kişi kendi kanıtına da yazabilir. Yorum düzenlenemez.
- **BR-02 Hangi düelloda (D5):** Düello `active` veya `completed` iken yazılır. Kaçırılan günün (`missed`) altına da yazılır. `frozen` ve `cancelled` düelloda yorumlar yalnızca okunur; silme ve gizleme her durumda açıktır.
- **BR-03 Silme (FR-CM-03):** Yazan, yorumunu siler: `visible → deleted`. Geri alınamaz.
- **BR-04 Gizleme (FR-CM-03):** Kabul etmiş hakem veya admin gizler: `visible → hidden`, `hiddenBy` kendisidir. Hakem uygulamadan doğrudan, admin yalnızca yönetim panelinden (`moderate`) gizler. Hakem geri açamaz; admin açabilir ve `hiddenBy` boşalır (admin BR-12). Kendi yorumunda yalnızca "Sil" görünür.
- **BR-05 Görünürlük (D4):** Silinen ve gizlenen yorumu üyeler, yazanı ve gizleyen hakem dahil, hiç okuyamaz; listede iz kalmaz. Kayıt durur, metni yalnızca admin okur. Böylece bildirilen yorum, yazanı silse de incelenebilir.
- **BR-06 Engel (D7):** Aralarında engel bulunan iki kişi ortak düelloda birbirinin yorumunu görür; kanıtlarını da görüyorlar. İstenmeyen yorum bildirilir.
- **BR-07 Kanıt silinirse (D11):** Kanıtın ID'si gün ve kişiden oluşur; aynı gün yeniden yüklenen kanıt aynı ID'yi alır. Bu yüzden kanıtı silen işlem, aynı transaction'da görünür yorumlarını `deleted` yapar. Kanıtın düzenlenmesi yorumlara ve tepkilere dokunmaz.
- **BR-08 Sayı:** `commentCount`, görünür yorumların sayısıdır. Her değişiklikte baştan sayılır, artırılmaz.
- **BR-09 Adlar:** Ad ve avatar katılımcı kaydından okunur (checkins-review BR-19). Kaydı olmayan yazarda (düello üyesi olmayan admin) `authorSnapshot` kullanılır.

**Tepkiler**

- **BR-10 Tepki (FR-CM-02, D1):** Beş tepki vardır: 🔥 `fire`, 👏 `clap`, 💪 `strong`, 😂 `laugh`, 😮 `wow`. Kişi bir kanıta tek tepki verir; başkasını seçerse değişir, aynısını seçerse kalkar.
- **BR-11 Kim, nerede (D5, D6):** Düellonun aktif üyeleri, BR-02'deki durumlarda. Kimse kendi kanıtına tepki veremez. Üye olmayan admin de veremez.
- **BR-12 Karardan bağımsız:** Yorum ve tepki kanıtın durumunu, süresini, puanını ve `revision` değerini değiştirmez. Değiştirselerdi hakemin gördüğü içeriğe bağlı kararı `check-in-changed` ile reddedilirdi.

**Rozetler**

- **BR-13 Başlangıç rozetleri (FR-BD-03):**

| Rozet | ID | Koşul (`type`, `threshold`) | Derece | İkon |
|---|---|---|---|---|
| İlk Düello | `first-challenge` | `challenges_completed`, 1 | `bronze` | `flag` |
| 7 Gün Seri | `streak-7` | `streak`, 7 | `bronze` | `local_fire_department` |
| 30 Gün Seri | `streak-30` | `streak`, 30 | `gold` | `whatshot` |
| Kusursuz Düello | `perfect-challenge` | `perfect_challenge`, 1 | `silver` | `verified` |
| Şampiyon | `champion` | `wins`, 1 | `gold` | `emoji_events` |
| Adil Hakem | `fair-moderator` | `moderated`, 10 | `silver` | `gavel` |

- **BR-14 Sayılan şey:** Değer her seferinde kayıtlardan bulunur, ayrı sayaç tutulmaz.

| Tür | Değer |
|---|---|
| `challenges_completed` (D3) | Ayrılmadan bitirilen ve en az bir onaylı kanıtı olan düellolar |
| `perfect_challenge` | Kusursuz düello bonusu alınan düellolar (leaderboard-penalties BR-14) |
| `wins` | Kazanılan düellolar; beraberlikte her kazanan |
| `moderated` | Biten ve bittiği anda hakemi olunan düellolar. Sonradan hakem olan da sayılır; oynayan hakem de sayılır |
| `streak` (D8) | Genel serinin en uzunu (`longest`), gün olarak. Düello serisi haftalık düelloda hafta saydığı için kullanılmaz |

- **BR-15 Tekrar (D2, D13):** `wins` ve `perfect_challenge` türü, **eşiği 1 ise** her düello için ayrı verilir ve vitrinde "×3" gibi sayılır. Diğer bütün rozetler kişiye bir kez verilir.
- **BR-16 Dağıtım (FR-BD-02, D12):** Düello rozetleri düello `completed` olunca, seri rozetleri genel seri değişince verilir. Puanı ve bitişi yazan transaction'ların dışındadır: rozetteki hata sonucu durdurmaz, trigger yeniden dener.
- **BR-17 Kalıcılık:** Kazanılan rozet geri alınmaz: seri bozulsa, rozetin tanımı değişse veya kapatılsa da durur. Rozet silinmez, kapatılır; koşulu sonradan değişmez (admin BR-22, BR-23). Rozet hazır olmadan önceki başarılar için ayrıca dağıtım yapılmaz; sayı baştan bulunduğu için kişi bir sonraki olayda alır.
- **BR-18 Vitrin (D9):** Kendi profilinde bütün etkin rozetler görünür; alınmamış olan soluktur ve "Henüz kazanılmadı" yazar. Başkasının profilinde yalnızca kazandıkları görünür. Rozete dokununca ad, açıklama, derece, son kazanma tarihi ve kaç kez kazanıldığı açılır.
- **BR-19 Hesap silme:** Kişinin yorumları, tepkileri ve `userBadges` kayıtları silinir. Sonuçlanmamış kanıtları da silindiği için (checkins-review BR-18) onların altındaki yorumlara BR-07 uygulanır. Sonuçlanmış kanıtlarının altındaki başkalarına ait yorumlar kalır.

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.6, §3.11–3.13.

| Koleksiyon | Okuma | Yazma |
|---|---|---|
| `comments/{id}` | üye, yalnızca `status == visible`; admin hepsini | Oluşturma, silme, hakemin gizlemesi: Rules. Adminin gizlemesi ve geri açması: `moderate`. Temizlik: Function |
| `dailyCheckIns.reactions`, `commentCount` | üye, admin | Yalnızca Function |
| `badges/{slug}` | aktif kullanıcı | admin (yönetim paneli); silinmez, kapatılır. Başlangıç kayıtları `seed:badges` |
| `userBadges/{id}` | aktif kullanıcı | Yalnızca Function |

- **`dailyCheckIns.reactions` (D10):** Emoji sayacı değil, `{ uid: "fire" }` haritasıdır. Sayılar ve kişinin kendi tepkisi ek okuma olmadan bulunur, çift sayma olamaz, kanıt silinince tepkiler de gider. En çok 21 kayıttır (20 oyuncu ve oynamayan hakem). Alan ilk tepkiyle oluşur.
- **`badges.icon` (D14):** `iconUrl` yerine, kategorilerdeki gibi Material ikon adıdır. Uygulama desteklediği adları listeler; bilmediği adda genel bir rozet ikonu gösterir.
- **`userBadges`:** ID `{uid}_{badgeId}`; BR-15'e göre tekrarlanan rozette `{uid}_{badgeId}_{challengeId}`. `badgeSnapshot`, `{ name, icon, tier }` taşır; tanım silinmişse vitrin bunu gösterir.

**Sorgular:**

| Sorgu | Bileşik indeks |
|---|---|
| Kanıtın yorumları: `challengeId ==`, `checkInId ==`, `status == visible`, `orderBy createdAt desc` | **yeni:** `comments`, `challengeId ASC, checkInId ASC, status ASC, createdAt DESC` |
| Yorum sayımı ve BR-07: `checkInId ==`, `status == visible` | gerekmez |
| Kişinin yorumları (BR-19): `authorId ==` | gerekmez |
| Kişinin tepkileri (BR-19): `reactions.{uid} > ""` | gerekmez (harita alt alanının otomatik indeksi) |
| Bitirdiği ve kusursuz düellolar: `challengeParticipants`, `userId ==`; `rank`, `approvedCount` ve `perfectBonus` kodda elenir | gerekmez |
| Kazandığı düellolar: `challenges`, `winnerIds array-contains` | gerekmez |
| Hakemlikleri: `challenges`, `moderatorId ==`, `status == completed` | gerekmez |
| Vitrin: `userBadges`, `userId ==`; `badges`, `isActive ==` | gerekmez; sıralama istemcide |

- Yorum sorgusunda `status == visible` zorunludur: kural filtre değildir, onsuz sorgu tümüyle reddedilir.
- Emulator eksik bileşik indeksi bildirmez; yorum indeksi ilk gerçek projede denenmelidir.

## 6. Akış / Durum Diyagramı

### 6.1 Yorum

```
 yaz ─► visible ──yazan siler / kanıt silinir──► deleted
          │  ▲
   gizle  │  │  admin geri açar
          ▼  │
         hidden          (gizleyen: hakem veya admin)
```

### 6.2 Rozet

```
 düello active → completed ─► onChallengeStatusChange ─┬─ davetleri kapat
                                                       └─ oyuncular ve hakem ─┐
 streaks/global_{uid} yazıldı ─► onStreakWrite ─────────────── kişi ──────────┤
                                                                              ▼
                              etkin tanımlar ─► değer ≥ eşik ─► userBadges (create)
```

### 6.3 İzin verilen eylemler

Arayüz düğmeleri yalnızca bu tablodan (`commentActions`, `canReact`) öğrenir.

| Eylem | Kim | Düello |
|---|---|---|
| Yorum yaz | Aktif üye | `active`, `completed` |
| Tepki ver, değiştir, kaldır | Aktif üye; kendi kanıtı değil | `active`, `completed` |
| Yorumu sil | Yazanı | hepsi |
| Yorumu gizle | Kabul etmiş hakem; kendi yorumu değil | hepsi |
| Yorumu bildir | Üye; kendi yorumu değil | hepsi |

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3.

| İşlem | Üye değil | Player | Moderator | Admin | Yol |
|---|:-:|:-:|:-:|:-:|---|
| Görünür yorumu okuma | ❌ | ✅ | ✅ | ✅ | Rules |
| Silinen veya gizlenen yorumu okuma | ❌ | ❌ | ❌ | ✅ | Rules |
| Yorum yazma | ❌ | ✅ | ✅ | ✅ | Rules |
| Kendi yorumunu silme | ❌ | ✅ | ✅ | ✅ | Rules |
| Başkasının yorumunu gizleme | ❌ | ❌ | ✅ | ✅ | hakem: Rules, admin: `moderate` |
| Gizlenen yorumu geri açma | ❌ | ❌ | ❌ | ✅ | `moderate` |
| Tepki verme | ❌ | başkasınınkine | başkasınınkine | üyeyse | `reactToCheckIn` |
| Rozetleri görme | ✅ | ✅ | ✅ | ✅ | Rules (aktif kullanıcı) |
| Rozet verme | ❌ | ❌ | ❌ | ❌ | Yalnızca Function |

## 8. Katman Tasarımı

### 8.1 Domain
- **`features/comments/domain`:** `Comment`, `CommentText` (1–300, kırpılmış), `commentActions(...)` (§6.3), `CommentRepository`.
- **`features/checkins/domain`:** `Reaction` enum'u (`wire` adı ve emoji), `CheckIn.reactions` ve `commentCount`, `canReact(...)`.
- **`features/badges/domain`:** `Badge`, `BadgeTier`, `EarnedBadge`, `showcase(badges, earned, isMine)` (BR-15, BR-18), `BadgeRepository`.
- Uygulama rozet koşulunu hesaplamaz.

### 8.2 Data
- `CommentDto`, `CommentFirestoreDataSource`; `BadgeDto`, `UserBadgeDto`, `BadgeFirestoreDataSource`.
- Yorum yazmaları `core/firebase/online_write.dart` ile yapılır, çevrimdışı kuyruğa girmez. Yeni yorumda okunan doküman `users/{me}`'dir: olmayan yorumu okumak reddedilir. `authorSnapshot` bu okumadan kurulur, önbellekteki eski profil kuralla çelişmez.
- `reactToCheckIn`, `CheckInFunctionsDataSource`'a eklenir. Bilinmeyen tepki adı okunurken atlanır.
- `iconUrl` okuyan kod yoktur; yeni alan doğrudan `icon` olarak yazılır.

### 8.3 Presentation

| Ekran | Rota | İçerik |
|---|---|---|
| Kanıt detayı (S13) | `/check-ins/:id` | Karar geçmişinin altında tepki satırı ve yorumlar. Yazma alanı bölümün üstünde, en yeni yorum başta; 30'arlı, "Daha eski yorumlar" düğmesiyle; uzayan liste de canlıdır. Yorumun menüsünde §6.3'teki eylemler |
| Akış (S10) | `/challenges/:id` | Kartta tepkilerin emojileri ve toplamı, yorum sayısı. Sıfır olan yazılmaz |
| Profilim (S20) | `/profile` | Vitrin: kazanılanlar önce, alınmamışlar soluk |
| Kullanıcı profili (S19) | `/users/:uid` | Yalnızca kazanılanlar; hiç yoksa bölüm görünmez |

- **İnceleme ekranında (S15) yorum ve tepki yoktur:** karar kanıta göre verilir. `CheckInDetails` iki ekranın ortak widget'ıdır; yorum bölümü ona S13'ün verdiği ek içerik olarak girer.
- Yazma alanı kapalıysa (BR-02) yerinde "Bu düelloda artık yorum yazılamaz" yazar; tepkiler dokunulmaz görünür.
- Tepkiye dokununca sonuç hemen gösterilir; sunucu reddederse eski hâline döner ve mesaj çıkar. İstek sürerken yeni dokunuş alınmaz.
- **Akış canlı değildir** (checkins-review): sayılar yenileyince güncellenir.
- **Erişilebilirlik:** Tepki düğmesi "Alev, 3 kişi, seçili" diye okunur. Rozet tek cümledir: "Şampiyon, altın, 3 kez kazanıldı". Derece ve kazanılmamış olma yalnızca renkle anlatılmaz. Dokunma alanı en az 44×44'tür.

### 8.4 Cloud Functions

| Function | Girdi | Görev |
|---|---|---|
| `reactToCheckIn` *(yeni)* | `checkInId`, `reaction` (ad veya `null`) | BR-10–12. Yalnızca `reactions.{uid}` ve `updatedAt` yazar; değer zaten aynıysa yazmaz |
| `onCommentWrite` *(yeni)* | trigger, `comments/{id}` | BR-08. `status` değişmediyse çıkar. Sayım ve yazma tek transaction'dadır; kanıt yoksa yazmaz |
| `onStreakWrite` *(yeni)* | trigger, `streaks/{id}` | `longest` arttıysa seri rozetleri |
| `onChallengeStatusChange` *(genişler)* | trigger | `active → completed` geçişinde düello rozetleri. Davet kapatma ile birbirinin hatasından etkilenmez; biri başarısızsa Function yine hata verir ve yeniden denenir |
| `deleteCheckIn` *(genişler)* | — | BR-07 |
| `onUserDelete` *(genişler)* | trigger | BR-19 |

- **Saf mantık:** `functions/src/domain/badge.ts` (`userBadgeIdOf`, `isRepeatable`, `earnedBadges(definitions, progress)`) ve `reaction.ts`.
- **Yazma:** `functions/src/data/badgeStore.ts`. Rozet başına bir transaction: `users/{uid}` ve rozet kaydı okunur; kullanıcı yoksa veya kayıt varsa yazılmaz, yoksa `create` edilir. Trigger iki kez çalışsa da tek kayıt oluşur ve `awardedAt` değişmez.
- Düelloda ayrılan ve çıkarılan oyuncuya rozet verilmez.
- **`seed:badges`:** BR-13'teki altı tanımı ekler, var olanı değiştirmez (`seed:categories` gibi).

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Yorumlar | Skeleton satırlar; kanıtın kendisi beklemez | Satır içi mesaj + Tekrar dene | "İlk yorumu sen yaz"; dokununca yazma alanına odaklanır. Yazılamayan düelloda "Yorum yok" |
| Yorum gönderme | Düğmede spinner, alan kapalı | Alanın altında mesaj; metin korunur | — |
| Tepkiler | — (kanıtla gelir) | Snackbar | Beş emoji sayısız |
| Vitrin (S20) | Skeleton | Satır içi mesaj + Tekrar dene | Alınmamış rozetler. Hiç tanım yoksa bölüm görünmez |
| Vitrin (S19) | Skeleton | Satır içi mesaj + Tekrar dene | Bölüm görünmez |

Onay isteyen eylemler: yorumu silme, yorumu gizleme.

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `comment_added` | Yorum yazıldı | — |
| `comment_removed` | Silindi veya gizlendi | `action` (`delete`, `hide`) |
| `reaction_set` | Tepki verildi veya kaldırıldı | `reaction` (ad veya `none`) |
| `badge_viewed` | Rozet ayrıntısı açıldı | `badge` |

Parametrelerde kimlik veya yorum metni gönderilmez. Bildirimler Prompt 09'dadır.

## 11. Hata Senaryoları ve Uç Durumlar

| `reactToCheckIn` hatası | Ne zaman | Kullanıcıya |
|---|---|---|
| `check-in-not-found` | Kanıt silinmiş | checkins-review §11 ile aynı |
| `challenge-not-active` | Düello `active` veya `completed` değil | checkins-review §11 ile aynı |
| `not-allowed` | Üye değil veya kendi kanıtı | checkins-review §11 ile aynı |
| `invalid-content` | Bilinmeyen tepki | checkins-review §11 ile aynı |

Yeni hata kodu yoktur.

- **Yorum yazılırken düello donduruldu, kanıt silindi veya kişi ayrıldı.** Kural reddeder (`permission-denied`); "Durum değişti" mesajı çıkar, metin alanda kalır.
- **Silinen kanıt aynı gün yeniden yüklendi.** Yeni kanıt yorumsuz ve tepkisiz başlar (BR-07).
- **Aynı yorumu yazan siler, hakem gizler.** İlk işlem geçer. İkincisi, yorum artık `visible` olmadığı için reddedilir; yorum iki ekranda da zaten kaybolmuştur, hata gösterilmez.
- **Trigger gecikti veya iki kez çalıştı.** Sayı baştan bulunduğu için son çalıştırma doğru değeri yazar.
- **Kişinin iki düellosu aynı anda bitti.** Her trigger kendi değerini okur; bir kez verilen rozette ikinci `create` yapılmaz.
- **Geç gelen onay iki seriyi birleştirdi.** `longest` 5'ten 9'a sıçrasa da 7 gün rozeti verilir.
- **Rozet tanımları eklenmemiş.** Trigger bir şey yazmadan biter; vitrin görünmez.
- **Hesap silinirken yazılan yorum veya rozet.** Kullanıcı dokümanı önce silinir; kural ve `badgeStore` ondan sonra yazdırmaz.
- **Yorum yağmuru.** Hız sınırı yoktur. Hakem gizler, üyeler bildirir.

## 12. Test Planı

- [x] **Birim (TS):** BR-10; BR-14'ün her türü; BR-15'te eşik 1 ve daha büyük; eşiğin iki yanı.
- [x] **Birim (Dart):** `commentActions` ve `canReact` (§6.3'ün her satırı), `CommentText` sınırları, `showcase`.
- [x] **Data:** DTO'lar (`reactions` alanı olmayan kanıt, bilinmeyen tepki), yorum sorgusu, sayfalama, bağlantı yokken yazma.
- [x] **Widget:** §9'daki dört durum; %200 yazı boyutu; tepkinin geri dönmesi; S15'te yorum olmaması; akış kartındaki sayılar.
- [x] **Security Rules (FR-CM-01, FR-CM-03):** BR-01–05; `status` filtresi olmayan sorgunun reddi; düellonun her durumunda yazma; `icon` alanı.
- [x] **Functions (emulator):** `reactToCheckIn` (FR-CM-02) izinleri ve yinelenmesi; bekleyen hakem kararının tepkiden sonra da geçmesi; BR-07; BR-08; her rozet (FR-BD-02, FR-BD-03); trigger'ların iki kez çalışması; rozet hatasında davetlerin kapanması ve tersi; BR-19.
- [x] **Uçtan uca:** `test:e2e`.
- [x] **Manuel akış:** Prompt 08 §5, gerçek telefonda.

## 13. Açık Sorular

- [ ] Yoruma hız sınırı gerekir mi? Gerçek kullanımda görülecek.
- [ ] Tepkiyi kimlerin verdiği listelensin mi? Veri hazır, ekranı yok.

## 14. İlgili Prompt'lar

- [`docs/prompts/08-badges-comments/`](../prompts/08-badges-comments/README.md): bu modülün uygulanması
- [`docs/prompts/03-database-rules/`](../prompts/03-database-rules/README.md): mevcut yorum ve rozet kuralları
- [`docs/prompts/07-scoring-penalties-leaderboard/`](../prompts/07-scoring-penalties-leaderboard/README.md): düellonun bitişi ve genel seri
