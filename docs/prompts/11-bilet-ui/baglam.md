# Prompt 11 — Bilet Arayüzü: Bağlam ve Kararlar

[← Prompt 11](README.md)

## 2. Bağlam

### 2.1 Maket

`docs/design/bilet/index.html` tarayıcıda açılır (yazı tipleri için internet gerekir). "Simülasyonu oynat" bütün akışı gösterir; "Onayla" ve "Reddet" kanıt gönderilince açılır. Ekran görüntüleri: [`ekranlar.png`](../../design/bilet/ekranlar.png) (üst sıra açık, alt sıra koyu tema) ve [`akis.png`](../../design/bilet/akis.png) (hareketlerin kareleri).

Kesin renk, ölçü ve süreler `bilet.css` ile `bilet.js`'tedir. Maketin çizim ve ölçüleri örnek alınır; HTML yapısı Flutter'a birebir çevrilmez. `shell.*` yalnızca simülatördür, uygulamaya taşınmaz. Kişiler ve puanlar örnektir.

**Renkler**

| Rol | Açık | Koyu |
|---|---|---|
| Zemin (mercan) | `#D23A24` | `#2E0912` |
| Bilet kâğıdı | `#FFF6F5` | `#511A27` |
| İkinci kâğıt | `#FFE0DB` | `#41131F` |
| Mürekkep (metin) | `#171A45` | `#FFF0F1` |
| Soluk metin | `#585A7C` | `#DCB4BA` |
| Vurgu / üzerindeki yazı | `#C4301B` / `#FFFFFF` | `#FF8F78` / `#2E0912` |
| Kesik çizgi | `#E9C8C5` | `#7A3A47` |
| Alt çubuk / soluk yazısı | `#171A45` / `#C7C9EA` | `#17040A` / `#C9A9B0` |
| Onaylı | `#0C6B47` | `#6EE0AA` |
| Bekliyor | `#85520A` | `#FFCB66` |
| Ret | `#A50F3C` | `#FFA3B8` |
| Kaçırıldı | `#6A6478` | `#C9B3BC` |
| Ceza | `#9F3A0C` | `#FFB07A` |

**Yazı:** iri rakam ve başlıkta Sofia Sans Extra Condensed (800/900), gövdede Sofia Sans.

**Hareketler**

| An | Hareket | Süre |
|---|---|---|
| Ana sayfa açılışı | Bilet, yazıcı ağzından kademe kademe iner; koşucu bugünkü güne ilerler; alttaki biletler yukarı kayar | ~1,1 sn; koşucu ardından 0,9 sn |
| Kanıt gönderilince | Koçan delikli çizgiden yırtılır ve dönerek uçar; ana sayfada "Hakem incelemesi bekleniyor" koçanı yerine oturur | ~1,1 sn + 0,5 sn |
| Onay | Büyük ONAYLANDI mührü ortaya vurur, bilet sarsılır, kâğıt parçaları saçılır, mühür köşeye çekilir, puan sayarak artar | ≤ 1,5 sn |
| Ret | REDDEDİLDİ mührü vurur, bilet yana sallanır | ≤ 1 sn |
| Takvim ve liderlik açılışı | Kuponlar ve satırlar sırayla çevrilerek gelir | ~1 sn |
| Sıra değişimi | Satır yeni yerine kayar, puan sayarak artar | ~1,2 sn |

### 2.2 Bugünkü durum

- **Tema** tek dosyada: `lib/app/theme/app_theme.dart`, mor tohum rengi (`0xFF5B4BDB`), sistem yazı tipi. `assets/` klasörü ve özel yazı tipi yok.
- **Ana sayfa** (`home_screen.dart`, `today_sections.dart`): davetler, yanıt bekleyenler, bugün kartları, hakem incelemeleri, aktif ve başlayacak düellolar. Hepsi düz kart.
- **`TodayCardView`** ana sayfada ve düellonun Özet sekmesinde ortaktır. Dokuz durumu vardır; maket bunların dördünü gösterir (açık, bekliyor, onaylı, ret).
- **Düello** ekranı üç sekmelidir: Özet, Akış, Liderlik. Maket Özet ile Akış'ı birleştirir.
- **Onay kutlaması var:** `ApprovalCelebration` konfeti ve alev gösterir. Kanıt başına bir kez oynar, ekran kapalıyken gelen onayda ve azaltılmış harekette oynamaz.
- **Yeniden kullanılacaklar:** `todayCardsProvider`, `needsMyAnswerProvider`, `participantsProvider`, `leaderboard()`, `calendarDays()`, `todayCard()`, `celebratedCheckInsProvider`, `minuteClockProvider`, `ChallengeFormat`, `categoryIcon`, `statusLook`, `dayLook`.

### 2.3 Dikkat edilecek noktalar

- **Gerçek veri maketten çeşitlidir.** Aynı gün birden çok düello, hiç düello olmaması, yalnızca hakemlik, haftada birkaç günlük düello, başlamamış, dondurulmuş ve biten düello, 60 karakterlik düello adı, 3 ile 90 gün arası süre, eksi puan, 20 oyuncu.
- **Koşucu günü gösterir, puanı değil.** Haftalık düelloda da takvim günü sayılır; hafta hedefi (`weekProgress`) ayrıca yazılır.
- **Bekleyen kanıt puan vermez.** Puan ve sıra yalnızca sunucudan gelen kayıtla değişir; istemcide `+17` gibi bir değer hesaplanmaz, onaylı kanıtın `pointsAwarded` alanından okunur.
- **Ret hemen puan düşürmez;** itiraz süresi dolunca kesinleşir. "Reddedildi" mührü altında itiraz için kalan süre görünür.
- **Mercan zemin ile ret rengi yakındır.** Durum her yerde ikon ve metinle birlikte yazılır, ret koyu pembe-kırmızıdır.
- **Zemine doğrudan yazılan metin beyazdır,** kâğıttaki metin mürekkeptir. `ListTile` gibi hazır widget'lar mercan zeminde mürekkep renkle okunmaz (D3).
- **%200 yazı boyutu:** 96 px'lik rakamlar ve yan yana alanlar sığmaz; büyük yazıda bilet alt alta dizilir, mühür metnin üstünü kapatmaz.
- **`ApprovalCelebration`'ın koşulları korunur** ("ekrandaysa", "bir kez", "yetişirken değil"). Yalnızca çizimi değişir.
- **Yırtılma, sunucu kabul ettikten sonra oynar.** Gönderim başarısızsa form ve fotoğraflar ekranda kalır (docs/05 E7). Yüzde ve iptal görünür kalır.
- **Türkçe büyük harf:** `toUpperCase()` "i"yi "I" yapar. Mühür metinleri ARB'de büyük yazılı durur.
- **Bilet kesimi:** çentikler `CustomClipper`, delikler `CustomPainter` ile çizilir. Gölge için `BackdropFilter` veya her karede yeniden çizilen bulanıklık kullanılmaz.

### 2.4 Kararlar

Kullanıcı 2026-12-30'da "Öneri" sütununun **tamamını onayladı**. Yazı tipi dosyalarının indirilmesi de bu onayın içindedir (D8). Ek istek: hareketler akıcı olmalı.

| # | Konu | Neden soruluyor | Öneri | Diğer seçenek |
|---|---|---|---|---|
| D1 | Uygulamanın rengi | Mor marka rengi kalkıyor | Mercan ve lacivert **her yerde** marka rengi olur | Mor kalır, mercan yalnızca biletlerde |
| D2 | Hangi ekranlar | 25 ekran var, maket dördünü gösteriyor | Ana sayfa, düello, liderlik ve kanıt formu **yeniden düzenlenir**; diğerleri yalnızca temayı alır | Bütün ekranlar |
| D3 | Zemin | Bütün ekranlar mercan olursa hazır listeler okunmaz | Mercan zemin **bu dört ekranda**; diğerleri açık kâğıt zemin, mercan üst çubuk | Her yer mercan |
| D4 | Aynı gün birden çok düello | Makette tek büyük bilet var | Büyük bilet, **kanıt bekleyen ve süresi en az kalandır**; eşitse erken başlayan. Diğerleri altta yığındadır, dokununca düello açılır, kanıt bekleyenin durumu yığında da yazar | Yana kaydırılan büyük biletler |
| D5 | Düello sekmeleri | Maket Özet ile Akış'ı birleştiriyor | **Üç sekme kalır** (Özet, Akış, Liderlik); kupon takvim Özet'in başına gelir | İki sekme |
| D6 | Biletteki sıra ve puan | Ana sayfa bugün katılımcı kaydı okumuyor | Yalnızca **büyük biletin** düellosu için `participantsProvider` dinlenir; yüklenene kadar yeri boş tutulur | Sıra ve puan ana sayfada yok |
| D7 | Üstteki gün şeridi | Birden çok düello varsa hangi düellonun günleri belirsiz | Şerit **büyük biletin** bu haftasını gösterir; onay ve kaçırma bilgisi zaten okunan son 14 günden gelir | Bütün düelloların toplamı |
| D8 | Yazı tipi | Pakette yazı tipi yok, internetten indirme ilk açılışı bozar | Sofia Sans ve Sofia Sans Extra Condensed dosyaları **`assets/fonts/`'a eklenir** (SIL OFL, lisans metniyle) | `google_fonts` paketi |
| D9 | Kutlama | docs/05 §6 konfeti ve alev diyor | Onayda **mühür ve kâğıt parçaları**; rette mühür, ekrandayken ve bir kez | Yalnızca onayda mühür |
| D10 | Barkod | Süs; okunur sanılabilir | Barkod **çizilmez**, yeri boş kalır | Süs olarak durur, ekran okuyucudan gizlenir |

### 2.5 Kararların işleneceği dokümanlar

| Doküman | Değişiklik |
|---|---|
| docs/05 §2 | Renk tablosu, yazı tipi, bilet biçimi; tohum renginin kalkması (D1, D3, D8) |
| docs/05 §3 | S07, S10, S12, S16 açıklamaları (D4–D7) |
| docs/05 §6 | Onay ve ret mührü, yırtılma, açılış hareketleri (D9) |
| docs/modules/checkins-review §9 | Büyük bilet ve yığın, seçim kuralı (D4) |
| docs/prompts/README.md | Durum |

### 2.6 Değişmesi beklenen testler

Yalnızca görünüşe bağlı bulucular değişebilir; metin, davranış ve erişilebilirlik beklentileri değişmez.

| Dosya | Neden |
|---|---|
| `test/features/leaderboard/presentation/leaderboard_screens_test.dart` | Satırı `Card` türüyle buluyor (iki yer) |
| `test/features/home/home_today_test.dart` | Kart sırası ve büyük bilet (D4) |
| `test/features/checkins/presentation/approval_celebration_test.dart` | Yalnızca çizim ve süre; koşulları denetleyen beklentiler aynı kalır |
