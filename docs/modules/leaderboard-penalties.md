# Modül: Liderlik Tablosu, Puan, Seri ve Cezalar

| Alan | Değer |
|---|---|
| Durum | ✅ Uygulandı (Prompt 07) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-27 |
| İlgili gereksinimler | FR-SC-01 … FR-SC-03, FR-SC-05, FR-SC-06; docs/02 §6.1, §6.2, §6.4 |
| İlgili koleksiyonlar | `challengeParticipants`, `dailyCheckIns`, `penalties`, `proofMedia`, `streaks`, `challenges`, `users.stats` |
| İlgili ekranlar | S10 (Özet, Akış, Liderlik), S13, S16, S17, S19, S20 |
| İlgili prompt'lar | [07](../prompts/07-scoring-penalties-leaderboard/README.md) |

> D1–D15 kararlarının gerekçeleri: [Prompt 07 §2.3](../prompts/07-scoring-penalties-leaderboard/baglam.md).

---

## 1. Amaç

Sonuçlanan kanıtın ve kaçırılan günün puana, seriye ve cezaya nasıl dönüştüğünü, sıralamayı ve düellonun nasıl bittiğini tanımlar.

## 2. Kapsam

### 2.1 Dahil
- Puan, düello serisi ve sayaçların hesabı.
- Reddin kesinleşmesi, gün kapanışı ve `missed` kayıtları.
- Cezanın oluşması, sosyal ceza kanıtı, tamamlama ve affetme.
- Düellonun bitişi: kusursuz düello bonusu, sıra, kazananlar, profil istatistikleri.
- Liderlik sekmesi, sonuç kartı, cezalar ekranı, takvimde kaçırılan gün, onay animasyonu, profilde genel seri.
- Hesap silinince ceza fotoğraflarının ve genel serinin temizlenmesi.

### 2.2 Hariç
- **Rozetler (FR-BD-01 … 03) ve yorumlar.** [badges-comments](badges-comments.md) modülü (Prompt 08). Rozetler bitiş transaction'ının dışında, trigger'dan verilir.
- **Bildirimler (FR-NT-03, FR-NT-07).** Prompt 09.
- **Dondurulan günlerin telafisi, adminin ceza ekranı.** Prompt 10b.
- **Ceza katlanması (FR-SC-04, P2).** `escalation` her zaman `false`'tur.

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Oyuncu | Onaylanan kanıtımın bana ne kazandırdığını görmek istiyorum. | Kanıt detayında aldığı puan, Liderlik sekmesinde toplam görünür. |
| US-02 | Üye | Kimin önde olduğunu görmek istiyorum. | Sıra, puan, seri ve ceza sayısı; karar verilince kendiliğinden güncellenir. |
| US-03 | Oyuncu | Kaçırdığım günü ve sonucunu görmek istiyorum. | Gün takvimde ve akışta "Kaçırıldı" görünür, cezası listededir. |
| US-04 | Oyuncu | Sosyal cezamı yaptığımı göstermek istiyorum. | 1–3 fotoğraf yüklerim, ceza "Hakem bakıyor" olur. |
| US-05 | Hakem | Cezayı kapatmak veya affetmek istiyorum. | Tamamlandı derim ya da gerekçeyle affederim. |
| US-06 | Üye | Düellonun nasıl bittiğini görmek istiyorum. | Kazananlar özetin üstünde, son sıralama Liderlik sekmesindedir. |
| US-07 | Kullanıcı | Genel serimi görmek istiyorum. | Profilimde ve arkadaşlarımın profilinde görünür. |

## 4. İş Kuralları

**Puan**

- **BR-01 Yeniden hesap:** Puan artırılıp azaltılmaz. Oyuncunun bütün kanıtlarından ve cezalarından her değişiklikte baştan hesaplanır. Geç gelen karar, sonraki günlerin serisini ve bonusunu da düzeltir; aynı işlemin yinelenmesi sonucu değiştirmez.
- **BR-02 Kesin sonuç:** Yalnızca şunlar puanı değiştirir: `approved`, `auto_approved`, `missed` ve kesin ret. Kesin ret, `status == rejected` ve `statusDeadline == null` demektir. `pending_review`, `needs_more_proof`, `appealed` ve hâlâ itiraz edilebilen ret puansızdır, seriyi ne artırır ne bozar.
- **BR-03 Puanlar (D1):** Değerler `challenges.scoring`'den okunur; kaçırma ve ret puanı sabittir.

| Olay | Puan | Nerede durur |
|---|---|---|
| Onay | `approvedPoints` (10) + `min(seri, streakBonusCap)` | kanıtın `pointsAwarded` alanı |
| Kaçırılan gün, kesin ret | −5 | kanıtın `pointsAwarded` alanı |
| Ceza (affedilmemiş) | −`penalties.points` | ceza kaydı |
| Kusursuz düello (BR-14) | `perfectBonus` (50) | katılımcının `perfectBonus` alanı |

  `score` bunların toplamıdır ve 0'ın altına düşebilir. Seri, o günün onayını da içerir: ilk üç onaylı gün 11 + 12 + 13 = 36 puandır. Ceza puanı 5 olan düelloda kaçırılan gün toplam −10'dur.
- **BR-04 Günlük düelloda seri:** Kanıtlar gün sırasıyla gezilir. Onay seriyi 1 artırır, kaçırma ve kesin ret 0 yapar. Kaydı olmayan gün (BR-09'da sayılmayan) seriyi etkilemez.
- **BR-05 Haftalık düelloda puan ve seri (D3):** Haftalar ilk günden sayılır (checkins-review BR-05).
  - Haftanın hedefi `timesPerWeek`'tir. Geç başlayan düelloda BR-09'daki kısaltılmış hedef seri ve bonusta da geçerlidir (D15). Hedefi 0 olan haftada onaylanan kanıt 10 puandır ve `approvedCount`'a girer, seriyi etkilemez.
  - Gün sırasıyla hedef kadar onay sayılır. Fazlası 0 puandır ve `approvedCount`'a girmez.
  - Hedefe ulaşan hafta seriyi 1 artırır. Seri bonusu haftada bir kez, hedefi tamamlayan onaya eklenir; diğer onaylar 10 puandır.
  - Hedefe ulaşmadan kapanan hafta (BR-08), haftada sonucu kesinleşmemiş kanıt kalmayınca seriyi 0 yapar. Hedefe ulaşılan haftadaki ret −5'tir ama seriyi bozmaz.
- **BR-06 Sayaçlar:** `approvedCount`, `rejectedCount` (kesin ret), `missedCount`, `penaltyCount` (affedilmemiş), `currentStreak`, `longestStreak`.

**Günün kapanışı ve ret**

- **BR-07 Reddin kesinleşmesi:** İtirazın reddi hemen kesindir. İlk ret, 24 saatlik itiraz süresi dolunca kesinleşir: zamanlayıcı `statusDeadline`'ı `null` yapar, durum değişmez. Süresi `null` olan redde itiraz edilemez.
- **BR-08 Gün kapanışı:** Bir gün, düellonun saat diliminde bitmesinden 5 dakika sonra kapanır. Bu pay, pencerenin son saniyesinde sunucuya varmış gönderimin tamamlanması içindir. Oyuncunun kapanan son günü katılımcı kaydındaki `closedThrough`'dadır. Zamanlayıcı geciktiyse aradaki bütün günler birden kapanır.
- **BR-09 Kaçırılan gün:**
  - Günlük düelloda kapanan her kanıtsız gün kaçırılmıştır.
  - Haftalık düelloda haftanın son günü kapanınca bakılır (D2): `hedef − o hafta gönderilen kanıt` kadar gün kaçırılmıştır; durumu ne olursa olsun her kanıt gönderilmiş sayılır. Kayıtlar haftanın en son boş günlerine yazılır.
  - **Geç başlayan düello (D10, D15):** `startedAt` gününden önceki günler sayılmaz. Başlama günü, düello pencere açıldıktan 60 dakikadan fazla sonra veya pencere kapandıktan sonra başladıysa sayılmaz. Haftalık hedef, o haftanın sayılan gün sayısını aşamaz. Sayılmayan günde gönderilen kanıt yine puan kazandırır.
  - Kaçırılan gün için `dailyCheckIns`'e `missed` kaydı yazılır (§5).
- **BR-10 Kimin günü kapanır?** Düello `active`, kayıt `role: player` ve `status: active` olmalıdır. Ayrılmış oyuncu, oynamayan hakem ve dondurulmuş düello atlanır. Oynayan hakem oyuncu gibi sayılır.
- **BR-11 Ayrılan oyuncu (D8):** Ayrılırken açık olan kanıtları sonuçlanınca puanını değiştirir. Ayrıldıktan sonra kaçırma ve ceza yazılmaz. Var olan cezası kalır; hakem kapatabilir veya affedebilir. Son gün geçtikten sonra ayrılınamaz; daha önce ayrılanın henüz kapanmamış günleri için de kaçırma yazılmaz (D13).

**Bitiş**

- **BR-12 Ne zaman biter?** Düello `active` ve son günü geçmişse, zamanlayıcı şunların hepsini arar: bütün aktif oyuncuların son günü kapanmış, düelloda açık kanıt (`pending_review`, `needs_more_proof`, `appealed`) yok, itiraz edilebilen ret yok. Ayrılmış oyuncuların kanıtları da beklenir, çünkü biten düelloda karar verilemez. Her adım süreyle sonuçlandığı için en geç 8 gün içinde biter.
- **BR-13 Tek oyuncu (D7):** Oyuncu sayısı 1'e veya 0'a düşse de düello son güne kadar sürer.
- **BR-14 Kusursuz düello:** `missedCount == 0`, `rejectedCount == 0` ve `approvedCount > 0` olan aktif oyuncu 50 puan alır. Sıralamadan önce eklenir.
- **BR-15 Sıra ve kazanan (D6, D12):** Aktif oyuncular `score` ↓, `longestStreak` ↓, `approvedCount` ↓ ile sıralanır. Üçü de eşitse sıra numarası aynıdır (1, 1, 3); listede önce katılan üstte durur. 1. sıradaki herkes kazanandır; onaylı kanıtı olmayan kazanamaz. 1. sıradakilerin hiçbirinin onayı yoksa, onayı olanların en üst sırasındakiler kazanır. Kimsenin onayı yoksa `winnerIds` boştur.
- **BR-16 Profil istatistikleri (D11):** Yalnızca bitişte artar: aktif oyuncularda `totalApproved` ve `totalScore`, kazananlarda `challengesWon`. Ayrılan oyuncununki artmaz. Hesabı silinmiş kişi atlanır.
- **BR-17 Bitince:** Durum, sıra, bonus, kazananlar ve istatistikler tek transaction'da yazılır. Puan, sıra ve kazananlar bir daha değişmez. Bekleyen hakem daveti `expired` olur.

**Ceza**

- **BR-18 Oluşma:** Her kaçırılan gün ve kesin ret için düellonun `penaltyRule`'una göre bir ceza yazılır. ID'si kanıtın ID'sidir, bu yüzden ikinci kez oluşamaz. Puanı 0 olan `points` cezası yazılmaz.
- **BR-19 Puan hemen düşer:** Ceza puanı ceza oluşunca düşer, sosyal görevin yapılmasını beklemez. Görevi yapmak puanı geri getirmez.
- **BR-20 Durum (D9):** `points` cezası `applied` başlar; yapılacak bir şey yoktur. `social` ve `both` `pending` başlar (§6.2).
- **BR-21 Affetme (D4):** Hakem 10–500 karakter gerekçeyle affeder. Ceza puanı geri gelir, kaçırmanın veya reddin −5'i kalır. Biten düelloda yalnızca sosyal görev affedilir; `penaltyCount` dahil katılımcı kaydı, sıra ve kazanan değişmez.
- **BR-22 Kendi cezası:** Kimse kendi cezasını kapatamaz veya affedemez, hakem olsa da. Admin affedebilir; ekranı Prompt 10b'dedir.
- **BR-23 Ceza kanıtı:** 1–3 fotoğraf, bir kez gönderilir. "Yalnızca kamera" ayarı burada aranmaz. Fotoğraf kuralları checkins-review BR-06 ile aynıdır.

**Genel seri ve hesap**

- **BR-24 Genel seri (D5):** Herhangi bir düelloda en az bir onaylı kanıtı olan ardışık günlerin sayısıdır. Gün, kanıtın `dayKey`'idir. Kaçırma veya ret onu değiştirmez; araya boş gün girince yeni seri başlar. Geç gelen onay iki seriyi birleştirebilir. İnceleme günlerce sürebildiği için ekran, son onaylı gün bugünden en çok 3 gün önceyse seriyi, değilse 0 gösterir. "Bugün", profil sahibinin saat dilimindeki gündür.
- **BR-25 Hesap silme:** Ceza fotoğrafları, onların `proofMedia` kayıtları ve genel seri silinir. Ceza kaydı kalır, `proofMediaIds` boşalır. Puanlar katılımcı kaydında adsız kalır (modules/challenges BR-20).

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.3, §3.5–3.7, §3.9, §3.10.

| Koleksiyon | Okuma | Yazma |
|---|---|---|
| `penalties/{checkInId}` | üye, admin | Yalnızca Function |
| `proofMedia/{mediaId}` | üye, admin | Yalnızca Function (ceza kanıtı da) |
| `streaks/global_{uid}` | aktif kullanıcı | Yalnızca Function |
| `challengeParticipants`, `challenges` | değişmez | Puan alanları yalnızca Function |
| Storage `penalties/…` | üye, admin; yalnızca `get` | Cezalı oyuncu bir kez yükler, silemez |

- **`challengeParticipants`:** `closedThrough` (string?, kapanan son gün) ve `perfectBonus` (int) eklenir. `lastCheckInDayKey` kaldırılır (D11). `rank` yalnızca bitişte yazılır.
- **`challenges`:** `closedThrough` (string?) eklenir. Bütün oyuncuların günü kapanınca yazılır ve yalnızca zamanlayıcının gereksiz okumasını önler. Kesin bilgi katılımcı kaydındadır.
- **`dailyCheckIns`, `missed` kaydı:** `submitCheckIn`'in yazdığı alanların hepsini taşır: `note: null`, `mediaIds: []`, `submittedAt: null`, `statusDeadline: null`, yeni bir `revision`, `lastReviewId: null`, `extraProofUsed: false`, `appealUsed: false`, `appealReason: null`; ayrıca `pointsAwarded`.
- **`streaks`:** Yalnızca `scope: global` kaydı tutulur (D11): `userId`, `scope`, `current`, `longest`, `lastDayKey`, `runs`. `runs`, onaylı gün aralıklarıdır (`{ first, last }`); geç gelen onayın doğru yere eklenmesini sağlar, son günden 30 günden eski aralıklar silinir. Uygulama `runs`'ı okumaz.

**Sorgular:**

| Sorgu | Bileşik indeks |
|---|---|
| Oyuncunun kanıtları (`settle`): `challengeId ==`, `userId ==`, `orderBy dayKey` | var |
| Oyuncunun cezaları (`settle`): `penalties`, `challengeId ==`, `userId ==` | gerekmez |
| Kesinleşecek retler: `status == rejected`, `statusDeadline <= now` | var (`status ASC, statusDeadline ASC`) |
| Günü kapanacak düellolar: `status == active`, `startDate <= now` | var (`status ASC, startDate ASC`) |
| Bitecek düellolar: `status == active`, `endDate <= now` | **yeni:** `challenges`, `status ASC, endDate ASC` |
| Bitişi bekleten kanıt: `challengeId ==`, `status in [...]`, `orderBy statusDeadline`; `rejected` için ayrı sorgu: `statusDeadline > Timestamp.fromMillis(0)`. Sayıyla karşılaştırılırsa sorgu hep boş döner | var (`challengeId ASC, status ASC, statusDeadline ASC`) |
| Cezalar ekranı: `penalties`, `challengeId ==` | gerekmez; sıralama istemcide |
| Profildeki seri: `streaks`, `userId ==`, `scope == global` | gerekmez |

- Seri, doküman yoluyla değil sorguyla okunur: hiç onayı olmayan kullanıcının kaydı yoktur ve kural, olmayan dokümanın okunmasını reddeder.
- Liderlik ayrı bir sorgu açmaz; düello ekranının zaten okuduğu katılımcılardan sıralanır (en çok 20 oyuncu).

## 6. Akış / Durum Diyagramı

### 6.1 Hesap

```
 hakem kararı ─┐
 süre doldu ───┤                       ┌─ kanıtların pointsAwarded'ı
 ret kesinleşti┼──► settle(oyuncu) ──► ├─ katılımcı: puan, seri, sayaçlar
 gün kapandı ──┤    (tek transaction)  ├─ yeni cezalar
 affetme ──────┘                       └─ genel seri (yalnızca onayda)

 son gün geçti + her şey kesin ──► bitiş ──► bonus, sıra, kazananlar, istatistik
```

Zamanlayıcı adımları sırayla çalışır: başlat → süresi dolanlar → kesinleşen retler → gün kapanışı → bitiş. Bir adımın hatası sonrakini durdurmaz.

### 6.2 Ceza durumları

```
 points ───────► applied ───────────────────────── affet ─► waived

 social, both ─► pending ── kanıt gönder ─► proof_submitted
                    │                            │
                    ├───────── tamamlandı ───────┴─► completed
                    └─────────── affet ──────────┴─► waived
```

### 6.3 İzin verilen eylemler

Bu tablo arayüzün ve Function'ların tek kaynağıdır.

| Eylem | Kim | Tür | Durum | Düello |
|---|---|---|---|---|
| Kanıt gönder | Cezanın sahibi, aktif oyuncu | `social`, `both` | `pending` | `active`, `completed` |
| Tamamlandı | Kabul etmiş hakem veya admin; kendi cezası değil | `social`, `both` | `pending`, `proof_submitted` | `active`, `completed` |
| Affet | Aynı | `social`, `both` | `pending`, `proof_submitted` | `active`, `completed` |
| Affet | Aynı | `points` | `applied` | `active` |

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3, §4.

| İşlem | Üye değil | Player | Moderator | Admin | Yol |
|---|:-:|:-:|:-:|:-:|---|
| Sıralamayı ve cezaları görme | ❌ | ✅ | ✅ | ✅ | Rules |
| Genel seriyi görme | ✅ | ✅ | ✅ | ✅ | Rules (aktif kullanıcı) |
| Ceza kanıtı gönderme | ❌ | kendi | oynuyorsa kendi | ❌ | `submitPenaltyProof` |
| Tamamlama, affetme | ❌ | ❌ | başkasınınki | başkasınınki | `resolvePenalty` |
| Puan, seri, sıra, ceza yazma | ❌ | ❌ | ❌ | ❌ | Yalnızca Function |

## 8. Katman Tasarımı

### 8.1 Domain
- **`features/leaderboard/domain`:** `leaderboard(participants)` sıralı satırları verir (BR-15); ayrılanlar sonda (kendi aralarında puana göre) ve sırasızdır, oynamayan hakem ile çıkarılanlar yoktur. Bitmiş düelloda kayıtlı `rank` kullanılır.
- **`features/penalties/domain`:** `Penalty`, `PenaltyType`, `PenaltyStatus`, `PenaltyReason`, `penaltyActions(...)` (§6.3), `PenaltyRepository`.
- **`features/profile/domain`:** `GlobalStreak`, `visibleStreak(streak, today)` (BR-24), `StreakRepository`.
- **Genişleyenler:** `ChallengeParticipant` (puan, seri, sayaçlar, `rank`), `Challenge.winnerIds`, `CheckIn.pointsAwarded`, `DayState.missed`. `checkInActions`: süresi `null` olan redde itiraz yoktur; `missed` kaydı bildirilemez.
- Uygulama puan hesaplamaz.

### 8.2 Data
- `PenaltyDto`, `PenaltyFirestoreDataSource`, `PenaltyFunctionsDataSource`; `StreakFirestoreDataSource`.
- Fotoğraf hazırlama, yükleme ve okuma `features/checkins`'teki sınıflarla yapılır. Yükleme döngüsü `CheckInForm`'dan ortak bir `PhotoUploader`'a taşınır.
- Hatalar `CheckInErrorCode` üzerinden taşınır; iki yeni kod eklenir (§11).

### 8.3 Presentation

| Ekran | Rota | İçerik |
|---|---|---|
| Düello (S10) | `/challenges/:id` | `active`, `frozen` ve `completed` düelloda üç sekme: Özet, Akış, **Liderlik**. Bitince Özet'in üstünde sonuç kartı; altında takvim kalır, bugün kartı ve inceleme düğmesi yoktur. Son günü geçmiş `active` düelloda Özet ve Liderlik'in üstünde "Sonuçlar kesinleşiyor" yazar (D14) |
| Liderlik (S16) | `/challenges/:id/leaderboard` | S10'u Liderlik sekmesiyle açar. Satır: sıra, ad, puan, seri (haftalık düelloda hafta), ceza sayısı; kendi satırı lacivert zeminle vurguludur (koyu temada açık zemin). Sıra değişince satır kayar (Prompt 11). "Cezalar" düğmesi buradadır |
| Cezalar (S17) | `/challenges/:id/penalties` | Son gün üstte, aynı günde ada göre: kişi, gün, neden, puan, görev, durum, kanıt fotoğrafları, §6.3'teki eylemler. Affedilen cezada puan yazmaz; bitişten sonra affedilen `both` cezasında da, puan düşülmüş kaldığı hâlde (Prompt 07 §7'de onay bekliyor). Admin düğmeleri Prompt 10b'dedir |
| Ceza kanıtı (S17) | `/penalties/:id/proof` | Kamera / galeri, önizleme, ilerleme, iptal |
| Kanıt detayı (S13) | `/check-ins/:id` | Kesinleşen kanıtın puanı; kaçırılan günde fotoğraf bölümü ve "Bildir" yoktur |
| Profil (S19, S20) | — | Genel seri |

- **Takvim ve akış:** Yalnızca `missed` kaydı olan gün "Kaçırıldı" ikonu ve metniyle gösterilir; uygulama bunu tarihten çıkarmaz. Kaydı olmayan geçmiş gün (kapanmamış, sayılmayan, ayrıldıktan sonrası) "Kanıt yok" kalır.
- **Onay animasyonu:** Bugün kartı ekrandayken kanıt `approved` veya `auto_approved` olursa oynar. Yalnızca görünen ekrandaki kartta ve kanıt başına bir kez; en çok 1,5 saniye sürer; "azaltılmış hareket" açıksa oynamaz.
- **Erişilebilirlik:** Satır tek cümle okunur: "1. sıra, Ayşe, 36 puan, 3 gün seri, ceza yok". Sıra ve kazanan yalnızca renkle anlatılmaz.

### 8.4 Cloud Functions

| Function | Girdi | Görev |
|---|---|---|
| `submitPenaltyProof` | `penaltyId`, `photos` | BR-23. Dosyaları `submitCheckIn` gibi denetler |
| `resolvePenalty` | `penaltyId`, `decision` (`complete`, `waive`), `reason` | BR-21, BR-22 |
| `reviewCheckIn`, `appealCheckIn` *(genişler)* | — | `applyDecision` puanı da yazar |
| `dailyChallengeTick` *(genişler)* | 15 dakikada bir | BR-07, BR-08, BR-12 |
| `onChallengeStatusChange` *(genişler)* | trigger | `completed`'a geçişte bekleyen hakem daveti `expired` olur. Dondurmada olmaz |
| `onUserDelete` *(genişler)* | trigger | BR-25 |

- **Tek adım:** `settle`, oyuncunun bütün kanıtlarını, cezalarını ve katılımcı kaydını aynı transaction'da okuyup yazar. Düello dokümanını yazmaz ve başka oyuncunun kaydına dokunmaz; oyuncular birbirini beklemez.
- **Saf mantık** `functions/src/domain/` altındadır: `scoring.ts`, `closing.ts`, `globalStreak.ts`, `result.ts`, `penalty.ts`.
- `rejected`, `EXPIRES` listesine eklenmez: `OPEN_STATUSES` oradan türer ve hesap silme açık kanıtları tamamen siler.
- Sıralama ve ceza izinleri Dart ile TS'te aynı örneklerle sınanır (`test/fixtures/`).

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Liderlik | Düello ekranının skeleton'ı | `AppErrorView` + Tekrar dene | Bütün oyuncuların `approvedCount`, `missedCount` ve `rejectedCount` değerleri 0 ise liste yine görünür, üstünde "Henüz sonuçlanan kanıt yok" yazar |
| Sonuç kartı | — | — | "Kazanan yok" |
| Cezalar | Skeleton satırlar | `AppErrorView` | "Temiz sicil! Bu düelloda ceza yok." |
| Ceza kanıtı | Hazırlanırken yer tutucu; gönderirken yüzde ve İptal | Fotoğrafın üstünde; seçilenler korunur | "İlk fotoğrafını ekle" |
| Profildeki seri | Skeleton | Satır içi mesaj + Tekrar dene | 0 |

Onay isteyen eylemler: tamamlandı, affetme (gerekçe penceresi), gönderilmemiş fotoğraf varken çıkma.

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `penalty_proof_submitted` | Ceza kanıtı gönderildi | `photo_count` |
| `penalty_resolved` | Hakem karar verdi | `decision` |
| `leaderboard_viewed` | Liderlik sekmesi açıldı | `status` |

Parametrelerde kimlik, gerekçe, görev metni veya dosya yolu gönderilmez. Bildirimler Prompt 09'dadır.

## 11. Hata Senaryoları ve Uç Durumlar

| Function hatası | Kullanıcıya |
|---|---|
| `penalty-not-found` | "Bu ceza artık yok" |
| `penalty-closed` (durum, tür veya düello bu eyleme uygun değil) | "Bu ceza sonuçlandı veya artık değiştirilemez"; ekran yenilenir |
| `photo-missing`, `invalid-content`, `not-allowed` | checkins-review §11 ile aynı |

- **Üye olmayan biri ceza ID'si dener.** ID'yi biliyorsa `penalty-not-found` ile `not-allowed` farkından cezanın var olup olmadığını anlar, içeriğini göremez. Check-in callable'ları da böyledir (Prompt 07 §7, bilinen eksik).
- **Yanıt kayboldu.** Aynı fotoğraflarla yinelenen kanıt ve aynı hakemin aynı kararı hatasız döner.
- **Aynı anda "tamamlandı" ve "affet".** Transaction birini kabul eder, diğeri `penalty-closed` alır.
- **Geç gelen ret.** Üç gün önceki kanıt şimdi kesin reddedilirse sonraki günlerin serisi ve puanı düşer; toplam puan birden azalabilir.
- **İtiraz ile kesinleşme aynı anda.** İkisi de durumu ve süreyi transaction içinde yeniden okur, biri kazanır.
- **Zamanlayıcı saatlerce çalışmadı.** Aradaki günler sonraki turda birden kapanır.
- **Dondurulmuş düello.** Hiçbir adım çalışmaz. Yeniden açılınca dondurulduğu günler kaçırılmış sayılır; telafisi Prompt 10b'dedir.
- **Prompt 07'den önce sonuçlanmış kanıt.** `pointsAwarded` alanı yoktur; oyuncunun ilk `settle`'ında puanlanır. Genel seriye geriye dönük eklenmez: gerçek kullanıcı verisi henüz yoktur.
- **Hesabı silinmiş oyuncunun kararı.** Genel seri ve istatistik yazılmaz, düello puanı yazılır.
- **Biten düelloda hakemin hesabı silinmiş.** Yeni hakem atanamaz (checkins-review BR-17). Hakemi yasaklanan biten düello da böyledir. Açık sosyal cezalar Prompt 10b'deki admin ekranına kadar `pending` veya `proof_submitted` kalır; puanı etkilemez.
- **Bitmek üzere olan düellodan ayrılma.** Son günden sonra ayrılma `challenge-not-open` döner (BR-11). Son anda gelen ayrılma ile bitiş aynı düello dokümanını yazar; biri diğerinden sonra yeniden denenir.

## 12. Test Planı

- [x] **Birim (TS):** BR-02–BR-06, BR-08, BR-09, BR-14, BR-15, BR-24'ün her maddesi; sınır anları iki yanıyla; yaz saati.
- [x] **Birim (Dart):** `leaderboard`, `penaltyActions` (§6.3'ün her satırı), `visibleStreak`, `checkInActions` ve `calendarDays` değişiklikleri.
- [x] **Data:** DTO'lar (`missed` kaydı dahil), sorgular, yeni hata kodları.
- [x] **Widget:** §9'daki her ekran için dört durum; %200 yazı boyutu; animasyon ve azaltılmış hareket.
- [x] **Security Rules:** ceza ve ceza fotoğrafı kaydını kimse yazamaz; ceza dosyası silinemez, listelenemez; istemci sorguları için izin ve ret.
- [x] **Functions (emulator):** `settle`'ın beş çağıranı; her adımın iki kez çalışması; §11'deki eşzamanlı durumlar; BR-12'nin her engeli; BR-25.
- [x] **Uçtan uca:** `test:e2e` ve Prompt 07 §5'teki manuel akış.

## 13. Açık Sorular

- [ ] Dondurulan günler nasıl telafi edilmeli? (Prompt 10b)
- [ ] Hakem yetersiz bulduğu ceza kanıtını geri çevirebilmeli mi? Şimdilik tamamlar veya affeder.
- [ ] Cezası `pending` kalan oyuncu için bir yaptırım olmalı mı? Şimdilik ceza listede açık durur.

## 14. İlgili Prompt'lar

- [`docs/prompts/07-scoring-penalties-leaderboard/`](../prompts/07-scoring-penalties-leaderboard/README.md): bu modülün uygulanması
- [`docs/prompts/06-checkins-review/sonuc.md`](../prompts/06-checkins-review/sonuc.md): kanıt kararları ve bu prompt'a bırakılanlar (§7)
- [`docs/prompts/03-database-rules/`](../prompts/03-database-rules/README.md): mevcut ceza ve seri kuralları
