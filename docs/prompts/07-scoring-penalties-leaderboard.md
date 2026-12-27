# Prompt 07 — Puan, Seri, Ceza ve Liderlik

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-27 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 05, 06 |
| Referans dokümanlar | `docs/modules/leaderboard-penalties.md` (birincil), `docs/modules/checkins-review.md`, `docs/modules/challenges.md`, `docs/02-functional-requirements.md` §6, `docs/04-database-design.md` §3.3, §3.5–3.10, §5–6, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–6 |

---

## 1. Hedef

Kanıt kararından düellonun kazananına kadar olan akışı Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Onayın puana ve seriye, kaçırılan günün ve kesin reddin ceza puanına dönüşmesi
- Sosyal cezanın fotoğrafla kanıtlanması; hakemin tamamlaması veya affetmesi
- Düellonun kendiliğinden bitmesi, sıra ve kazananlar
- Liderlik sekmesi, sonuç kartı, cezalar ekranı, takvimde kaçırılan gün
- Profilde genel seri, onay animasyonu
- Hesap silinince ceza fotoğraflarının ve genel serinin temizlenmesi

**Kapsam dışı:**
- Rozet, yorum, tepki (Prompt 08); bildirim ve hatırlatma (Prompt 09)
- Dondurulan günlerin telafisi, ikinci retten sonra admin'e başvuru, admin ekranı (Prompt 10)
- Ceza katlanması (FR-SC-04, P2)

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

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/leaderboard-penalties.md (birincil: BR-01…25, §5, §6, §8, §9, §11)
  - docs/prompts/07-scoring-penalties-leaderboard.md §2 (mevcut durum, tuzaklar, D1–D15)
  - docs/modules/checkins-review.md     (BR-05, BR-07, BR-13–18, §6.2, §8.4, §11)
  - docs/modules/challenges.md          (BR-03, BR-16–20)
  - docs/02-functional-requirements.md  (§6)
  - docs/04-database-design.md          (§3.3, §3.5–3.10, §5, §6)
  - docs/05-ui-ux-guidelines.md         (§3–§7)
  - docs/06-authentication-authorization.md (§2.2, §3–§6)
  - docs/prompts/06-checkins-review.md §7

D12–D15 onaylanmadıysa BAŞLAMA, önce bana sor. Onaylandıysa ilk commit dokümanlardır: kararları
modül dokümanına işle, "Onay bekliyor" işaretlerini kaldır; D12'yi docs/02 §6.4'e, D14'ü docs/05
S10 satırına yaz. Önerilenden farklı onaylanan kararda ilgili kuralı ve örneği de düzelt.

GÖREV: docs/modules/leaderboard-penalties.md'yi uçtan uca uygula. Rozet, yorum, tepki ve
bildirim YAZMA; bunlar için boş bölüm veya sekme de gösterme.

Sırayı koru: önce Functions ve kurallar (1–5), testleri geçtikten sonra uygulama (6–8). Her
maddede önce testi yaz, başarısız olduğunu gör, sonra uygula. Her madde ayrı commit'tir.

1) Functions: saf hesap (functions/src/domain, birim testli) — BR-01–09, BR-14, BR-15, BR-24
   - scoring.ts: isFinalRejection(checkIn); standingOf(rules, checkIns, penalties, closedThrough).
     Sonuç; score, currentStreak, longestStreak, approvedCount, rejectedCount, missedCount,
     penaltyCount ve gün başına puandır. score bitiş bonusunu içermez. rules, ilk sayılan günü
     de taşır; kısaltılmış haftalık hedef onaylanan D15'e göre uygulanır (BR-05, BR-09).
   - closing.ts: lastClosedDay(challenge, now); missedDays(challenge, closedThrough, through,
     checkIns). Gün bitiminden sonraki pay 5 dakikadır.
   - globalStreak.ts: addApprovedDay(streak, dayKey). result.ts: resultOf(players, perfectBonus).
   - En az şu örnekler test edilir (günlük, ceza puansız): onay onay onay = 36; onay kaçırma
     onay = 17 ve seri 1; onay açık onay = 23 ve seri 2; açık olan kesin reddedilirse 17 ve
     seri 1; 12. ardışık onay 20 puan. Haftada 3: üç onay = 31. Haftada 2: üç onay = 21.
     Haftada 6, ilk haftada 5 gün sayılıyor: beş onay = 51 ve seri 1 (D15).
   - test/fixtures/rankings.json: sıralama örnekleri; madde 6'da Dart da çalıştırır.

2) Functions: karar puanı yazar, ret kesinleşir — BR-02, BR-07, BR-11, BR-18–20, BR-24
   - data/standingStore.ts: loadPlayer(tx, db, challengeId, uid) ilk yazmadan önce okur;
     settle(tx, db, player, change, now) yazar. Yalnızca değişen pointsAwarded yazılır. Düello
     dokümanı ve başka oyuncunun kaydı yazılmaz.
   - applyDecision, loadPlayer'ın sonucunu alır ve settle'ı çağırır. Bütün çağıranlar değişir;
     var olan testlerin karar ve hata beklentileri değişmez. checkIns.emulator.test.ts'teki
     runTick testi istisnadır: sonuca yeni listeler girer, dayKey'siz örnek kanıtlara dayKey eklenir.
   - scheduled/finalizeRejections.ts: rejected ve süresi geçmiş kanıtın süresini null yapar ve
     settle eder. Kanıt başına bir transaction; durum ve süre yeniden okunur; yalnızca active.
   - requireCanAppeal, süresi null olan redde deadline-passed verir. EXPIRES'a rejected EKLEME.
   - Ceza kaydı create ile, kanıtın ID'siyle yazılır.
   - users dokümanı yoksa genel seri yazılmaz.

3) Functions: gün kapanışı ve bitiş — BR-08–17
   - scheduled/closeDays.ts: oyuncu başına bir transaction. missed kaydı modül §5'teki bütün
     alanları taşır. Düellodaki closedThrough, bütün aktif oyuncular bitince yazılır.
   - scheduled/completeChallenges.ts: BR-12'nin bütün koşulları ve BR-17'nin bütün yazmaları tek
     transaction'da. Yeni indeks: challenges, status ASC, endDate ASC.
   - runTick adımları sırayla çalıştırır: başlat, süresi dolanlar, kesinleşen retler, gün
     kapanışı, bitiş. Bir adımın veya tek bir kaydın hatası diğerlerini durdurmaz, sonunda
     bildirilir. Sayfalama, hatalı kayıtta takılmamalı.
   - onChallengeStatusChange: active → completed geçişinde bekleyen hakem daveti expired olur.
   - D13 onaylandıysa: leaveChallenge, active düelloda endDate'ten sonra challenge-not-open verir;
     Dart'ta allowedActions ayrılmayı göstermez. modules/challenges BR-16 ve §6.2 ile docs/06
     dipnot 5'i güncelle.
   - lastCheckInDayKey'i COUNTERS'tan ve rules-tests/test/helpers/world.ts'ten kaldır;
     perfectBonus: 0 ve closedThrough: null ekle.

4) Functions ve kurallar: ceza işlemleri — BR-21–23, modül §6.3, §8.4, §11
   - domain/penalty.ts: penaltyActions, modül §6.3'ün tamamı. test/fixtures/penalty_actions.json
     örneklerini madde 6'da Dart da çalıştırır.
   - callable/penalties.ts: submitPenaltyProof ve resolvePenalty, checkInHandler düzeniyle.
     Yolu Function kurar; dosyanın varlığı, türü ve boyutu Storage'dan okunur; proofMedia
     create ile yazılır. Yinelenen istek modül §11'deki gibi zararsızdır.
   - Bitmiş düelloda affetme settle ÇAĞIRMAZ; yalnızca cezanın durumu değişir.
   - firestore.rules: penalties ve proofMedia istemciye tamamen kapanır, okuma değişmez.
     streaks okuması yalnızca scope == global olur. Kullanılmayan yardımcıları sil.
   - storage.rules penalties: okuma yalnızca get; silme kapanır; create değişmez.
   - rules-tests: yalnızca bu değişiklikler yüzünden anlamı değişen testleri güncelle, hangilerini
     neden değiştirdiğini §7'ye yaz. Kapanan her yol için oyuncu, hakem ve admin ile ret testi.

5) Functions: hesap silme — BR-25
   - Ceza dosyaları ve genel seri silinir, cezaların proofMediaIds'i boşalır. Mevcut "bir adımın
     hatası diğerlerini durdurmaz" düzenini koru. TODO(prompt-09)'u bırak.

6) Domain ve data (Dart) — modül §8.1, §8.2
   - Yeni paket ekleme. Puan hesabını Dart'ta tekrarlama.
   - UI ceza düğmelerini yalnızca penaltyActions'tan öğrenir.
   - checkInActions: süresi null olan redde itiraz yok, missed kaydında bildirme yok.
   - CheckInDto, modül §5'teki missed kaydını hatasız okur.
   - CheckInErrorCode'a penalty-not-found ve penalty-closed eklenir.
   - PhotoUploader: yükleme döngüsü CheckInForm'dan taşınır. Var olan form testlerinin
     beklentileri değişmez. ProofPhotoPicker'ın checkInId parametresi target olur.

7) Ekranlar: liderlik, sonuç, kaçırılan gün — modül §8.3, §9
   - Üç sekme; sonuç kartı; takvim, akış ve kanıt detayında missed; onay animasyonu.
   - /challenges/:id/leaderboard Liderlik sekmesini açar.
   - Bitmiş düelloda Özet'te takvim kalır. D14 onaylandıysa "Sonuçlar kesinleşiyor" bilgisi.
   - Kaçırılan gün "0 fotoğraf" yazmaz, fotoğraf bölümü göstermez.

8) Ekranlar: cezalar ve genel seri — modül §8.3, §9
   - Liderlik sekmesindeki "Cezalar" düğmesi active, frozen ve completed düelloda S17'yi açar.
   - Ceza kanıtı formu; kamera açıkken kapanan uygulamanın fotoğrafı aynı cezaya döner.
   - Affetme gerekçe ister. Bir karar işlerken bütün düğmeler kapanır.
   - S19 ve S20'de genel seri.
   - Bütün akışlar oturumdaki uid'e bağlıdır. Her ekran Loading / Error / Empty / Data. Metinler
     app_tr.arb + app_en.arb. %200 yazı boyutunda taşma olmamalı.

9) Testler
   - Modül §12'deki plan. BR-02–BR-06, BR-09, BR-12, BR-15 ve §6.3'ün her satırı test edilir.
   - Süre sınırları handler'a verilen now ile, sınırın iki yanında denenir.
   - Eşzamanlılık, emulator'da: itiraz ile kesinleşme, gönderim ile gün kapanışı, tamamlandı ile
     affetme, affetme ile bitiş, iki düellodan aynı anda gelen onayın genel seriye yazılması.
   - backend-e2e.mjs: onay → puan; boş gün → kaçırma ve ceza; ceza kanıtı → tamamlandı; son gün
     → bitiş, kazanan ve istatistik.

10) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md, README (proje durumu), modül
     dokümanının Durum alanı.
   - Prompt 08, 09 ve 10'a bırakılanları §7'de listele. En az şunlar: rozetin nereden
     dağıtılacağı, ceza ve bitiş bildirimleri, dondurulan günlerin telafisi.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme.
- Kullanıcıya ham Firebase hatası gösterme. Analitiğe ve loglara gerekçe, görev metni, dosya yolu
  veya kimlik yazma; Function loglarında yalnızca doküman ID'si olabilir.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme,
  deploy etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `functions/src/domain/`: `scoring.ts`, `closing.ts`, `globalStreak.ts`, `result.ts`, `penalty.ts`
- [x] `functions/src/data/standingStore.ts`; genişletilmiş `applyDecision`, `dailyChallengeTick`, `onChallengeStatusChange`, `onUserDelete`
- [x] 2 yeni callable: `submitPenaltyProof`, `resolvePenalty`
- [x] `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `rules-tests/`
- [x] `lib/features/leaderboard/` ve `lib/features/penalties/`
- [x] Liderlik sekmesi, sonuç kartı, S17, kaçırılan gün, onay animasyonu, profilde genel seri; yeni rotalar
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (madde 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] Modül BR-02–BR-06, BR-09, BR-12, BR-15 ve §6.3'ün her satırı test edilmiş
- [x] Zamanlayıcının her adımı iki kez çalışınca ikinci çalıştırma hiçbir şeyi değiştirmiyor
- [x] Geç gelen ret sonraki günlerin puanını düzeltiyor; kesinleşen redde itiraz edilemiyor
- [x] İstemci puan, seri, ceza ve ceza fotoğrafı kaydı yazamıyor; ceza dosyasını silemiyor
- [x] Bitmiş düelloda hiçbir işlem puanı, sırayı veya kazananı değiştirmiyor
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. Bir gün bitiminden 5 dakika sonra kapandığı için `tick` anları düellonun saat diliminde ertesi gün 00:10'dur. Hesaplar: A sahip-oyuncu, B oyuncu, H hakem. Düello 3 günlük, her gün, ceza "ikisi birden": 5 puan ve "Gruba kahve ısmarla":
  1. A düelloyu kurar, B ve H kabul eder; `start-now` ile bugün başlar. Liderlik sekmesinde herkes 0 puandır
  2. A kanıt gönderir, ekranı açık bırakır; H'nin onayı bilgisayardan, H'nin oturumuyla emulator'daki `reviewCheckIn` çağrılarak verilir. A'da animasyon oynar, puanı 11 olur, profilinde genel seri 1 görünür
  3. B kanıt gönderir, H reddeder. B'nin puanı değişmez
  4. `tick`, ikinci günün 00:10'uyla çalıştırılır: kaçırma yazılmaz (iki oyuncunun da kanıtı var)
  5. `tick`, üçüncü günün 00:10'uyla çalıştırılır: B'nin reddi kesinleşir; A ve B'nin ikinci günü "Kaçırıldı" olur. A 1, B −20 puandır; A'nın bir, B'nin iki cezası vardır
  6. A ceza kanıtı yükler; H tamamlandı der. A'nın puanı değişmez
  7. H, B'nin bir cezasını gerekçeyle affeder: B −15 olur
  8. `tick`, son günün ertesinin 00:10'uyla çalıştırılır: düello biter. A −9, B −25 puandır; A kazanan görünür, profilinde kazandığı düello 1 olur
  9. H, B'nin kalan cezalarından birini affeder: ceza kapanır; puan, ceza sayısı ve sıra değişmez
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
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run start-now -- --challenge <düello ID>)
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at <§5'teki an>)

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayanlar: zamanlayıcının gerçekten 15 dakikada bir çalışması ve bileşik indeksler. İkisi de ilk gerçek projede denenmelidir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, bağımsız incelemeler ve gerçek telefondaki manuel akış tamam. CI geçti.

### Doğrulananlar
2026-12-27:
- **Uygulama:** `flutter analyze` ve `dart format` temiz, `flutter test` 889/889. Android dev derlemesi geçti.
- **Functions:** lint ve build temiz, birim 372/372, emulator 286/286. `test:e2e` 78 kontrolün hepsi geçti.
- **Security Rules:** 468/468.
- **Puan hesabı:** Modül dokümanından ayrıca yazılan ikinci bir hesapla 6000 rastgele zaman çizgisinde karşılaştırıldı (günlük ve haftalık, 12 saat dilimi); sonuçlar aynı. Karşılaştırma aşağıdaki iki sunucu düzeltmesinden önce yapıldı. Geç başlama sınırı bu yöntemle sınanamadı, ayrı birim testleri var.
- **Eşzamanlılık (emulator'da):** itiraz ile kesinleşme, gönderim ve ayrılma ile gün kapanışı, tamamlandı ile affetme, affetme ile bitiş, iki düellodan aynı anda gelen onay.
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.
- **CI:** PR #18'de ve birleşmeden sonra `main`'de 7 job'ın hepsi geçti (Flutter, Android, iOS dev/staging/prod, Functions, Security Rules).

**Manuel akış (§5, 9 adım), 2026-12-27:** Android 13 telefon (Infinix Note 30), USB ile bilgisayardaki emulator'lara bağlı. Dokuz adımın hepsi beklendiği gibi sonuçlandı; puan, sıra ve cezalar sunucudaki kayıtlardan da denetlendi. Telefon baştan sona bilgisayardan kumandayla kullanıldı.
- **Telefonda yapılanlar:** düelloyu kurma ve yayınlama, A'nın kanıtı ve ceza kanıtı (kamera), hakemin "tamamlandı" ve iki "affet" kararı. 10 karakterden kısa gerekçe kabul edilmedi.
- **Betikle yapılanlar:** hesaplar ve arkadaşlıkları, davet kabulleri, B'nin kanıtı, ilk kanıtların onayı ve reddi, günlerin ilerletilmesi (`tick`).
- **Onay animasyonu:** ekran kaydında oynadığı görüldü.
- **Kamera açıkken kapanan uygulama:** ceza kanıtında çekilen fotoğraf, form yeniden açılınca geldi ve gönderildi.
- **"Sonuçlar kesinleşiyor":** son günü geçmiş, bir kanıtı incelemede olan ikinci düello (kayıtları kopyalanarak hazırlandı) `tick`'te bitmedi, onaydan sonraki `tick`'te bitti. Bu sırada "Ayrıl" menüsü yoktu.
- **%200 yazı boyutu:** yeni ekranlarda kesilme veya taşma görülmedi.

### Doğrulanmayanlar
- [ ] Telefonda TalkBack ile kullanım, ceza kanıtını bağlantı kesikken gönderme ve açık tema.
- [ ] Liderlikteki avatar düzeltmesi (aşağıda) telefonda yeniden denenmedi; widget testi var.
- [ ] Zamanlayıcının 15 dakikada bir çalışması ve yeni bileşik indeks (`challenges`: `status`, `endDate`): ilk gerçek projede denenmeli.

### Bulunan ve düzeltilen hatalar
- **Sunucu incelemesi:**
  - Hesap silinirken çalışan gün kapanışı, silinen oyuncuya kaçırma ve ceza yazabiliyordu.
  - Saatin gece yarısı ileri alındığı yerlerde geç başlama sınırı bir saat erken doluyordu.
- **Arayüz incelemesi:**
  - Üçüncü sekmeyle birlikte sekme adları büyük yazıda kesiliyordu.
  - Yanıtı kaybolan ceza kanıtı, form meşgulken sunucuda görünürse form kapanmıyordu.
  - Affedilen ceza hâlâ "−5 puan" gösteriyordu; "Hakem bakıyor" yerine başka metin yazıyordu.
- **Manuel akış:** Liderlikte kendi satırının dolgu rengi avatarla aynıydı, avatarın dairesi görünmüyordu. Satır artık çerçeveyle vurgulanıyor.
- İki incelemede de bozuk kodu fark etmeyen testler bulundu ve sıkılaştırıldı.

### Kararlar ve sapmalar
- `ScoringRules` ilk sayılan günü de taşır; kısaltılmış haftalık hedef (D15) tek yerde hesaplanır (`closing.ts`).
- Ceza fotoğrafının kaydında `checkInId` yerine `penaltyId` vardır. Ceza ile kanıtın ID'si aynı olduğu için kamera hedefi `penalty:<id>` biçimindedir.
- Bir oyuncunun son saniyedeki gönderimi gün kapanışıyla çakışırsa o tur hata bildirebilir; sonraki tur tamamlar, yanlış veri oluşmaz.
- Ceza listesinde adlar Türkçe alfabeye göre sıralanmaz (Ç ve Ş sonda).

### Onay bekleyen seçimler
Dokümanda yazmıyordu, uygulanırken seçildi:
- Affedilen cezada puan gösterilmez. Düello bittikten sonra affedilen `both` cezasında puan aslında düşülmüş kalır (D4), ama kart bunu yazmaz: kayıt, affın bitişten önce mi sonra mı olduğunu söylemiyor.
- Genel seride "bugün", profil sahibinin saat dilimindeki gündür.

### Bilinen eksikler
- Ceza ID'sini bilen, üye olmayan bir kullanıcı hata mesajından cezanın var olup olmadığını anlayabilir; içeriğini göremez. Check-in callable'ları da böyle olduğu için bırakıldı.
- Onay animasyonu, bugün kartının üstünde bir pencere açıkken arkada oynayabilir; başka ekrandan dönüldükten sonraki yarım saniyede gelen onayda oynamaz.
- Kanıt formunda (Prompt 06) da, yanıtı kaybolan gönderim form meşgulken sunucuda görünürse form açık kalabilir. Ceza formundaki düzeltme oraya taşınmadı: bu prompt'un kapsamı dışında.

### Sonraki prompt'lara kalanlar
- **Prompt 08:** Rozetin nereden dağıtılacağı. Bitiş `completeChallenge`'ın tek transaction'ıdır; `onChallengeStatusChange` bitişi de görür.
- **Prompt 09:** Ceza ve bitiş bildirimleri; `onUserDelete` içindeki `TODO(prompt-09)`.
- **Prompt 10:** Dondurulan günlerin telafisi (bugün kaçırılmış sayılır), admin'in ceza düğmeleri (sunucu hazır), hakemsiz kalan bitmiş düellonun açık cezaları.

### Anlamı değişen kural testleri (madde 4)

| Dosya | Eski beklenti | Yeni beklenti ve neden |
|---|---|---|
| `rules-tests/test/penalties.test.ts` | Oyuncu ceza kanıtı gönderir, hakem veya admin tamamlar ya da affeder; alan denetimleri | Üçü de yazamaz: bu işler `submitPenaltyProof` ve `resolvePenalty`'dedir. Alan ve izin denetimleri Functions testlerine taşındı |
| `rules-tests/test/penalties.test.ts` | Oyuncu ceza fotoğrafı kaydını açar ve `pending` iken siler | `proofMedia` istemciye kapalı: kaydı Function açar |
| `rules-tests/test/penalties.test.ts` | Düello serisini sahibi, üyeler ve admin okur (S3) | Yalnızca `scope == global` okunur: düello serisi kaydı artık tutulmuyor (D11) |
| `rules-tests/test/storage.test.ts` | Cezalı oyuncu `pending` iken ceza fotoğrafını siler | Kimse silemez ve listeleyemez: denetlenmiş bir yol yeniden boşalmamalı |
| `rules-tests/test/banned-users.test.ts` | Engelli hakem cezayı sonuçlandıramaz | Yazma herkese kapalı olduğu için örnek "cezayı okuyamaz" oldu |

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-27 | İlk sürüm: modül dokümanıyla birlikte yazıldı. D1–D11 önerildiği gibi onaylandı, kararlar docs/02–06'ya işlendi |
| 2026-12-27 | Dört bağımsız incelemenin bulguları işlendi; D12–D15 onaya sunuldu |
| 2026-12-27 | D12–D15 önerildiği gibi onaylandı ve dokümanlara işlendi; uygulama başladı |
| 2026-12-27 | Uygulandı, iki aşamada dört bağımsız incelemenin bulguları işlendi |
| 2026-12-27 | Telefondaki manuel akış yapıldı, avatar kusuru düzeltildi; tamamlandı |
