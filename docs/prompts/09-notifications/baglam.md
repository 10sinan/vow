# Prompt 09 — Uygulama İçi Bildirimler: Bağlam ve Kararlar

[← Prompt 09](README.md)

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
