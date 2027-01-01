# Prompt 08 — Rozetler, Yorumlar ve Tepkiler: Bağlam ve Kararlar

[← Prompt 08](README.md)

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
