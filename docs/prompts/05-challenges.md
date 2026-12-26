# Prompt 05 — Düellolar

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-24 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 04 |
| Referans dokümanlar | `docs/modules/challenges.md` (birincil), `docs/02-functional-requirements.md` §3, `docs/04-database-design.md` §3.3–3.5, §3.16, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–3, §5 |

---

## 1. Hedef

Düelloyu kurulumdan başlangıcına kadar Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Oluşturma sihirbazı, taslak, yayınlama, düzenleme, iptal
- Hakem atama, arkadaş daveti, kodla katılma, önizleme, ayrılma, çıkarma
- Başlangıç anında otomatik başlama veya iptal
- Düellolar sekmesi, (+) butonu, düello özeti, Ana Sayfa'da düello bölümü, ortak düellolar
- `userSnapshot` güncellemesi ve hesap silinince düello kayıtlarının temizlenmesi
- Başlangıç kategorileri

**Kapsam dışı:**
- Check-in, akış, ilerleme takvimi (Prompt 06)
- Düellonun bitişi, puan, liderlik, ceza, "kusursuz düello" (Prompt 07)
- Bildirim gönderimi (Prompt 09), admin ekranları (Prompt 10)
- Şablonlar (FR-CH-12), ceza katlanması (FR-SC-04), deep link

## 2. Bağlam

### 2.1 Mevcut durum

- **Kurallar:** `challenges`, `challengeParticipants`, `challengeInvites` ve `challengeCategories` kuralları Prompt 03'te yazıldı. İstemciye şu yazmalar açık: taslak oluşturma, taslak ve bekleyen düelloyu düzenleme, `draft→pending`, iptal, davet oluşturma/yanıtlama/silme, ayrılma. D1 bunların çoğunu kapatır.
- **Prompt 03 §7'nin bıraktıkları:** `inviteCode`, `participantCount`, katılımcı kayıtları, hakem kabulü, kesin gün hesabı, davetli için önizleme, tekrar gönderilen davetler.
- **Prompt 04'ün bıraktıkları:** Düellolar sekmesi ve (+), ortak düellolar, snapshot güncellemesi. `onUserDelete` içinde `TODO(prompt-05)` var.
- **İstemci:** `features/challenges` boş. `HomeScreen` yer tutucu. `AppShell` üç sekmeli. Arkadaş listesi `usersByRelationProvider`'da hazır.
- **Functions:** `completeProfile`, `onUserCreate`, `onUserDelete` var; Firestore trigger'ı veya zamanlanmış Function yok.
- **Yeniden kullanılacaklar:** `onlineWrite`, `serverConfirmed`, `asyncFromResult`, `ServerFieldError`, `validateAndFocus`, `SubmitButton`, `showTimezonePicker`, `confirm_dialog`, `UserAvatar`, `UserTile`, `Skeleton`, `AppErrorView`, `AppEmptyView`; testlerde `pumpScreen`, `fakeOverrides`, `rules-tests/test/helpers/world.ts`.

### 2.2 Dikkat edilecek noktalar

- **Kategori yoksa düello kurulamaz.** Kural aktif bir kategori ister, yönetim ekranı ise Prompt 10'dadır. Bu yüzden seed betiği gerekir.
- **Emulator zamanlanmış Function'ı çalıştırmaz** (firebase-tools 16.0.1 kaynağında ve bu yapılandırmada: Pub/Sub emulator'ı olmadan yok sayılıyor). Tick mantığı `handler(db, now)` olarak yazılır ve betikle tetiklenir.
- **En erken başlangıç yarındır**, yani manuel denemede beklenemez. Betik `now` değerini dışarıdan alır.
- **`endDate` hariç sınırdır.** `startDate + 90 gün`, yaz saatiyle en çok 2161 saat eder ve mevcut kuralın sınırına (90 × 24 + 1) sığar.
- **Gün başlangıcı paketsiz doğrulanır:** `gün(t) != gün(t − 1 ms)`. İstanbul, Berlin, Santiago, Kahire ve Katmandu ile denendi; saat geçişlerinde de doğru.
- **`memberIds` sorgusu kanıtlanabiliyor.** Emulator'da denendi: üye `array-contains` + `status in` + `orderBy startDate` ile listeliyor, üye olmayan başkasının uid'iyle listeleyemiyor. Taslaklarda alan olmadığı için kural koşulu öteki seçeneklerle `||` içinde kalmalı.
- **Sahibin davet sorgusu `inviterId == uid` içermeli.** Yalnızca `challengeId` ile yapılan sorgu reddedildi.
- **Olmayan `challenges` ve `challengeInvites` dokümanını okumak `permission-denied` verir**, "yok" değil. `onlineWrite` yazmadan önce bir doküman okur; ilk taslakta düellonun kendisi verilirse kayıt her zaman reddedilir. Dart testleri bunu göstermez, çünkü `fake_cloud_firestore` kuralları uygulamaz.
- **Kurallar modülden gevşektir.** `validSettings`; haftada 7 günü, `escalation: true`'yu ve geçersiz saat dilimi adını kabul ediyor. Değiştirilmiş bir istemci böyle bir taslak yazabilir; yayınlarken sunucu hepsini yeniden doğrular.
- **(+) bir sekme değildir.** `NavigationBar` beş öğeli, `StatefulShellRoute` dört dallı olur; dizin eşlemesi kayar.
- **Rota sırası:** `/challenges/new`, `/challenges/:id`'den önce gelmelidir.
- **Saat dilimi paketi yok.** `flutter_timezone` yalnızca adları verir; dönüşüm için `timezone` paketi gerekir (Dart'tır, domain'de kullanılabilir).
- **Callable hataları:** `completeProfile`, hata kodlarını kendi içinde çeviriyor. Yeni callable'lar aynı yolu ortak bir çeviriciyle kullanmalı.
- **Deep link tuzağı (şimdi yapılmayacak, D11):** `vow://join/ABC123` adresinde `join` yol değil host'tur ve `auth_redirect.dart` içindeki `_isSafe` şemalı adresi reddeder; giriş gerektiğinde bağlantı kaybolur.

### 2.3 Kararlar (D1–D14 önerildiği gibi onaylandı, 2026-12-24)

**Ürün davranışını etkileyenler**

| # | Konu | Neden soruluyor | Öneri |
|---|---|---|---|
| D3 | Düelloyu kim başlatır? | Yol haritası `dailyChallengeTick`'i Prompt 07'ye koyuyor; o zamana kadar aktif düello olmaz ve Prompt 06 denenemez | Yalnızca **başlatma adımı** bu prompt'a alınır, bitiş 07'de kalır. docs/03'teki saatlik çalışma **15 dakikaya** iner: saat farkı yarım veya çeyrek olan bölgelerde de düello zamanında başlar. |
| D4 | Tarih sınırları | `endDate`'in anlamı, bugün başlama ve en geç başlangıç dokümanda yok | `endDate`, son günün ertesinin başlangıcıdır. İlk gün en erken yarın, en geç 90 gün sonradır. |
| D5 | Kim davet edilebilir ve hakem olabilir? | FR-CH-08 "arkadaş daveti" diyor, kural herkese izin veriyor | Yalnızca **arkadaşlar**. Arkadaş olmayan kodla katılır. Hakem, sahibin kendisi veya bir arkadaşıdır. |
| D6 | Tekrar tekrar davet | Prompt 03 bu sınırı buraya bıraktı | Reddedilen davet aynı rol için yeniden gönderilemez. Bir kişiye bir düelloda en fazla 3 davet gider. |
| D7 | Katılanlar varken şartları değiştirme | FR-CH-09 düzenlemeye izin veriyor; katılan kişi farklı bir ceza kabul etmiş olabilir | Serbest. Katılanlara "Şartlar değişti" bandı gösterilir, yeniden onay istenmez, isteyen ayrılır. |
| D8 | Kim sayılır, kim ayrılabilir? | FR-CH-07'deki 2–20 sınırının hakemi kapsayıp kapsamadığı ve sahibin ayrılması belirsiz | Yalnızca **oynayanlar** sayılır. Sahip oyuncudur (hakem değilse). Sahip başlamadan ayrılamaz, iptal eder; başladıktan sonra ayrılabilir. Başlamadan ayrılan oyuncunun kaydı silinir; FR-CH-11'deki "ayrıldı" yalnızca başladıktan sonrası içindir. |
| D9 | Oyuncu-hakem modu | Yalnızca iki kişiyle düello ancak bu modla kurulabilir; ama hakemin kendi kanıtlarını kimse incelemez, 48 saatte otomatik onaylanır | Mod **sunulur**, varsayılan kapalıdır ve sihirbaz bu sonucu açıkça yazar. |
| D10 | Haftalık sıklık | Yarım haftada hedefin nasıl sayılacağı belirsiz | Haftalık düello **tam hafta** sürer (7–84 gün), haftalar ilk günden sayılır. |
| D11 | Kodun biçimi ve paylaşımı | FR-CH-08 "6 haneli" diyor, docs/05 `ABC123` yazıyor. `https` bağlantısı alan adı ister; `vow://` bağlantıları mesajlaşma uygulamalarında genelde tıklanamaz | 6 karakter harf + rakam, karışan karakterler yok. Kod **paylaşım menüsüyle metin olarak** gönderilir. Deep link, alan adı alınınca ayrı bir prompt olur. |
| D12 | Başlangıç kategorileri | Liste hiçbir dokümanda yok | Spor, Yürüyüş, Okuma, Erken Kalkma, Beslenme, Su İçme, Ders, Meditasyon, Diğer. TR + EN adlarla, seed betiğiyle eklenir. |
| D13 | Ana Sayfa | Prompt 04 yer tutucu bıraktı | Bekleyen davetler ile aktif ve yaklaşan düellolar gösterilir. Check-in kartları 06'da gelir. Düello özetinde akış ve liderlik için boş sekme gösterilmez. |
| D14 | Hesabı silinen sahip veya hakem | docs/04 §6 yalnızca anonimleştirmeyi yazıyor | Sahibin bekleyen düellosu iptal olur. Aktif düello, sahibi veya hakemi silinse de sürer; hakemsiz kanıtlar 48 saatte onaylanır. Ayrıntı: modül BR-20. |

**Teknik**

| # | Konu | Neden soruluyor | Öneri |
|---|---|---|---|
| D1 | Yayınladıktan sonra kim yazar? | Prompt 03 kuralları davet kabulünü ve düzenlemeyi istemciye açtı. Kapasite, kod, katılımcı kaydı ve hakem kabulü ayrı ayrı yazılırsa kullanıcı "kabul edildi" görüp yer bulamayabilir | **Taslağı istemci, sonrasını callable yazar;** her işlem tek transaction'dır. Kapanan kurallar: `draft→pending`, bekleyen düelloyu düzenleme (iptal hariç), bütün davet yazmaları, ayrılma. *Alternatif:* kurallar kalır, trigger'lar sonradan düzeltir; daha az callable ama çelişkili ara durumlar. |
| D2 | "Düellolarım" listesi | Üyelik ayrı koleksiyonda; liste için önce katılımcı kayıtları, sonra her düello tek tek okunmalı | `challenges.memberIds` eklenir, yalnızca Function yazar. Tek canlı sorgu yeter; ortak düellolar da buradan bulunur. *Alternatif:* yeni alan yok, düello sayısı kadar ek okuma. |

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/challenges.md          (birincil: BR-01…20, §5 sorgular, §6 tablolar, §8, §11)
  - docs/prompts/05-challenges.md §2    (mevcut durum, tuzaklar, D1–D14)
  - docs/02-functional-requirements.md  (§3)
  - docs/04-database-design.md          (§3.3–3.5, §3.16, §6)
  - docs/05-ui-ux-guidelines.md         (§3–§7)
  - docs/06-authentication-authorization.md (§2.2, §3, §5)
  - docs/prompts/03-database-rules.md §7 ve 04-profile-friends.md §7

GÖREV: docs/modules/challenges.md'yi uçtan uca uygula. Check-in, puan, düello bitişi ve
bildirim gönderimi YAZMA; bunlar için boş bölüm veya sekme de gösterme.

Sırayı koru: önce kurallar ve Functions (1–5), testleri geçtikten sonra uygulama (6–9).

1) Kararları dokümanlara işle
   - Onaylanan D1–D14'ü yaz: docs/02 §3 (D4, D5, D8, D10, D11), docs/03 (§2 paketler, §4.2
     sayfalama istisnası, §4.4 Function tablosu), docs/04 (§2 özet, §3.3, §3.5, §3.16, §6; yeni
     inviteCodes), docs/05 (§3 rotalar, §4.1 alt çubuk, §4.3 deep link ertelendi), docs/06
     (§2.2 ayrılma satırı ve dipnot 2–5, §3.3, §5). Yol haritasında 07'nin kapsamını D3'e göre düzelt.
     Modül dokümanının Durum alanını "Onaylandı" yap.

2) Security Rules ve testleri
   - challenges read: uid() in resource.data.memberIds seçeneğini ekle; mevcutları koru.
   - challenges update (sahip): ayarlar yalnızca draft iken; draft→cancelled. pending iken
     yalnızca status + updatedAt ile pending→cancelled. draft→pending istemciye kapanır.
     Admin geçişleri değişmez.
   - challengeParticipants ve challengeInvites: istemci yazması tamamen kapanır, okuma
     kuralları değişmez. Kullanılmayan yardımcıları sil.
   - inviteCodes: herkese kapalı (varsayılan ret); testini yaz.
   - rules-tests: yalnızca D1 yüzünden anlamı değişen testleri güncelle, hangilerini neden
     değiştirdiğini §7'ye yaz. Kapanan her yol için ret testi; memberIds sorguları için izin ve
     ret testi. Diğer testler değişmeden geçmeli.

3) Functions: ortak mantık (functions/src/domain, saf ve birim testli)
   - calendar.ts: dayKeyOf(ms, tz), startOfDay(dayKey, tz), dayCount. Yalnızca Intl; paket ekleme.
     dayKey biçimi yyyyMMdd'dir (docs/04 §1).
   - challengeSettings.ts: BR-01–04. validSettings'ten gevşek olamaz; BR daha darsa BR geçerlidir
     (ör. haftada 1–6 gün, tam hafta). Bunun için kuralı değiştirme.
     Uzunluklar UTF-16 birimiyle sayılır (Prompt 04 §7).
   - membership.ts: participantCount, memberIds ve modül §6.3'teki hakem değişikliği tablosu.
   - inviteCode.ts: crypto.randomInt ile üretim, normalleştirme.

4) Functions: callable, trigger, zamanlayıcı — modül §8.4, §11
   - Hepsi europe-west1, App Check completeProfile'daki gibi. Handler'lar (db, auth, data, now)
     alır; böylece emulator testinden doğrudan çağrılır.
   - Çağıranın hesabı transaction içinde denetlenir. Hata mesajları modül §11'deki sabit adlar.
   - Kapasite, participantCount alanına değil transaction içinde okunan katılımcılara göre
     denetlenir; participantCount ve memberIds aynı transaction'da yazılır.
   - publishChallenge ve updateChallenge bütün ayarları yeniden doğrular; istemciye güvenme.
   - Kod çakışırsa yeniden üretilir (en fazla 5 deneme).
   - previewChallenge yalnızca izin verilen alanları döner; engelli, olmayan ve kapanmış kod
     aynı hatayı verir.
   - dailyChallengeTick: her 15 dakikada; BR-17. Düello başına bir transaction, durum yeniden
     okunur; biri hata verirse diğerleri sürer ve Function sonunda hata bildirir. İki kez
     çalışması challengesJoined'ı iki kez artırmaz.
   - onChallengeStatusChange: BR-18. onUserUpdate: BR-19; yalnızca ad, kullanıcı adı veya avatar
     değiştiyse çalışır.
   - onUserDelete: BR-20. TODO(prompt-05)'i kaldır, diğerlerini bırak. Mevcut "bir adımın hatası
     diğerlerini durdurmaz" düzenini koru.
   - firestore.indexes.json: modül §5'teki üç bileşik indeks.

5) Betikler (functions/scripts, npm komutlarıyla)
   - seed-categories: D12 listesi; var olan kategorinin üzerine yazmaz. suggestedRules boş liste.
   - run-tick: dailyChallengeTick mantığını --at <ISO zaman> ile çalıştırır.
   - İkisi de FIRESTORE_EMULATOR_HOST yoksa durur; gerçek projeye yalnızca seed-categories,
     açıkça verilen --project ile yazabilir.
   - backend-e2e.mjs: yayınla → davet → kabul → kodla katıl → tick → active; ardından hesap silme.

6) Domain ve data (Dart) — modül §8.1, §8.2
   - Paketler: timezone (bütün bölgeleri içeren veri seti) ve share_plus. Başka paket ekleme.
   - Domain saf Dart. UI hangi eylemi göstereceğini yalnızca allowedActions'tan öğrenir.
   - Taslak: düello ID'si sihirbaz açılınca bir kez üretilir. Yazma ve iptal onlineWrite ile;
     ilk kayıtta okunan doküman users/{uid}'dir (ReportRepositoryImpl gibi). Tekrar deneme modül
     §11'deki üç duruma göre işler.
     Yazılan alan kümesi firestore.rules'taki hasFields ile birebir aynı olmalı.
   - Failure.challenge(ChallengeErrorCode) ve callable'lar için ortak hata çevirici;
     completeProfile'ın davranışı değişmemeli. Hata, varsa alan veya kişi bilgisini de taşır (§11).

7) Ekranlar — modül §8.3, §9
   - AppShell: beş öğe, dört dal; (+) alt sayfa açar, seçili sekmeyi değiştirmez. Düellolar'da
     davet rozeti. Mevcut nav-* anahtarları korunur.
   - Sihirbaz: her adım kendi alanlarını doğrular; geri dönünce girilenler durur; değişiklik
     varken çıkış onay ister. Sunucu bir alanı reddederse o adıma dönülür.
   - Oyuncu-hakem seçeneğinin yanında 48 saat uyarısı (BR-10).
   - Düello özeti: başlama koşulları (startBlockers), iptal nedeni, "Şartlar değişti" bandı,
     §6.2'ye göre eylemler, kod ve paylaşma.
   - Önizleme ekranı kod ve davet için ortaktır; termsVersion'ı yanıtla birlikte gönderir.
   - Ana Sayfa düello bölümü ve S19'da ortak düellolar (yoksa bölüm gösterilmez).
   - Saatler düello saat diliminde, farklıysa yanında yerel karşılığıyla.
   - Her ekran Loading / Error / Empty / Data. Metinler app_tr.arb + app_en.arb. %200 yazı
     boyutunda taşma olmamalı.

8) Oturum
   - Bütün düello akışları oturumdaki uid'e bağlıdır; çıkışta kapanır, önceki kullanıcının
     düelloları bir an bile görünmez. Üyelik biterken gelen permission-denied uygulamayı bozmaz.

9) Testler
   - Modül §12'deki plan. §6.2 ve §6.3 tablolarının her satırı test edilir.
   - Eşzamanlılık: son yer için paralel katılım ve başlama ile çakışan düzenleme, emulator'da.
   - fake_cloud_firestore kuralları uygulamaz; taslağın gerçek kurallardan geçtiğini
     rules-tests'te, Dart tarafının yazdığı alanlarla aynı veriyle doğrula.

10) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md, README (proje durumu, doküman
     haritası, "Başlarken": kategori ekleme ve düelloyu run-tick ile başlatma).
   - Prompt 06 ve 07'ye bırakılanları §7'de listele.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme.
- Kullanıcıya ham Firebase hatası gösterme. Analitiğe kimlik, kod, başlık veya serbest metin
  gönderme.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme,
  deploy etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `firestore.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `functions/src/{domain,callable,triggers,scheduled}/`: 9 callable, 2 yeni trigger, `dailyChallengeTick`, genişletilmiş `onUserDelete`
- [x] `functions/scripts/`: `seed-categories`, `run-tick`, genişletilmiş `backend-e2e.mjs`
- [x] `lib/features/challenges/{domain,data,presentation}/`
- [x] `lib/app/router/`: beş öğeli alt çubuk ve yeni rotalar; `lib/features/home/`; S19'da ortak düellolar
- [x] TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (madde 1 ve 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Modül §6.2 ve §6.3'ün her satırı test edilmiş
- [x] İstemci `challengeParticipants` ve `challengeInvites`'a hiçbir şey yazamıyor; yayınlanmış düelloda yalnızca iptal yapabiliyor
- [x] Son yer için paralel katılımda tam bir kişi kabul ediliyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Emulator'da üç arkadaş hesabıyla (A sahip, B oyuncu, H hakem) ve A ile arkadaş olmayan C ile manuel akış çalışıyor:
  1. A dört adımı doldurur, taslak kaydeder; taslak yalnızca A'da görünür
  2. A taslağı açar, B'yi davetli olarak seçip yayınlar; B ve H'de davet rozeti belirir
  3. B önizlemeyi açar; o sırada A cezayı değiştirir; B kabul edince uyarı alır, yeni şartları görüp kabul eder
  4. A cezayı yeniden değiştirir; B'de "Şartlar değişti" bandı görünür
  5. H reddeder; A'da "Yeni hakem seç" uyarısı çıkar; A kendini oyuncu-hakem yapar
  6. C kodla katılır; A, C'yi çıkarır; C aynı kodla dönemez. H aynı kodla oyuncu olarak katılır
  7. `run-tick` başlangıç anıyla çalıştırılır; düello Aktif sekmesine geçer, Düzenle ve İptal kaybolur, kod çalışmaz
  8. Tek oyunculu ikinci düello aynı yolla iptal olur ve nedeni görünür
  9. B adını değiştirir; A'daki oyuncu listesinde yenilenir. B ayrılır; listede "ayrıldı" görünür
  10. A çevrimdışıyken yayınlamayı dener: ağ hatası görür, girilenler durur; bağlantı gelince yayınlar, H kodla katılır
  11. A hesabını siler; H'de bekleyen düello iptal olmuş görünür, aktif düelloda "Silinmiş kullanıcı" yazar
- [x] CI'daki tüm job'lar geçiyor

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

# Uçtan uca (manuel)
npx firebase-tools emulators:start --project demo-vow
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories)
flutter run --flavor dev -t lib/main_dev.dart
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at <başlangıç anı>)

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayanlar: zamanlayıcının gerçekten 15 dakikada bir çalışması ve bileşik indeksler. İkisi de ilk gerçek projede denenmelidir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, bağımsız inceleme ve manuel akış tamam. CI geçti.

D1–D14 kararlarının tamamı 2026-12-24'te önerildiği gibi onaylandı.

### Doğrulananlar
- `flutter analyze` ve `dart format` temiz; `flutter test` 524/524. Android dev derlemesi geçti.
- Security Rules: 640/640.
- Functions: birim 195/195, emulator 127/127, `test:e2e` geçti (taslak → yayın → davet → kod → başlatma → hesap silme).
- Son yer için paralel katılımda tam bir kişi kabul ediliyor; başlatmayla çakışan düzenleme reddediliyor (emulator).
- Dart'ın yazdığı taslak ve başlangıç kategorileri gerçek kurallardan geçiyor (`rules-tests`).
- **Manuel akış (§5, 11 adım):** Android 15 sanal cihazı ve Firebase emulator'ları, `ef9e1da` commit'i, uygulama İngilizce. Tek cihaz vardı. A'nın adımları uygulamada yapıldı; B'nin rozeti, önizlemesi, kabulü ve "Şartlar değişti" bandı ile H'nin 11. adımdaki ekranları aynı cihazda hesap değiştirilerek görüldü.
- **Çevrimdışı (cihazda):** hem taslak yazımı hem Function çağrısı 2 saniyede ağ hatası gösteriyor, girilenler duruyor. Bağlantı dönerken yapılan ilk yayınlama denemesinde taslak yazıldı ama düello yayınlanmadı. O andaki mesaj görülmedi, nedeni belirlenemedi. Yeniden deneme aynı taslağı yayınladı, ikinci düello oluşmadı; senaryonun tekrarında ilk deneme başarılı oldu. "Taslak yazıldı, yayınlama ağ hatası verdi" yolu widget testinde ayrıca denetleniyor.

**Manuel akışta betikle yapılanlar:** A'nın 3. ve 4. adımdaki ceza değişiklikleri; H'nin reddi ve kodla katılması; C'nin bütün işlemleri; B'nin ad değişikliği ve ayrılması. Ad değişikliği dışındakiler kişinin kendi oturumuyla callable üzerinden, ad değişikliği doğrudan veritabanına yazılarak yapıldı. H'nin davet rozeti görülmedi, daveti sunucudan doğrulandı.

### Doğrulanmayanlar
- [ ] iOS'ta çalışma: CI yalnızca derler. Çevrimdışı callable'ın iOS'ta da ağ hatası verdiği denenmedi.
- [ ] Zamanlayıcının gerçekten 15 dakikada bir çalışması ve bileşik indeksler: emulator ikisini de uygulamaz, ilk gerçek projede denenmeli.

**Sonradan gerçek telefonda doğrulananlar (2026-12-26):** Android 13 telefon, USB ile bilgisayardaki emulator'lara bağlı (PR #14), iki test hesabı.
- [x] Panoya kopyalama ve paylaşma penceresi (deneyen kişi onayladı).
- [x] Uygulamanın GPU ile çizimi (Impeller, OpenGLES).
- [x] Kayıt, e-posta doğrulama, profil fotoğrafı, arkadaşlık, düello kurma ve yayınlama, hakemliği kabul, şart değişikliği, başlama. Başlangıç `run-tick` betiğiyle tetiklendi; açık ekran kendiliğinden Aktif'e geçti ve kod kayboldu.
- "Şartlar değişti" bandının telefonda göründüğü ayrıca teyit edilmedi; sanal cihazda görülmüştü.
- **Bulunan küçük hata:** hiç kategori yokken sihirbaz "Kategoriler yüklenemedi" diyor. Prompt 06'da düzeltilecek.

### Bulunan ve düzeltilen hatalar
- **Sunucu incelemesi:** saat dilimi adlarının cihaz ve sunucuda farklı kabul edilmesi; geç gelen reddin aynı kişinin yeni rol davetini reddetmesi; başlamış düelloyu düzenlerken yanlış hata; çıkarılmış ama hakemliğe çağrılmış kişinin daveti görememesi.
- **Arayüz incelemesi:** ayrılınca ekranın "erişimin yok"ta kalması; yayın yanıtı kaybolduktan sonra atılan değişikliklerin "kaydedildi" denmesi; sunucunun reddinin sihirbazı kilitlemesi; artık arkadaş olmayan davetlinin gizli kalıp her yayını düşürmesi; biten düellolar yenilenemeyince yakalanmayan hata; davet yanıtlanınca aynı özetin iki kez açılması; reddeden hakemin "Yanıt bekleniyor" görünmesi; %200 yazıda kesilen sekme adı; yerel saatin yaz saati geçişinden sonra yanlış kalması.
- **Manuel akış:** düzeltme gerektiren bir hata çıkmadı; nedeni belirlenemeyen tek durum yukarıdaki yayınlama denemesi.

### Kararlar ve sapmalar
- **Taslağı atanan hakem okuyabilir.** Uygulama taslağı hakeme göstermez ama kural okumaya izin verir (K11, BR-05). §5'teki "yalnızca A'da görünür" arayüz için geçerlidir.
- **Değişen Rules testleri (D1):** Yayınlanmış düelloyu düzenleme, `draft→pending`, ayrılma ve davet oluşturma/yanıtlama/silme testleri "istemci yazamaz" testlerine dönüştü. Düzenleme durumları taslağa taşındı. "Üyeden az kontenjan" kuralda anlamsızlaştığı için silindi, Function'da test ediliyor.
- **Hata kodları:** Yetkisiz işlem için `not-allowed` eklendi. Kapalı kod, katılmada da `invalid-code` döner.
- **Davet reddi rolü taşır** (`role`); modül §8.4 ve §11'e işlendi.
- **Saat dilimleri:** Sunucu yalnızca uygulamanın veri setindeki adları kabul eder; `functions/src/domain/timezones.json` Dart paketinden üretildi, bir test iki listeyi karşılaştırır.
- **Yeni düellonun varsayılanları:** yarından başlayan 28 gün, 10 oyuncu, 5 ceza puanı.
- **Davetli sınırı** (yayında 20) sihirbazda da denetlenir. Ana Sayfa en çok 3 bekleyen düello gösterir. Biten sekmesi canlı değildir, çekerek yenilenir.
- **Trigger'lar** hata alınca yeniden denenir (`retry: true`); ilk deploy'da `firebase deploy` onay ister.

### CI
`03ab87d` commit'inde 7 job'ın hepsi geçti: Flutter, Android, iOS (dev, staging, prod), Functions, Security Rules. Sonraki kapanış commit'i yalnızca doküman değiştirir.

### Sonraki prompt'lara kalanlar
- **Prompt 06:** check-in ve inceleme; `dailyChallengeTick`'e otomatik onay; oyuncu-hakemin kanıtları için 48 saat kuralı; hesabı silinen hakemin yerine yenisi (modül §13).
- **Prompt 07:** kaçırılan günler (`startedAt` esas alınır), puan, düello bitişi; oyuncu sayısı 1'e düşerse ne olacağı (modül §13).
- **Prompt 09:** davet, hakemlik ve şart değişikliği bildirimleri.

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-24 | İlk sürüm: modül dokümanı ve onay bekleyen kararlarla (D1–D14) birlikte yazıldı |
| 2026-12-24 | D1–D14 onaylandı ve uygulandı; iki bağımsız incelemenin bulguları düzeltildi, manuel akış yapıldı |
| 2026-12-24 | CI geçti, prompt kapatıldı |
| 2026-12-26 | Gerçek telefon denemesinin sonuçları eklendi |
