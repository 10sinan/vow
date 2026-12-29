# 02 — Fonksiyonel Gereksinimler

Gereksinim kimlikleri `FR-<ALAN>-<NO>` biçimindedir. Öncelikler: **P0** (MVP zorunlu), **P1** (MVP'de olmalı), **P2** (sonraki sürüm).

---

## 1. Kimlik ve Profil (AUTH)

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-AUTH-01 | Kullanıcı e-posta/şifre ile kayıt olabilmeli ve e-postasını doğrulamalı | P0 |
| FR-AUTH-02 | Kullanıcı Google ile giriş yapabilmeli. Apple ile giriş MVP dışıdır: ücretli Apple Developer hesabı gerektirir, iOS'ta yayın gündeme gelirse eklenir. | P1 |
| FR-AUTH-03 | Kullanıcı şifresini sıfırlayabilmeli | P0 |
| FR-AUTH-04 | İlk girişte benzersiz kullanıcı adı (`username`), görünen ad ve avatar belirlenmeli | P0 |
| FR-AUTH-05 | Kullanıcı profilini düzenleyebilmeli, hesabını ve verilerini silebilmeli | P0 |
| FR-AUTH-06 | Yasaklı (`banned`) kullanıcı giriş yapamamalı | P0 |

## 2. Arkadaşlık (SOCIAL)

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-SOC-01 | Kullanıcı adı ile kullanıcı aranabilmeli | P0 |
| FR-SOC-02 | Arkadaşlık isteği gönderilebilmeli, kabul/ret edilebilmeli, geri çekilebilmeli | P0 |
| FR-SOC-03 | Arkadaş listeden çıkarılabilmeli; herhangi bir kullanıcı, önceden ilişki olmasa da engellenebilmeli. Engellenen kişiye engellendiği söylenmez | P1 |
| FR-SOC-04 | Kullanıcı veya içerik (check-in, yorum) raporlanabilmeli | P1 |

## 3. Düello Oluşturma ve Yönetimi (CH)

### 3.1 Gereksinimler

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-CH-01 | Kullanıcı başlık, açıklama, kategori, kural metni ile düello oluşturabilmeli | P0 |
| FR-CH-02 | İlk ve son gün seçilmeli (3–90 gün). İlk gün en erken yarın, en geç 90 gün sonradır | P0 |
| FR-CH-03 | Günlük check-in zaman penceresi tanımlanabilmeli (ör. 05:00–23:59) | P0 |
| FR-CH-04 | Haftalık sıklık seçilebilmeli (her gün / haftada 1–6 gün). Haftalık düello tam hafta sürer (7–84 gün), haftalar ilk günden sayılır | P1 |
| FR-CH-05 | Ceza kuralı tanımlanabilmeli: puan cezası ve/veya serbest metin sosyal ceza | P0 |
| FR-CH-06 | Bir hakem atanmalı; hakem daveti kabul etmeden düello başlayamaz | P0 |
| FR-CH-07 | Oyuncu sayısı 2–20 arasında olmalı. Yalnızca oynayanlar sayılır; oynamayan hakem sayılmaz | P0 |
| FR-CH-08 | Arkadaş daveti ve 6 karakterli davet kodu (harf ve rakam) ile katılım desteklenmeli. Yalnızca arkadaşlar davet edilir ve hakem olur; diğerleri kodla katılır | P0 |
| FR-CH-09 | Sahip, düello başlamadan ayarları düzenleyebilmeli, katılımcı çıkarabilmeli, iptal edebilmeli | P0 |
| FR-CH-10 | Düello başladıktan sonra kurallar değiştirilemez | P0 |
| FR-CH-11 | Oyuncu düellodan ayrılabilmeli. Başlamadan ayrılanın kaydı silinir; başladıktan sonra ayrılan tabloda "ayrıldı" olarak kalır. Son gün geçtikten sonra ayrılınamaz. Sahip başlamadan ayrılamaz, iptal eder | P1 |
| FR-CH-12 | Düello şablondan oluşturulabilmeli (kategori önerileri) | P2 |

### 3.2 Düello Yaşam Döngüsü

```
 draft ──► pending ──► active ──► completed
   │          │           │
   └──────────┴──► cancelled   frozen (admin) ──► active | cancelled
```

| Durum | Açıklama | Geçiş tetikleyicisi |
|---|---|---|
| `draft` | Sahip düzenliyor | Sahip "Yayınla" der → `pending` |
| `pending` | Davetler gönderildi, başlangıç bekleniyor | `startDate` geldi + hakem kabul etti + ≥2 oyuncu → `active`; koşullar eksikse `cancelled` (Function) |
| `active` | Check-in'ler alınıyor | `endDate` (son günün ertesinin başlangıcı) geçti ve bütün kanıtlar kesin sonuçlandı → `completed` (Function; modules/leaderboard-penalties BR-12) |
| `completed` | Sonuçlar kesinleşti; puan ve kazanan bir daha değişmez | — |
| `cancelled` | Sahip iptal etti veya başlangıçta koşullar sağlanmadı | — |
| `frozen` | Admin moderasyonu nedeniyle donduruldu | Admin kararı |

## 4. Günlük Kanıt Yükleme / Check-in (CI)

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-CI-01 | Oyuncu, aktif düelloda her gün için **en fazla bir** check-in oluşturabilir. Haftalık düelloda haftanın hedefi dolunca yenisi alınmaz; reddedilen check-in yer açar | P0 |
| FR-CI-02 | Check-in en az bir fotoğraf (max 3) ve opsiyonel not (max 500 karakter) içerir | P0 |
| FR-CI-03 | Fotoğraf kamera veya galeriden seçilebilir; düello ayarında "yalnızca kamera" zorunlu kılınabilir | P1 |
| FR-CI-04 | Fotoğraflar yüklenmeden önce sıkıştırılır (max 1920px, ~%80 JPEG) | P0 |
| FR-CI-05 | Check-in yalnızca tanımlı zaman penceresi içinde oluşturulabilir (sunucu zamanı esas) | P0 |
| FR-CI-06 | Hakem karar vermeden ve günün zaman penceresi kapanmadan oyuncu check-in'i düzenleyebilir/silebilir | P1 |
| FR-CI-07 | Hakem bir check-in için **bir kez** "ek kanıt" isteyebilir; oyuncu 12 saat içinde ek medya yükler. Yüklemezse check-in reddedilir, oyuncu itiraz edebilir | P1 |
| FR-CI-08 | Günlük hatırlatma bildirimi gönderilir (pencere bitmeden 2 saat önce) | P0 |
| FR-CI-09 | Yüklenme anındaki zaman damgası ve (izin verildiyse) konum meta verisi saklanır | P2 |

## 5. Hakem Onay / Ret Akışı (RV)

### 5.1 Gereksinimler

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-RV-01 | Hakem, bekleyen check-in'leri bir inceleme kuyruğunda görür | P0 |
| FR-RV-02 | Hakem check-in'i **onaylar**, **reddeder** veya **ek kanıt ister** | P0 |
| FR-RV-03 | Ret kararında gerekçe zorunludur (min 10 karakter) | P0 |
| FR-RV-04 | İnceleme süresi: check-in'in veya ek kanıtın yüklenmesinden itibaren 48 saat; aşılırsa **otomatik onay**. İtiraz da 48 saat içinde karara bağlanmazsa onaylanır | P0 |
| FR-RV-05 | Oyuncu ret kararına 24 saat içinde bir kez itiraz edebilir | P1 |
| FR-RV-06 | İtirazı hakem yeniden değerlendirir; ikinci ret kesindir, admin'e başvuru yoktur | P2 |
| FR-RV-07 | Hakem kendi check-in'ini onaylayamaz | P0 |
| FR-RV-08 | Her karar `CheckInReviews` içinde değiştirilemez (append-only) kayıt olarak saklanır | P0 |

### 5.2 Check-in Durum Makinesi

```
                  ┌──── ek kanıt yüklendi ────┐
                  ▼                           │
 gönder ──► pending_review ──ek kanıt iste──► needs_more_proof
              │   │    │                      │
        onay  │   │    └─ ret ─► rejected ◄───┘ 12 saat doldu
              │   │                 │
              ▼   │ 48 saat         └─ itiraz (24 saat içinde, bir kez)
         approved │                                │
              ▲   ▼                                ▼
              │  auto_approved ◄──── 48 saat ─── appealed
              └──────────── itiraz kabul ──────────┤
                                                   └─ itiraz ret ─► rejected (kesin)

 (gün geçti, check-in yok) ──► missed   [Function tarafından oluşturulur, modules/leaderboard-penalties BR-09]
```

Ayrıntı: [`modules/checkins-review.md`](modules/checkins-review.md) §4 ve §6.

## 6. Puan, Streak ve Ceza Mantığı (SC)

> Tüm hesaplamalar **Cloud Functions** tarafından yapılır; istemci bu alanları yazamaz. Ayrıntı: [`modules/leaderboard-penalties.md`](modules/leaderboard-penalties.md) §4.

### 6.1 Puan

| Olay | Puan |
|---|---|
| Onaylı check-in (`approved` / `auto_approved`) | **+10** |
| Streak bonusu | `+min(streak, 10)` (her onaylı günde, o gün dahil mevcut streak'e göre). Haftalık düelloda haftada bir kez, hedefi tamamlayan onayda |
| Kusursuz düello (hiç kaçırma/kesin ret yok, en az bir onay var) | Düello sonunda **+50** |
| Haftalık hedeften fazla onay | **0** |
| Kaçırılan gün (`missed`) | **−5** + düello ceza kuralı |
| Kesinleşmiş ret (`rejected`, itiraz yok veya itiraz reddedildi) | **−5** + düello ceza kuralı |

Örnek: 5 günlük streak'teki oyuncu 6. günü onaylatırsa: `10 + min(6,10) = 16` puan. Ceza puanı 5 olan düelloda kaçırılan gün toplam `−5 − 5 = −10` puandır.

Haftada X gün düellolarında kaçırma hafta bitince hesaplanır: hedeften, o hafta gönderilen kanıt sayısı çıkarılır. Reddedilen kanıt gönderilmiş sayılır, aynı eksik iki kez cezalandırılmaz.

### 6.2 Streak

- `currentStreak`: onaylı günlerde +1, kaçırılan veya kesin reddedilen günde **0**'a döner.
- `longestStreak`: tüm düello boyunca ulaşılan maksimum değer.
- Haftada X gün düellolarında streak **hafta** bazında hesaplanır (hedef tamamlanan hafta = +1). Hedefe ulaşılan haftadaki kaçırma veya ret streak'i bozmaz; hedefe ulaşmadan kapanan hafta bozar.
- İnceleme bekleyen gün streak'i bozmaz; karar gelince yeniden hesaplanır.
- Kullanıcı bazlı global streak (`Streaks` koleksiyonu), herhangi bir düelloda en az bir onaylı check-in yapılan ardışık gün sayısıdır. Son onaylı gün 3 günden eskiyse 0 gösterilir.

### 6.3 Ceza

| ID | Kural | Öncelik |
|---|---|---|
| FR-SC-01 | Ceza türleri: `points` (puan düşümü), `social` (serbest metin görev, ör. "Gruba kahve ısmarla"), `both` | P0 |
| FR-SC-02 | Ceza otomatik olarak `missed` veya kesin `rejected` sonrası oluşturulur. `social` ve `both` `pending`, `points` `applied` başlar. Puan hemen düşer | P0 |
| FR-SC-03 | Sosyal ceza için oyuncu tamamlama kanıtı yükler, hakem `completed` olarak işaretler | P1 |
| FR-SC-04 | Ardışık 3 kaçırma sonrası ceza katlanabilir (düello ayarı: `escalation: true`) | P2 |
| FR-SC-05 | Hakem cezayı gerekçeyle affedebilir (`waived`). Yalnızca ceza puanı geri gelir; biten düelloda puan değişmez | P1 |
| FR-SC-06 | Toplam puan 0'ın altına düşebilir | P0 |

### 6.4 Liderlik Tablosu ve Sonuç

- Sıralama: `score` ↓, eşitlikte `longestStreak` ↓, sonra `approvedCount` ↓. Üçü de eşitse sıra numarası aynıdır; listede önce katılan üstte durur.
- Düello bittiğinde sonuçlar kesinleşir ve 1. sıradaki herkes kazanan olur. Onaylı kanıtı olmayan kazanamaz; 1. sıradakilerin hiçbirinin onayı yoksa, onayı olanların en üst sırasındakiler kazanır. Bitiş, düello rozetlerini de tetikler (§8).
- Düellodan ayrılan oyuncu tablonun sonunda, sırasız görünür.

## 7. Sosyal Etkileşim (CM)

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-CM-01 | Düello üyeleri check-in altına yorum yazabilir (max 300 karakter). Düello `active` veya `completed` olmalıdır; yorum düzenlenemez | P1 |
| FR-CM-02 | Başkasının check-in'ine emoji tepki verilebilir: 🔥 👏 💪 😂 😮, kişi başı bir tane | P1 |
| FR-CM-03 | Yorum sahibi yorumunu silebilir; hakem düellosundaki yorumu gizleyebilir. İkisi de üyeler için tamamen kaybolur, metni yalnızca admin okur | P1 |

Ayrıntı: [`modules/badges-comments.md`](modules/badges-comments.md) §4.

## 8. Rozetler (BD)

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-BD-01 | Admin rozet tanımlar (ad, ikon, koşul türü, eşik) | P1 |
| FR-BD-02 | Koşul sağlandığında rozet Function tarafından otomatik verilir | P1 |
| FR-BD-03 | Başlangıç rozetleri: İlk Düello, 7 Gün Streak, 30 Gün Streak, Kusursuz Düello, Şampiyon, Adil Hakem (10 düello hakemliği) | P1 |

- İlk Düello, ayrılmadan ve en az bir onayla bitirilen ilk düelloda verilir. Seri rozetleri genel seriye (§6.2) bakar.
- Şampiyon ve Kusursuz Düello her düelloda yeniden kazanılır, diğerleri bir kez. Kazanılan rozet geri alınmaz.
- Ayrıntı: [`modules/badges-comments.md`](modules/badges-comments.md) §4.

## 9. Bildirimler (NT)

| ID | Olay | Alıcı | Kanal |
|---|---|---|---|
| FR-NT-01 | Arkadaşlık isteği / kabul | İlgili kullanıcı | Push + in-app |
| FR-NT-02 | Düello daveti / hakemlik daveti | Davetli | Push + in-app |
| FR-NT-03 | Düello başladı / bitti | Tüm üyeler | Push + in-app |
| FR-NT-04 | Check-in hatırlatma | Henüz check-in yapmamış oyuncu | Push |
| FR-NT-05 | Yeni check-in incelemeye düştü | Hakem | Push (gruplanmış) + in-app |
| FR-NT-06 | Check-in onaylandı / reddedildi / ek kanıt istendi | Oyuncu | Push + in-app |
| FR-NT-07 | Ceza oluştu / affedildi | Oyuncu | Push + in-app |
| FR-NT-08 | Yeni yorum | Check-in sahibi | In-app |
| FR-NT-09 | Rozet kazanıldı | Kullanıcı | Push + in-app |
| FR-NT-10 | Bekleyen düello iptal oldu | Tüm üyeler; kendisi iptal eden sahip hariç | Push + in-app |
| FR-NT-11 | Bekleyen düellonun şartları değişti | Eski şartları kabul etmiş üyeler | Push + in-app |
| FR-NT-12 | Yönetim uyardı | Uyarılan kullanıcı | Push + in-app |
| FR-NT-13 | Bildirim (rapor) incelendi; sonuç yazılmaz | Bildiren | In-app |

- Kullanıcı bildirim tercihlerini kategori bazında kapatabilmelidir. Tercihler yalnızca push'u kapatır, uygulama içi liste eksiksiz kalır.
- Uygulama içi bildirimler Prompt 09'da, push ve hatırlatma (FR-NT-04, FR-CI-08) Prompt 09b'dedir.
- Ayrıntı: [`modules/notifications.md`](modules/notifications.md) §4.

## 10. Admin (AD)

| ID | Gereksinim | Öncelik |
|---|---|---|
| FR-AD-01 | Kategori ekleme, düzenleme, kapatma; silinmez | P0 |
| FR-AD-02 | Rozet ekleme, düzenleme, kapatma; silinmez, koşulu sonradan değişmez | P1 |
| FR-AD-03 | Rapor kuyruğu: içerik gizle / kullanıcı uyar / askıya al / yasakla | P1 |
| FR-AD-04 | Düelloyu dondurma / iptal etme (Prompt 10b) | P1 |
| FR-AD-05 | Rol atama (Admin yetkisi verme) yalnızca mevcut Admin tarafından | P0 |

## 11. Fonksiyonel Olmayan Gereksinimler (NFR)

| ID | Gereksinim |
|---|---|
| NFR-01 | Soğuk açılış < 3 sn (orta segment cihaz) |
| NFR-02 | Fotoğraf yükleme sırasında ilerleme göstergesi; ağ kesilirse yeniden deneme |
| NFR-03 | Çevrimdışı modda okunan veriler önbellekten gösterilir (Firestore offline persistence) |
| NFR-04 | Tüm kritik yazmalar Security Rules ile doğrulanır |
| NFR-05 | Erişilebilirlik: min 44×44 dokunma alanı, dinamik yazı boyutu, kontrast AA |
| NFR-06 | Lokalizasyon: Türkçe (varsayılan) ve İngilizce |
| NFR-07 | KVKK/GDPR: hesap silme talebinde 30 gün içinde tüm kişisel veri ve medya silinir |
