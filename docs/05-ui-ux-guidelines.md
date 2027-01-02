# 05 — UI / UX Kılavuzu

## 1. Tasarım İlkeleri

1. **Kanıt odaklı:** Fotoğraf kanıtı her ekranda birinci sınıf vatandaştır; büyük, net önizleme.
2. **Tek dokunuşla check-in:** Ana ekrandan bugünkü check-in'e en fazla 2 dokunuşla ulaşılır.
3. **Durum her zaman görünür:** Bir check-in'in durumu (bekliyor / onaylı / reddedildi) renk + ikon + metin ile gösterilir (yalnızca renge güvenilmez).
4. **Dostça rekabet:** Ceza dili esprili ama aşağılayıcı değil.
5. **Tutarlılık:** Material 3, tek tema dosyası, 8pt spacing sistemi.

## 2. Görsel Sistem (Özet)

| Öğe | Kural |
|---|---|
| Tema | Material 3, açık + koyu mod. Renkler §2.1'deki tablodan elle yazılır, tohum rengi yoktur |
| Spacing | 4 / 8 / 12 / 16 / 24 / 32 |
| Köşe yarıçapı | Kart 16, buton 12, chip 8 |
| Tipografi | Başlık ve iri rakam: Sofia Sans Extra Condensed (800/900); gövde: Sofia Sans; min 14sp. Dosyalar `assets/fonts/`'tadır (SIL OFL) |
| Durum renkleri | Onaylı: yeşil · Bekliyor: amber · Ret: koyu pembe-kırmızı · Kaçırıldı: gri · Ceza: turuncu |
| Dokunma alanı | Min 48×48 dp |
| İkon | Material Symbols (rounded) |

### 2.1 Bilet görünümü (Prompt 11)

Her düello bir biniş kartıdır. Görsel kaynak: [`design/bilet/`](design/bilet/index.html).

| Rol | Açık | Koyu |
|---|---|---|
| Zemin (mercan) | `#D23A24` | `#2E0912` |
| Bilet kâğıdı | `#FFF6F5` | `#511A27` |
| İkinci kâğıt | `#FFE0DB` | `#41131F` |
| Mürekkep (metin) | `#171A45` | `#FFF0F1` |
| Soluk metin | `#585A7C` | `#DCB4BA` |
| Vurgu / üzerindeki yazı | `#C4301B` / `#FFFFFF` | `#FF8F78` / `#2E0912` |
| Kesik çizgi | `#E9C8C5` | `#7A3A47` |
| Alt çubuk / soluk yazısı | `#171A45` / `#C7C9EA` | `#17040A` / `#C9A9B0` |
| Onaylı | `#0C6B47` | `#6EE0AA` |
| Bekliyor | `#85520A` | `#FFCB66` |
| Ret | `#A50F3C` | `#FFA3B8` |
| Kaçırıldı | `#6A6478` | `#C9B3BC` |
| Ceza | `#9F3A0C` | `#FFB07A` |

- Mercan ve lacivert bütün uygulamanın marka rengidir. **Mercan zemin** yalnızca ana sayfa, düello, liderlik ve kanıt formundadır; diğer ekranlar açık kâğıt zemin ve mercan üst çubuk kullanır.
- Zemine doğrudan yazılan metin beyazdır, kâğıttaki metin mürekkeptir.
- Biletlere barkod çizilmez: okunur sanılabilir.

## 3. Ekran Listesi

| # | Ekran | Rota | Rol | Açıklama |
|---|---|---|---|---|
| S01 | Splash | `/splash` | Hepsi | Auth durumu kontrolü, yönlendirme |
| S02 | Onboarding | `/onboarding` | Misafir | 3 adımlı tanıtım (Düello kur → Kanıt yükle → Kazan) |
| S03 | Giriş | `/login` | Misafir | E-posta/şifre (Google: Prompt 02b) |
| S04 | Kayıt | `/register` | Misafir | E-posta, şifre, şifre tekrar, KVKK onayı |
| S05 | Şifremi Unuttum | `/forgot-password` | Misafir | Sıfırlama e-postası |
| S06 | Profil Kurulumu | `/setup-profile` | Yeni kullanıcı | Kullanıcı adı, görünen ad, avatar, zaman dilimi |
| S07 | Ana Sayfa (Dashboard) | `/home` | Player/Mod | Gün şeridi, büyük bilet (modules/checkins-review §9.1), yanıt bekleyenler, bekleyen incelemeler, diğer düelloların bilet yığını, davetler (Prompt 11). Şerit, sıra ve puan büyük biletin düellosuna aittir |
| S08 | Düellolarım | `/challenges` | Player/Mod | Sekmeler: Aktif · Bekleyen · Biten |
| S09 | Düello Oluştur / Düzenle (Wizard) | `/challenges/new`, `/challenges/:id/edit` | Kullanıcı | 4 adım: Temel bilgi → Takvim & pencere → Kurallar & ceza → Hakem & davet |
| S10 | Düello Detay | `/challenges/:id`, `/challenges/:id/invite` | Üye | Özet ve arkadaş daveti (Prompt 05); ilerleme takvimi ve akış (Prompt 06); Liderlik sekmesi, son günden sonra "Sonuçlar kesinleşiyor" bilgisi, bitince sonuç kartı (Prompt 07); akış kartında tepki ve yorum sayısı (Prompt 08). Üç sekme kalır; kuponlu takvim Özet'in başındadır (Prompt 11 B) |
| S11 | Düelloya Katıl | `/join`, `/join/:code`, `/invites/:challengeId` | Kullanıcı | Davet kodu girişi; kod ve davet için ortak önizleme, kabul |
| S12 | Check-in Yükle | `/challenges/:id/check-in`, `/check-ins/:id/edit` | Player | Kamera/galeri, not, önizleme, gönder; düzenleme ve ek kanıt ikinci rotada. Form bilet biçimindedir (Prompt 11 C) |
| S13 | Check-in Detay | `/check-ins/:id` | Üye | Fotoğraflar, not, durum, karar geçmişi, itiraz, bildirme; tepkiler ve yorumlar (Prompt 08) |
| S14 | Hakem İnceleme Kuyruğu | `/challenges/:id/review` | Moderator | Bekleyen check-in'ler, süresi en yakın üstte. Dokununca S15 açılır; kaydırarak karar yoktur |
| S15 | İnceleme Karar Sayfası | `/check-ins/:id/review` | Moderator | Tam ekran kanıt, Onayla / Reddet (gerekçe) / Ek kanıt iste; itirazda kabul / ret. Sonra sıradaki açılır |
| S16 | Liderlik Tablosu | `/challenges/:id/leaderboard` | Üye | S10'un Liderlik sekmesi: sıra, puan, streak, ceza sayısı; Cezalar'a giriş. Sıra değişince satır kayar (Prompt 11 B) |
| S17 | Cezalar | `/challenges/:id/penalties`, `/penalties/:id/proof` | Üye | Ceza listesi; oyuncu: kanıt yükle (ikinci rota), hakem: tamamla/affet |
| S18 | Arkadaşlar | `/friends`, `/friends/search` | Kullanıcı | Liste, istekler, kullanıcı arama |
| S19 | Kullanıcı Profili | `/users/:uid` | Kullanıcı | İstatistik, global streak, kazandığı rozetler, ortak düellolar, arkadaş ekle |
| S20 | Profilim & Rozetler | `/profile`, `/profile/edit` | Kullanıcı | Kendi istatistikleri, rozet vitrini (alınmamışlar soluk), global streak; profil düzenleme |
| S21 | Bildirimler | `/notifications` | Kullanıcı | Liste, okundu işaretleme, ilgili ekrana geçiş |
| S22 | Ayarlar | `/settings`, `/settings/blocked` | Kullanıcı | Bildirim tercihleri, tema, dil, engellenenler, çıkış, hesap sil |
| S23 | Admin Paneli | `/admin`, `/admin/reports`, `/admin/reports/:id` | Admin | Özet metrikler, rapor kuyruğu, rapor ayrıntısı ve karar |
| S24 | Admin – Kategoriler & Rozetler | `/admin/categories`, `/admin/categories/:slug`, `/admin/badges`, `/admin/badges/:slug`; yeni kayıt için `new` | Admin | Ekleme, düzenleme, kapatma |
| S25 | Admin – Kullanıcı Moderasyonu | `/admin/users`, `/admin/users/:uid` | Admin | Arama; geçmiş, uyar / askıya al / yasakla, profili temizle, rol ata |

## 4. Navigasyon Akışı

### 4.1 Ana Yapı

```
Splash
 ├─(oturum yok)──► Onboarding ─► Login ⇄ Register ─► Forgot Password
 │                                  │
 │                                  ▼
 ├─(profil eksik)─────────────► Setup Profile
 │                                  │
 └─(oturum var)─────────────────────▼
                     ┌───────── Bottom Navigation ─────────┐
                     │ Ana Sayfa │ Düellolar │ (+) │ Arkadaşlar │ Profil │
                     └─────┬───────────┬──────┬──────┬───────────┬───┘
                           │           │      │      │           │
                  Check-in Yükle   Detay   Oluştur  Kullanıcı   Ayarlar
                  Hakem Kuyruğu    ├ Akış  Wizard   Profili     Admin (yalnızca admin)
                                   ├ Liderlik
                                   ├ Cezalar
                                   └ Check-in Detay ─► İnceleme Kararı (mod)
```

- **Alt çubuk** beş öğelidir. (+) bir sekme değildir, seçili sekmeyi değiştirmez. Arkadaşlar'da bekleyen istek, Düellolar'da bekleyen davet sayısı rozet olarak görünür.
- **Ayarlar**: Profil'in üst çubuğundaki dişli ikonundan açılır.
- **Bildirimler**: Dört sekmenin üst çubuğundaki zil ikonu (okunmamış rozeti ile) → S21.
- **(+) butonu**: Alt sayfa (bottom sheet) açar: "Düello Oluştur" / "Kodla Katıl".
- **Admin**: Yalnızca adminler için (`users.globalRole == admin`) Ayarlar'da "Yönetim" satırı olarak görünür; rota guard ile korunur. Yetki ekran açıkken alınırsa guard kişiyi panelden çıkarır (modules/admin §8.3).

### 4.2 Rota Koruma Kuralları (go_router redirect)

Kurallar yukarıdan aşağıya sırayla değerlendirilir; ilk eşleşen uygulanır.

| Koşul | Yönlendirme |
|---|---|
| Oturum yok ve korumalı rota | `/login?from=<rota>` |
| E-posta doğrulanmamış | `/verify-email` |
| `status == banned/suspended` | `/blocked` bilgi ekranı: neden ve askının bitiş tarihi |
| Profil kurulumu eksik | `/setup-profile` |
| `/admin/**` ve admin değil | `/home` + snackbar |
| `/check-ins/:id/review` ve hakem değil | Check-in detay ekranına |

### 4.3 Deep Link

- `vow://join/ABC123` ve `https://<domain>/join/ABC123` → S11. **Ertelendi:** alan adı alınınca ayrı bir prompt olur; o zamana kadar kod, paylaşım menüsüyle metin olarak gönderilir.
- Bildirimin rotası kayıtta tutulmaz; uygulama türünden bulur (modules/notifications BR-11). Rota değişince eski bildirimler bozulmaz.

## 5. Durum (State) Kuralları

Her veri gösteren ekran **dört durumu** açıkça ele almak zorundadır: **Loading, Error, Empty, Data**. Ortak widget'lar `lib/core/widgets/` altında bulunur ve doğrudan `CircularProgressIndicator` / ham hata metni kullanılmaz.

### 5.1 Loading

| Kural | Açıklama |
|---|---|
| L1 | Liste ve kart ekranlarında **skeleton (shimmer)** kullanılır; tam ekran spinner yalnızca Splash ve ilk auth kontrolünde |
| L2 | Buton tetikli işlemlerde buton içinde spinner, buton devre dışı (çift gönderim engeli) |
| L3 | Fotoğraf yüklemede yüzde ilerleme çubuğu + iptal seçeneği |
| L4 | 300 ms altındaki yüklemelerde loading gösterilmez (titreme önleme) |
| L5 | Önbellekte veri varsa önce önbellek gösterilir, arka planda yenilenir (pull-to-refresh desteklenir) |

### 5.2 Error

| Kural | Açıklama |
|---|---|
| E1 | Tam ekran hata: ikon + insan dostu mesaj + **"Tekrar dene"** butonu (`AppErrorView`) |
| E2 | Kısmi hata (ör. yorum gönderilemedi): satır içi mesaj veya snackbar + tekrar dene aksiyonu |
| E3 | Form hataları alan altında, gönderimde ilk hatalı alana kaydırılır |
| E4 | Ağ yok: üstte kalıcı "Çevrimdışısın" bandı; önbellek verisi gösterilmeye devam eder |
| E5 | Yetki hatası (`permission-denied`): "Bu içeriğe erişimin yok" + geri dön |
| E6 | Teknik detay (stack trace, Firebase kodu) kullanıcıya gösterilmez; Crashlytics'e loglanır |
| E7 | Check-in gönderimi başarısız olursa form verisi ve seçili fotoğraflar ekranda kalır. Uygulama kapanırsa saklanmaz |

### 5.3 Empty

| Kural | Açıklama |
|---|---|
| M1 | Her boş durum: illüstrasyon/ikon + açıklayıcı başlık + **bir sonraki adımı gösteren CTA** (`AppEmptyView`) |
| M2 | Boş durum metinleri bağlama özel olmalı, genel "Veri yok" kullanılmaz |

Örnekler:

| Ekran | Başlık | CTA |
|---|---|---|
| Düellolarım (Aktif) | "Henüz bir düellon yok" | "Düello Oluştur" / "Kodla Katıl" |
| Hakem Kuyruğu | "Bekleyen kanıt yok 🎉" | — (Düelloya dön) |
| Arkadaşlar | "Rakip arıyoruz!" | "Arkadaş Bul" |
| Bildirimler | "Her şey sessiz" | — |
| Cezalar | "Temiz sicil! Bu düelloda ceza yok." | — |
| Check-in yorumları | "İlk yorumu sen yaz" | Yorum alanına odaklan |

### 5.4 Data

- Liste sonu: sonsuz kaydırma ile sonraki sayfa; son sayfada "Hepsi bu kadar" göstergesi.
- Gerçek zamanlı güncellemelerde içerik zıplamaz; yeni öğe varsa "Yeni gönderiler" çipi gösterilir.

## 6. Etkileşim Kuralları

- Yıkıcı işlemler (düello iptali, check-in silme, hesap silme, ret kararı) **onay diyaloğu** gerektirir.
- Başarılı işlemler kısa snackbar ile bildirilir (ör. "Kanıt gönderildi, hakem incelemesi bekleniyor").
- **Karar mührü:** Bugünün kanıtı ekrandayken onaylanırsa ONAYLANDI mührü bilete vurur ve kâğıt parçaları saçılır (≤ 1,5 sn); reddedilirse REDDEDİLDİ mührü vurur ve bilet yana sallanır (≤ 1 sn). Kanıt ve sonuç başına bir kez; ekran kapalıyken verilen kararda ve "azaltılmış hareket" ayarında oynamaz.
- **Ana sayfa açılışı:** Büyük bilet yazıcı ağzından iner, koşucu bugünün gününe ilerler, diğer biletler yukarı kayar. Oturumda bir kez oynar; sekme değişimi ve yenileme tekrarlatmaz.
- **Takvim ve liderlik açılışı:** Kuponlar ve satırlar sırayla açılır (~1 sn), düello ekranı açıldığında bir kez.
- **Sıra değişimi:** Satır yeni yerine kayar, puan ardından sayarak artar (Prompt 11 B).
- **Kanıt gönderimi** kabul edilince formun koçanı yırtılıp uçar (~1 sn), sonra ekran kapanır. Ana sayfada "Hakem incelemesi bekleniyor" koçanı yukarıdan inip yerine oturur (~0,5 sn). Hatada oynamaz (Prompt 11 C).
- **Akıcılık:** Hareketler yalnızca konum, dönüş, ölçek ve saydamlık değiştirir; yerleşimi veya bulanıklığı her karede yeniden hesaplamaz. Hareket sürerken dokunma engellenmez.
- Zaman pencereleri her zaman kullanıcının yerel saatinde **ve** düello saat diliminde (farklıysa) gösterilir.
- Kalan süre göstergesi: "Bugünkü check-in için 3 sa 12 dk kaldı".

## 7. Erişilebilirlik ve Lokalizasyon

- Tüm görsellere `Semantics` etiketi; kanıt fotoğraflarına "X kullanıcısının 12 Aralık kanıtı" açıklaması.
- Dinamik yazı boyutu %200'e kadar kırılmadan desteklenir.
- Kontrast WCAG AA.
- Tüm metinler ARB dosyalarından gelir; sabit metin yazılmaz. Varsayılan dil Türkçe, ikinci dil İngilizce.
- Tarih/sayı biçimleri `intl` ile yerelleştirilir.
