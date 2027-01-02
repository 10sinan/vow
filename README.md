# Vow — Alışkanlık Düelloları

> Arkadaşlarınla süreli alışkanlık düellolarına gir, her gün kanıtını yükle, hakem onayıyla puan topla, streak'ini koru — sözünü tutmayana ceza!

Vow; kullanıcıların arkadaş gruplarıyla **süreli alışkanlık düelloları (challenge)** kurduğu, her gün **fotoğraf/not kanıtı (check-in)** yüklediği ve **hakem (moderator) onaylı** puan, ceza ve streak takibi yaptığı sosyal bir mobil uygulamadır. **Mobil Geliştirme** dersi projesidir.

![Ana sayfa, düello özeti, kanıt akışı ve liderlik tablosu](docs/images/ekranlar.png)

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
| Bildirimler | Hatırlatma, onay/ret, ceza, davet bildirimleri (uygulama içi; push sonraki adım) |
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
| Kimlik Doğrulama | **Firebase Authentication** (e-posta/şifre; Google ile giriş sonraki adım) |
| Veritabanı | **Cloud Firestore** |
| Medya Depolama | **Firebase Storage** |
| Sunucu Mantığı | Cloud Functions for Firebase (TypeScript) — skor, ceza, streak hesapları |
| Bildirim | Uygulama içi: Firestore + Cloud Functions. Push (FCM) sonraki adım |
| Gözlem | Firebase Crashlytics, Analytics |
| Test | flutter_test, mocktail, Firebase Emulator Suite |

Mimari ayrıntılar: [`docs/03-technical-architecture.md`](docs/03-technical-architecture.md)

## Geliştirme Metodolojisi: PDD

Bu proje **PDD — Prompt Driven Development** yaklaşımıyla geliştirilir:

1. **Önce doküman:** Her özellik önce `docs/` altında gereksinim, veri modeli ve yetki kurallarıyla tanımlanır.
2. **Sonra prompt:** Uygulama adımları `docs/prompts/` altında numaralı, tekrar üretilebilir prompt klasörleri olarak yazılır. Tüm adımların sırası [`docs/prompts/README.md`](docs/prompts/README.md) yol haritasındadır; her prompt'un ayrıntısı sırası gelince yazılır.
3. **Sonra kod:** Kod, bu prompt'lar ve dokümanlar referans alınarak üretilir; doküman **tek doğruluk kaynağıdır (single source of truth)**.
4. **Geri besleme:** Uygulama sırasında ortaya çıkan kararlar ilgili dokümana geri işlenir.

Yapay zekâ ajanları için kalıcı kurallar (PDD akışı, kod kuralları, doğrulama komutları) [`AGENTS.md`](AGENTS.md) dosyasındadır; `CLAUDE.md` bu dosyayı içeri alır.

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
├── design/bilet/                     # "Bilet" arayüzünün maketi
├── modules/                          # Modül bazlı spesifikasyonlar
│   ├── admin.md
│   ├── auth.md
│   ├── badges-comments.md
│   ├── challenges.md
│   ├── checkins-review.md
│   ├── leaderboard-penalties.md
│   ├── notifications.md
│   └── profile-friends.md
└── prompts/                          # PDD prompt kayıtları, her prompt bir klasör
    ├── README.md                     # yol haritası: tüm adımlar ve durumları
    ├── 01-project-setup/
    │   ├── README.md                 # durum, hedef, bölümler
    │   ├── baglam.md                 # başlangıçtaki durum
    │   ├── prompt/                   # prompt metni, adım adım
    │   ├── kabul-kriterleri.md       # beklenen çıktılar ve doğrulama
    │   └── sonuc.md                  # yapılanlar ve sapmalar
    ├── 02-auth-implementation/
    ├── 03-database-rules/
    ├── 04-profile-friends/
    ├── 05-challenges/
    ├── 06-checkins-review/
    ├── 07-scoring-penalties-leaderboard/
    ├── 08-badges-comments/
    ├── 09-notifications/
    ├── 10-admin/
    ├── 11-bilet-ui/
    └── 12-online-backend/
```

## Başlarken

### Ön koşullar

- Flutter SDK (stable, 3.50+) ve Dart 3.14+
- JDK 21 Android derlemesi için (`flutter config --jdk-dir <jdk21-yolu>`), Java 25+ Firebase emülatörleri için
- Android SDK + emülatör (Android Studio ya da `cmdline-tools`)
- Node.js 22 (Cloud Functions ve Emulator Suite için)
- VS Code + Flutter/Dart eklentileri (önerilir; `.vscode/extensions.json`)
- iOS derlemesi için macOS + Xcode. Mac yoksa iOS, CI'daki macOS job'unda derlenir.

### 1. Firebase seçenek dosyaları

`lib/firebase_options_{dev,staging,prod}.dart` dosyaları repoda **yoktur**.

**Firebase projesi olmadan (emulator ile):** Şablonu kopyalaman yeterli. Şablon `demo-vow` proje kimliğini kullanır.

```bash
for f in dev staging prod; do cp lib/firebase_options.example.dart lib/firebase_options_$f.dart; done
```

2026-12-24'ten önce kopyaladıysan komutu yeniden çalıştır: eski şablondaki anahtar yüzünden Android'de profil kurulumu tamamlanamıyordu.

**Gerçek Firebase projeleriyle:**

```bash
npm i -g firebase-tools && firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=vow-dev --out=lib/firebase_options_dev.dart
# staging ve prod için de aynı komutu çalıştır (vow-staging, vow-prod)
```

### 2. Bağımlılıklar ve kod üretimi

```bash
flutter pub get
dart run build_runner build
flutter gen-l10n
```

### 3. Emulator Suite

Güncel `firebase-tools` emülatörleri **Java 25+** ister (Android derlemesi ise JDK 21 kullanır). Bu yüzden bu komutu JAVA_HOME JDK 21'i gösterirken çalıştırma.

```bash
(cd functions && npm ci && npm run build)
npx firebase-tools emulators:start --project demo-vow   # Emulator UI: http://localhost:4000
```

**E-posta doğrulama linki:** Auth emülatörü gerçek e-posta göndermez. Linki emülatörün terminal çıktısında bulursun: `To verify the email address ..., follow this link: http://127.0.0.1:9099/emulator/action?mode=verifyEmail...` satırındaki linki bilgisayarın tarayıcısında aç. Kullanıcıları ve doğrulama durumlarını Emulator UI → **Authentication** sekmesinde (http://localhost:4000/auth) görebilirsin. Link aynı kodlarla `http://127.0.0.1:9099/emulator/v1/projects/demo-vow/oobCodes` adresinde de listelenir.

Linki açtıktan sonra uygulamada **Doğruladım** butonuna bas. Şifre sıfırlama linki de aynı şekilde terminal çıktısına yazılır.

Bir kullanıcıyı engelli durumuna almak için Emulator UI → **Firestore** → `users/{uid}` dokümanında `status` alanını `banned` ya da `suspended` yap; açık oturum hemen `/blocked` ekranına geçer.

**Kategoriler ve rozetler:** Düello kurmak için kategori gerekir ve emülatör boş başlar. Emülatörler açıkken başka bir terminalde bir kez çalıştır:

```bash
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories)
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:badges)
```

İkincisi başlangıç rozetlerini ekler; onlar olmadan rozet verilmez ve profilde rozet bölümü görünmez. İki betik de var olan kayıtlara dokunmaz. Gerçek projeye yazmak için: `npm run seed:categories -- --project vow-dev` (rozetler için `seed:badges`).

**İlk admin:** Kişinin e-postası doğrulanmış, profili tamamlanmış olmalı. `uid`'i Emulator UI → **Authentication** sekmesinden al:

```bash
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 npm run grant-admin -- --uid <uid>)
```

Ayarlar'da "Yönetim" satırı kendiliğinden belirir. Sonraki adminler panelden atanır. Gerçek projede: `npm run grant-admin -- --uid <uid> --project vow-dev`.

### 4. Uygulamayı çalıştırma

`dev` flavor'ı varsayılan olarak emülatörlere bağlanır. Android emülatöründe host olarak `10.0.2.2` kullanılır.

```bash
flutter run --flavor dev -t lib/main_dev.dart
flutter run --flavor staging -t lib/main_staging.dart
flutter run --flavor prod -t lib/main_prod.dart
```

VS Code'da aynı ayarlar Run & Debug menüsünde hazırdır (`.vscode/launch.json`) ve F5 ile çalışır.

Ek seçenekler:
- `--dart-define=USE_EMULATOR=false`: emülatörü kapatır.
- `--dart-define=EMULATOR_HOST=127.0.0.1`: USB ile bağlı Android telefonu emülatörlere bağlar (aşağıda).

**Android telefonda (USB):** Telefonda USB hata ayıklamayı aç, kabloyla bağla ve çıkan izni onayla. Emülatörler açıkken:

```bash
for p in 9099 8080 9199 5001; do adb reverse tcp:$p tcp:$p; done
flutter run --flavor dev -t lib/main_dev.dart --dart-define=EMULATOR_HOST=127.0.0.1
```

`adb` bulunamazsa `~/Android/Sdk/platform-tools/adb` yolunu kullan. Birden fazla cihaz bağlıysa `adb`'ye `-s <cihaz>`, `flutter run`'a `-d <cihaz>` ekle. Kablo çıkarılıp takılınca ya da telefon yeniden başlayınca `adb reverse` satırını tekrar çalıştır. Telefonu Wi-Fi üzerinden bağlamak (`192.168.x.x`) desteklenmez: `dev` flavor'ı şifresiz HTTP'ye yalnızca `10.0.2.2`, `localhost` ve `127.0.0.1` için izin verir.

**Android telefonda, internet üzerinden (kablosuz):** Backend bilgisayarında çalışır, ngrok onu internete açar. Telefon Wi-Fi ya da mobil veriyle bağlanabilir; bilgisayar açık kalmalıdır.

1. Bir kez: [ngrok](https://ngrok.com) kur, ücretsiz hesap aç, `ngrok config add-authtoken <anahtar>` çalıştır.
2. Backend'i aç. Java 25+ gerekir; diğer emülatörleri önce kapat. Kategoriler, rozetler ve zamanlayıcı kendiliğinden çalışır:

   ```bash
   (cd functions && npm ci && npm run online)
   ```

3. `Backend internette: <alan adı>` satırındaki adresle uygulamayı derleyip yükle:

   ```bash
   flutter build apk --release --flavor dev -t lib/main_dev.dart --target-platform android-arm64 --dart-define=ONLINE_HOST=<alan adı>
   ```

Ctrl+C veriyi `vow.firebase-emulator-data/` klasörüne kaydedip her şeyi kapatır. Yalnızca uydurma hesap ve fotoğraf kullan: bu, test sunucusudur ve adresi bilen biri sahte oturum üretebilir. Ayrıntı: [docs/03 §6.1](docs/03-technical-architecture.md).

**Arkadaşlığı iki kullanıcıyla denemek:** İki emülatör aç (ya da bir emülatör ve bir fiziksel cihaz), her birinde ayrı bir hesapla kayıt ol. Birinde Arkadaşlar → Arkadaş Bul ile diğerinin kullanıcı adını ara ve istek gönder; istek diğer cihazda rozetle görünür. Tek cihazda da olur: çıkış yapıp diğer hesapla gir. Emülatör uygulama açılınca kapanıyorsa `-gpu swangle` ile başlat ve `flutter run`'a `--enable-software-rendering --no-enable-impeller` ekle; Impeller yazılımla çizimi desteklemez, yalnız ilk bayrak uygulamayı açılışta kapatır.

**Düelloyu başlatmak:** Düello en erken yarın başlar ve başlatan zamanlayıcı emülatörde kendiliğinden çalışmaz. Aynı işi istediğin an için elle çalıştırırsın; saat UTC'dir (İstanbul'da gece yarısı = önceki gün 21:00Z):

```bash
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at 2027-01-10T21:00:00Z)
```

Hakemi kabul etmiş ve en az iki oyunculu düellolar başlar, diğerleri iptal olur.

**Kanıt yüklemeyi hemen denemek:** Kanıt, sunucunun gerçek saatiyle kabul edilir; bu yüzden `tick --at` ile ileri tarihte başlatılan düelloya bugün kanıt yüklenemez. `start-now`, yayınlanmış bir düellonun ilk gününü bugüne çeker ve başlatır. `--challenge` vermezsen bekleyen düelloları listeler:

```bash
(cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run start-now -- --challenge <düello ID>)
```

İnceleme süreleri (12, 24 ve 48 saat) dolunca olacakları görmek için `tick`'i ileri bir saatle çalıştır.

### 5. Kontroller

```bash
dart format --set-exit-if-changed . && flutter analyze && flutter test
(cd functions && npm run lint && npm run build && npm test)
(cd functions && npm run test:emulator)   # callable'lar, trigger'lar, zamanlayıcı (Firestore + Storage emulator)
(cd functions && npm run test:e2e)        # kayıt → profil → düello → silme, emülatörlerin tamamıyla
(cd rules-tests && npm ci && npm run test:emulator)   # Security Rules
```

Emulator kullanan komutlar Java 25+ ister.

## Proje Durumu

| Aşama | Durum |
|---|---|
| PDD dokümantasyon iskeleti | ✅ Tamamlandı |
| Proje kurulumu (Flutter + Firebase) | ✅ Tamamlandı (Prompt 01) |
| Auth modülü (e-posta/şifre) | ✅ Tamamlandı (Prompt 02) |
| Google ile giriş | ⏳ Firebase projesi bekleniyor (Prompt 02b) |
| Firestore ve Storage Security Rules | ✅ Tamamlandı (Prompt 03) |
| Profil ve arkadaşlık | ✅ Tamamlandı (Prompt 04) |
| Düellolar: kurma, davet, katılma, başlama | ✅ Tamamlandı (Prompt 05) |
| Check-in ve hakem incelemesi | ✅ Tamamlandı (Prompt 06) |
| Puan, seri, ceza ve liderlik | ✅ Tamamlandı (Prompt 07) |
| Yorumlar, tepkiler ve rozetler | ✅ Tamamlandı (Prompt 08) |
| Uygulama içi bildirimler | ✅ Tamamlandı (Prompt 09) |
| Admin paneli ve moderasyon | ✅ Tamamlandı (Prompt 10) |
| Bilet arayüzü ve animasyonlar | ✅ Tamamlandı (Prompt 11) |
| İnternetten erişilen backend (ngrok) | 🔵 Telefonda denendi, CI bekleniyor (Prompt 12) |
| Push bildirimleri ve hatırlatmalar | ⏳ Firebase projesi bekleniyor (Prompt 09b) |
| Düello moderasyonu (dondurma, iptal) | ⏳ Planlandı (Prompt 10b) |
