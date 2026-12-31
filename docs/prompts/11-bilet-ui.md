# Prompt 11 — Bilet Arayüzü

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (2026-12-31). A, B ve C `main`'de (PR #27), gerçek telefonda denendi (§7.4) |
| Tarih | 2026-12-30 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 05, 06, 07, 09 |
| Referans dokümanlar | [`docs/design/bilet/`](../design/bilet/index.html) (görsel kaynak), `docs/05-ui-ux-guidelines.md` (birincil), `docs/modules/challenges.md`, `docs/modules/checkins-review.md` §9, `docs/modules/leaderboard-penalties.md` §4, §8 |

---

## 1. Hedef

Uygulamanın görünümünü ve hareketlerini **Bilet** tasarımına geçirmek: her düello bir biniş kartıdır. Beş tasarım maketi (Vitrin, Bilet, Rota, Arena, Albüm) hazırlandı; kullanıcı 2026-12-30'da **Bilet'i seçti**. İstek: renkli, canlı, sıkıcı olmayan bir arayüz; animasyonlar da değişsin.

Aşamalar sırayla yapılır, her biri tek başına çalışır ve gösterilebilir durumdadır:

- **A. Temel ve ana sayfa:** tema, yazı tipi, alt çubuk, büyük bilet, bilet yığını, onay mührü
- **B. Düello:** kuponlu takvim, akış kartları, liderlik tablosu
- **C. Kanıt gönderme:** bilet biçimli form, koçanın yırtılması

**Kapsam dışı:** Yeni özellik, veri modeli, Security Rules ve Functions değişikliği. Giriş, ayarlar, bildirimler, sihirbaz, profil, arkadaşlar, hakem ve admin ekranlarının yerleşimi; bunlar yalnızca yeni temayı alır (D2). Diğer dört tasarım.

## 2. Bağlam

### 2.1 Maket

`docs/design/bilet/index.html` tarayıcıda açılır (yazı tipleri için internet gerekir). "Simülasyonu oynat" bütün akışı gösterir; "Onayla" ve "Reddet" kanıt gönderilince açılır. Ekran görüntüleri: [`ekranlar.png`](../design/bilet/ekranlar.png) (üst sıra açık, alt sıra koyu tema) ve [`akis.png`](../design/bilet/akis.png) (hareketlerin kareleri).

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

## 3. Prompt

```text
Sen kıdemli bir Flutter geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile geliştirilir.
Önce şu dosyaları oku:
  - AGENTS.md
  - docs/prompts/11-bilet-ui.md §2      (maket, renkler, tuzaklar, D1–D10)
  - docs/design/bilet/ekranlar.png ve akis.png  (görsel hedef; ikisine de bak)
  - docs/design/bilet/bilet.css ve bilet.js     (kesin ölçü, renk, süre)
  - docs/05-ui-ux-guidelines.md
  - docs/modules/checkins-review.md §9, docs/modules/leaderboard-penalties.md §4 ve §8

ÖNCE KARARLAR: §2.4'te onaylanmamış karar varsa kodlamadan önce hepsini bana tek seferde, sade
dille ve önerinle birlikte sor. Onaydan sonra kararları §2.4'e ve §2.5'teki dokümanlara işle.

GÖREV: Uygulamayı Bilet görünümüne geçir. Yalnızca presentation, tema, ARB ve assets değişir.
Repository, domain kuralları, firestore.rules ve functions/ DEĞİŞMEZ. Saf seçim kuralı (D4) domain'e
eklenebilir. Yeni paket ekleme. Yazı tipi dosyalarını indirmeden önce kaynağını ve boyutunu söyle,
onayımı al.

Aşamaları sırayla yap. Her aşamanın sonunda testler geçer, telefonda gösterilebilir ve ayrı
commit'tir. A bitince dur, sonucu göster; devam edip etmeyeceğimi sor.

A) Temel ve ana sayfa
   1. Tema: §2.1'deki renkler açık ve koyu ColorScheme olarak elle yazılır; StatusColors yenilenir.
      Zemin, ikinci kâğıt, kesik çizgi ve alt çubuk için tek bir ThemeExtension. Yazı tipleri.
      Kontrastı denetleyen bir test yaz: metin en az 4.5:1, iki temada.
   2. Ortak parçalar (core/widgets): çentikli bilet (gövde + koçan), delikli çizgi, mühür.
   3. Alt çubuk: NavigationBar kalır, görünümü değişir; rozetler ve anahtarlar aynı.
   4. Ana sayfa: üst alan, gün şeridi (D7), büyük bilet, bilet yığını, davet. TodayState'in dokuz
      durumunun hepsi, kısmi hata ve yükleme koçanda gösterilir. "Yanıtını bekleyenler" ve
      "İncelemen bekleniyor" kaybolmaz.
   5. Hareketler: açılış, onay ve ret mührü. ApprovalCelebration'ın koşullarını koru.

B) Düello
   6. Özet: 7'li sıralarda kupon takvim; güne dokununca kanıt açılır, bugünkü anlamlar korunur.
      Kanıt saatleri, hakem ve ceza kuralı bileti.
   7. Akış kartları ve liderlik tablosu; sıra değişimi hareketi. Cezalar'a giriş kalır.

C) Kanıt gönderme
   8. Form bilet biçimini alır; ek kanıt ve düzenleme aynı ekranı kullanır. Sunucu kabul edince
      koçan yırtılır, sonra ekran kapanır. Hata ve iptal davranışı değişmez.

HER AŞAMADA
- Loading / Error / Empty / Data durumlarının dördü de yeni görünümdedir.
- Azaltılmış harekette her şey doğrudan son hâlindedir. Hareket süresince dokunma engellenmez,
  açılış hareketi sekme değişiminde ve her yenilemede tekrar oynamaz.
- 320 dp genişlik, %200 yazı, TR ve EN, açık ve koyu temada taşma yok; bunun için widget testi yaz.
- Durum renk + ikon + metin; dokunma alanı en az 48 dp; ekran okuyucu metinleri korunur.
- Metinler ARB'den gelir (TR ve EN), aralıklar AppSpacing'den.
- §2.6 dışındaki bir testin beklentisi değişmek zorunda kalırsa dur ve sor.

SON OLARAK
- docs/05 ve modül dokümanları, bu dosyanın §7'si ve Durum alanı, docs/prompts/README.md.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] Yeni açık ve koyu tema, `StatusColors`, `assets/fonts/` ve lisans metni
- [x] Ortak bilet, delikli çizgi ve mühür widget'ları
- [x] Yeni ana sayfa ve alt çubuk (A)
- [x] Kupon takvim, akış kartları, liderlik tablosu (B)
- [x] Bilet biçimli kanıt formu ve yırtılma (C)
- [x] TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (§2.5)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] §2.6 dışında var olan hiçbir testin beklentisi değişmedi
- [x] `functions/`, `rules-tests/`, `firestore.rules`, `storage.rules` ve `data` katmanları değişmedi
- [x] Kontrast testi iki temada geçiyor
- [x] 320 dp, %200 yazı, TR/EN, açık/koyu testlerinde taşma yok
- [x] Azaltılmış harekette hiçbir hareket oynamıyor, her içerik görünür
- [x] Onay kutlaması ≤ 1,5 sn ve kanıt başına bir kez
- [x] Gerçek Android telefonda manuel akış, açık ve koyu temada (açıkta görülmeyenler §7.4'te):
  1. Ana sayfa açılır: bilet iner, koşucu bugünün gününde durur
  2. İki aktif düelloda süresi en az kalan, kanıt bekleyen büyük bilettir (D4)
  3. Kanıt gönderilir: koçan yırtılır, ana sayfada "Hakem incelemesi bekleniyor" görünür
  4. İnternet kapalıyken gönderilir: koçan yırtılmaz, fotoğraf ve not kalır
  5. Hakem onaylar, ana sayfa açıkken: mühür vurur, puan ve sıra değişir; yeniden açınca hareket tekrarlanmaz
  6. Hakem başka bir kanıtı reddeder: mühür ve itiraz süresi görünür, puan değişmez
  7. Takvimde bir güne dokununca o kanıt açılır
  8. Liderlikte sıra değişir: satır kayar
  9. Hareketler takılmaz (`flutter run --profile`)

## 6. Doğrulama Adımları

```bash
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --flavor dev -t lib/main_dev.dart --debug

# Sunucu ve kurallar değişmedi
git diff --stat main -- functions rules-tests firestore.rules storage.rules firestore.indexes.json
git diff --stat main -- 'lib/features/*/data'
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"

# Manuel (telefon bağlantısı için README "Başlarken")
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1
```

## 7. Sonuç ve Notlar

### 7.1 A aşaması (2026-12-30)

**Yapılanlar**

- Tema: elle yazılmış açık ve koyu renkler, `StatusColors`, `TicketColors` eklentisi, iki yazı tipi ve lisansları.
- Ortak parçalar: `ticket.dart`, `stamp.dart`, `rolling_number.dart` (`core/widgets`).
- Ana sayfa: gün şeridi, büyük bilet, bilet yığını, davet. Seçim kuralı (D4) saf Dart: `checkins/domain/services/ticket_order.dart`.
- Hareketler: açılış 1,9 sn, onay mührü 1,4 sn, ret mührü 0,95 sn. Açılışı tek bir saat yürütür. Bilet ve mühür kendi katmanında bir kez çizilir, her karede yalnızca yerleri değişir.

**Maketten ve prompt'tan sapmalar**

- Maketteki barkodun yerinde (D10) "Bugün" yazar.
- Yığındaki kanıt bekleyen bilette küçük bir kamera düğmesi var. Yoksa ikinci düellonun kanıtı ana sayfadan gönderilemezdi, bu bugün mümkündü.
- Büyük bilet yoksa gün şeridi de yoktur; gösterecek bir haftası olmaz.
- Mührün köşesi baştan boş durur ve bütün durumlar aynı yüksekliktedir. Yoksa karar gelince altındaki biletler 14 dp zıplıyordu.
- %200 yazıda mühür başlığın üstüne yeni bir satır açar; o boyutta karar gelince içerik aşağı kayar.
- `today_sections.dart` silindi, içeriği yeni ana sayfa dosyalarına geçti.

**Testler**

- `home_today_test.dart`: beklentiler aynı kaldı; büyük bilet yer kapladığı için iki test uzun ekranda çalışıyor (§2.6'da izinli).
- §2.6 dışında hiçbir testin beklentisi değişmedi.
- Yeni: kontrast, bilet sırası, ana sayfa (seçim, hareket, azaltılmış hareket, 320 dp × üç yazı boyutu × TR/EN × açık/koyu).

**Akıcılık ölçümü** (sanal telefon, profile derlemesi, örnek veri, 60 Hz)

| Hareket | Kare | Hazırlama (p90) | Çizim (en uzun) |
|---|---|---|---|
| Açılış, uygulama açıkken | 118 | 0,5 ms | 11 ms |
| Açılış, uygulama yeni açılırken (3 ölçüm) | 117–118 | 0,9 ms | 20–42 ms |
| Ret mührü | 57–59 | 0,4 ms | 31 ms |
| Onay mührü | 86 | 1,1 ms | 24 ms |

- Kare sayısı neredeyse hiç düşmedi. En çok yavaşlayan an, uygulamanın ilk açılışı.
- Ekran kaydı sürerken ve uygulama yeni kurulmuşken ilk açılışta bir kez 206 ms'lik takılma görüldü (108 kare). Kayıtsız üç açılışta tekrarlanmadı.
- Sanal telefon bilgisayarın ekran kartını kullanır. Bu sayılar gerçek telefon yerine geçmez.

**Doğrulama**

- `flutter analyze`: sorun yok. `dart format`: temiz. `flutter test`: 1146 test geçti.
- `functions/`, `rules-tests/`, kurallar ve `data` katmanları `main` ile aynı; `domain` temiz.
- Debug APK derlendi; ondan sonra yalnızca puan alanı ve dar ekran başlığı değişti. Son hâlin derlemesi CI'da doğrulanacak.

**Doğrulanmadı**

- Gerçek telefonda akış ve akıcılık (§5'in son maddesi): bağlı telefon yoktu.
- iOS: CI'da doğrulanacak.
- `functions/` ve `rules-tests/` değişmedi, testleri yerelde çalıştırılmadı; CI'da doğrulanacak.

### 7.2 B aşaması (2026-12-30)

**Yapılanlar**

- Özet: yedili kupon takvim, bugün kartı, kanıt saatleri + hakem + ceza bileti (`RulesTicket`), koşullar ve oyuncular. Hepsi mercan zeminde kâğıt kartlar.
- Akış: fotoğraf solda koçan gibi durur; kaçırılan günde fotoğraf yerine durum ikonu vardır. Aynı kart ana sayfada ve hakem kuyruğunda da kullanılır.
- Liderlik: tek kâğıtta tablo, kendi satırın lacivert. Cezalar'a giriş üstte kaldı.
- Hareketler (`core/widgets`): `Unfolding` kuponları ve satırları sırayla açar (~1 sn, ekran açıldığında bir kez). `SlidingColumn` sıra değişince satırı yeni yerine kaydırır (0,8 sn), puan ardından sayarak artar. İkisi de yalnızca çizimi değiştirir, yerleşim bir kez hesaplanır.

**Maketten ve prompt'tan sapmalar**

- Beş haftadan uzun düelloda takvim önce dört haftayı gösterir, "Bütün günler" ile açılır. Yoksa 90 günlük düelloda "Kanıt yükle" ekranın çok altında kalırdı.
- 320 dp genişlikte takvim günleri yaklaşık 41 dp enindedir (yükseklik 90 dp); yedi sütun 48 dp'ye sığmaz. 390 dp'de 48 dp'yi geçer.
- Takvim yazıları en çok %120 büyür. Gün ve durum ekran okuyucuya tam okunur.
- Takvimin altındaki açıklama satırı (Onaylandı, Kaçırıldı) çizilmedi; basılı tutunca günün durumu yazar.
- Dar ekranda dört haneli puan adın altına iner.

**Testler:** Var olan hiçbir test değişmedi (`leaderboard_screens_test.dart` dahil). Yeni: `duel_look_test.dart` (takvim, açılış, sıra kayması, azaltılmış hareket, 320 dp × üç yazı boyutu × TR/EN × açık/koyu). `flutter analyze` temiz, `flutter test`: 1168 test geçti.

**Doğrulanmadı:** Gerçek telefonda akıcılık. B aşamasının hareketleri sanal telefonda da ölçülmedi.

### 7.3 C aşaması (2026-12-30)

**Yapılanlar**

- Form tek bir bilet: gövdede düello, kalan süre, fotoğraflar ve not; koçanda kanıt saatleri, hata, yükleme yüzdesi, iptal ve "Gönder". Ek kanıt ve düzenleme aynı ekranı kullanır.
- İlk fotoğrafın yeri bütün genişliği kaplar (`PhotoGrid.isRoomy`). Ceza kanıtı formu eski düzeninde kaldı.
- Yırtılma (`core/widgets/tear_off_ticket.dart`): sunucu kabul edince koçan gevşer, kopar ve dönerek ekranın üstünden çıkar. Tek katman taşınır, yerleşim yeniden hesaplanmaz. Hatada ve iptalde oynamaz; geri tuşu beklemez; azaltılmış harekette form hemen kapanır.
- İniş (`home/presentation/landing_ticket.dart`): form kapanırken büyük biletin koçan yeri boş kalır, sonra "Hakem incelemesi bekleniyor" koçanı yukarıdan inip yerine oturur (0,5 sn, bir kez). Kanıt bekleyen başka düello varsa büyük bilet o olur (D4); gönderilen bilet yığına geçer ve iniş oynamaz.

**Maketten ve prompt'tan sapmalar**

- Ekran, koçan gözden kaybolunca (~0,9 sn) kapanmaya başlar; 1,1 sn'nin sonu beklenmez.
- "Kanıtın gönderildi" bildirimi yırtılmadan sonra çıkar; o sırada koçanda aynı yazı durur.
- Koçan ve "Gönder" klavye açıkken de görünür kalır. Yazı büyükse yer kalmadığı için bilet bütün olarak kayar.
- Başlık çubuğu `Scaffold.appBar` yerine gövdededir; koçan çubuğun önünden geçer. Büyük yazıda çubuğun altında kesilir.

**Testler:** Var olan hiçbir testin beklentisi değişmedi. Ortak yardımcı `settle()` (`challenge_app.dart`) 1 sn yerine 2,2 sn bekliyor, çünkü form artık yırtılmadan sonra kapanıyor. Yeni: `check_in_form_look_test.dart`. `flutter analyze` temiz, `flutter test`: 1189 test geçti. Android ve iOS derlemesi, `functions` ve `rules-tests` CI'da doğrulanır.

**O gün doğrulanmamıştı:** §5'teki manuel akış ve gerçek telefonda akıcılık. Sonuçları §7.4'te.

### 7.4 Gerçek telefonda deneme (2026-12-31)

**Ortam:** Infinix X6833B, Android 13, 120 Hz (kare başına 8,3 ms). `--profile` derlemesi, bilgisayardaki emulator'lara USB üzerinden bağlı, örnek veriyle. Telefon `adb` ile kullanıldı.

**Akış:** §5'teki dokuz adım koyu temada beklendiği gibi çalıştı. Açık temada iki aktif düello (2) ile takvimden kanıt açma (7) yinelenmedi; internetsiz gönderimde (4) koçan yırtılmadı ve aynı fotoğraf bağlantı gelince gönderildi, ama hata yazısı görülmedi. Ek olarak denenenler:

- İtiraz ve kabulü, ek kanıt isteği, hakemin incelemesi
- Yorum, tepki, cezalar, bildirimler, profil ve ayarlar
- Yeni düello oluşturma

Denenen ekranlarda taşma görülmedi. Puan ve sıra değişimi, reddin ardından kabul edilen itirazla görüldü. Satır kayması için Mert'in puanı test verisinde elle değiştirildi.

**Akıcılık** (`Flutter.Frame` olayları):

| Hareket | Tema | Ölçüm | Kare | 8,3 ms'yi aşan | Çizim ortancası | En uzun ara |
|---|---|---|---|---|---|---|
| Düello açılışı (takvim) | Koyu | 4 | 129–136 | 1–2 | 5,9–6,1 ms | 16–23 ms |
| Düello açılışı (takvim) | Açık | 1 | 129 | 2 | 5,8 ms | 20 ms |
| Özet kaydırma | Koyu | 5 | 185–188 | 0 | 3,3–3,7 ms | 17–108 ms |
| Özet kaydırma | Açık | 1 | 92 | 0 | 3,5 ms | 17 ms |
| Kanıt gönderimi: yırtılma ve iniş | Koyu | 2 | 210–216 | 10–23 | 5,6–6,1 ms | 19–21 ms |
| Kanıt gönderimi: yırtılma ve iniş | Açık | 1 | 221 | 17 | 6,2 ms | 83 ms |
| Onay mührü | Koyu | 3 | 165–166 | 5–13 | 4,4–4,7 ms | 19–25 ms |
| Onay mührü | Açık | 1 | 162 | 27 | 7,6 ms | 25 ms |
| Ret mührü | Koyu | 2 | 109–112 | 6–14 | 5,2–6,0 ms | 17–25 ms |
| Ret mührü | Açık | 1 | 118 | 21 | 6,8 ms | 25 ms |
| Liderlikte satır kayması | Koyu | 1 | 159 | 5 | 4,9 ms | 18 ms |
| Liderlikte satır kayması | Açık | 2 | 160 | 2 | 4,7 ms | 18–19 ms |

- Ana sayfanın açılışı koyu temada bir kez ölçüldü: 253 karenin 7'si gecikti, en uzun ara 24 ms.
- Kaydırmadaki 58 ve 108 ms'lik aralar büyük olasılıkla iki kaydırma arasındaki beklemedir; o ölçümlerde 8,3 ms'yi aşan kare yok.
- Açık temada gönderimdeki 83 ms'lik ara yırtılmadan yaklaşık 1 sn önce, form gönderirken oldu; yırtılma ve inişte en uzun ara 18 ms.
- **Koyu temanın ilk ölçümleri tabloda yok.** Düello açılışı, Özet kaydırma, gönderim ve ret mührü ilk ölçümde daha yavaştı (örneğin düello açılışında 109 karenin 46'sı 8,3 ms'yi aştı, gönderimde bir ara 266 ms sürdü). Nedeni bulunmadı, tekrarlarda görülmedi. Onay mührünün ilk ölçümü ekran görüntüsü alınırken, açık temadaki ilk gönderim ölçümü ekran kaydedilirken yapıldığı için sayılmadı.
- Mühürde her seferinde bir kare 20–28 ms sürüyor. Onay mühründe alınan iz, sürenin çoğunun büyüyüp küçülen yazının yeniden hazırlanmasına (`CreateGlyphAtlas`) gittiğini gösterdi. Kod değiştirilmedi.

**Denenmedi:** iPhone, 60 Hz telefon, gerçek (emulator olmayan) sunucu, telefonda %200 yazı.

**Gözlem:** Ayarlar'dan çıkış yapıp yeniden girince ana sayfa yerine Profil açılıyor, çünkü giriş kalınan adrese döner (`auth_redirect.dart`). Prompt 11'den önceki davranış, değiştirilmedi.

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-30 | İlk taslak: beş maketten Bilet seçildi. D1–D10 onay bekliyor |
| 2026-12-30 | D1–D10 önerildiği gibi onaylandı, A aşaması başladı |
| 2026-12-30 | A aşaması bitti; sonuçlar §7.1'de |
| 2026-12-30 | B aşaması bitti; sonuçlar §7.2'de |
| 2026-12-30 | C aşaması kodlandı; sonuçlar §7.3'te |
| 2026-12-31 | Gerçek telefonda denendi, tamamlandı; sonuçlar §7.4'te |
