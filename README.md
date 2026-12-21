# Vow — Alışkanlık Düelloları

> Arkadaşlarınla süreli alışkanlık düellolarına gir, her gün kanıtını yükle, hakem onayıyla puan topla, streak'ini koru — sözünü tutmayana ceza!

Vow; kullanıcıların arkadaş gruplarıyla **süreli alışkanlık düelloları (challenge)** kurduğu, her gün **fotoğraf/not kanıtı (check-in)** yüklediği ve **hakem (moderator) onaylı** puan, ceza ve streak takibi yaptığı sosyal bir mobil uygulamadır.

---

## İçindekiler

- [Proje Özeti](#proje-özeti)
- [Temel Özellikler](#temel-özellikler)
- [Roller](#roller)
- [Teknoloji Yığını](#teknoloji-yığını)
- [Geliştirme Metodolojisi: PDD](#geliştirme-metodolojisi-pdd)
- [Dokümantasyon Haritası](#dokümantasyon-haritası)
- [Başlarken](#başlarken)
- [Proje Durumu](#proje-durumu)

---

## Proje Özeti

Alışkanlık edinmek yalnızken zordur. Vow, motivasyonu **sosyal taahhüt** ve **dostça rekabet** ile güçlendirir:

1. Bir kullanıcı, belirli bir süre (ör. 30 gün) ve kuralla bir düello açar ("Her gün 10.000 adım", "Sabah 07:00'de kalk").
2. Arkadaşlar düelloya katılır; bir kişi **hakem** olarak atanır.
3. Katılımcılar her gün kanıt (fotoğraf + not) yükler.
4. Hakem kanıtları **onaylar veya reddeder**.
5. Onaylanan günler puan ve streak kazandırır; kaçırılan ya da reddedilen günler **ceza** doğurur.
6. Düello sonunda liderlik tablosu kazananı belirler, rozetler dağıtılır.

## Temel Özellikler

| Alan | Özellik |
|---|---|
| Düellolar | Süreli düello oluşturma, kategori seçimi, kural/ceza tanımı, davet kodu ile katılım |
| Check-in | Günlük fotoğraf/not kanıtı, zaman penceresi kontrolü, tek gün = tek check-in |
| Hakem Akışı | Onay / ret / ek kanıt isteme, ret gerekçesi, itiraz (appeal) |
| Skor & Streak | Onaylı gün başına puan, streak çarpanı, en uzun streak takibi |
| Cezalar | Kaçırılan/reddedilen gün cezası, özel (sosyal) cezalar, ceza tamamlama takibi |
| Sosyal | Arkadaşlık, yorumlar, tepkiler, liderlik tablosu |
| Oyunlaştırma | Rozetler (ilk düello, 7/30 gün streak, kusursuz düello vb.) |
| Bildirimler | Hatırlatma, onay/ret, ceza, davet bildirimleri (push + uygulama içi) |
| Yönetim | Admin paneli: kategori/rozet yönetimi, içerik moderasyonu, kullanıcı yasaklama |

## Roller

| Rol | Kapsam | Özet |
|---|---|---|
| **Admin** | Global | Sistemi yönetir: kategoriler, rozetler, raporlanan içerik, kullanıcı yasakları |
| **Hakem (Moderator)** | Düello bazlı | Atandığı düellodaki kanıtları onaylar/reddeder, ceza onaylar |
| **Katılımcı (Player)** | Düello bazlı | Düelloya katılır, check-in yükler, yorum yapar |

> Not: Hakem ve Katılımcı rolleri **düello bazlıdır**; aynı kullanıcı bir düelloda hakem, diğerinde oyuncu olabilir. Ayrıntılar: [`docs/06-authentication-authorization.md`](docs/06-authentication-authorization.md)

## Teknoloji Yığını

| Katman | Teknoloji |
|---|---|
| Mobil İstemci | **Flutter** (Dart 3), Material 3 |
| State Management | Riverpod |
| Navigasyon | go_router |
| Kimlik Doğrulama | **Firebase Authentication** (E-posta/Şifre, Google, Apple) |
| Veritabanı | **Cloud Firestore** |
| Medya Depolama | **Firebase Storage** |
| Sunucu Mantığı | Cloud Functions for Firebase (TypeScript) — skor, ceza, streak hesapları |
| Bildirim | Firebase Cloud Messaging (FCM) |
| Gözlem | Firebase Crashlytics, Analytics |
| Test | flutter_test, mocktail, Firebase Emulator Suite |

Mimari ayrıntılar: [`docs/03-technical-architecture.md`](docs/03-technical-architecture.md)

## Geliştirme Metodolojisi: PDD

Bu proje **PDD — Prompt Driven Development** yaklaşımıyla geliştirilir:

1. **Önce doküman:** Her özellik önce `docs/` altında gereksinim, veri modeli ve yetki kurallarıyla tanımlanır.
2. **Sonra prompt:** Uygulama adımları `docs/prompts/` altında numaralı, tekrar üretilebilir prompt dosyaları olarak yazılır.
3. **Sonra kod:** Kod, bu prompt'lar ve dokümanlar referans alınarak üretilir; doküman **tek doğruluk kaynağıdır (single source of truth)**.
4. **Geri besleme:** Uygulama sırasında ortaya çıkan kararlar ilgili dokümana geri işlenir.

```
Gereksinim (docs/0x-*.md) ──► Modül Spec (docs/modules/*.md) ──► Prompt (docs/prompts/*.md) ──► Kod + Test
        ▲                                                                                     │
        └──────────────────────────── karar / değişiklik geri bildirimi ◄────────────────────┘
```

## Dokümantasyon Haritası

```
docs/
├── 01-project-overview.md            # Amaç, kapsam, roller
├── 02-functional-requirements.md     # Fonksiyonel gereksinimler ve iş kuralları
├── 03-technical-architecture.md      # Flutter + Firebase katmanlı mimari
├── 04-database-design.md             # Firestore koleksiyonları ve ilişkiler
├── 05-ui-ux-guidelines.md            # Ekranlar, navigasyon, state kuralları
├── 06-authentication-authorization.md# RBAC matrisi ve Security Rules mantığı
├── modules/                          # Modül bazlı spesifikasyonlar
│   ├── auth.md
│   ├── challenges.md
│   ├── checkins-review.md
│   ├── leaderboard-penalties.md
│   └── notifications.md
└── prompts/                          # PDD prompt kayıtları
    ├── 01-project-setup.md
    ├── 02-auth-implementation.md
    └── 03-database-rules.md
```

## Başlarken

> Flutter projesi henüz oluşturulmadı. Kurulum adımları `docs/prompts/01-project-setup.md` ile tanımlanacaktır.

Ön koşullar (planlanan):

- Flutter SDK (stable kanal) ve Dart 3
- Firebase CLI ve FlutterFire CLI
- Node.js LTS (Cloud Functions ve Emulator Suite için)
- Android Studio / Xcode

## Proje Durumu

| Aşama | Durum |
|---|---|
| PDD dokümantasyon iskeleti | ✅ Tamamlandı |
| Proje kurulumu (Flutter + Firebase) | ⏳ Planlandı |
| Auth modülü | ⏳ Planlandı |
| Firestore Security Rules | ⏳ Planlandı |
