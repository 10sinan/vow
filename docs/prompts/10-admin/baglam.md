# Prompt 10 — Admin Paneli ve Moderasyon: Bağlam ve Kararlar

[← Prompt 10](README.md)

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
