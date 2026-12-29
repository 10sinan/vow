# 01 — Proje Genel Bakış

| Alan | Değer |
|---|---|
| Proje adı | Vow |
| Tür | Sosyal mobil uygulama (iOS + Android) |
| Teknoloji | Flutter + Firebase |
| Metodoloji | PDD (Prompt Driven Development) |
| Doküman durumu | Taslak v0.1 |

---

## 1. Amaç

Vow'un amacı, kullanıcıların yeni alışkanlıkları **sosyal taahhüt, kanıt ve dostça rekabet** yoluyla kalıcı hâle getirmesini sağlamaktır.

Çözülen problemler:

- **Motivasyon kaybı:** Bireysel alışkanlık uygulamalarında hesap verilebilirlik yoktur. Vow'da arkadaşlar ve hakem sürece dahildir.
- **Dürüstlük sorunu:** "Yaptım" demek kolaydır. Vow her gün kanıt ister ve bu kanıt bir hakem tarafından doğrulanır.
- **Sıkıcılık:** Puan, streak, ceza ve rozetlerle süreç oyunlaştırılır.

## 2. Hedef Kitle

- 18–35 yaş arası, sosyal medya kullanımı yüksek kullanıcılar
- Spor, okuma, erken kalkma, diyet gibi hedefleri olan arkadaş grupları
- Birbirini motive etmek isteyen oda arkadaşları, iş arkadaşları, öğrenci grupları

## 3. Kapsam

### 3.1 Kapsam Dahilinde (MVP)

- Kullanıcı kaydı, girişi ve profil yönetimi
- Arkadaşlık sistemi (istek gönder / kabul et / reddet)
- Süreli düello oluşturma (başlangıç–bitiş tarihi, kategori, kural, ceza tanımı)
- Davet kodu / arkadaş daveti ile düelloya katılım
- Düello bazlı hakem atama
- Günlük fotoğraf + not ile check-in
- Hakem onay / ret / ek kanıt isteme akışı
- Puan, streak ve ceza hesaplama
- Düello liderlik tablosu
- Rozet sistemi
- Yorumlar (check-in altında)
- Push ve uygulama içi bildirimler
- Admin: kategori ve rozet yönetimi, raporlanan içerik moderasyonu

### 3.2 Kapsam Dışında (Sonraki Sürümler)

- Video kanıt
- Para/ödül havuzu, ödeme entegrasyonu
- Wearable / sağlık API entegrasyonları (otomatik adım doğrulama)
- Herkese açık (public) düellolar ve keşfet akışı
- Yapay zekâ ile otomatik kanıt doğrulama
- Web istemcisi (admin paneli de uygulamanın içindedir)

## 4. Roller

Vow iki seviyeli bir rol modeli kullanır: **global rol** ve **düello bazlı rol**.

### 4.1 Admin (Global)

Sistemin bütününden sorumludur.

- Kategori (`ChallengeCategories`) ve rozet (`Badges`) tanımlarını yönetir
- Raporlanan check-in, yorum ve kullanıcıları inceler
- Kullanıcıyı askıya alır / yasaklar
- Gerektiğinde düelloyu dondurur veya kapatır (Prompt 10b)
- Hakem kararını bozmaz; itirazda da son söz hakemindir (docs/02 FR-RV-06)

### 4.2 Hakem / Moderator (Düello bazlı)

Bir düelloda tarafsız doğrulayıcıdır.

- Düello oluşturulurken atanır (oluşturan kişi veya davet edilen biri)
- Kanıtları onaylar, reddeder veya ek kanıt ister
- Ret kararında gerekçe yazmak zorundadır
- Ceza kayıtlarını onaylar, ceza tamamlandığını işaretler
- Kural ihlali içeren yorumları gizleyebilir
- Varsayılan olarak o düelloda **oyuncu olamaz** (çıkar çatışması); düello ayarında "oyuncu-hakem" modu açıkça seçilirse kendi check-in'lerini onaylayamaz

### 4.3 Katılımcı / Player (Düello bazlı)

Düellonun yarışmacısıdır.

- Davetle veya kodla düelloya katılır
- Günde bir check-in (fotoğraf + not) yükler
- Diğer katılımcıların check-in'lerini görür, yorum yapar, tepki verir
- Ret kararına itiraz edebilir
- Puanını, streak'ini ve cezalarını takip eder

### 4.4 Düello Sahibi (Owner)

Ayrı bir rol değil, Player veya Moderator'a ek bir **sahiplik** niteliğidir.

- Düelloyu oluşturur, başlamadan önce ayarlarını düzenler
- Katılımcı davet eder / çıkarır (başlamadan önce)
- Düelloyu iptal edebilir (başlamadan önce)

## 5. Temel Kullanıcı Yolculuğu

```
Kayıt ol ─► Arkadaş ekle ─► Düello oluştur ─► Hakem ata & davet gönder
                                                     │
          ┌──────────────────────────────────────────┘
          ▼
   Düello başlar ─► Her gün check-in ─► Hakem incelemesi ─► Puan / Streak / Ceza
                                                                   │
                                   Düello biter ◄──────────────────┘
                                        │
                                        ▼
                         Liderlik tablosu ─► Rozetler ─► Yeni düello
```

## 6. Başarı Metrikleri

| Metrik | Hedef (MVP) |
|---|---|
| Düello tamamlama oranı | ≥ %60 |
| Günlük check-in oranı (aktif düellolarda) | ≥ %70 |
| Ortalama hakem inceleme süresi | ≤ 12 saat |
| D30 elde tutma (retention) | ≥ %25 |
| Düello başına ortalama katılımcı | ≥ 3 |

## 7. Varsayımlar ve Kısıtlar

- Tüm tarih hesapları düellonun **zaman dilimine (timezone)** göre yapılır.
- Kritik hesaplar (puan, streak, ceza) istemcide değil **Cloud Functions** üzerinde yapılır.
- Kanıt fotoğrafları yalnızca düello üyelerine görünür.
- KVKK / GDPR: kullanıcı hesabını ve verilerini silebilmelidir.

## 8. Sözlük

| Terim | Açıklama |
|---|---|
| Düello (Challenge) | Belirli süre ve kurala sahip alışkanlık yarışması |
| Check-in | Bir katılımcının belirli bir gün için yüklediği kanıt kaydı |
| Kanıt (Proof) | Check-in'e eklenen fotoğraf ve/veya not |
| İnceleme (Review) | Hakemin check-in hakkındaki onay/ret kararı |
| Streak | Kesintisiz onaylı gün sayısı |
| Ceza (Penalty) | Kaçırılan veya reddedilen gün sonucunda doğan puan kaybı veya sosyal görev |
| İtiraz (Appeal) | Katılımcının ret kararına karşı yaptığı başvuru |
