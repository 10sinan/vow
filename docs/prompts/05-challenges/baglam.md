# Prompt 05 — Düellolar: Bağlam ve Kararlar

[← Prompt 05](README.md)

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
