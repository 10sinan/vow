# Prompt 10 — Admin Paneli ve Moderasyon

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (2026-12-30) |
| Tarih | 2026-12-29 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 04, 06, 07, 08, 09 |
| Referans dokümanlar | `docs/modules/admin.md` (birincil), `docs/modules/auth.md`, `docs/modules/challenges.md`, `docs/modules/checkins-review.md`, `docs/modules/leaderboard-penalties.md`, `docs/modules/badges-comments.md`, `docs/modules/notifications.md`, `docs/02-functional-requirements.md` §10, `docs/04-database-design.md` §3, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` |

---

## 1. Hedef

Admin panelini Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Admin yetkisi verme ve alma, ilk admini oluşturan betik
- Rapor kuyruğu: içerik kaldırma, uyarma, askıya alma, yasaklama
- Askının kendiliğinden bitmesi, yasaklının düellolardan çıkması, `/blocked` ekranında neden
- Kategori ve rozet ekleme, düzenleme, kapatma

**Kapsam dışı:**
- Düello dondurma ve iptal, adminin düello ekranı ve ceza affetme düğmeleri, dondurma bildirimleri, dondurulan günlerin telafisi (Prompt 10b, D1)
- İkinci retten sonra admin'e başvuru (D3), rozet görseli yükleme (D9), `roles` düzenleme, push (Prompt 09b)

## 2. Bağlam

### 2.1 Mevcut durum

- **Bildirme çalışıyor, okuyan yok:** Kullanıcı, kanıt ve yorum bildirilebiliyor (`features/reports`); raporlar `reports`'ta birikiyor. `features/admin` boş.
- **Kurallar kısmen hazır:** Admin kategori ve rozet yazabiliyor, raporu kapatabiliyor, yorum gizleyebiliyor. Hepsi yalnızca token'daki `role` claim'ine bakıyor.
- **Admin olmanın yolu yok:** `setUserRole` yazılmadı, claim'i yazan kod yok.
- **Hesap durumu okunuyor, yazılmıyor:** `suspended` ve `banned` her yerde denetleniyor, `/blocked` ekranı var; durumu değiştiren kod ve neden alanı yok.
- **`GlobalRole`** `AppUser`'da var; Ayarlar'da ve guard'da kullanılmıyor.
- **Yeniden kullanılacaklar:** `requireCaller`, `inTransaction`, `runAll`, `forEachDocument`, `applyDecision`, `retirePhotos`, `deleteFiles`, `deleteInvites`, `forgetAccount`, `saveMembership`, `syncNotification`; Dart'ta `onlineWrite`, kullanıcı arama, `categoryIcon`, `badgeIcon`, kanıt fotoğrafı widget'ı.

### 2.2 Dikkat edilecek noktalar

- **Token bayat kalır:** Yeni admin, token yenilenene kadar yetkisizdir; yetkisi alınan kişi bir saate kadar claim'i taşır.
- **`users/{uid}` herkese açıktır** (giriş yapmış). Engelin nedeni oraya yazılamaz.
- **Engelli kullanıcı** yalnızca `users`, `private/data` ve `usernames` okuyabilir; bildirimlerini okuyamaz.
- **Kanıt ID'si yeniden kullanılır.** Rapor, silinip yeniden yüklenmiş başka bir içeriği gösterebilir; gizlenen yorum da yeni kanıtın altında açılabilir.
- **Fotoğrafsız kanıt 48 saatte otomatik onaylanır.** İçeriği silip durumu bırakmak puan kazandırır.
- **`detach` (hesap silme) yasak için kullanılamaz:** adı anonimleştirir ve taslakları siler.
- **`applyDecision`** düello durumuna bakmaz. Biten düelloda çağrılırsa kesinleşmiş puanı değiştirir.
- **Genel seri azalmaz:** `addApprovedDay` yalnızca ekler; kaldırılan kanıtın günü seride kalır.
- **Bildirim, listeden bir yere götürmeyebilir:** `notificationLocation` bugün her tür için bir rota döndürüyor.
- **Bilinmeyen `decision` ve `cancelReason`:** Dart'taki eşlemelere yeni değerler eklenmeli.
- **Storage kuralı** değerlendirme başına en çok iki Firestore dokümanı okuyabilir. Emulator bu sınırı göstermeyebilir.
- **Emulator eksik bileşik indeksi göstermez**; üç yeni indeks var.
- **`test:emulator` Auth ve Functions çalıştırmaz.** Claim'in gerçekten yazıldığını ve trigger'ların bağlı olduğunu `test:e2e` gösterir.

### 2.3 Kararlar

Hepsi 2026-12-29'da "Öneri" sütunundaki gibi **onaylandı**.

**Ürün davranışını etkileyenler**

| # | Konu | Neden soruluyor | Öneri | Diğer seçenek |
|---|---|---|---|---|
| D1 | Düelloya müdahale (FR-AD-04) | Dondurma puan hesabını ve bütün süreleri değiştiriyor; en riskli parça. Diğerlerinden bağımsız | **Ayrı prompt: 10b.** Dondurma ve iptalle birlikte adminin düello ekranı ve hakemsiz kalmış cezaları kapatması da oraya kalır | Hepsi bu prompt'ta; iş ve inceleme büyür |
| D2 | Panel nerede? | docs/01 §3 "web istemcisi (admin paneli hariç)" diyerek web'i ima ediyor, docs/05 uygulama içi rota veriyor | **Uygulamanın içinde**, Ayarlar'dan | Ayrı web paneli |
| D3 | İkinci ret admin'e gider mi? | docs/01 §4.1 admini son merci sayıyor; docs/02 bu soruyu bu prompt'a bırakmış | **Hayır.** İkinci ret kesin kalır, docs/01 düzeltilir | Admin kararı bozabilir |
| D4 | Askı süresi | Bitiş tarihi olup olmayacağı açık soruydu | **1, 7 veya 30 gün**, kendiliğinden biter. Süresiz olan yasaktır | Admin elle kaldırana kadar |
| D5 | Engellenen kişinin düelloları | Oyuncu ve hakem için açık soruydu | **Askıda** hiçbir şey değişmez, kaçırdığı günler sayılır. **Yasakta** düellolardan çıkar; hakemse sahip yenisini çağırır, bekleyen düellosu iptal olur. Yasak kalkınca geri dönmez | Yasakta da üyelik kalır |
| D6 | Uygunsuz kanıt fotoğrafı | Gereksinim "içerik gizle" diyor; kanıtın gizli durumu yok | **Fotoğraf ve not kalıcı silinir**, süren düelloda kanıt **reddedilmiş sayılır**, itirazı yoktur | Yalnızca içerik silinir, sonucu hakem veya süre belirler |
| D7 | Uygunsuz avatar veya ad | Askıdaki kişi profilini düzeltemiyor, avatarı görünür kalıyor | Admin **profili temizleyebilir**: avatar ve biyografi silinir, ad kullanıcı adı olur | Yalnızca hesap işlemi |
| D8 | Bildirene haber | Gereksinimde yok | **"Bildirimini inceledik"**, sonuç söylenmez | Haber verilmez |
| D9 | Kategori ve rozet | "CRUD" silmeyi de içeriyor; rozet görseli bu prompt'a bırakılmıştı | **Silinmez, kapatılır.** Rozetin koşulu sonradan değişmez. Görsel yükleme yok, ikon seçilir | Kalıcı silme; görsel yükleme |
| D10 | Hesap silinince | Raporlar bugün hiç temizlenmiyor | Gönderdiği raporda **kimliği silinir**, metin kalır; hakkındaki açık rapor kapanır; işlem kaydının gerekçesi silinir | Hepsi silinir |

**Teknik**

| # | Konu | Neden soruluyor | Öneri |
|---|---|---|---|
| D11 | Admin denetimi | Yalnızca claim'e bakılıyor; yetkisi alınan kişi bir saate kadar admin kalır | Claim **ve** `users.globalRole` birlikte aranır |
| D12 | Moderasyon yolu | docs/06 raporu ve yorum gizlemeyi istemciye bırakıyor; işlem ile raporun kapanması birbirinden kopabilir | Tek callable, **`moderate`**; bu iki kural kapanır |
| D13 | İşlem kaydı | docs/04'te yok; kimin neyi neden yaptığı bilinmez, uyarı geçmişi görünmez | Yeni koleksiyon **`moderationActions`** |
| D14 | İlk admin | `setUserRole` var olan bir admin ister | **`grant-admin` betiği** |
| D15 | Uyarının metni | Prompt 09, bildirimde serbest metin tutmuyor | İstisna: gerekçe **`params.reason`**'da |
| D16 | Engelin nedeni | `users` herkese açık, bildirim okunamıyor | **`private/data.moderation`**; bitiş tarihi zamanlayıcı için `users.suspendedUntil`'de |

### 2.4 Kararların işlendiği dokümanlar

| Doküman | Değişiklik |
|---|---|
| docs/01 §3, §4.1 | Panelin uygulama içinde olduğu (D2); "itirazlarda son merci" kalkar (D3) |
| docs/02 §5.1, §9, §10 | FR-RV-06'daki "Prompt 10'da yeniden değerlendirilir" kalkar (D3); FR-NT-12 uyarı, FR-NT-13 bildirim incelendi (D8); FR-AD-02 silme yerine kapatma (D9); FR-AD-04 için "Prompt 10b" (D1) |
| docs/03 §4.1, §4.3, §4.4 | İki koşullu admin (D11); rozet görseli (D9); yeni ve genişleyen Function'lar |
| docs/04 §2, §3.1, §3.3, §3.4, §3.8, §3.11, §3.15, §3.16, §6 | Modül §5'teki alanlar ve koleksiyon; ikonun Storage adresi olamayacağı; silme satırları (D10) |
| docs/05 §3, §4.2 | S23–S25 rotaları |
| docs/06 §2, §3, §4, §5 | Modül §7'deki kural değişiklikleri; not 10 (D3) |
| modules/auth | `/blocked` içeriği, askının bitişi (§13'teki soru kapanır) |
| modules/challenges, modules/checkins-review | Yasaklanan üye ve hakem (§13'teki sorular kapanır); `cancelReason: moderation`; `remove` kararı |
| modules/badges-comments | Admin gizlemesinin yolu, geri açma, rozetin kapatılması |
| modules/notifications | İki yeni tür, `params.reason` istisnası |
| modules/leaderboard-penalties, diğer modüller | Dondurma, adminin ceza ekranı ve hakemsiz kalan cezalar için "Prompt 10" yazan yerler "Prompt 10b" olur (D1) |
| docs/prompts/README.md | 10b satırı eklenir (D1) |

### 2.5 Değişecek testler

| Dosya | Bugünkü beklenti | Yeni beklenti | Karar |
|---|---|---|---|
| `rules-tests/test/auth-collections.test.ts` | Yalnızca claim'i olan `root` özel veriyi okur | `root`'un `active` ve `globalRole: admin` dokümanı da olmalı | D11 |
| `rules-tests/test/reference-data.test.ts` | Admin oluşturur, günceller ve siler | Kategori ve rozette silme reddedilir; rozetin `criteria`'sı değişmez | D9 |
| `rules-tests/test/notifications-reports.test.ts` | Admin raporu kapatır | Kimse istemciden kapatamaz | D12 |
| `rules-tests/test/social.test.ts` | Admin yorum gizler | Yalnızca kabul etmiş hakem gizler | D12 |
| `functions/src/penalties.emulator.test.ts` | Claim yeterlidir | `root` kullanıcısının `globalRole`'u da `admin`'dir | D11 |

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/admin.md               (birincil: BR-01…25, §5–§11)
  - docs/prompts/10-admin.md §2         (mevcut durum, tuzaklar, D1–D16, değişecek testler)
  - docs/06-authentication-authorization.md
  - docs/modules/challenges.md          (BR-16–20, §6.3)
  - docs/modules/checkins-review.md     (BR-10–18)
  - docs/modules/leaderboard-penalties.md (BR-01, BR-02, BR-07, BR-11, BR-17)
  - docs/modules/notifications.md       (BR-01, BR-02, §5, §6)
  - docs/05-ui-ux-guidelines.md         (§3–§7)

GÖREV: docs/modules/admin.md'yi §15 hariç uçtan uca uygula. Düello dondurma, iptal ve adminin
düello ekranını YAZMA; adminStatusChange kuralına dokunma. Yeni paket ekleme.

Sırayı koru: önce kurallar ve Functions (1–5), testleri geçtikten sonra uygulama (6–8). Her
maddede önce testi yaz, başarısız olduğunu gör, sonra uygula. Her madde ayrı commit'tir.

0) Dokümanlar
   - §2.4'teki değişiklikleri işle.

1) Kurallar ve indeksler — modül §5, §7
   - isAdmin() claim ve globalRole; Storage'da tek get. private/data okumasına isActiveUser.
   - reports güncellemesi, adminin yorum gizlemesi, kategori ve rozet silme kapanır.
   - criteria sabit, slug biçimi, moderationActions, üç indeks.
   - Var olan testlerden yalnızca §2.5'tekiler değişebilir. Başkası değişmek zorunda kalırsa
     dur ve sor.

2) Functions: yetki — BR-01–BR-04
   - requireAdmin, setUserRole, grant-admin betiği; resolvePenalty ortak denetime geçer.
   - Yarıda kalma: claim yazıldı ama globalRole yazılamadı ve tersi; ikisi de yetki vermemeli.
     Yinelenen çağrı, işlem kaydı var olsa da claim'i tamamlar.

3) Functions: moderate — BR-06–BR-18, BR-21
   - Saf kurallar domain/moderation.ts'te. Tek transaction; dosyaları trigger siler.
   - Adminin kimliği ve gerekçesi üyelerin okuduğu kayda (checkInReviews) yazılmaz.
   - Kanıt kaldırma applyDecision üzerinden, yalnızca active ve frozen düelloda.

4) Functions: askı bitişi, yasak, hesap silme — BR-17, BR-19, BR-20, BR-25
   - Askı adımı zamanlayıcının ilk adımıdır; hatası diğer adımları durdurmaz.
   - Yasak temizliği onUserUpdate'te; iki kez çalışınca ikinci çalışma hiçbir şeyi değiştirmez.
     Ad ve fotoğraf anonimleşmez, taslaklar silinmez.

5) Functions: bildirimler — modül §10
   - warning, report_reviewed, remove kararının metni. actorId her zaman null.

6) Domain ve data (Dart) — modül §8.1, §8.2
   - actionId ekran açılınca bir kez üretilir. Token yenileme. Yeni decision ve cancelReason.

7) Ekranlar: yetki, raporlar, kullanıcılar, /blocked — modül §8.3, §9
   - Guard hem /admin/** rotalarını korur hem globalRole değişince yeniden çalışır.
   - Bildirilen fotoğraf dokunulana kadar bulanık.

8) Ekranlar: kategoriler ve rozetler — BR-22–BR-24
   - İkon seçici, uygulamanın bildiği adları gösterir; liste categoryIcon ve badgeIcon ile aynı
     yerden gelir, bir test ikisinin ayrışmadığını denetler.

9) Testler
   - Modül §12'deki plan. backend-e2e.mjs'e modül §12'deki uçtan uca akış.
   - Eşzamanlılık, emulator'da: iki admin birbirinin yetkisini alır; iki admin aynı rapora karar
     verir; hakem onaylarken admin kaldırır; zamanlayıcı düelloyu başlatırken sahibi yasaklanır.

10) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md, README (proje durumu ve grant-admin),
     modül dokümanının Durum alanı. 10b'ye kalanları §7'de listele.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme.
- Kullanıcıya ham Firebase hatası gösterme. Loglara ad, e-posta, gerekçe veya içerik yazma;
  yalnızca doküman ID'si olabilir.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme,
  deploy etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `firestore.rules`, `storage.rules`, `firestore.indexes.json` ve testleri
- [x] `setUserRole`, `moderate`, `onReportWrite`, `onModerationActionCreate`; genişletilmiş `dailyChallengeTick`, `onUserUpdate`, `onUserDelete`
- [x] `functions/scripts/grant-admin.mjs` ve `npm run grant-admin`
- [x] `lib/features/admin/`: domain, data ve modül §8.3'teki ekranlar
- [x] Ayarlar'da "Yönetim" satırı, `/admin/**` guard'ı, yenilenen `/blocked`
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (§2.4 ve madde 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] §2.5 dışında var olan hiçbir testin beklentisi değişmedi
- [x] Yetkisi alınan admin, token'ı yenilenmeden de hiçbir admin işlemi yapamıyor
- [x] Her moderasyon işlemi `moderationActions`'ta; istemciden rapor kapatan veya kayıt atlayan yol yok. Bilinen istisna: `adminStatusChange` kuralı 10b'ye kadar açık kalır, arayüzü yoktur
- [x] Yinelenen `moderate` çağrısı ikinci uyarı, ikinci askı veya ikinci kayıt oluşturmuyor
- [x] Kaldırılan fotoğraf Storage'da yok; biten düellonun puanı ve sırası değişmiyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. M admin; A sahip-oyuncu, B oyuncu, H hakem:
  1. `grant-admin` M'yi admin yapar: Ayarlar'da "Yönetim" belirir. A'da satır yoktur, `/admin` açılmaz
  2. M yeni kategori ekler: A'nın sihirbazında görünür. Kapatır: kaybolur
  3. M yeni rozet ekler: A'nın vitrininde soluk görünür. Kapatır: kaybolur
  4. A, B'nin yorumunu bildirir: M'nin kuyruğunda görünür. M kaldırır ve B'yi uyarır: yorum A'da kaybolur, B'ye gerekçeli uyarı, A'ya "inceledik" gelir
  5. M, B'nin sayfasında geçmişi görür ve yorumu geri açar: yorum yeniden görünür
  6. H, B'nin kanıtını bildirir. M fotoğrafı bulanık görür, açar ve kaldırır: kanıt reddedilmiş görünür, puan ve ceza değişir, itiraz düğmesi yoktur
  7. M, B'yi 1 gün askıya alır: B'nin açık ekranı `/blocked` olur, neden ve tarih yazar. M engeli kaldırır: B uygulamaya döner ve düellodadır
  8. M, H'yi yasaklar: A'nın düellosunda hakem düşer, A yeni hakem çağırabilir
  9. M, A'ya admin yetkisi verir: A'da panel açılır. M yetkiyi A panelin içindeyken alır: A ana sayfaya döner
  10. M kendi yetkisini alamaz ve kendisini yasaklayamaz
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

# Uçtan uca (manuel; telefon bağlantısı için README "Başlarken")
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1

# Değişen testler, gizli dosya ve domain saflığı
git diff --stat main -- rules-tests functions/src/penalties.emulator.test.ts
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayan: üç bileşik indeks ve Storage kuralının iki doküman sınırı. İlk gerçek projede denenmelidir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, bağımsız inceleme ve gerçek telefondaki manuel akış tamam. CI geçti.

### Doğrulananlar
2026-12-29, geliştirme bilgisayarında:
- **Uygulama:** `flutter analyze` ve `dart format` temiz, `flutter test` 1106/1106. Android dev derlemesi geçti.
- **Functions:** lint ve tip denetimi temiz, birim 459/459, emulator 500/500. `test:e2e` 152 kontrolün hepsi geçti; claim'in gerçekten yazıldığını ve trigger'ların bağlı olduğunu gösterir.
- **Security Rules:** 520/520.
- **Eşzamanlılık (emulator'da):** iki admin birbirinin yetkisini alır; biri yetkiyi alırken öteki geri verir; iki admin aynı rapora karar verir; hakem onaylarken admin kaldırır; zamanlayıcı düelloyu başlatırken sahibi yasaklanır.
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.

Emulator testleri aynı anda, her parça kendi portunda çalıştırıldı; §6'daki komutlarla aynı testlerdir.

**İnceleme sonrası, 2026-12-30:**
- **CI:** PR #25'te `70ec9c7` için 7 job'ın hepsi geçti (Flutter, Android, iOS dev/staging/prod, Functions, Security Rules). Uygulamadaki düzeltmelerden sonra `adc522c` için de hepsi geçti.
- **Bağımsız inceleme:** Sunucu ve kurallar kodlama sırasında, uygulama tarafı ve yetki eşitlemesi 2026-12-30'da üçer ayrı gözle okundu; uygulama bulguları ayrıca doğrulandı. Bulgular düzeltildi (aşağıda).
- **Düzeltmelerden sonra:** `flutter test` 1111/1111, `flutter analyze` ve `dart format` temiz, Functions lint ve birim 459/459.

**Manuel akış (§5, 10 adım), 2026-12-30:** Android 13 telefon (Infinix X6833B), USB ile bilgisayardaki emulator'lara bağlı; telefon bilgisayardan kumandayla, dört hesapla sırayla kullanıldı. On adımın hepsi beklendiği gibi sonuçlandı; sonuçlar sunucudaki kayıtlardan da denetlendi.
- Ekrandan ve betikle yapılanlar aşağıdaki provayla aynıdır. Ek olarak yeni hakem telefondan çağrıldı, daveti oluştu; arama listesinin yenilendiği ve yeni hakem metni görüldü.
- **`/admin`:** Ayşe'de "Yönetim" satırı yoktu; adresin doğrudan açılması telefonda denenmedi, widget testi var.
- **Kesinti:** 9. adımda telefonun bağlantısı koptu; yetki geri verilip adım baştan yapıldı.

**Akışın provası, 2026-12-30:** Android 15 emülatörü (yazılımla çizim), bilgisayardaki Firebase emulator'larına bağlı; dört hesap tek cihazda sırayla kullanıldı. On adımın hepsi beklendiği gibi sonuçlandı, sonuçlar sunucudaki kayıtlardan da denetlendi.
- **Ekrandan yapılanlar:** kategori ve rozet ekleyip kapatma, yorumu bildirme, iki rapora karar, yorumu geri açma, Bora'yı askıya alma, Hakan'ı yasaklama, Ayşe'ye yetki verme.
- **Betikle yapılanlar:** hesaplar, düello, kanıtlar ve yorum; `grant-admin`; kanıtın bildirilmesi; askının kaldırılması ve uygulama açıkken yeniden askı; Ayşe panelin içindeyken yetkinin alınması; adminin kendisine işlem denemesi (sunucu reddetti).

### Doğrulanmayanlar
- [ ] Üç bileşik indeks ve Storage kuralının iki doküman sınırı: emulator ikisini de göstermez, ilk gerçek projede denenmeli.
- [ ] `grant-admin`'in gerçek projede (`--project`) çalışması.
- [ ] TalkBack ile kullanım.

### Test ve incelemede bulunan, düzeltilen hatalar
- **Aynı anda verilen ve alınan yetki:** Token'daki claim ile `globalRole` ayrı düşebiliyordu. İki koşul birden arandığı için kimse fazladan yetki almazdı, ama yetkili kişi paneli kullanamazdı. Claim yazıldıktan sonra rol yeniden okunur, eşitlenene kadar yinelenir.
- **Yetki, panel açıkken alınınca** Ayarlar'ın üstüne açılmış admin ekranları açık kalıyordu; guard yalnızca en alttaki rotayı görüyor. Yönlendirici artık rol değişimini ayrıca dinler ve ana sayfaya döndürür. Veri zaten kurallarla korunuyordu.
- **Bozuk hedef kimlikli rapor** (bildiren yazar, `a/b` gibi) kapatılamıyordu; artık yalnızca kapatılabilir.

- **2026-12-30'daki inceleme ve provada bulunanlar:**
  - Karar gönderilirken açılan kullanıcı sayfası veya fotoğraf, karar bitince kapanıyordu.
  - İkon ve renk düğmelerinin adları çevrilmemişti ("fitness center", "#E4572E"); ekran okuyucu bunları okuyordu.
  - %200 yazıda, bildirilen profil fotoğrafının üstündeki "Görmek için dokun" kesiliyordu.
  - Kullanıcı arama listesi, hesabın sayfasından dönünce eski durumu gösteriyordu.
  - Hakemi yasaklanan düelloda "Hakemin hesabı silinmiş" yazıyordu; BR-20 gereği metin artık "Hakem artık düelloda değil".

### Kararlar ve sapmalar
- **`actionId` her kesin yanıttan sonra yenilenir** (modül §8.2). Kimlik yalnızca ekran açılınca üretilseydi, aynı ekrandan verilen ikinci uyarı yineleme sayılır ve kaybolurdu. Yanıtı kaybolan işlem yine aynı kimlikle gider.
- **Fotoğraf rapordan yeniyse** ekran bunu söyler: kanıt ID'si yeniden kullanıldığı için bildirilen içerik bu olmayabilir (BR-09).
- **Arama ekranı paylaşılır:** Kullanıcı aramasının çerçevesi `UserSearchScaffold`'a çıkarıldı. Admin araması engellenmiş kişileri ve adminin kendisini de gösterir.
- **İkonlar tek listeden gelir:** `categoryIcon` ve `badgeIcon` artık `categoryIcons` ve `badgeIcons` haritalarını okur, form da onları gösterir. Bir test, başlangıç verisindeki ikon ve renklerin seçilebildiğini denetler.
- **Uygulamanın tanımadığı kayıtlı ikon veya renk** formda seçili kalır, düzenleme onu değiştirmez.
- **Bilinen sınır:** Yeni kategori veya rozet kaydedilip yanıtı kaybolursa, yeniden deneme "Bu kısa ad kullanılıyor" der. Kayıt listede görünür.
- **`test:e2e`** bilgisayar çok yüklüyken bir kez, düello adımlarına gelmeden durdu: Auth emulator'ı boşta kalan bağlantıyı kapatmıştı. Tek başına yeniden çalıştırınca hepsi geçti; betik değiştirilmedi.

### Değişen testler
§2.5'teki beş dosya planlandığı gibi değişti. Başka hiçbir testin beklentisi değişmedi; var olan bazı dosyalara yeni değerler (`remove` kararı, `moderation` iptal nedeni, iki bildirim türü) ve durumlar eklendi. Bildirimlerde iki yeni tür bir ekrana götürmediği için var olan üç dosyanın ortak döngüleri de genişledi, eski türlerin beklentisi aynı kaldı:
- `notification_samples.dart`: rota boş olabilir.
- `notifications_screen_test.dart`: rotası olmayan bildirime dokununca liste açık kalır.
- `notification_data_test.dart`: `report_reviewed`'in alanı olmadığı için "eksik alan" denetimi onu atlar.

### Prompt 10b'ye kalanlar
Ayrıntısı modül §15'te:
- Dondurma, açma ve iptal; `adminStatusChange` kuralının kapatılması
- Adminin düello ekranı ve hakemsiz kalan cezaların kapatılması
- Dondurulan günlerin telafisi ve sürelerin ertelenmesi
- Dondurma ve iptal bildirimleri

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-29 | İlk taslak: modül dokümanıyla birlikte yazıldı. D1–D16 onay bekliyor |
| 2026-12-29 | D1–D16 önerildiği gibi onaylandı ve §2.4'teki dokümanlara işlendi |
| 2026-12-29 | Çalıştırıldı: kod ve otomatik testler tamam, manuel akış bekliyor |
| 2026-12-30 | Uygulama tarafı incelendi, beş küçük hata düzeltildi; akış Android emülatöründe denendi |
| 2026-12-30 | Telefondaki manuel akış tamamlandı |
