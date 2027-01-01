# Prompt 11 — Bilet Arayüzü: Sonuç ve Notlar

[← Prompt 11](README.md)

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
