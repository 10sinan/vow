# Prompt 08 — Rozetler, Yorumlar ve Tepkiler

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-28 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 06, 07 |
| Referans dokümanlar | `docs/modules/badges-comments.md` (birincil), `docs/modules/checkins-review.md`, `docs/modules/leaderboard-penalties.md`, `docs/02-functional-requirements.md` §7–8, `docs/04-database-design.md` §3.6, §3.11–3.13, §6, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–6 |

---

## 1. Hedef

Düellonun sosyal tarafını ve başarı rozetlerini Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Kanıta yorum yazma, silme, hakemin gizlemesi, bildirme
- Kanıta emoji tepkisi
- Altı başlangıç rozetinin otomatik verilmesi ve profildeki vitrin
- Kanıt veya hesap silinince bunların temizlenmesi

**Kapsam dışı:**
- Yorum ve rozet bildirimleri (Prompt 09)
- Rozet yönetimi, rapor kuyruğu, gizlenen yorumu geri açma, rozet görseli (Prompt 10)
- Yorumu düzenleme, yanıtlama, etiketleme

## 2. Bağlam

### 2.1 Mevcut durum

- **Yorum kuralları hazır, kullanan yok:** `comments` için oluşturma, silme ve gizleme kuralları Prompt 03'te yazıldı. Üyeler silinen ve gizlenen yorumun metnini hâlâ okuyabiliyor (Prompt 03 §7). Düellonun durumu denetlenmiyor.
- **Tepki ve sayı:** `reactions` ve `commentCount` yalnızca dokümanda var; ne Function yazıyor ne uygulama okuyor.
- **Rozetler:** `badges` ve `userBadges` kuralları var, kayıt ve dağıtan kod yok.
- **Bitiş:** `completeChallenge` tek transaction'da `rank`, `perfectBonus`, `winnerIds` ve `users.stats` yazıyor. `onChallengeStatusChange` (`retry: true`) bu geçişi görüyor, yalnızca davetleri kapatıyor.
- **Genel seri:** `settle`, onayda `streaks/global_{uid}` kaydını `longest` ile yazıyor.
- **İstemci:** `features/comments` ve `features/badges` boş. `ReportTargetType.comment` var, ama `_ReportDialog` kanıt dışındaki her şeye kullanıcı metni gösteriyor.
- **Yeniden kullanılacaklar:** `checkInHandler`, `checkInCallable`, `requireCaller`, `loadCheckInChallenge`, `inTransaction`, `seed-categories.mjs`; Dart'ta `onlineWrite`, `watchList`, `forSession`, `memberName`, `showReportDialog`, `confirmDestructive`, `InlineError`, `StreakCard` düzeni, `categoryIcon` yaklaşımı.

### 2.2 Dikkat edilecek noktalar

- **Kanıt ID'si yeniden kullanılır.** `deleteCheckIn`'den sonra aynı gün gönderilen kanıt aynı ID'yi alır. Yorumlar trigger'la temizlenirse, gecikmiş trigger yeni kanıtın yorumlarını da siler. Temizlik, silmeyle aynı transaction'dadır.
- **`revision`'a dokunma.** Hakemin kararı gördüğü `revision`'a bağlıdır; yorum veya tepki onu yenilerse bekleyen karar boşa düşer.
- **Trigger iki kez çalışabilir** ve sırası garanti değildir. `FieldValue.increment` kullanılmaz.
- **Kural filtre değildir.** Üyenin sorgusu `status == visible` içermezse tümüyle reddedilir.
- **Olmayan dokümanı okumak reddedilir.** `onlineWrite` yeni yorumu okuyamaz; `users/{me}` okunur.
- **`Actor.isPlayer` oynamayan hakemde `false`'tur.** `loadCheckInChallenge` üyeliği ayrıca vermez; tepki izni için katılımcının `status == active` bilgisi gerekir.
- **Yorum kuralı artık düelloyu da okur.** İstek başına 10 doküman sınırının altındadır (kullanıcı, katılımcı, kanıt, düello).
- **`onChallengeStatusChange` erken çıkıyor.** Davet kapatmadaki hata rozetleri, rozetteki hata davetleri engellememeli; ama Function yine hata vermeli ki yeniden denensin.
- **`CheckInDetails` iki ekranın ortağıdır** ve kendi `ListView`'ünü kurar. Yorumlar yalnızca S13'te görünür.
- **`onUserDelete` paralel adımlar çalıştırır.** Kişinin kendi yorumları silinirken `forgetCheckIns` aynı yorumu `deleted` yapabilir; ikisi de tekrar denenince sonuç aynı olmalı.
- **Emulator eksik bileşik indeksi bildirmez.**

### 2.3 Kararlar

D1–D14 onaylandı (2026-12-28). D1–D4 seçenekler arasından seçildi, D5–D14 önerildiği gibi kabul edildi.

**Ürün davranışını etkileyenler**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D1 | Tepkiler | FR-CM-02 hangi emojiler ve kişi başı kaç tane olduğunu yazmıyor | **Sabit beş emoji** (🔥 👏 💪 😂 😮), **kişi başı bir tane**. |
| D2 | Rozet tekrarı | docs/04 düelloya bağlı rozet ID'sine izin veriyor, hangileri olduğunu yazmıyor | **Şampiyon ve Kusursuz Düello** her düelloda yeniden kazanılır, vitrinde "×3". Diğerleri bir kez. |
| D3 | İlk Düello ne zaman? | Katılınca mı, bitince mi belli değil | **Bitince, en az bir onayla.** Ayrılan alamaz. |
| D4 | Silinen ve gizlenen yorum | Metni üyeler hâlâ okuyabiliyor | **Tamamen kaybolur.** Yalnızca admin okur. |
| D5 | Hangi düelloda yorum ve tepki? | Kurallar durumu denetlemiyor | **`active` ve `completed`**, kaçırılan gün dahil. `frozen` ve `cancelled` yalnızca okunur. |
| D6 | Kendi kanıtına tepki | Yazmıyor | **Verilemez.** Yorum yazılabilir. |
| D7 | Engellenen kişinin yorumu | FR-SOC-03 ortak düelloyu söylemiyor | **Görünür**; kanıtları da görünüyor. Bildirilebilir. |
| D8 | Seri rozetleri | Genel seri mi, düello serisi mi belli değil | **Genel seri.** Düello serisi haftalık düelloda hafta sayar. Rozet geri alınmaz. |
| D9 | Vitrin | docs/05 yalnızca "rozet vitrini" diyor | Kendi profilinde **alınmamışlar da soluk** görünür; başkasında yalnızca kazanılanlar. |

**Teknik**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D10 | Tepkinin yeri | Prompt 03 K17 yöntemi buraya bıraktı. docs/04'teki `{ "🔥": 3 }` sayacı kimin tepki verdiğini bilmez | `reactions: { uid: "fire" }`, yazan **`reactToCheckIn`** callable'ı. |
| D11 | Yeniden yüklenen kanıt | Aynı ID yüzünden eski yorumlar yeni fotoğrafın altında çıkar | Kanıt silinirken yorumlar **aynı transaction'da `deleted`**. |
| D12 | Rozet nereden dağıtılır? | Prompt 07'den kaldı | **Trigger'lardan.** Rozet hatası puanı veya bitişi durdurmaz. |
| D13 | Tekrarın kuralı | Tanımda "tekrarlanır" alanı yok | `wins` ve `perfect_challenge`, **eşik 1 ise** düello başına. "5 galibiyet" rozeti bir kez verilir. |
| D14 | Rozet ikonu | Hazır görsel yok | `iconUrl` yerine Material ikon adı taşıyan **`icon`**. |

### 2.4 Anlamı değişecek kural testleri

| Dosya | Bugünkü beklenti | Yeni beklenti ve neden |
|---|---|---|
| `rules-tests/test/social.test.ts`, "members and admins read them, also as a list" | Üye, `status` filtresi olmadan listeler | Üyenin sorgusu `status == visible` içerir; filtresiz sorgu ve görünmeyen yorum yalnızca admine açıktır (D4) |
| `rules-tests/test/reference-data.test.ts`, `badges` örneği | `iconUrl` | `icon` (D14) |
| `rules-tests/test/checkins-media.test.ts`, K17 satırı | İstemci `{ "🔥": 3 }` yazamaz | İstemci `{ uid: "fire" }` da yazamaz; alan Function'ındır (D10) |

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/badges-comments.md     (birincil: BR-01…19, §5, §6, §8, §9, §11)
  - docs/prompts/08-badges-comments.md §2 (mevcut durum, tuzaklar, D1–D14)
  - docs/modules/checkins-review.md     (BR-11, BR-17–19, §8, §11)
  - docs/modules/leaderboard-penalties.md (BR-12–17, BR-24, BR-25)
  - docs/04-database-design.md          (§3.6, §3.11–3.13, §6)
  - docs/05-ui-ux-guidelines.md         (§3–§7)
  - docs/06-authentication-authorization.md (§2.2, §3, §5, §6)
  - docs/prompts/07-scoring-penalties-leaderboard.md §7

GÖREV: docs/modules/badges-comments.md'yi uçtan uca uygula. Bildirim, admin ekranı ve rozet
yönetimi YAZMA; bunlar için boş bölüm de gösterme.

Sırayı koru: önce Functions ve kurallar (1–4), testleri geçtikten sonra uygulama (5–7). Her
maddede önce testi yaz, başarısız olduğunu gör, sonra uygula. Her madde ayrı commit'tir.

1) Kurallar ve indeks — BR-01–05, D14
   - comments okuma: admin veya (status == visible ve üye). Oluşturma: düello active veya
     completed. Silme ve gizleme kuralları değişmez.
   - badges: iconUrl yerine icon (1–64 karakter).
   - firestore.indexes.json: modül §5'teki yorum indeksi.
   - rules-tests: yalnızca §2.4'teki testlerin anlamı değişir; başka test değişirse nedenini
     §7'ye yaz.

2) Functions: tepki ve yorum sayısı — BR-07, BR-08, BR-10–12
   - domain/reaction.ts, callable/reactToCheckIn.ts (checkInHandler düzeniyle), triggers/
     onCommentWrite.ts. Hata kodları modül §11'de; yeni kod ekleme.
   - deleteCheckIn ve forgetCheckIns, kanıtı silerken görünür yorumlarını aynı transaction'da
     deleted yapar. Okumalar ilk yazmadan önce gelir.
   - Tepki ve sayı; revision, status, statusDeadline ve pointsAwarded alanlarına dokunmaz.

3) Functions: rozetler — BR-13–17
   - domain/badge.ts (saf), data/badgeStore.ts, triggers/onStreakWrite.ts;
     onChallengeStatusChange genişler.
   - completeChallenge'a ve settle'a rozet kodu EKLEME.
   - scripts/badges.json, seed-badges.mjs ve package.json'da seed:badges. Ad ve açıklamalar
     Türkçe ve İngilizce. seed-categories.mjs ile ortak kısmı tek yerde tut.

4) Functions: hesap silme — BR-19
   - Yorumlar ve userBadges silinir, tepkiler kanıtlardan çıkarılır. "Bir adımın hatası
     diğerlerini durdurmaz" düzenini koru. TODO(prompt-09)'u bırak.

5) Domain ve data (Dart) — modül §8.1, §8.2
   - Yeni paket ekleme. CheckInDto, reactions ve commentCount alanı olmayan kaydı okur.
   - UI, yorum ve tepki düğmelerini yalnızca commentActions ve canReact'ten öğrenir.

6) Ekranlar: yorum ve tepki — modül §8.3, §9
   - S13'te tepki satırı ve yorumlar; S15'te ikisi de yok. Akış kartında sayılar.
   - _ReportDialog yoruma özel başlık ve açıklama alır.
   - Onay animasyonu ve hakem ekranı, yorum veya tepki gelince yeniden tetiklenmez.

7) Ekranlar: rozet vitrini — modül §8.3, §9
   - S19 ve S20'de vitrin ve ayrıntı penceresi. Profil, vitrin yüklenmese de açılır.
   - Bütün akışlar oturumdaki uid'e bağlıdır. Metinler app_tr.arb + app_en.arb; rozet adı ve
     açıklaması tanımdan, seçili dilde. %200 yazı boyutunda taşma olmamalı.

8) Testler
   - Modül §12'deki plan. Eşzamanlılık, emulator'da: tepki ile hakem kararı, yorum ile kanıt
     silme, iki düellonun aynı anda bitmesi.
   - backend-e2e.mjs: yorum → sayı; tepki; kanıt silme → yorumsuz yeni kanıt; bitiş → rozetler;
     hesap silme → hiçbiri kalmaz.

9) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md, README (proje durumu, seed:badges),
     modül dokümanının Durum alanı.
   - Prompt 09 ve 10'a bırakılanları §7'de listele. En az şunlar: comment ve badge_awarded
     bildirimleri, rozet yönetimi ve görseli, gizlenen yorumu geri açma, rapor kuyruğu.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme.
- Kullanıcıya ham Firebase hatası gösterme. Analitiğe ve loglara yorum metni veya kimlik yazma;
  Function loglarında yalnızca doküman ID'si olabilir.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme,
  deploy etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `functions/src/domain/`: `badge.ts`, `reaction.ts`; `functions/src/data/badgeStore.ts`
- [x] Yeni Function'lar: `reactToCheckIn`, `onCommentWrite`, `onStreakWrite`; genişletilmiş `onChallengeStatusChange`, `deleteCheckIn`, `onUserDelete`
- [x] `seed:badges` betiği ve altı rozet tanımı
- [x] `firestore.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `lib/features/comments/` ve `lib/features/badges/`
- [x] S13'te yorum ve tepkiler, akış kartında sayılar, S19 ve S20'de vitrin
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (madde 9)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Üye, silinen veya gizlenen yorumu ne tek tek ne listeyle okuyabiliyor
- [x] Yorum veya tepki geldikten sonra hakemin açık ekrandaki kararı geçiyor
- [x] Silinip aynı gün yeniden yüklenen kanıt yorumsuz ve tepkisiz başlıyor
- [x] Rozet trigger'ları iki kez çalışınca ikinci çalıştırma hiçbir şeyi değiştirmiyor
- [x] İstemci tepki, yorum sayısı ve rozet yazamıyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. A sahip-oyuncu, B oyuncu, H hakem; 3 günlük, her gün düello. `tick` anları Prompt 07 §5'teki gibidir:
  1. `seed:badges` çalıştırılır; A kendi profilinde altı soluk rozet görür, B'nin profilini açınca rozet bölümü görmez
  2. A kanıt gönderir. B 🔥 verir, sonra 👏'ye geçer: sayı 1 kalır. A kendi kanıtına tepki veremez
  3. B yorum yazar; A'nın açık ekranında belirir. Akış yenilenince kartta tepki ve yorum sayısı görünür
  4. H, 3. adımdan önce açtığı inceleme ekranından onaylar: karar geçer
  5. A yorum yazar ve siler; H, B'nin yorumunu gizler; B'nin ekranında ikisi de kaybolur
  6. B kanıt gönderir, A yorum yazar, B kanıtı silip yeniden yükler: yeni kanıt yorumsuzdur
  7. A, B'nin bir yorumunu bildirir: rapor `targetType: comment` ile oluşur
  8. Üç günün üçünde de A'nın kanıtı onaylanır, B sonraki günleri kaçırır; son `tick` ile düello biter. A İlk Düello, Kusursuz Düello ve Şampiyon'u; B, bir onayı varsa yalnızca İlk Düello'yu alır
  9. A ikinci bir düelloyu kazanır (kayıtlar betikle hazırlanabilir): Şampiyon "×2", İlk Düello tek görünür
  10. Bağlantı kesikken yazılan yorum hata verir, metin alanda kalır; bağlantı gelince kendiliğinden gönderilmez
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
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories)
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:badges)
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayan: yorumların bileşik indeksi. İlk gerçek projede denenmelidir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler ve gerçek telefondaki manuel akış tamam. CI geçti.

### Doğrulananlar
2026-12-28:
- **Uygulama:** `flutter analyze` ve `dart format` temiz, `flutter test` 957/957. Android dev derlemesi geçti.
- **Functions:** lint ve tip denetimi temiz, birim 402/402, emulator 307/307. `test:e2e` 90 kontrolün hepsi geçti.
- **Security Rules:** 478/478.
- **Eşzamanlılık (emulator'da):** tepki ile hakem kararı, sekiz kişinin aynı anda tepkisi, iki düellonun aynı anda bitmesi, aynı rozetin iki kez dağıtılması, tepki ile hesap silme. `test:e2e` içinde, gerçek kurallarla: kanıt silinirken aralıksız gönderilen yorumlardan silmeden önce yazılanların hepsi `deleted` oldu, sonrakiler reddedildi (iki çalıştırmada da).
- **Testlerin sınanması:** Kodun kopyalarına yedi kasıtlı hata kondu (yorumların kanıtla silinmemesi, tepkinin `revision` değiştirmesi, rozette kullanıcı ve tekrar denetiminin kalkması, tepkinin geri dönmemesi, hakem ekranında yorum, "zaten silinmiş" denetiminin kalkması, taslağın kaybolması). Sonuncusunu ilk yazılan test yakalamadı; test sıkılaştırıldı, şimdi yedisi de yakalanıyor.
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.
- **CI:** PR #21'de 7 job'ın hepsi geçti (Flutter, Android, iOS dev/staging/prod, Functions, Security Rules).

**Manuel akış (§5, 10 adım), 2026-12-28:** Android 13 telefon (Infinix X6833B), USB ile bilgisayardaki emulator'lara bağlı; telefon bilgisayardan kumandayla kullanıldı. On adımın hepsi beklendiği gibi sonuçlandı, sonuçlar sunucudaki kayıtlardan da denetlendi.
- **Telefonda yapılanlar:** A ve B'nin ilk gün kanıtları (kamera), kanıtı silip yeniden yükleme, tepki verme ve değiştirme, yorum yazma ve silme, hakemin onayı ve yorum gizlemesi, bildirme, profiller ve rozet ayrıntısı.
- **Betikle yapılanlar:** hesaplar, arkadaşlıklar ve düellolar; başka bir ekran açıkken gelen tepki ve yorumlar; sonraki günlerin kanıtları (gelecek tarihli oldukları için) ve onayları, `tick`, ikinci düello.
- **Arada yeniden kurulan ortam:** 7. adımdan sonra emulator'lar kapandığı için 8. ve 9. adımlar yeni hesaplarla, aynı düzende yapıldı.
- **Bağlantı kesikken yorum:** 8 saniyede hata çıktı, metin alanda kaldı; bağlantı dönünce kendiliğinden gitmedi, elle gönderilince gitti.
- **Tema:** rozetler koyu ve açık temada okunaklı.

Emulator takımları aynı anda, her biri kendi kopyasında ve kendi portlarında çalıştırıldı; komutlar §6'dakilerle aynı testleri çalıştırır.

### Doğrulanmayanlar
- [ ] Telefonda TalkBack ile kullanım.
- [ ] Yorumların bileşik indeksi: emulator eksik indeksi bildirmez, ilk gerçek projede denenmeli.
- [ ] Bağımsız inceleme yapılmadı (Prompt 07'de yapılmıştı).

### Bulunan ve düzeltilen hatalar
- **Manuel akış:** Tepki seçilince çıkan onay işareti düğmeyi genişletiyor, beşinci emoji alt satıra kayıyor ve ekran zıplıyordu. Seçim artık kalın çerçeve ve dolguyla gösteriliyor; beş emoji tek satırda, her biri en az 48×48. Telefonda yeniden denendi, widget testi eklendi.

### Kararlar ve sapmalar
- **Yorum sayfalama:** "Daha eski yorumlar" ayrı bir sayfa eklemez, canlı sorgunun sınırını 30 artırır. Böylece eski bir yorum da silinince ekrandan kaybolur; karşılığında liste büyürken baştaki yorumlar yeniden okunur.
- **Vitrin satır satırdır:** Alınmamış rozetin koşulu listede de yazdığı için ızgara yerine satır kullanıldı; %200 yazı boyutunda da sığar.
- **Reddedilen yorum yazma ve silme** `ConflictFailure` olur ("Durum değişti…"): arayüz yalnızca az önce izinli olanı gösterdiği için ret, durumun değiştiği anlamına gelir.
- `badgeIdOf` yerine `userBadgeIdOf`; `earnedBadges` sayılarla birlikte biten düelloda kazanılanları (`here`) da alır.
- `runAll` (`functions/src/data/runAll.ts`): davet kapatma ve rozet dağıtımı gibi birbirini durdurmaması gereken adımlar için.
- Akış kartındaki sayılar hakem kuyruğunda (S14) gösterilmez.

### Anlamı değişen testler
Yalnızca §2.4'te adı geçenler değişti.

### Sonraki prompt'lara kalanlar
- **Prompt 09:** `comment` ve `badge_awarded` bildirimleri; `onUserDelete` içindeki `TODO(prompt-09)`.
- **Prompt 10:** Rozet yönetimi (CRUD) ve görseli, gizlenen yorumu geri açma, rapor kuyruğu, admin'in yorum gizleme ekranı (kural hazır).

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-28 | İlk sürüm: modül dokümanıyla birlikte yazıldı. D1–D14 onaylandı, kararlar docs/02–06'ya işlendi |
| 2026-12-28 | Kod ve testler yazıldı; §7 dolduruldu. Telefondaki manuel akış bekliyor |
| 2026-12-28 | Telefondaki manuel akış tamamlandı, tepki satırı düzeltildi |
