# Prompt 06 — Check-in ve Hakem İncelemesi

| Alan | Değer |
|---|---|
| Durum | 🔵 Çalıştırıldı; son commit'in CI'ı bekleniyor |
| Tarih | 2026-12-26 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 05 |
| Referans dokümanlar | `docs/modules/checkins-review.md` (birincil), `docs/modules/challenges.md`, `docs/02-functional-requirements.md` §4–5, `docs/04-database-design.md` §3.6–3.8, §5–6, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–5 |

---

## 1. Hedef

Aktif düelloda kanıttan karara kadar olan akışı Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Fotoğraflı kanıt yükleme, düzenleme, silme
- Hakem kuyruğu; onay, ret, ek kanıt isteme
- Ek kanıt, itiraz ve süresi dolan adımların kendiliğinden sonuçlanması
- Ana Sayfa'da bugünkü kanıt kartları; düelloda akış ve ilerleme takvimi
- Uygunsuz kanıtı bildirme (Prompt 04 D8 buraya bıraktı)
- Hesabı silinen hakemin yerine yenisi; hesap silinince kanıtların temizlenmesi
- Küçük düzeltme: kategori yokken çıkan yanıltıcı "Kategoriler yüklenemedi" mesajı

**Kapsam dışı:**
- `missed`, puan, seri, ceza, düellonun bitişi (Prompt 07)
- Yorum ve tepki (Prompt 08), bildirim ve hatırlatma (Prompt 09)
- Admin'e eskalasyon, yasaklanan hakem, dondurulmuş düelloda süre uzatma (Prompt 10)
- Onay animasyonu (docs/05 §6; seri alevi ile birlikte Prompt 07)
- Konum bilgisi (FR-CI-09), küçük resim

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

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/checkins-review.md     (birincil: BR-01…19, §5, §6.2, §8, §9, §11)
  - docs/prompts/06-checkins-review.md §2 (mevcut durum, tuzaklar, D1–D15)
  - docs/modules/challenges.md          (BR-02, BR-03, BR-08–11, BR-17–20, §8.4)
  - docs/02-functional-requirements.md  (§4–5)
  - docs/04-database-design.md          (§3.6–3.8, §5, §6)
  - docs/05-ui-ux-guidelines.md         (§3–§7)
  - docs/06-authentication-authorization.md (§2.2, §3–§6)
  - docs/prompts/03-database-rules.md §7 ve 05-challenges.md §7

GÖREV: docs/modules/checkins-review.md'yi uçtan uca uygula. missed, puan, seri, ceza, düello
bitişi, yorum, tepki ve bildirim YAZMA; bunlar için boş bölüm veya sekme de gösterme.

Sırayı koru: önce kurallar ve Functions (1–6), testleri geçtikten sonra uygulama (7–9).

1) Onaylanan kararları dokümanlara işle
   - docs/02 §4–5: FR-CI-01 (D9), FR-CI-05, FR-CI-06 (D7), FR-CI-07 (D2, D8),
     FR-RV-04 (D1, D3), FR-RV-06 (D5); durum makinesi modül §6.1 ile aynı olsun.
   - docs/03: §4.3 küçük resim (D14); §4.4 Function tablosu (onCheckInCreate ve onReviewCreate
     çıkar, yeni callable'lar girer).
   - docs/04: §2 "Yazan" sütunu (satır 6–8), §3.6–3.8 alanlar ve indeksler, §5 yazma
     sırası, §6 silme.
   - docs/05: S12–S15 satırları (D10), E7 (D6).
   - docs/06: §2.1 hakem satırı (D4), §2.2 dipnot 3, 5–11 ve 13, §3.1 madde 8–9, §3.2 isModerator,
     §3.3 satırları, §3.4, §3.5, §4 proofs satırı ve altındaki maddeler, §5.
   - modules/challenges: BR-09, BR-20, §6.2, §7, §8.4, §11 ve §13 (D4); §9 sihirbaz satırı (boş
     kategori listesi).
   - Modül dokümanının Durum alanını "Onaylandı" yap. Karar önerildiği gibi onaylanmadıysa önce
     modül dokümanını düzelt.

2) Security Rules ve testleri
   - dailyCheckIns ve checkInReviews: istemci yazması tamamen kapanır. proofMedia: yalnızca
     penalty_proof kuralı kalır. Okuma kuralları değişmez. Kullanılmayan yardımcıları sil.
   - isModerator'ın yetki verdiği yazmalar (penalties, comments) moderatorAccepted da ister;
     okuma için atanan hakemin mevcut hakkı değişmez (BR-17).
   - storage.rules proofs: istemci hiçbir dosyayı silemez; okuma yalnızca get olur, list
     kapanır (modül §5). create değişmez. Silme ve listeleme için ret testi yaz.
   - rules-tests: yalnızca bu değişiklikler yüzünden anlamı değişen testleri güncelle, hangilerini
     neden değiştirdiğini §7'ye yaz. Kapanan her yol için oyuncu, hakem ve admin ile ret testi;
     modül §5'teki her istemci sorgusu için izin ve ret testi. Diğer testler değişmeden geçmeli.
   - reports kuralı checkin hedefini zaten kabul ediyor; yalnızca testini ekle.
   - firestore.indexes.json: modül §5'teki dört bileşik indeks.

3) Functions: saf mantık (functions/src/domain, birim testli)
   - checkIn.ts: modül §6.2'nin tamamı, BR-13 süreleri, BR-05 hafta hesabı.
   - calendar.ts: bir anın, verilen saat diliminde gün içi dakikası. Yalnızca Intl; paket ekleme.

4) Functions: kanıt ve inceleme callable'ları — modül §8.4, §11
   - Mevcut callable düzenini kullan: handler (db, auth, data, now), hesap denetimi transaction
     içinde, sabit hata adları. Storage erişimi handler'a dışarıdan verilir ki testte
     değiştirilebilsin.
   - loadChallenge/saveMembership kullanma; yalnızca gereken dokümanları oku. Haftalık düelloda
     haftanın kanıtları aynı transaction'da sorgulanır.
   - proofMedia kaydı yalnızca create ile yazılır, silinen fotoğrafın kaydı removedAt ile kalır
     (modül §5). Başkasının mediaId'si ve silinmiş bir mediaId ile gönderim testleri yaz.
   - storagePath'i Function kurar. Dosyanın varlığı, türü ve boyutu Storage'dan okunur.
   - Yinelenen istek modül §11'deki gibi zararsızdır.
   - Durum, statusDeadline, lastReviewId ve checkInReviews kaydı tek applyDecision fonksiyonundan
     geçer; hakem kararı ve otomatik sonuç aynı yolu kullanır. Prompt 07 puanı buraya ekleyecek.
   - Silinen veya çıkarılan fotoğrafın dosyası transaction'dan sonra silinir. Dosya silinemezse
     istek başarısız sayılmaz, hata kaydedilir.
   - dailyChallengeTick: BR-13. Kanıt başına bir transaction, durum ve süre yeniden okunur;
     yalnızca active düellolar. Başlatma ve sonuçlandırma birbirini durdurmaz; bir kanıtın hatası
     diğerlerini durdurmaz ve sonunda bildirilir. Sayfalama, hatalı kayıtta takılmamalı.
   - onUserDelete: BR-18. TODO(prompt-06)'yı kaldır, prompt-09'u bırak. Bir adımın hatası
     diğerlerini durdurmaz düzenini koru. Silinen hesabın eşzamanlı gönderimi geride kayıt
     bırakmamalı.

5) Functions: yeni hakem (D4 onaylanmadıysa atla) — BR-17
   - replaceModerator; respondToInvite ve previewChallenge aktif düelloda YALNIZCA bekleyen
     hakem davetine açılır. Oyuncu daveti ve kod aktif düelloda kapalı kalır.
   - Yalnızca moderatorAccepted false iken. Var olan katılımcı kayıtları değişmez.
   - Bekleyen hakem daveti düellonun durumu ne olursa olsun reddedilebilir.
   - onUserDelete, active ve frozen düellodaki hakem için moderatorAccepted: false yazar.
   - membership.ts'teki pending davranışı değişmemeli; mevcut testleri aynen geçmeli.

6) Betikler
   - start-now: verilen pending düellonun ilk gününü, gün sayısını koruyarak düellonun saat
     diliminde bugüne çeker ve başlatır. FIRESTORE_EMULATOR_HOST yoksa durur; gerçek projeye
     yazacak bir seçeneği yoktur.
   - backend-e2e.mjs: gönder → ek kanıt iste → ekle → reddet → itiraz → kabul; tick ile otomatik
     onay; hesap silmede dosyaların da gittiği.

7) Domain ve data (Dart) — modül §8.1, §8.2
   - Yeni paket ekleme.
   - UI hangi eylemi göstereceğini yalnızca checkInActions'tan öğrenir.
   - Fotoğraf: hedef boyutu kendin hesapla, dönüşü (EXIF) uygula, üst veriyi bırakma. Yükleme
     ilerlemesi ve iptali; yeniden denemede modül §11'deki mediaId kuralı.
   - Kamera kapanırsa: modül §11'deki ortak okuyucu. lostAvatarProvider doğrudan
     retrieveLostData çağırmaz; mevcut avatar kurtarma testleri geçmeye devam etmeli.
   - Failure.checkIn(CheckInErrorCode). mapChallengeFailure ve completeProfile'ın davranışı
     değişmemeli.

8) Ekranlar — modül §8.3, §9
   - S12, S13, S14, S15; Ana Sayfa bölümleri; düello ekranında Özet ve Akış sekmeleri (yalnızca
     active ve frozen); D4 onaylandıysa yeni hakem kartı ve seçimi. Rotalar modül §8.3'teki gibi; ek kanıt, istenen
     kanıtın ID'siyle açılır.
   - S13'te "Bildir": mevcut ReportRepository ve report_dialog, targetType checkin.
   - /check-ins/:id/review, hakem olmayanı veya kendi kanıtını açanı detaya yönlendirir.
   - Bugün, düellonun saat dilimindedir; gün veya pencere değişince ekran kendiliğinden yenilenir.
   - "Yalnızca kamera" düelloda galeri seçeneği hiç görünmez.
   - Karar düğmelerinden biri işlerken hepsi kapanır.
   - Bütün akışlar oturumdaki uid'e bağlıdır; çıkışta kapanır ve bellekteki fotoğraflar silinir.
   - Kategori adımı: yükleme hatası ile boş liste ayrılır. Boş listede "Henüz kategori yok"
     yazar. wizard_test.dart içindeki "categories: loading, error with retry, none" testinin
     "none" bölümü buna göre değişir.
   - Her ekran Loading / Error / Empty / Data. Metinler app_tr.arb + app_en.arb. %200 yazı
     boyutunda taşma olmamalı.

9) Testler
   - Modül §12'deki plan. §6.2, BR-13, BR-17, BR-18 ve §9.1 tablolarının her satırı test edilir.
   - 12, 24 ve 48 saat sınırları handler'a verilen now ile, sınırın iki yanında denenir.
   - Eşzamanlılık, emulator'da: hakem ile zamanlayıcı, ek kanıt ile zamanlayıcı, düzenleme ile
     karar, aynı günün iki gönderimi.
   - Dart ve TS aynı gün, pencere ve hafta örnekleriyle sınanır.

10) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md, README (proje durumu; "Başlarken"e
     start-now).
   - Prompt 07 ve sonrasına bırakılanları §7'de listele. En az şunlar: açık kanıt varken düello
     bitmemeli; itiraz süresi dolmadan ret kesin sayılmaz; haftalık hedeften fazlası sayılmaz;
     applyDecision'dan önce sonuçlanmış kanıtların puanı; biten düelloda bekleyen hakem daveti;
     onay animasyonu (docs/05 §6).

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme.
- Kullanıcıya ham Firebase hatası gösterme. Analitiğe ve loglara not, gerekçe, dosya yolu veya
  kimlik yazma; Function loglarında yalnızca doküman ID'si olabilir.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme,
  deploy etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `functions/src/domain/checkIn.ts`, 7 yeni callable (D4 onaylanmazsa 6), genişletilmiş `dailyChallengeTick` ve `onUserDelete`
- [x] `functions/scripts/`: `start-now`, genişletilmiş `backend-e2e.mjs`
- [x] `lib/features/checkins/` ve `lib/features/reviews/`
- [x] Ana Sayfa kartları, düelloda Özet ve Akış, S12–S15, yeni rotalar
- [x] Sihirbazda boş kategori mesajı
- [x] TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (madde 1 ve 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Modül §6.2, BR-13, BR-17, BR-18 ve §9.1'in her satırı test edilmiş
- [x] İstemci `dailyCheckIns` ve `checkInReviews`'a hiçbir şey yazamıyor; gönderilmiş bir fotoğrafı silemiyor veya değiştiremiyor
- [x] Hakem ile zamanlayıcı aynı kanıta aynı anda karar verince tam bir kayıt oluşuyor
- [x] Yüklenen fotoğrafın uzun kenarı en çok 1920 piksel, konum bilgisi yok
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. Hesaplar: A sahip-oyuncu, B oyuncu, H hakem, Y düelloda olmayan. B, H ve Y, A'nın arkadaşı:
  1. A düelloyu kurar, B ve H kabul eder; `start-now` ile düello bugün başlar, Ana Sayfa'da "Kanıt yükle" kartı belirir
  2. A kamerayla bir, galeriden bir fotoğraf ve not gönderir; ilerleme görünür, kart "inceleme bekleniyor" olur
  3. A notu düzenler; sonra kanıtı silip yenisini gönderir
  4. `adb reverse --remove-all` ile bağlantı kesilir (USB'de uçak modu yetmez). B göndermeyi dener: ağ hatası görür, fotoğraf ve not durur; portlar yeniden bağlanınca gönderir
  5. H kuyrukta ikisini görür; A'dan ek kanıt ister, B'yi gerekçeyle reddeder
  6. A ek kanıt ekler, kanıt kuyruğa döner; H onaylar
  7. B gerekçeyi okur, itiraz eder; H itirazı reddeder; B'de yeniden itiraz düğmesi yoktur
  8. Akışta, takvimde ve karar geçmişinde sonuçlar doğru görünür
  9. "Yalnızca kamera" ve "not zorunlu" ikinci düello (A, B, H) `start-now` ile başlar; galeri görünmez, notsuz gönderilemez. A bir kanıt gönderir, karar verilmez
  10. `tick` 49 saat sonrasıyla çalıştırılır: A'nın kanıtı "otomatik onaylandı" olur
  11. Aynı düelloda B kanıt gönderir; H hesabını siler; A, Y'yi hakemliğe çağırır; Y kabul edip B'nin kanıtını kuyrukta görür (D4 onaylandıysa)
  12. B hesabını siler; akışta sonuçlanmış kanıtı "Silinmiş kullanıcı" ve fotoğrafsız görünür
- [ ] CI'daki tüm job'lar geçiyor

## 6. Doğrulama Adımları

```bash
# Flutter
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --flavor dev -t lib/main_dev.dart --debug

# Security Rules ve Functions (Java 25+)
(cd rules-tests && npm ci && npx tsc --noEmit -p . && npm run test:emulator)
(cd functions && npm ci && npm run lint && npm run build && npm test && npm run test:emulator && npm run test:e2e)

# Uçtan uca (manuel; telefon bağlantısı için README "Başlarken")
npx firebase-tools emulators:start --project demo-vow
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories)
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run start-now -- --challenge <düello ID>)
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at <49 saat sonrası>)

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayanlar: zamanlayıcının gerçekten 15 dakikada bir çalışması, bileşik indeksler ve Functions'ın Storage'a gerçek projedeki erişim izni. Üçü de ilk gerçek projede denenmelidir. iOS'ta kamera yalnızca bir Mac'le denenebilir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, iki bağımsız inceleme ve gerçek telefondaki manuel akış tamam. Son commit'in CI'ı bekleniyor.

D1–D15 kararlarının tamamı 2026-12-26'da önerildiği gibi onaylandı.

### Doğrulananlar
2026-12-26:
- `0a93b6a`: `flutter analyze` ve `dart format` temiz; `flutter test` 725/725. Android dev derlemesi geçti ve telefona kuruldu.
- Security Rules: 507/507. Functions: birim 255/255, emulator 211/211, `test:e2e` geçti.
- **Eşzamanlılık (emulator'da):** aynı günün iki gönderimi; düzenleme ile karar; hakem, oyuncu ve zamanlayıcı; ek kanıt ile zamanlayıcı. Her birinde yalnızca biri kazanıyor. Hesap silinirken gelen gönderim geride kayıt bırakmıyor.
- **Fotoğraf:** hedef boyut, dönüş ve üst verinin silinmesi testli. Kamera açıkken kapanan uygulamanın fotoğrafı yalnızca istendiği yere gidiyor.
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.

**Manuel akış (§5, 12 adım), 2026-12-26:** Android 13 telefon (Infinix Note 30), USB ile bilgisayardaki emulator'lara bağlı. Hepsi beklendiği gibi sonuçlandı; sunucudaki kayıtlar her adımda ayrıca denetlendi.
- Kameradan 1440×1920 (292 KB), galeriden 738×1600 (90 KB) fotoğraf yüklendi; ikisinde de EXIF ve konum yok.
- Bağlantı kesikken gönderim yaklaşık 30 saniyede ağ hatası verdi; fotoğraf ve not kaldı, bağlantı gelince aynı formdan gönderildi.
- 1.–8. adımları kullanıcı telefonda yaptı. 9.–12. adımlarda ekranlar telefonda, bilgisayardan kumandayla denetlendi.
- **Betikle yapılanlar:** dört hesap ve arkadaşlıkları; B ve H'nin davet kabulü; ikinci düellonun kurulması; 9. ve 11. adımdaki kanıt gönderimleri; H ve B'nin hesaplarının silinmesi.

Emulator testleri, 8080 portu başka bir projede kullanıldığı için geçici olarak başka portlarda çalıştırıldı; testler ve komutlar aynıdır.

### Doğrulanmayanlar
- [ ] Telefonda denenmeyenler: yüklemeyi iptal etme, kamera açıkken Android'in uygulamayı kapatması, "yalnızca kamera" düellosunda çekilen fotoğrafı gönderme, TalkBack ile kullanım. İlk ikisi otomatik testlerde var.
- [ ] iOS'ta kamera ve galeri: CI yalnızca derler.
- [ ] Zamanlayıcının 15 dakikada bir çalışması, bileşik indeksler ve Functions'ın Storage'a erişim izni: ilk gerçek projede denenmeli.

### Bulunan ve düzeltilen hatalar
- **Sunucu incelemesi:** Başlamamış düellodan ayrılan kişinin kaydı silindiği için, oraya yüklediği dosyaları hesap silme bulamıyordu. Artık ayrılınca siliniyor.
- **Arayüz incelemesi (11 bulgu, hepsi düzeltildi ve testli):**
  - Kaydedilen ama yanıtı kaybolan gönderimden sonra form kilitleniyordu. Artık gönderilen içerik sunucuda görülünce form kendiliğinden kapanır.
  - "Çıkılsın mı?" sorusu açıkken gönderim bitince form yerine soru kapanıyordu.
  - Yanıtı kaybolan düzenlemeden sonra yapılan yeni değişiklik hep reddediliyordu; düzenleme fotoğraf eklediyse fotoğraf ikinci kez gönderiliyordu.
  - İlk fotoğraf açılamayınca nedeni yazmıyordu.
  - Kurtarılan fotoğraf hazırlanırken form gönderilebiliyordu.
  - Çıkışta fotoğraflar, biri yeniden isteyene kadar bellekte kalıyordu.
  - Akış günlere göre gruplanmıyordu; boşken yenilenemiyordu; geç gelen sayfa yenilenmiş listeyi eskisiyle değiştirebiliyordu.
  - Dondurulmuş düelloda akış "Sonuçlanıyor" diyordu.
  - İngilizcede "1 check-ins waiting" yazıyordu.

- **Manuel akış:** Karar ekranında not ve itiraz gerekçesi fotoğrafın altında, düğmelerin arkasında kalıyordu; hakem görmeden karar verebilirdi. Artık fotoğrafın üstünde. Kanıt fotoğrafı düğmesinin ekran okuyucuda adı yoktu, eklendi.

### Kararlar ve sapmalar
- **Değişen Rules testleri (D12):** 640 test 507'ye indi, çünkü kapanan yolların ayrıntı testleri anlamsızlaştı.

| Dosya | Değişiklik |
|---|---|
| `checkins-media.test.ts` | Yeniden yazıldı: hiçbir istemci kanıt yazamaz; üyelerin sorguları |
| `reviews.test.ts` | Hakem kararı istemciden yazılamaz |
| `storage.test.ts` | Kimse dosya silemez, klasör listelenemez |
| `banned-users.test.ts` | Artık herkese kapalı olan silme denemelerinin yerini okuma denemeleri aldı |
| `penalties.test.ts` | Fotoğraf kaydı sınırları buraya taşındı; hakemliği kabul etmemiş kişi ceza affedemez |
| `social.test.ts` | Hakemliği kabul etmemiş kişi yorum gizleyemez |

- **Saat:** Sıradaki sınıra kurulan zamanlayıcı yerine dakikada bir yenilenen ortak saat kullanıldı. Kalan süreler de aynı yerden güncellenir (modül §8.3).
- **Analitik:** `checkin_reported` olayı eklendi (modül §10).
- **Davet reddi:** Düello artık açık değilse de bekleyen hakem daveti önizleme ekranından reddedilebilir (BR-17).

### CI
`0383dcc` commit'inde 7 job'ın hepsi geçti: Flutter, Android, iOS (dev, staging, prod), Functions, Security Rules. Manuel akıştan sonraki düzeltmenin CI'ı bekleniyor.

### Sonraki prompt'lara kalanlar
- **Prompt 07:**
  - Açık kanıt (`pending_review`, `needs_more_proof`, `appealed`) varken düello bitmemeli.
  - İtiraz süresi dolmadan ret kesin sayılmaz.
  - Haftalık hedeften fazlası sayılmaz (BR-05).
  - Puan `applyDecision`'a eklenir. Prompt 07'den önce sonuçlanmış kanıtların puanı ayrıca hesaplanmalı.
  - Biten düelloda bekleyen hakem davetine ne olacağı belirlenmeli.
  - Onay animasyonu (docs/05 §6).
- **Prompt 09:** Hatırlatma, karar, ek kanıt, itiraz ve yeni hakem bildirimleri. `onUserDelete` içindeki `TODO(prompt-09)`.
- **Prompt 10:** İkinci retten sonra admin'e başvuru (D5), yasaklanan hakem, dondurulmuş düelloda sürelerin uzatılması, bildirilen kanıtların incelenmesi.
- **Gerçek projede:** Küçük resim gerekip gerekmediği (D14) ve gönderilmeden kalan dosyaların temizliği (modül §13).

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-26 | İlk sürüm: modül dokümanı ve onay bekleyen kararlarla (D1–D15) birlikte yazıldı; dört bağımsız incelemenin bulguları işlendi |
| 2026-12-26 | D1–D15 onaylandı, kararlar docs/02–06'ya işlendi |
| 2026-12-26 | Uygulandı; iki bağımsız incelemenin bulguları düzeltildi |
| 2026-12-26 | Gerçek telefonda manuel akış yapıldı, karar ekranı düzeltildi |
