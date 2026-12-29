# Prompt 09 — Uygulama İçi Bildirimler

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (2026-12-29) |
| Tarih | 2026-12-28 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 04, 05, 06, 07, 08 |
| Referans dokümanlar | `docs/modules/notifications.md` (birincil), `docs/modules/profile-friends.md`, `docs/modules/challenges.md`, `docs/modules/checkins-review.md`, `docs/modules/leaderboard-penalties.md`, `docs/modules/badges-comments.md`, `docs/02-functional-requirements.md` §9, `docs/04-database-design.md` §3.15, §6, `docs/05-ui-ux-guidelines.md` §3–7 |

---

## 1. Hedef

Uygulama içi bildirimleri Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Dört sekmede zil ikonu ve okunmamış sayısı
- Bildirim listesi, okundu işaretleme, ilgili ekrana geçiş
- Arkadaşlık, davet, düello, inceleme, karar, ceza, yorum ve rozet bildirimlerinin otomatik üretilmesi
- Geçersiz kalan bildirimin kaybolması; hesap silinince temizlik

**Kapsam dışı:**
- Push, bildirim izni, FCM token'ları, günlük hatırlatma, ayarlardaki anahtarların etkisi (Prompt 09b)
- Dondurma ve rapor bildirimleri (Prompt 10)

## 2. Bağlam

### 2.1 Mevcut durum

- **Kurallar hazır:** `notifications` için okuma ve `isRead` kuralları Prompt 03'te yazıldı. Oluşturma istemciye kapalı.
- **Üreten ve gösteren kod yok:** `features/notifications` boş, `/notifications` rotası yok. `firestore.indexes.json`'da `notifications` indeksi yok.
- **Ayarlardaki dört anahtar** kaydediliyor, okuyan kod yok.
- **Hazır trigger'lar:** `onChallengeStatusChange` (`runAll` ile), `onCommentWrite`, `onStreakWrite`, `onUserUpdate`. `friendships`, `challengeInvites`, `dailyCheckIns`, `penalties` ve `userBadges` için trigger yok.
- **`onUserDelete`** içinde `TODO(prompt-09)` duruyor.
- **Yeniden kullanılacaklar:** `inTransaction`, `runAll`, `deleteOwned`, `isBlockedBetween`, `badgeStore`'daki "kullanıcı var mı" düzeni; Dart'ta `watchList`, `forSession`, `userProfileProvider`, `UserAvatar`, `Badge.count` kullanımı (`app_shell.dart`), yorumlardaki sayfalama.

### 2.2 Dikkat edilecek noktalar

- **Trigger iki kez, geç ve ters sırada çalışabilir.** Olaydaki veriye değil, transaction içinde yeniden okunan kayda bakılır.
- **Kanıt ID'si yeniden kullanılır.** Silinip aynı gün yüklenen kanıt aynı ID'yi alır.
- **`dailyCheckIns` sık yazılır:** tepki, yorum sayısı ve puan da trigger'ı çalıştırır. İlgisiz yazımda okuma yapmadan çıkılmalı.
- **`missed` kaydı da bir `dailyCheckIns` oluşturmasıdır**; kuyruğa ve karara girmez.
- **Davet, yeniden gönderilmeden `accepted → pending` olabilir:** hakemin rolü değişince `sendCount` artmadan yeniden sorulur.
- **Bekleyen davet, düellonun başlığı değişince de yazılır** (`challengeSnapshot`); bu yeni bir davet değildir.
- **`frozen → active` başlangıç değildir.**
- **Oynayan hakem** kendi kanıtını inceleyemez; kuyruğunda sayılmaz.
- **`changeModerator` sonrası `moderatorId` henüz kabul etmemiş kişidir.** Kuyruk için `moderatorAccepted` da aranır.
- **Bildirim yerinde yenilenir.** Geç giden bir okundu yazımı yeni olayı okunmuş gösterebilir; yazmadan önce `createdAt` karşılaştırılır.
- **`allowModeratorAsPlayer` değişince** hem `termsVersion` artar hem hakeme yeniden sorulur; aynı kişiye iki bildirim gitmemeli.
- **Kural `updatedAt` ister:** `isRead` tek başına yazılırsa reddedilir (K15).
- **Emulator eksik bileşik indeksi ve TTL'i göstermez.**
- **`test:emulator` yalnızca Firestore ve Storage çalıştırır.** Trigger'ların bağlı olduğunu `test:e2e` gösterir.

### 2.3 Kararlar

D1–D14 onaylandı (2026-12-28). D1 seçenekler arasından seçildi, diğerleri önerildiği gibi kabul edildi.

**Ürün davranışını etkileyenler**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D1 | Push şimdi mi? | Push, emulator'da denenemez; gerçek Firebase projesi ister | **Sonra.** 09 yalnızca uygulama içi; push ve hatırlatma **09b** |
| D5 | Gereksinimde olmayan iki olay | Düello iptal olunca veya şartları değişince üyeler bunu ancak düelloyu açınca görüyor. Prompt 05, şart değişikliğini bu prompt'a bıraktı; ikisi de FR-NT'de yok | **İkisi de bildirilir** (FR-NT-10, FR-NT-11 olarak eklenir) |
| D6 | Hakemin kuyruğu | 20 oyunculu düelloda günde 20 satır olurdu | **Düello başına tek satır**, bekleyen sayısıyla. Kuyruk boşalınca kaybolur |
| D7 | Engellenen kişinin yorumu | Yorum kanıtta görünüyor (badges-comments BR-06) | **Bildirimi oluşmaz** |
| D8 | Bitmiş işin bildirimi | Yanıtlanmış davet veya silinmiş yorum listede kalırsa boş ekrana götürür | **Silinir.** Karar, ceza, düello ve rozet bildirimleri kalır |
| D9 | Ne zaman okundu? | Yazmıyor | **Dokununca** veya "Tümünü okundu yap" ile. Listeyi açmak yetmez |
| D10 | Ayarlardaki anahtarlar | "Kategori bazında kapatılabilmeli" neyi kapattığını söylemiyor | **Yalnızca push'u** (09b). Liste her zaman eksiksizdir |

**Teknik**

| # | Konu | Neden soruldu | Karar |
|---|---|---|---|
| D2 | Nereden üretilir? | İşlemin transaction'ı, trigger veya zamanlayıcı olabilir | **Trigger.** Transaction içinde olsaydı bildirim hatası hakemin kararını geri alırdı; zamanlayıcı 15 dakikaya kadar geciktirirdi. Rozetlerle aynı yol (Prompt 08 D12) |
| D3 | Metin | docs/04 lokalize `title` ve `body` saklıyor; dil değişince eski dilde kalır, AGENTS.md ise metni ARB'den ister | Kayıtta **`type` ve `params`**, metin uygulamada |
| D4 | Kişinin adı | Kopyalanan ad, hesap silinse de başkasının listesinde kalır | Yalnızca **`actorId`**; ad profilden okunur |
| D11 | Rota | docs/05 §4.3 hazır rota saklıyor; rota değişirse eski bildirimler bozulur | Rota **uygulamada** türden bulunur |
| D12 | 90 gün | TTL, bitiş anını tutan bir alan ister; `createdAt` olmaz | Yeni alan **`expiresAt`** |
| D13 | Yeni tür | FR-NT-01'deki "kabul", docs/04'teki tür listesinde yok | **`friend_accepted`** |
| D14 | Tekrar | Trigger yinelenince okunan bildirim yeniden okunmamış olabilir | Belirli ID ve **`source`** alanı; aynıysa dokunulmaz |

### 2.4 Dokümanlara işlenenler

| Doküman | Değişiklik |
|---|---|
| docs/02 §9 | FR-NT-10, FR-NT-11 (D5); push sütunlarına "Prompt 09b"; anahtarların yalnızca push'u kapattığı (D10) |
| docs/03 §4.4, §4.5 | Yeni ve genişleyen trigger'lar; `fcmTokens`'ın yeri `users/{uid}/private/data` olarak düzeltilir (docs/04 ve kurallar böyle) |
| docs/04 §3.15 | Modül §5'teki biçim, türler ve indeksler |
| docs/05 §4.3 | `data.route` yerine türden bulunan rota (D11) |
| modules/profile-friends §13 | Açık soru: uygulama içinde tek satır, push sınırı 09b'de |
| Diğer modüller | Hatırlatma ve push için "Prompt 09" yazan yerler "Prompt 09b" olur |

### 2.5 Değişecek testler

| Dosya | Değişiklik |
|---|---|
| `rules-tests/test/notifications-reports.test.ts` | Yalnızca örnek kayıt yeni alanları taşır; beklentiler aynı kalır |

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/notifications.md       (birincil: BR-01…21, §5, §6, §8, §9, §11)
  - docs/prompts/09-notifications.md §2 (mevcut durum, tuzaklar, D1–D14)
  - docs/modules/challenges.md          (BR-09, BR-11, BR-15–18, §6.3)
  - docs/modules/checkins-review.md     (BR-07, BR-11–18)
  - docs/modules/badges-comments.md     (BR-05–08, BR-16)
  - docs/05-ui-ux-guidelines.md         (§3–§7)
  - docs/prompts/08-badges-comments.md §7

GÖREV: docs/modules/notifications.md'yi uçtan uca uygula. Push, bildirim izni, FCM token'ı,
hatırlatma ve ayar anahtarlarıyla ilgili kod YAZMA. firebase_messaging'i çağırma, yeni paket
ekleme.

Sırayı koru: önce Functions (1–4), testleri geçtikten sonra uygulama (5–6). Her maddede önce
testi yaz, başarısız olduğunu gör, sonra uygula. Her madde ayrı commit'tir.

1) İndeks, TTL ve ortak yazma — BR-01, BR-02, BR-06, BR-09, §5, §6
   - firestore.indexes.json: liste indeksi ve expiresAt için TTL.
   - domain/notification.ts (saf), data/notificationStore.ts (§6'daki tek transaction).
   - firestore.rules DEĞİŞMEZ. Değişmesi gerekiyorsa dur ve sor.

2) Functions: arkadaşlık, davet, düello — BR-12, BR-13, BR-18
   - onFriendshipWrite, onInviteWrite; onChallengeStatusChange genişler.
   - Davet kapatma, rozet ve bildirim birbirinin hatasından etkilenmez (runAll).

3) Functions: kuyruk, karar, ceza, yorum, rozet — BR-14–17
   - onCheckInWrite, onPenaltyWrite, onUserBadgeCreate; onCommentWrite genişler.
   - applyDecision, settle, completeChallenge, badgeStore ve callable'lara bildirim kodu EKLEME.
   - İlgisiz yazımlarda (tepki, commentCount, pointsAwarded) hiçbir okuma yapmadan çık.

4) Functions: hesap silme — BR-09
   - Bildirimler, users/{uid} silindikten sonra silinir. "Bir adımın hatası diğerlerini
     durdurmaz" düzenini koru. TODO(prompt-09)'u kaldır.

5) Domain ve data (Dart) — modül §8.1, §8.2
   - Türler sealed sınıf; metin ve rota eşlemesinde default dal bırakma ki yeni tür derlemede
     yakalansın. Bilinmeyen tür DTO'da elenir.

6) Ekranlar — modül §8.3, §9
   - NotificationBell dört sekmede, /notifications tam ekran.
   - Bütün akışlar oturumdaki uid'e bağlıdır; çıkışta kapanır. Metinler app_tr.arb + app_en.arb.
     %200 yazı boyutunda taşma olmamalı.

7) Testler
   - Modül §12'deki plan. Her üretici için: iki kez çalışma, ters sıra, alıcının hesabı yok.
   - Eşzamanlılık, emulator'da: aynı anda yedi kanıt → sayı 7; karar ile yeni kanıt aynı anda.
   - backend-e2e.mjs: istek → bildirim → geri çekme → yok; davet; başlama; kanıt → kuyruk;
     onay → kuyruk boş ve karar; ceza; yorum ve gizleme; bitiş ve rozet; hesap silme → hiçbiri
     kalmaz.

8) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md, README (proje durumu), modül
     dokümanının Durum alanı.
   - 09b'ye bırakılanları §7'de listele. En az şunlar: token kaydı ve çıkışta silme, izin isteme,
     push gönderimi (yenilenen bildirim yeni doküman değildir), hatırlatma, gruplama, anahtarlar,
     yinelenen istek için sınır.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Testi geçirmek için kuralı gevşetme.
- Kullanıcıya ham Firebase hatası gösterme. Analitiğe ve loglara ad, başlık veya kimlik yazma;
  Function loglarında yalnızca doküman ID'si olabilir.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme,
  deploy etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `functions/src/domain/notification.ts`, `functions/src/data/notificationStore.ts`
- [x] Yeni trigger'lar: `onFriendshipWrite`, `onInviteWrite`, `onCheckInWrite`, `onPenaltyWrite`, `onUserBadgeCreate`; genişletilmiş `onChallengeStatusChange`, `onCommentWrite`, `onUserDelete`
- [x] `firestore.indexes.json`: liste indeksi ve TTL
- [x] `lib/features/notifications/`: domain, data, zil ve liste ekranı
- [x] `/notifications` rotası, dört sekmede zil
- [x] TR + EN ARB anahtarları
- [x] Genişletilmiş `backend-e2e.mjs`
- [x] Güncellenmiş dokümanlar (§2.4 ve madde 8)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` (birim, emulator, e2e) ve `rules-tests/` testlerinin tamamı geçiyor
- [x] `firestore.rules` değişmedi
- [x] Her trigger iki kez çalışınca ikinci çalıştırma hiçbir şeyi değiştirmiyor; okunmuş bildirim okunmuş kalıyor
- [x] Bildirim yazılamasa da karar, puan, düello başlangıcı ve bitişi etkilenmiyor
- [x] Kayıtlarda ad, yorum metni, gerekçe veya ceza görevi yok
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Gerçek Android telefonda (USB) manuel akış çalışıyor. A sahip-oyuncu, B oyuncu, H hakem; A ile H baştan arkadaştır:
  1. B, A'ya istek gönderir: A'nın zilinde 1 görünür. B geri çeker: kaybolur. Yeniden gönderir, A kabul eder: A'nınki silinir, B'ye kabul bildirimi gelir
  2. A düello açıp B'yi ve H'yi davet eder: ikisi de bildirimden daveti açıp kabul eder, davet bildirimi kaybolur
  3. A kural metnini değiştirir: B'ye ve H'ye "şartlar değişti" gelir, A'ya gelmez
  4. Düello başlar: üçüne de bildirim gelir
  5. A ve B kanıt gönderir: H'de tek satır, "2 kanıt". H birini onaylar: sayı 1 olur. Diğerinden ek kanıt ister: satır kaybolur, B'ye bildirim gelir
  6. B ek kanıt yükler: B'nin "ek fotoğraf istendi" satırı kaybolur, H'de satır yeniden, okunmamış görünür. H reddeder, B itiraz eder, H itirazı reddeder: B'de tek satır kalır, iki rette de yenilenir
  7. B'ye ceza bildirimi gelir; H affeder: satır "affedildi" olur
  8. B, A'nın kanıtına yorum yazar: A'ya gelir. H yorumu gizler: A'nın listesinden kaybolur
  9. Düello biter: üyelere bitiş, kazanana rozet bildirimi gelir; rozet bildirimi Profil sekmesini açar
  10. "Tümünü okundu yap" sayıyı sıfırlar. Uygulama dili değişince eski bildirimler de yeni dilde görünür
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

# Kurallar, gizli dosya ve domain saflığı
git diff --stat main -- firestore.rules
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

Emulator'da doğrulanamayan: liste indeksi ve TTL. İlk gerçek projede denenmelidir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler ve gerçek telefondaki manuel akış tamam. CI geçti.

### Doğrulananlar
2026-12-29:
- **Uygulama:** `flutter analyze` ve `dart format` temiz, `flutter test` 996/996. Android dev derlemesi geçti.
- **Functions:** lint ve tip denetimi temiz, birim 418/418, emulator 382/382. `test:e2e` 119 kontrolün hepsi geçti; trigger'ların gerçekten bağlı olduğunu gösterir.
- **Security Rules:** 479/479. `firestore.rules` değişmedi.
- **Eşzamanlılık (emulator'da):** aynı anda yedi kanıt, karar ile yeni kanıt, bildirim ile hesap silme. Her üretici iki kez ve ters sırada denendi.
- **Testlerin sınanması:** Okundu yazımındaki `createdAt` karşılaştırması ve silinen kayıttan sonraki yeniden deneme bilerek bozuldu; testler ikisini de yakaladı.
- **Bağımsız inceleme:** Üç ayrı gözle okundu, bulgular ayrıca doğrulandı. Beş bulgunun beşi de düzeltildi (aşağıda).
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.
- **CI:** PR #23'te 7 job'ın hepsi geçti (Flutter, Android, iOS dev/staging/prod, Functions, Security Rules).

**Manuel akış (§5, 10 adım), 2026-12-29:** Android 13 telefon (Infinix X6833B), USB ile bilgisayardaki emulator'lara bağlı; telefon bilgisayardan kumandayla, üç hesapla sırayla kullanıldı. On adımın hepsi beklendiği gibi sonuçlandı; sonuçlar sunucudaki kayıtlardan da denetlendi.
- **Telefonda yapılanlar:** isteği ve iki daveti bildirimden açıp kabul etme, hakemin onayı ve ek kanıt isteği, bildirimlerden kanıt, cezalar, liderlik ve profil ekranlarına geçiş, tümünü okundu yapma, dil değiştirme.
- **Betikle yapılanlar:** hesaplar, düellolar ve kural değişikliği, kanıtlar, ret, itiraz ve reddi, affetme, yorum ve gizlenmesi, `start-now` ve `tick`. Bu sırada zil ve liste telefonda açıkken canlı değişti.
- **İkinci düello:** Ek kanıt dalı ilk düelloda denenemedi (kumanda yanlış yere dokundu), ikinci düelloda baştan yapıldı.
- **Bağlantı kesikken** (ek deneme): Dokununca ekran açıldı, bildirim okunmamış kaldı. "Tümünü okundu yap" 2 saniyede bağlantı hatası gösterdi; bağlantı dönünce kendiliğinden yazılmadı, yeniden basınca çalıştı.

Emulator testleri aynı anda, her parça kendi portunda çalıştırıldı; §6'daki komutlarla aynı testlerdir.

### Doğrulanmayanlar
- [ ] Liste indeksi ve TTL: emulator ikisini de göstermez, ilk gerçek projede denenmeli.
- [ ] TalkBack ile kullanım. Etiketler telefonda erişilebilirlik ağacından okundu ("Okunmadı. …", "Bildirimler, 2 okunmamış"), ekran okuyucuyla denenmedi.
- [ ] 100'den fazla okunmamış bildirimin gerçek ve yavaş bağlantıda topluca okunması.

### İncelemede bulunan ve düzeltilen hatalar
- **Tümünü okundu yap**, dokunuştan sonra ama sorgu bitmeden gelen bildirimi de okundu sayıyordu. Ekran artık gördüğü en yeni bildirimin zamanını iletir, daha yenisi okunmamış kalır.
- **100'lük grup**, okuma başına yaklaşık 300 ms'den yavaş bağlantıda 30 saniyelik sınıra takılıp hiç ilerleyemezdi. Süre sınırı artık her okuma için ayrıdır; çevrimdışıyken yine 10 saniyede vazgeçilir.
- **Zil**, sayı akışı hata verince son sayıyı göstermeyi sürdürüyordu; artık sayısız görünür (§9).
- **Eksik testler:** bildirim hatasında rozet dağıtımı; hesabı silinmiş ama düelloda hâlâ kayıtlı alıcı (karar ve yorum).

### Kararlar ve sapmalar
- **Kuyruk satırı, sayı artınca da yenilenir** (modül §5). Aynı anda gönderilen iki kanıtın trigger'ları ters sırada çalışınca ikincisi haber verilmeden kalıyordu.
- **Eksik `params` alanı `null` yazılır** (modül §5). Yoksa başlığı olmayan bir düello, trigger'ı günlerce yeniden denetirdi.
- **Düellodan ayrılanın bildirimlerine dokunulmaz:** Yeni bildirim oluşmaz, eskisi de silinmez (§11).
- **`markAllRead(uid)` yerine `markAllRead(uid, upTo)`** (modül §8.1): yukarıdaki ilk bulgunun gereği.
- **`onlineWriteAll`** (`lib/core/firebase/online_write.dart`): `onlineWrite`'ın birden çok dokümanlı hâli.
- **Satırda düello adı:** Metninde düello geçmeyen türlerde (karar, yorum) ad, sürenin yanında yazar. Bir haftadan eski bildirimde süre yerine tarih görünür.
- **Bilinen sınır:** İstek geri çekilip trigger çalışmadan yeniden gönderilirse, okunmuş satır okunmuş kalabilir. Arkadaşlık bildirimlerinde `source` olmadığı için iki istek ayırt edilemez; satır yine doğrudur.

### Anlamı değişen testler
§2.5'teki örnek kayıt yeni alanları taşır. Aynı dosyaya bir test eklendi: silinmiş bildirimi okumak "bulunamadı" değil "izin yok" döner. Uygulamadaki yeniden deneme buna dayanır.

### Prompt 09b'ye kalanlar
- FCM token kaydı, çıkışta ve hesap silinince token'ın silinmesi
- Bildirim izni isteme
- Push gönderimi. Bildirim yerinde yenilenir, yani yeni olay her zaman yeni doküman değildir; `createdAt` değişimine bakılmalı. `notificationLocation` push için de kullanılır
- Günlük kanıt hatırlatması (FR-NT-04, FR-CI-08)
- Hakeme gruplanmış push
- Ayarlardaki dört anahtarın etkisi (yalnızca push)
- Geri çekilip yinelenen istek için push sınırı

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-28 | İlk sürüm: modül dokümanıyla birlikte yazıldı. D1–D14 onaylandı, kararlar docs/02–05'e ve ilgili modüllere işlendi |
| 2026-12-29 | Kod ve testler yazıldı; §7 dolduruldu |
| 2026-12-29 | Telefondaki manuel akış tamamlandı |
