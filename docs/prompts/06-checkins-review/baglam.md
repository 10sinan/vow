# Prompt 06 — Check-in ve Hakem İncelemesi: Bağlam ve Kararlar

[← Prompt 06](README.md)

## 2. Bağlam

### 2.1 Mevcut durum

- **Kurallar:** `dailyCheckIns`, `proofMedia`, `checkInReviews` ve Storage `proofs/` kuralları Prompt 03'te yazıldı ve testli. İstemci kanıtı, fotoğraf kaydını ve hakem kararını doğrudan yazabiliyor. D12 bu yazmaları kapatır.
- **Prompt 03 §7'nin bıraktıkları:** kesin gün ve pencere kontrolü, dosyanın var olduğunun doğrulanması, otomatik onay, ek kanıttan sonra incelemeye dönüş.
- **Prompt 05'in bıraktıkları:** `dailyChallengeTick`'e otomatik onay, oyuncu-hakemin kanıtları, hesabı silinen hakemin yerine yenisi.
- **Functions:** Kanıtla ilgili hiçbir Function yok. `onUserDelete` içinde `TODO(prompt-06)` var.
- **İstemci:** `features/checkins` ve `features/reviews` boş. Düello özeti tek sayfa, Ana Sayfa yalnızca davet ve düelloları gösteriyor.
- **İndeksler:** `firestore.indexes.json`'da kanıt indeksi yok; docs/04 §3.6'daki iki indeks de eklenmemiş.
- **Yeniden kullanılacaklar:** `challengeCallable`/`challengeHandler`, `requireCaller`, `usableFriends`, `calendar.ts`, `inTransaction`; Dart'ta `CalendarDay`, `ChallengeSchedule`, `localWindow`, `instantAt`, `mapChallengeFailure`, `AvatarPicker` düzeni, `confirm_dialog`, `UserAvatar`, `Skeleton`, `AppErrorView`, `AppEmptyView`.

### 2.2 Dikkat edilecek noktalar

- **Rules saat dilimi bilmez.** Mevcut kural günü UTC−12 ile UTC+14 arasında kabul ediyor, saat penceresine hiç bakmıyor. İstanbul'da bir günün kanıtı ertesi gün 15:00'e kadar düzenlenebiliyor.
- **Sıkıştırma paketi kısa kenarı sınırlar.** Paket kaynağında doğrulandı: ölçek `min(genişlik / minWidth, yükseklik / minHeight)`. 1920 istemek uzun kenarı 1920 yapmaz.
- **Aynı yola ikinci yükleme reddedilir.** Yanıtı kaybolan yükleme yeniden denenince `unauthorized` gelir; bu bir yetki hatası gibi gösterilmemelidir.
- **Storage kuralı düellonun aktif olduğunu denetlemez** (2 doküman sınırı). Kesin kontrol Function'dadır.
- **`loadChallenge` bütün katılımcı ve davetleri okur, `saveMembership` düelloyu yazar.** Kanıt işlemlerinde kullanılırsa aynı düellodaki herkes birbirini bekler.
- **Aktif düelloda davet kapalı.** `requireOpen` daveti yanıtlamayı ve önizlemeyi `pending` ile sınırlar. Yeni hakem için yalnızca hakem davetine istisna gerekir.
- **`isModerator` kabulü sormuyor.** Aktif düelloda kabul etmemiş bir hakem ilk kez bu prompt'la mümkün olur (BR-17).
- **Emulator'ın gösteremedikleri:** zamanlanmış Function çalışmaz (`npm run tick`), eksik bileşik indeks bildirilmez. `fake_cloud_firestore` kuralları uygulamaz.
- **Düello en erken yarın başlar.** Kanıt, sunucunun gerçek saatiyle kabul edildiği için `tick --at` yetmez; düellonun başlangıcını bugüne çeken bir betik gerekir.
- **`retrieveLostData` tek kayıttır ve bugün avatara gidiyor.** `lib/app/app.dart` açılışta `lostAvatarProvider`'ı dinliyor; önlem alınmazsa kamera açıkken kapanan uygulamanın kanıt fotoğrafı profil fotoğrafı olarak yüklenebilir.
- **`mediaId`'yi istemci seçer** ve üyeler birbirinin ID'lerini okuyabilir. Function kaydı `set` ile yazarsa bir oyuncu başkasının kaydını ezebilir.
- **Kullanılan dosyanın yolu hiç boşalmamalıdır.** Storage kuralı boş yola yüklemeye her zaman izin verir (düellonun durumuna bakamaz); yol boşalırsa onaylanmış fotoğraf değiştirilebilir.

### 2.3 Kararlar (D1–D15 önerildiği gibi onaylandı, 2026-12-26)

**Ürün davranışını etkileyenler**

| # | Konu | Neden soruluyor | Öneri |
|---|---|---|---|
| D1 | 48 saat ne zaman başlar? | docs/02 "check-in gününden itibaren", docs/04 `submittedAt + 48s` diyor | **Yükleme anında.** Ek kanıt gelince yeniden başlar. |
| D2 | Ek kanıt 12 saatte gelmezse? | docs/02 yalnızca süreyi yazıyor, sonucu yazmıyor | Sistem **reddeder**; oyuncu itiraz edebilir. |
| D3 | Hakem itiraza yanıt vermezse? | Hiçbir dokümanda yok; kanıt sonsuza kadar açık kalır | 48 saat sonra **oyuncu lehine onaylanır**, ilk incelemedeki kural gibi. |
| D4 | Aktif düelloda hakem hesabını silerse? | modules/challenges §13'te açık soru | Sahip, düelloda olmayan bir **arkadaşını hakem yapabilir**; kabul edilene kadar 48 saat kuralı işler. *Alternatif:* yeni hakem yok, kalan kanıtların hepsi 48 saatte onaylanır. Çok daha az iş (madde 5 ve ekranı yapılmaz), ama düello hakemsiz biter. |
| D5 | İkinci ret admin'e gider mi? | FR-RV-06 bunu isteğe bağlı bırakıyor (P2) | **Hayır, ikinci ret kesindir.** Admin paneliyle (Prompt 10) yeniden bakılır. |
| D6 | İnternet yokken gönderilebilir mi? | docs/05 E7 "taslak saklanır" diyor, kapsamı belirsiz | **Hayır.** Ağ hatası görünür, fotoğraf ve not ekranda durur. Uygulama kapanırsa saklanmaz. |
| D7 | Kanıt ne zamana kadar düzenlenir? | FR-CI-06 "gün bitmeden" diyor. "Erken Kalkma"da 06:59'da rastgele bir fotoğraf yükleyip akşam değiştirmek mümkün olur | **Saat penceresi kapanana kadar.** |
| D8 | Ek kanıt kaç kez istenebilir? | Toplam 6 fotoğraf sınırı var; ikinci istek yanıtlanamayabilir ve D2 oyuncuyu haksız yere reddeder | **Bir kez.** Sonra hakem onaylar veya reddeder. |
| D9 | Haftalık düelloda fazladan kanıt | "Haftada 3 gün" düelloda 4. kanıtın ne olacağı yazmıyor | **Alınmaz**, kart "Bu haftanın hedefi tamam" der. Reddedilen kanıt yerine yenisi yüklenebilir. |
| D10 | Kuyrukta kaydırarak karar | docs/05 S14 istiyor. Karar geri alınamıyor, ret ise gerekçe istiyor | **Kaydırma yok.** Kanıt açılır, büyük düğmelerle karar verilir, sıradaki kendiliğinden gelir. |
| D11 | Hesabını silen oyuncunun kanıtları | docs/04 §6 hem "medya silinir" hem "geçmiş anonimleşir" diyor | **Fotoğraf ve yazılar silinir**, sonuçlanmış kanıtların durumu adsız kalır, sonuçlanmamışlar silinir. |

**Teknik**

| # | Konu | Neden soruluyor | Öneri |
|---|---|---|---|
| D12 | Kanıtı ve kararı kim yazar? | Prompt 03 kuralları bunları istemciye açtı, `onCheckInCreate` ve `onReviewCreate` sonradan denetleyecekti. O yolda oyuncu "gönderildi" görür, geçersiz kanıtı saniyeler sonra silinir; hakem, gördüğünden farklı bir içeriği onaylayabilir | **Callable yazar**, düellodaki D1 gibi. Red nedeni anında döner, durum ile karar kaydı aynı anda değişir. Bedeli: Prompt 03'teki kanıt kurallarının ve testlerinin çoğu "istemci yazamaz"a dönüşür. *Alternatif:* kurallar kalır, iki trigger ve düzeltme adımları yazılır. |
| D13 | Kanıttaki ad ve avatar kopyası | Ad değişince güncellenmiyor, hesap silinince kalıyor | **Kopya kaldırılır**, ad katılımcı kaydından okunur. |
| D14 | Küçük resim | docs/03 §4.3 söz veriyor; Function'a görüntü işleme paketi ister | **Ertelenir.** Fotoğraf zaten 1920 piksele iniyor; gerçek kullanımda indirilen veri ölçülür. |
| D15 | Fotoğraf nasıl gösterilir? | `getDownloadURL` adresi üyelikten bağımsız olarak herkese açıktır | **Her seferinde kuraldan geçerek okunur** (`getData`), bellekte tutulur. |
