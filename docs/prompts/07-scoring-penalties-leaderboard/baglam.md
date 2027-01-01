# Prompt 07 — Puan, Seri, Ceza ve Liderlik: Bağlam ve Kararlar

[← Prompt 07](README.md)

## 2. Bağlam

### 2.1 Mevcut durum

- **Tek karar adımı hazır:** Hakem kararı, itiraz ve otomatik sonuç `functions/src/data/checkInStore.ts` içindeki `applyDecision`'dan geçiyor. Bugün yalnızca yazıyor, okumuyor.
- **Zamanlayıcı:** `runTick` iki parçayı aynı anda çalıştırıyor: başlatma ve süresi dolan kanıtlar. `missed` kaydını ve bitişi üreten kod yok.
- **Sayaç alanları** (`score`, `currentStreak` …) katılımcı kaydında 0 olarak yazılıyor; hiçbir şey onları değiştirmiyor. Uygulama da okumuyor.
- **Kurallar:** `penalties` ve ceza fotoğrafı kaydını istemci yazabiliyor (Prompt 03). Bu prompt o yazmaları kapatır.
- **İstemci:** `features/leaderboard` ve `features/penalties` boş. Düello ekranında sekmeler yalnızca `active` ve `frozen` iken var. `UserStats` profilde gösteriliyor; yalnızca `challengesJoined` artıyor, diğer üçü hep 0.
- **Yeniden kullanılacaklar:** `inTransaction`, `checkInHandler`, `requireCaller`, `photosFrom`, `findPhotos`, `requireUnusedPhotos`, `createPhotos`, `weekOf`, `calendar.ts`; Dart'ta `ProofPhotoPicker`, `ProofPhotoRepository`, `PhotoDesk`, `CheckInTile`, `PersonRow`, `reason_dialog`, `confirm_dialog`, `StatusColors.missed` ve `penalty`.

### 2.2 Dikkat edilecek noktalar

- **`null` süre bugün "dolmadı" demek.** `requireBeforeDeadline` ve Dart'taki `isOverdue`, `null`'ı geçerli sayıyor. Ret kesinleşince süre `null` olacağı için itiraz süresiz yeniden açılır; iki taraf da düzeltilmelidir.
- **`rejected`, `EXPIRES`'a eklenmemeli.** `OPEN_STATUSES` oradan türüyor ve `forgetCheckIns` açık kanıtları kayıtlarıyla siliyor.
- **Transaction'da okuma yazmadan önce gelir.** `applyDecision`'ın çağıranları, oyuncunun kayıtlarını ilk yazmadan önce okumalıdır.
- **Geç gelen karar geçmişi değiştirir.** 48 saatlik inceleme yüzünden 1. günün sonucu 3. günden sonra gelebilir. Artırma yöntemiyle seri ve bonus yanlış kalır.
- **Firestore aralık sorgusu tür ayırır.** `statusDeadline` bir Timestamp'tir; sayıyla karşılaştıran sorgu hep boş döner ve düello itiraz süresi dolmadan biter.
- **Gün kapanışı gönderimle yarışır.** 23:59:59'da varan istek gece yarısından sonra yazılabilir.
- **`start-now` düelloyu gün ortasında başlatır.** `startedAt` pencerenin açılışından çok sonraysa ilk gün kaçırılmış sayılmaz (modül BR-09). Kaçırmayı denemek için ikinci gün kullanılmalıdır.
- **Olmayan dokümanı okumak reddedilir.** Kural `resource.data`'ya baktığı için hiç onayı olmayan kullanıcının seri kaydı yolla okunamaz; sorguyla okunur.
- **`onChallengeStatusChange` yalnızca `pending`'den çıkışa bakıyor.** Bitişte bekleyen hakem davetini de kapatmalı, dondurmada kapatmamalıdır.
- **Bitiş transaction'ı büyüktür:** en çok 20 katılımcı, 20 kullanıcı ve düello. Firestore'un 500 yazma sınırının altındadır.
- **Emulator'ın gösteremedikleri:** zamanlanmış Function çalışmaz (`npm run tick`), eksik bileşik indeks bildirilmez.

### 2.3 Kararlar

D1–D11 önerildiği gibi onaylandı (2026-12-27). D12–D15 doküman incelemesinde ortaya çıktı ve aynı gün önerildiği gibi onaylandı.

**Ürün davranışını etkileyenler**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D1 | Kaçırılan gün kaç puan? | docs/02 "−5 + düello ceza kuralı" diyor; ikisinin toplanıp toplanmadığı açık değil | **Toplanır.** Ceza puanı 5 ise toplam −10. Kesin ret de aynı. |
| D2 | Haftalık düelloda kaçırma | "Haftada 3 gün" düelloda boş gün tek başına kaçırma değil | Hafta bitince **`hedef − gönderilen kanıt`** kadar gün. Reddedilen kanıt gönderilmiş sayılır; aynı eksik iki kez cezalandırılmaz. |
| D3 | Haftalık seri bonusu | Seri hafta, puan gün bazında | **Haftada bir kez**, hedefi tamamlayan onayda. Hedeften fazlası 0 puan. |
| D4 | Affetme neyi geri verir? | FR-SC-05 yazmıyor | **Yalnızca ceza puanını**; −5 kalır. Bitmiş düelloda puan ve kazanan değişmez. |
| D5 | Genel seri | docs/02 "tüm aktif düellolarda en az bir" diyor; her düelloda mı, herhangi birinde mi belli değil | **Herhangi bir düelloda** en az bir onay. Son onaylı gün 3 günden eskiyse 0 gösterilir, çünkü inceleme günlerce sürebilir. |
| D6 | Beraberlik | docs/02 hem "kazanan(lar)" hem katılım tarihiyle tek sıra diyor | Puan, en uzun seri ve onay sayısı eşitse **birden çok kazanan**. Onaylı kanıtı olmayan kazanamaz. |
| D7 | Tek oyuncu kalırsa | modules/challenges §13'te açık soru | Düello **son güne kadar sürer**. |
| D8 | Ayrılan oyuncu | Tabloda "ayrıldı" kalacağı yazıyor, puanı yazmıyor | Sonda ve sırasız. Açık kanıtları puanını değiştirir; yeni kaçırma ve ceza yazılmaz. |

**Teknik**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D9 | Yalnızca puan cezasının durumu | FR-SC-02 "`pending`" diyor ama yapılacak bir şey yok | Yeni **`applied`** durumu; düello sürerken affedilebilir. |
| D10 | Geç başlayan düello | Zamanlayıcı gecikirse oyuncu kanıt yükleyemediği gün için ceza alır | Pencere açıldıktan **60 dakikadan fazla sonra** başladıysa o gün ve öncesi sayılmaz. |
| D11 | docs/04'ten ayrılanlar | Bazı alanları kimse okumuyor veya aynı bilgi iki yerde | İstatistikler **yalnızca bitişte** artar; düello serisi yalnızca katılımcı kaydında; `lastCheckInDayKey` ve `streaks.history` **kaldırılır**. |

**İncelemeden çıkanlar**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D12 | 1. sıradakinin hiç onayı yoksa kim kazanır? | D6 onu kazanan saymıyor ama yerine kimin geçeceğini söylemiyor. Olabilir: cezaları affedilen ve hiç kanıt yüklemeyen oyuncu, bir onayı olup çok ceza alan oyuncunun önüne geçer | **Onayı olanların en üst sırasındaki.** *Alternatif:* kazanan olmaz. |
| D13 | Son günden sonra ayrılma | Düello, son kanıtlar sonuçlanana kadar birkaç gün daha `active` kalıyor. Puanı eksideki oyuncu bu arada ayrılıp eksiyi profilinden kaçırabilir | **Ayrılınamaz.** Daha önce ayrılanın henüz kapanmamış günü için kaçırma yazılmaz. *Alternatif:* bugünkü gibi serbest kalır (madde 3'teki ilgili iş yapılmaz). |
| D14 | Son günden sonuca kadar ekran | Bugün kartı da sonuç kartı da yok; düello takılmış gibi görünür. En uzun 8 gün sürebilir | Özet ve Liderlik'in üstünde **"Sonuçlar kesinleşiyor"** bilgisi. *Alternatif:* bilgi gösterilmez. |
| D15 | Geç başlayan düellonun ilk haftası | D10 yalnızca günün sayılıp sayılmadığını söylüyor. "Haftada 6" düelloda ilk hafta 5 gün sayılırsa oyuncu hedefe hiç ulaşamaz. Kanıt penceresi 60 dakikadan kısaysa da oyuncu, düello başlamadan kapanmış pencere için ceza alır | O haftanın **hedefi sayılan gün kadar kısalır**, seri ve bonus da buna göre verilir. Pencere kapandıktan sonra başlayan gün sayılmaz. *Alternatif:* kısaltma yalnızca kaçırmada geçerli olur, o hafta seri ve bonus kazanılmaz. |

Ayrıca, Prompt 06 D12'nin gerekçesiyle, ceza yazmaları istemciden callable'a geçer: affetme puanı değiştirir ve puanı istemci yazamaz.
