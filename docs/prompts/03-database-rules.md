# Prompt 03 — Firestore & Storage Security Rules

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-22 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 01, 02 |
| Referans dokümanlar | `docs/06-authentication-authorization.md` §2–4, §6 (birincil), `docs/04-database-design.md` §3, §5, `docs/02-functional-requirements.md` §2–7, `docs/03-technical-architecture.md` §4.3 |

---

## 1. Hedef

Prompt 02'de açılmayan bütün koleksiyonların Firestore kurallarını ve Storage kurallarını yazmak, her kuralı emulator'da test etmek:

- **Firestore:** `roles`, `challengeCategories`, `badges`, `challenges`, `challengeParticipants`, `challengeInvites`, `dailyCheckIns`, `proofMedia`, `checkInReviews`, `penalties`, `streaks`, `userBadges`, `comments`, `friendships`, `notifications`, `reports`
- **Storage:** `avatars/`, `proofs/`, `penalties/`, `badges/`
- **Testler:** her koleksiyonun her işlemi için izin ve ret senaryoları, liste sorguları dahil
- **Dokümanlar:** §2.3'te onaylanan kararların docs/04 ve docs/06'ya işlenmesi

**Kapsam dışı:**
- Cloud Functions (trigger ve callable'lar ilgili modülün prompt'unda yazılır)
- Flutter kodu ve ekranlar
- `firestore.indexes.json` (indeksler, sorguyu kullanan prompt'ta eklenir)
- `users`, `users/{uid}/private/data` ve `usernames` kurallarının davranışını değiştirmek (Prompt 02'de tamamlandı)
- Kuralları gerçek bir Firebase projesine deploy etmek

## 2. Bağlam

### 2.1 Mevcut durum

- `firestore.rules`: auth koleksiyonları açık, geri kalan her şey reddediliyor. `signedIn`, `uid`, `isAdmin`, `isOwner(id)`, `userDoc`, `isActiveUser`, `onlyChanges`, `isNullOrString` yardımcıları var.
- `storage.rules`: her şeyi reddeden bir yer tutucu.
- `rules-tests/`: 28 test, tek dosya (`test/auth-collections.test.ts`). Sonundaki "everything else (until Prompt 03)" bloğu `challenges`'ın reddedildiğini varsayıyor; bu prompt'la geçersiz kalır.
- `npm run test:emulator` yalnızca Firestore emulator'ını başlatıyor. CI'daki `rules` job'u bu komutu Java 25 ile çalıştırıyor.

### 2.2 Dikkat edilecek noktalar

- **İsim çakışması:** Koddaki `isOwner(id)` "bu uid benim mi" demektir. docs/06 §3.2 taslağındaki `isOwner(cid)` ise düello sahibini sorar. Düello için `isChallengeOwner(cid)` kullanılır.
- **Yazma sırası:** docs/04 §5'e göre önce Storage'a yükleme, sonra `proofMedia`, en son `dailyCheckIns` yazılır. Medya oluşturulurken check-in dokümanı henüz yoktur; kurallar onun varlığını şart koşamaz.
- **Kurallar filtre değildir:** Bir liste sorgusu, ancak sorgudaki koşullar kuralı kanıtlıyorsa geçer. Tek doküman okuması geçen bir kural listede reddedilebilir.
- **Olmayan doküman:** `resource` null iken `resource.data` erişimi hata verir ve okuma reddedilir.
- **Erişim limitleri:** Kurallardaki `get()`/`exists()` çağrılarının istek başına üst sınırı vardır; Storage kurallarından Firestore'a erişimde sınır daha düşüktür. Yardımcı fonksiyonlar tasarlanmadan önce güncel sınırlar resmi dokümandan doğrulanır.
- **Function'lar henüz yok:** Kurallar yalnızca istemciyi sınırlar. Function'ların yazacağı veriler testlerde `withSecurityRulesDisabled` ile hazırlanır.

### 2.3 Kararlar (2026-12-22'de önerildiği gibi onaylandı)

docs/04 ve docs/06 bu konularda eksik, çelişkili ya da güvenlik açığı bırakıyor. **Öneri** sütunu varsayılandır; prompt başlatılmadan önce onaylanır veya değiştirilir. Onaylanan karar, eski doküman metninin yerine geçer.

**Ürün davranışını etkileyenler**

| # | Konu | Sorun | Öneri |
|---|---|---|---|
| K1 | Check-in oluşturma | docs/06 §3.4 kararı bu prompt'a bırakmış: istemci mi, callable mı? | **İstemci yazar.** Rules, `dayKey`'in olası saat dilimlerine göre "bugün" olabileceğini kabaca denetler; kesin gün ve pencere kontrolünü `onCheckInCreate` yapar (Prompt 06). docs/04 §5 akışı değişmez. |
| K2 | Yasaklı/askıdaki kullanıcının okuması | docs/06 §3.1(3) okuyamaz diyor, §3.3 tablosu `signedIn` diyor | Bu prompt'taki tüm koleksiyonlarda okuma da `isActiveUser()` ister. `users` kuralları aynı kalır, `/blocked` ekranı çalışmaya devam eder. |
| K3 | Check-in silme | Tablo yalnızca `submitted`, dipnot 8 `submitted \| pending_review` diyor | **Dipnot 8 geçerli:** iki durumda da, hakem kararı yokken (`lastReviewId` boş) düzenlenir ve silinir. |
| K4 | İtiraz gerekçesi | Gerekçe zorunlu ama yazılacağı alan yok; oyuncu `checkInReviews`'a yazamıyor | `dailyCheckIns.appealReason` alanı eklenir (10–500 karakter). |
| K5 | Ek kanıt | En fazla 3 fotoğraf sınırı, 3 fotoğrafla gelen oyuncunun ek kanıt yüklemesini engelliyor | `needs_more_proof` durumunda toplam sınır 6 olur; eski `mediaIds` korunur, yalnızca ekleme yapılır. |
| K6 | Oyuncu-hakem | `{cid}_{uid}` ID'si tek rol tutabiliyor | Kayıt `role: player` olur; hakemlik yetkisi `challenges.moderatorId`'den gelir. Kendi check-in'ini inceleyemez, **kendi cezasını da** kapatamaz veya affedemez. |
| K7 | Reddedilen arkadaşlık isteği | İstek sahibi kaydı silip tekrar tekrar istek atabilir | `declined` kaydı yalnızca isteği reddeden (addressee) silebilir. |

**Güvenlik ve teknik**

| # | Konu | Sorun | Öneri |
|---|---|---|---|
| K8 | Hakem kararı sahteciliği | §3.5 örneği `playerId` ve `challengeId`'yi check-in ile karşılaştırmıyor; hakem `playerId`'yi değiştirip kendi check-in'ini onaylayabilir | İkisi de gerçek check-in'den doğrulanır. `appeal_*` kararları yalnızca `appealed`, diğerleri yalnızca `pending_review` durumunda verilir. |
| K9 | Engeli kaldırma | "Taraflardan biri" silebildiği için engellenen kişi engeli silebilir | `blocked` kaydı yalnızca `blockedBy` değiştirebilir veya silebilir. |
| K10 | Kanıtın sonradan değiştirilmesi | Storage `write` izni, onaylanmış fotoğrafın üzerine yazmaya izin verir | Kanıt dosyaları yalnızca oluşturulur; üzerine yazılamaz. Silme, check-in hâlâ silinebilirken (K3) veya hiç oluşmamışken mümkündür. |
| K11 | Taslak düelloyu okuma | Katılımcı kaydını Function yazdığı için sahip kendi taslağını okuyamıyor | `challenges` okuması sahip ve atanmış hakeme de açılır. |
| K12 | "Düellolarım" sorgusu | `userId` ile yapılan sorguda üyelik kanıtlanamıyor | Kullanıcı kendi `challengeParticipants` kayıtlarını her durumda okur. |
| K13 | Düellonun sunucu alanları | `inviteCode` zorunlu ama benzersizliğini istemci garanti edemez | `inviteCode`, `participantCount`, `winnerIds` istemciye kapalıdır; Function yazar (Prompt 05). Sahip `moderatorAccepted`'ı `true` yapamaz; hakem değişirse değer `false` olmalıdır. |
| K14 | Snapshot alanları | İstemci başkasının adını ve avatarını yazabilir | İstemcinin yazdığı `userSnapshot`, `authorSnapshot` ve `categorySnapshot` kaynak dokümanla karşılaştırılır. |
| K15 | `updatedAt` | docs/04 her dokümanda istiyor, §3.3'teki alan listelerinde yok | Bu prompt'taki koleksiyonlarda her istemci güncellemesi `updatedAt == request.time` yazar. `users` kuralları değişmez. |
| K16 | Admin erişimi | §2.2 matrisi ile §3.3 tablosu uyuşmuyor | Matris geçerli: admin kanıt medyasını ve yorumları okur, yorum yazar, cezayı kapatır veya affeder. |
| K17 | Emoji tepkileri | `reactions` sayacının yazma kuralı tanımsız | İstemciye kapalı kalır; yöntem Prompt 08'de belirlenir. |

## 3. Prompt

```text
Sen kıdemli bir Firebase güvenlik mühendisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/prompts/03-database-rules.md §2   (mevcut durum ve K1–K17 kararları)
  - docs/06-authentication-authorization.md (§2.2 matris + dipnotlar, §3, §4, §6)
  - docs/04-database-design.md             (§3 alanlar, §5 yazma sırası)
  - docs/02-functional-requirements.md     (§2–§7)
  - docs/03-technical-architecture.md      (§4.3 Storage yolları)
  - firestore.rules, storage.rules, rules-tests/

GÖREV: Kalan koleksiyonların Firestore kurallarını ve Storage kurallarını testleriyle yaz.
Cloud Functions, Flutter kodu veya indeks YAZMA. Auth koleksiyonlarının davranışını DEĞİŞTİRME.

1) Kararları dokümanlara işle
   - §2.3'te onaylanan kararları docs/04 ve docs/06'ya yaz (yetki matrisi, dipnotlar,
     §3.2–§3.5 örnekleri, §3.3 ve §4 tabloları dahil). Bundan sonra doküman geçerlidir.
   - Resmi Firebase dokümanından get()/exists() sınırlarını doğrula: Firestore tek istek,
     toplu yazma/sorgu ve Storage'dan Firestore'a erişim. Sonucu docs/06 §3.1'e ekle.

2) Yardımcı fonksiyonlar (firestore.rules)
   - challenge(cid), participant(cid), isMember(cid), isPlayer(cid), isModerator(cid),
     isChallengeOwner(cid). Mevcut isOwner(id)'yi yeniden tanımlama.
   - Ortak doğrulayıcılar: string uzunluğu, createdAt/updatedAt == request.time,
     snapshot karşılaştırması (K14).
   - Create'te keys().hasOnly + hasAll, update'te onlyChanges kullan.
   - Aşağıda aksi yazmadıkça her okuma ve yazma isActiveUser() ister (K2); admin dahil.

3) Referans verisi
   - roles, challengeCategories, badges: aktif kullanıcı okur, admin yazar.
     isSystem == true olan rol silinemez. Alan listesi ve tipler docs/04 §3.2, §3.4, §3.11.

4) challenges
   - read: üye, sahip, atanmış hakem, admin (K11).
   - create: ownerId == uid, status == 'draft', moderatorAccepted == false,
     visibility == 'private'; sunucu alanları gönderilemez (K13).
   - Alan doğrulama: title 3–60, description ≤ 500, rules dolu ve ≤ 1000,
     maxParticipants 2–20, checkInWindow 0 ≤ start < end ≤ 1439, frequency
     (weekly ise timesPerWeek 1–7), proofRequirements 1 ≤ min ≤ max ≤ 3, penaltyRule
     (social/both ise socialText zorunlu), scoring docs/02 §6.1'deki sabit değerler (10/10/50),
     endDate > startDate ve süre en fazla 90 gün (yaz saati için 1 saat pay).
     categoryId var olan ve aktif bir kategori olmalı. Kesin 3–90 gün hesabı Prompt 05'te.
   - update (sahip): yalnızca draft/pending iken. ownerId, createdAt ve sunucu alanları
     değişmez. İzinli durum geçişleri: draft→pending, draft→cancelled, pending→cancelled.
     Sahip hiçbir zaman active, completed veya frozen yazamaz.
   - update (admin): yalnızca status + updatedAt. Geçişler: draft/pending/active→cancelled,
     active→frozen, frozen→active, frozen→cancelled.
   - delete: yok.

5) challengeParticipants
   - read: kendi kaydı (K12), aynı düellonun üyesi, düello sahibi/hakemi, admin.
   - update: yalnızca kendi kaydı, role == 'player', status active→left; düello pending veya
     active; hakem olan kullanıcı ayrılamaz (dipnot 5). create/delete: yok.

6) challengeInvites
   - read: davet eden veya davetli.
   - create: düello sahibi, düello draft/pending, inviterId == uid, inviteeId != uid ve var
     olan bir kullanıcı, status == 'pending'. role == 'moderator' ise
     inviteeId == challenge.moderatorId.
   - update: davetli, pending→accepted/declined, düello hâlâ draft/pending.
   - delete: düello sahibi.

7) dailyCheckIns
   - read: üye, admin. Kullanıcının kendi ID'siyle henüz olmayan bir check-in'i get etmesi
     reddedilmemeli ("bugün yükledim mi" kontrolü).
   - create: docs/06 §3.4 + K1. dayKey 8 haneli geçerli tarih; request.time, o günün
     UTC-12…UTC+14 aralığındaki olası sürelerinin içinde. mediaIds sayısı
     proofRequirements sınırlarında, tekrarsız. Her medya uid'e, bu düelloya ve bu check-in'e
     ait. noteRequired ise not zorunlu.
   - update, düzenleme: sahibi; status submitted/pending_review ve lastReviewId boş (K3);
     yalnızca note, mediaIds, updatedAt; create'teki doğrulamalar geçerli.
   - update, ek kanıt: sahibi; status needs_more_proof; yalnızca mediaIds, updatedAt; eski
     medyalar korunur, en az bir yeni medya eklenir, toplam ≤ 6 (K5); son kararın
     üzerinden 12 saat geçmemiş (FR-CI-07). Durumu Function değiştirir.
   - update, itiraz: sahibi; rejected→appealed, appealUsed henüz true değilken true yapılır,
     appealReason 10–500 (K4); son kararın (lastReviewId) üzerinden 24 saat geçmemiş.
   - Bütün istemci yazmaları düello active iken geçerlidir.
   - delete: sahibi, düzenleme ile aynı koşullar.
   - pointsAwarded, commentCount, reactions, reviewDeadline, lastReviewId istemciye kapalı.

8) proofMedia
   - read: üye, admin.
   - create: ownerId == uid, isPlayer, düello active, type == 'image', sizeBytes 1…5 MB,
     width/height > 0, source ve purpose enum. storagePath, docs/03 §4.3 yoluyla birebir aynı.
     purpose == 'penalty_proof' ise kendi pending cezası olmalı ve checkInId yerine
     penaltyId kullanılır.
   - update: yok. delete: sahibi; bağlı check-in yok ya da düzenlenebilir durumda (K3);
     ceza kanıtında ceza hâlâ pending.

9) checkInReviews (append-only)
   - read: üye, admin.
   - create: docs/06 §3.5 + K8. Düello active; reviewerId == uid; playerId ve challengeId
     check-in dokümanıyla aynı; playerId != uid; previousStatus gerçek durum; newStatus karara
     uygun; processed == false. reject ve appeal_reject için reason 10–500 karakter.
   - update, delete: yok (admin dahil).

10) penalties, streaks, userBadges
   - penalties read: üye, admin. create/delete: yok.
   - Oyuncu: kendi cezası, type social/both, pending→proof_submitted, 1–3 kendi
     penalty_proof medyası.
   - Hakem veya admin: pending/proof_submitted→completed/waived; resolvedBy == uid,
     resolvedAt == request.time; waived ise waiveReason 10–500. Kendi cezası olamaz (K6).
   - streaks, userBadges: aktif kullanıcı okur, kimse yazamaz.

11) comments
   - read: üye, admin.
   - create: üye veya admin; authorId == uid; text 1–300; status == 'visible'; checkInId var
     ve aynı düelloya ait.
   - update: yazar visible→deleted; hakem/admin visible→hidden ve hiddenBy == uid.
     Metin değişmez. delete: yok.

12) friendships
   - read: uid in userIds. Kendi uid'ini içeren, henüz olmayan ID get edilebilir.
   - create: requesterId == uid, addresseeId var olan başka bir kullanıcı, ID ve userIds
     alfabetik sıralı, status == 'pending'.
   - update: addressee pending→accepted/declined (respondedAt == request.time);
     iki taraf da engelleyebilir (blockedBy == uid); engeli yalnızca blockedBy değiştirir (K9).
   - delete: pending/accepted → iki taraf; declined → addressee (K7);
     blocked → blockedBy (K9).

13) notifications, reports
   - notifications: alıcı okur, yalnızca isRead (bool) + updatedAt günceller, siler.
     create: yok.
   - reports: admin okur. create: reporterId == uid, targetType enum, reason 1–500,
     status == 'open'. update: admin; status→resolved/dismissed, resolvedBy == uid, action.
     delete: yok.

14) storage.rules
   - avatars/{uid}/avatar.jpg: aktif kullanıcı okur; sahibi yazar ve siler;
     image/*, < 2 MB.
   - proofs/{cid}/{uid}/{checkInId}/{file}: üye ve admin okur; aktif oyuncu yalnızca kendi
     klasöründe oluşturur; image/*, < 5 MB. Üzerine yazma yok, silme K10'a göre.
   - penalties/{cid}/{uid}/{penaltyId}/{file}: aynı ilke; oluşturma ve silme yalnızca kendi
     cezası pending iken.
   - badges/{file}: aktif kullanıcı okur, admin yazar.
   - Diğer her yol reddedilir. Firestore erişim sınırı bir koşulu engellerse sessizce atlama:
     yasaklı kullanıcı ve üyelik kontrolünü koru, atlananı §7'ye yaz.

15) Testler (rules-tests/)
   - test:emulator betiğini `--only firestore,storage` yap; test ortamına storage.rules'u ekle.
   - Ortak kurulum ve fixture'ları test/helpers/ altına al; testleri konu bazında dosyalara
     böl: reference-data, challenges, participants-invites, checkins-media, reviews,
     penalties, social, notifications-reports, storage. Jest test dosyalarını sırayla çalıştırmalı.
   - Her koleksiyonun her işlemi için en az bir izin ve bir ret testi; ret testlerinde
     misafir, üye olmayan, yanlış rol, yasaklı kullanıcı ve izinsiz alan senaryoları.
   - Ret testi doğru sebepten geçmeli: geçerli bir fixture'dan yalnızca TEK alanı boz.
   - docs/06 §6'daki her madde ve K3–K16'nın her biri için adı kararı belirten bir test.
   - Liste sorguları: düellolarım, liderlik tablosu, hakem kuyruğu, check-in akışı,
     check-in yorumları, arkadaşlarım, bildirimlerim, davetlerim. Üye olmayanın aynı
     sorgusu reddedilmeli.
   - "everything else (until Prompt 03)" bloğunu, tanımsız bir yolun admin dahil herkese
     kapalı olduğunu doğrulayan testle değiştir. Diğer auth testleri değişmeden geçmeli.

16) Dokümantasyon
   - Bu dosyanın §7'sini doldur, Durum alanını ve docs/prompts/README.md'yi güncelle.
   - Function'lara bırakılan kontrolleri hangi prompt'ta yapılacağıyla birlikte §7'de listele.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme; önce kuralın mı testin mi yanlış olduğunu belirle.
- Kod ve yorumlar İngilizce, dokümanlar ve commit mesajları Türkçe.
- Ayrı branch'te çalış, sonunda draft PR aç. Deploy etme, merge etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [ ] `firestore.rules`: 16 yeni koleksiyonun kuralları; auth kuralları aynı
- [ ] `storage.rules`: `avatars`, `proofs`, `penalties`, `badges`
- [ ] `rules-tests/test/helpers/` ve konu bazında test dosyaları
- [ ] `rules-tests/package.json`: Firestore + Storage emulator'larıyla `test:emulator`
- [ ] `docs/04` ve `docs/06`: onaylanan kararlar işlenmiş
- [ ] Güncellenmiş `docs/prompts/README.md` ve bu dosyanın §7'si

## 5. Kabul Kriterleri

- [ ] `rules-tests/`: tip kontrolü temiz, bütün testler geçiyor
- [ ] Her koleksiyonun her işlemi için izin ve ret testi var
- [ ] docs/06 §6'daki bütün senaryolar test edilmiş
- [ ] K3–K16'nın her birinin kendi testi var
- [ ] Madde 15'teki liste sorguları üye için geçiyor, üye olmayan için reddediliyor
- [ ] Prompt 02'nin auth testleri, "everything else" bloğu dışında, değişmeden geçiyor
- [ ] Sunucu alanlarını (`score`, `currentStreak`, `pointsAwarded`, sayaçlar) admin dahil hiçbir istemci yazamıyor
- [ ] Tanımsız Firestore ve Storage yolları herkese kapalı
- [ ] Değişiklikler `functions/` ve `lib/` dizinlerine dokunmuyor
- [ ] CI'daki tüm job'lar geçiyor

## 6. Doğrulama Adımları

```bash
# Security Rules (Java 25+)
(cd rules-tests && npm ci && npx tsc --noEmit -p . && npm run test:emulator)

# Mevcut akışlar bozulmadı (Java 25+)
(cd functions && npm ci && npm run build && npm run test:emulator && npm run test:e2e)

# Kapsam kontrolü: çıktı boş olmalı
git diff --name-only origin/main...HEAD -- lib functions firestore.indexes.json

# Gizli dosya kontrolü
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
```

## 7. Sonuç ve Notlar

Çalıştırma tarihi: 2026-12-22. Ortam: Node 22, Java 25, firebase-tools 16, Linux (Fedora). Dal: `feat/prompt-03-rules`.

### Üretilen çıktı

- **`firestore.rules`:** 16 yeni koleksiyonun kuralları. Auth koleksiyonlarının kuralları değişmedi.
- **`storage.rules`:** `avatars`, `proofs`, `penalties`, `badges`.
- **`rules-tests/`:** ortak test dünyası (`test/helpers/world.ts`), konu bazında 10 yeni test dosyası; `test:emulator` artık Firestore ve Storage emulator'larını başlatıyor.
- **`docs/04`, `docs/06`:** K1–K17 kararları işlendi.

### Bağımsız inceleme

Kurallar yazıldıktan sonra üç ayrı inceleme (veri bütünlüğü saldırıları; okuma, sınırlar ve Storage; şartname ve mutasyon testi) ve bulguları çürütmeye çalışan bir doğrulama turu emulator üzerinde yapıldı. Onaylı kararlarla uyumlu olan şu açıklar kapatıldı, her birine test eklendi:

- **Kullanımdaki kanıtın silinmesi:** Fotoğraf silinip aynı yola başkası yüklenebiliyordu; check-in kanıtsız da kalabiliyordu (K5 ve K10'u deliyordu). Artık fotoğraf önce `mediaIds`'ten çıkarılır ya da check-in silinir. Batch içinde "gönder ve sil" de kapalı (`getAfter`).
- **Boş `newStatus`:** Hakem, tanımsız bir kararı `newStatus: ""` ile değiştirilemez kayda yazabiliyordu.
- **Aynı fotoğrafın iki kez sayılması:** `"1"` ve `1` farklı ID sayılıyordu.
- **Engellenen kullanıcı:** Düello daveti ve hakem ataması üzerinden engelleyene ulaşabiliyordu (FR-SOC-03).
- **Eski hakem daveti:** Hakem değiştikten sonra eski davet kabul edilebiliyordu.
- **Bozuk içerik türü:** `image/jpeg, text/html` gibi birleşik değerler kabul ediliyordu.
- **Zayıf testler:** Yanlış sebepten geçen veya eksik olan testler düzeltildi (özellikle referans verisi güncellemeleri, engelli kullanıcı ve sunucu zamanı kontrolleri).

### Prompt'tan sapmalar ve ek kararlar

- **`challengeId` yalnızca harf ve rakam.** ID; bileşik ID'lerin, Storage yollarının ve kural desenlerinin parçası. Firestore'un otomatik ID'leri uyuyor.
- **`isSystem` değiştirilemez.** Aksi halde admin önce `false` yapıp sistem rolünü silebilirdi.
- **Engel yalnızca silinerek kalkar.** `blocked` kaydı başka duruma çevrilemez. Reddedilen istek sahibi de engelleyemez; "engelle, sil, yeniden iste" yolu K7'yi delerdi.
- **`proofMedia` oluşturma** karara bağlanmış check-in için reddediliyor (K10); `cameraOnly` düelloda galeri fotoğrafı da reddediliyor (FR-CI-03).
- **`maxParticipants`,** mevcut katılımcı sayısının altına indirilemez.
- **Dokümanda olmayan üst sınırlar:** `penaltyRule.points` ≤ 100, `socialText` ≤ 200, rozet dosyası < 2 MB. docs/04 ve docs/06'ya işlendi.
- **Storage'da düello durumu denetlenmiyor:** Bir değerlendirmede en fazla 2 Firestore dokümanı okunabiliyor. Bu iki hak kullanıcı durumuna ve üyeliğe ayrıldı; düellonun `active` olmasını `proofMedia` kuralı denetliyor.
- **`env.clearStorage()` kullanılmadı.** Kütüphane yalnızca kök dizindeki dosyaları siliyor; testlerde özyinelemeli temizlik var.

### İnceleme sonrası kararlar (2026-12-22'de onaylandı ve uygulandı)

İnceleme, dokümanla veya onaylı bir kararla çelişen beş nokta daha buldu. Onaydan sonra kurallara, testlere ve dokümanlara işlendi:

| # | Sorun | Karar |
|---|---|---|
| S1 | Hakem karar verdikten sonra, Function `lastReviewId`'yi yazana kadar oyuncu check-in'i değiştirebiliyordu. | İlk kararın doküman ID'si check-in ID'sidir; kural kararı anında görür. |
| S2 | Geçmiş bir günün check-in'i karar verilene kadar değiştirilebiliyordu. | Düzenleme ve silme günle birlikte kapanır (K3'ü daraltır). Ek kanıt ve itiraz etkilenmez. |
| S3 | Düello `streaks` kayıtlarını üye olmayanlar okuyabiliyordu. | `scope: challenge` kayıtlarını yalnızca sahibi, üyeler ve admin okur. |
| S4 | Düello bitince bekleyen sosyal cezanın kanıtı kaydedilemiyordu. | Ceza kanıtı `completed` düelloda da kaydedilir. |
| S5 | `image/*`, betik içerebilen SVG'yi de kapsıyordu. | Kanıt ve avatarda yalnızca JPEG; rozette PNG, WebP veya JPEG. |

**S2'nin sınırı:** Rules saat dilimini bilmediği için gün denetimi kabadır. Türkiye saatiyle bir günün check-in'i ertesi gün 15.00'e kadar açık kalabilir. Kesin sınırı Prompt 06'daki Function uygular.

### Function'lara ve sonraki prompt'lara bırakılanlar

- **Prompt 04 (arkadaşlık):** Hiç ilişkisi olmayan bir kullanıcı doğrudan engellenemiyor; FR-SOC-03'ün bunu kapsayıp kapsamadığına karar verilmeli.
- **Prompt 05 (düellolar):**
  - `inviteCode`, `participantCount` ve katılımcı kayıtlarını Function yazar. Hakem daveti kabul edilince `moderatorAccepted` güncellenir; kabul eden hâlâ `moderatorId` mi diye bakılır.
  - `moderatorId == ownerId` ise kabulü Function verir. Sahip bunu istemciden yapamaz (K13).
  - Kesin 3–90 gün hesabı ve `startDate`'in geçmişte olmaması.
  - Davetli, katılmadan düelloyu okuyamıyor; önizleme için davet ID'sini kabul eden bir callable veya davette snapshot gerekir. Reddedilen davetin tekrar tekrar gönderilmesi de burada sınırlanır.
- **Prompt 06 (check-in):**
  - `onCheckInCreate`: kesin gün, düello tarih aralığı, `checkInWindow` ve her `storagePath`'te dosyanın gerçekten bulunması (düzenleme ve ek kanıtta da).
  - Check-in güncellenince de kesin gün kontrolü (S2). Otomatik onay kaydı ilk karar ise `{checkInId}` ID'siyle yazılır (S1).
  - Ek kanıttan sonra `pending_review`'a dönüş. Silinen check-in'in günü geçmişse `missed` üretilmesi.
  - `onReviewCreate`: transaction içinde yalnızca `previousStatus` güncel durumla aynıysa uygular; check-in silinmiş veya değişmiş olabilir.
- **Prompt 08 (yorumlar):** `reactions` yazma yöntemi (K17). Gizlenen ve silinen yorumların metni üyelere hâlâ açık; metni Function taşımalı ya da okuma `visible` ile sınırlanmalı.
- **Sorgu yazan her prompt:** Üyelikle korunan koleksiyonlarda `challengeId ==` filtresi zorunlu (docs/06 §3.1). Bileşik indeksler `firestore.indexes.json`'a eklenir; emulator eksik indeksi bildirmez.
- **Gerçek projeye ilk deploy:** Storage kurallarının Firestore'u okuması için Firebase CLI'ın istediği IAM izni verilmeli. Erişim sınırları emulator dışında denenmedi.

### Doğrulama sonuçları

- ✅ `rules-tests/`: `npx tsc --noEmit -p .` temiz; 596/596 test geçti (11 dosya)
- ✅ Mutasyon kontrolü: kurallara tek tek 57 bozulma uygulandı, testler hepsini yakaladı
- ✅ Erişim sınırı: en ağır istek (5 yeni fotoğraflı ek kanıt) 9 doküman okuyor, sınır 10
- ✅ `functions/`: `npm run test:emulator` 17/17 ve `npm run test:e2e` geçti
- ✅ Kapsam: `lib/`, `functions/` ve `firestore.indexes.json` değişmedi; gizli dosya yok
- ✅ **CI** (PR #9): Flutter, Android prod APK, iOS dev/staging/prod, Functions ve Rules job'larının hepsi geçti.

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-22 | İlk sürüm: kapsam ve onay bekleyen kararlarla (K1–K17) birlikte yazıldı |
| 2026-12-22 | K1–K17 onaylandı, prompt çalıştırıldı; §7 sonuçları işlendi |
| 2026-12-22 | İnceleme sonrası kararlar (S1–S5) onaylandı ve uygulandı |
