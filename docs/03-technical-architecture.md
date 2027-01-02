# 03 — Teknik Mimari

## 1. Genel Bakış

```
┌──────────────────────────────────────────────────────────────┐
│                     Flutter Uygulaması                       │
│  Presentation (Widgets, Screens, Controllers / Riverpod)     │
│  Domain (Entities, Use Cases, Repository arayüzleri)         │
│  Data (Repository impl., DTO/Model, Data Sources)            │
└──────────────┬──────────────────┬─────────────────┬──────────┘
               │                  │                 │
        Firebase Auth     Cloud Firestore    Firebase Storage
               │                  │                 │
               └────────┬─────────┴────────┬────────┘
                        │                  │
              Cloud Functions (TS)   Firebase Cloud Messaging
       (skor, streak, ceza, zamanlayıcılar,   (push bildirim)
        rozet, custom claims, temizlik)
```

## 2. Teknoloji Yığını

| Alan | Seçim | Gerekçe |
|---|---|---|
| Dil / SDK | Dart 3, Flutter (stable) | Tek kod tabanı ile iOS + Android |
| State management | `flutter_riverpod` (+ `riverpod_generator`) | Test edilebilir, compile-time güvenli DI |
| Navigasyon | `go_router` | Deklaratif rotalar, auth redirect, deep link |
| Model | `freezed` + `json_serializable` | Immutable modeller, `copyWith`, union tipler |
| Auth | `firebase_auth` | Yönetilen kimlik doğrulama (`google_sign_in` Prompt 02b'de eklenecek; Apple MVP dışı, bkz. docs/06 §1) |
| DB | `cloud_firestore` | Gerçek zamanlı akış, offline cache |
| Medya | `firebase_storage`, `image_picker`, `flutter_image_compress` | Kanıt ve profil fotoğrafları |
| Sunucu | Cloud Functions for Firebase (TypeScript, Node LTS) | Güvenilir hesaplama, zamanlanmış görevler |
| Bildirim | Firestore akışı, `firebase_messaging` | Uygulama içi bildirimler; push ve hatırlatma Prompt 09b'de |
| Gözlem | `firebase_crashlytics`, `firebase_analytics` | Hata ve kullanım takibi |
| Lokalizasyon | `flutter_localizations`, ARB / `intl` | TR + EN |
| Saat dilimi | `timezone` (bütün bölgeler), `flutter_timezone` | Düello günlerinin düellonun saat diliminde hesabı (saf Dart, domain'de kullanılabilir) |
| Paylaşım | `share_plus` | Davet kodunu paylaşma menüsüyle gönderme |
| Test | `flutter_test`, `mocktail`, `fake_cloud_firestore`, Firebase Emulator Suite | Birim, widget, entegrasyon |
| Lint | `very_good_analysis` + `riverpod_lint` (analyzer plugin) | Kod tutarlılığı |

## 3. Katmanlı Mimari (Feature-first Clean Architecture)

### 3.1 Katmanlar ve Bağımlılık Kuralı

```
presentation ──► domain ◄── data
```

- **Domain** hiçbir Flutter/Firebase paketine bağımlı değildir (saf Dart).
- **Data**, domain'deki repository arayüzlerini uygular; Firebase yalnızca bu katmanda kullanılır.
- **Presentation**, yalnızca domain use case'leri / repository arayüzleri üzerinden veriye erişir.

| Katman | İçerik | Sorumluluk |
|---|---|---|
| Presentation | `screens/`, `widgets/`, `controllers/` (Riverpod Notifier/AsyncNotifier) | UI, kullanıcı etkileşimi, UI state (loading/error/empty/data) |
| Domain | `entities/`, `repositories/` (abstract), `usecases/`, `value_objects/` | İş kuralları, doğrulama |
| Data | `models/` (DTO), `datasources/` (Firestore/Storage), `repositories/` (impl) | Serileştirme, ağ/DB erişimi, hata dönüştürme |

### 3.2 Klasör Yapısı

```
lib/
├── main.dart                    # varsayılan giriş = dev flavor
├── main_dev.dart / main_staging.dart / main_prod.dart
├── bootstrap.dart               # Firebase init, emulator, Crashlytics, App Check
├── firebase_options.example.dart# şablon; firebase_options_<flavor>.dart VCS dışı
├── app/
│   ├── app.dart                 # MaterialApp.router
│   ├── config/                  # Flavor, AppConfig
│   ├── router/                  # go_router config, guards
│   ├── theme/                   # renkler, tipografi, spacing
│   └── l10n/                    # ARB dosyaları (gen/ altına üretilir)
├── core/
│   ├── errors/                  # Failure, AppException, mapper
│   ├── result/                  # Result<T> / Either
│   ├── utils/                   # tarih/zaman dilimi, validator
│   ├── widgets/                 # AppLoading, AppErrorView, AppEmptyView ...
│   └── firebase/                # provider'lar (auth, firestore, storage instance), onlineWrite, serverConfirmed
└── features/
    ├── auth/
    │   ├── data/  domain/  presentation/
    ├── profile/
    ├── friends/
    ├── reports/                 # bildirme (kullanıcı, check-in, yorum)
    ├── settings/
    ├── challenges/
    ├── checkins/
    ├── reviews/
    ├── leaderboard/
    ├── penalties/
    ├── badges/
    ├── comments/
    ├── notifications/
    └── admin/

functions/                        # Cloud Functions (TypeScript)
├── src/
│   ├── triggers/                 # onCreate/onUpdate tetikleyicileri
│   ├── scheduled/                # günlük missed/auto-approve/hatırlatma
│   ├── callable/                 # joinByCode, setUserRole, appeal...
│   └── domain/                   # scoring.ts, closing.ts, penalty.ts...
firestore.rules
firestore.indexes.json
storage.rules
firebase.json / .firebaserc       # emulator + proje alias'ları (dev, staging, prod, demo)
```

## 4. Firebase Servisleri

### 4.1 Firebase Authentication

- Sağlayıcılar: E-posta/Şifre (e-posta doğrulama zorunlu), Google. Apple MVP dışı (docs/06 §1).
- Global rol **Custom Claims** ile taşınır: `{ role: "admin" | "user" }` — yalnızca callable Function (`setUserRole`) ile atanır; ilk admini `grant-admin` betiği oluşturur. Token bir saate kadar eski kalabildiği için claim tek başına yetmez: Rules ve Functions `users.globalRole == admin` koşulunu da arar (modules/admin BR-01).
- Düello bazlı roller (moderator/player) claim'de değil, Firestore'da `ChallengeParticipants` içinde tutulur.
- `onCreate` (Auth trigger) → `users/{uid}` dokümanı ve varsayılan ayarlar oluşturulur.

### 4.2 Cloud Firestore

- Koleksiyon tasarımı: [`04-database-design.md`](04-database-design.md)
- Offline persistence açık.
- Sayaç ve skor alanları yalnızca Functions tarafından yazılır (Admin SDK).
- Liste ekranlarında sayfalama: `limit` + `startAfterDocument` (sayfa boyutu 20). İstisna: arkadaşlık kayıtları sayfalanmaz, tek canlı akıştır; ilişki ve engel bilgisi her ekranda tam liste ister. Kullanıcının aktif ve bekleyen düelloları da tek canlı akıştır; biten düellolar sayfalanır.
- Kullanıcının beklediği yazmalar `onlineWrite` (transaction) ile yapılır: çevrimdışıyken hata verir, sıraya girip sonradan gönderilmez.
- Çevrimdışıyken önbellekte olmayan doküman "yok" görünür. `serverConfirmed`, sunucu doğrulamadan bunu "silinmiş" ya da "boş liste" saymaz.
- Bileşik indeksler `firestore.indexes.json` içinde versiyonlanır.

### 4.3 Firebase Storage

Yol şeması:

```
proofs/{challengeId}/{userId}/{checkInId}/{mediaId}.jpg
penalties/{challengeId}/{userId}/{penaltyId}/{mediaId}.jpg
avatars/{userId}/avatar.jpg
badges/{badgeId}.png               # yalnızca admin; kullanılmıyor, rozetler ikon adı taşır (Prompt 10 D9)
```

- Kanıtlar en fazla 5 MB, avatarlar 2 MB ve yalnızca `image/jpeg`; rozetler 2 MB ve PNG, WebP veya JPEG. İstemci yüklerken `contentType`'ı açıkça belirtir.
- Proof medyasına yalnızca düello üyeleri erişebilir (Storage rules → Firestore `get()` ile üyelik kontrolü).
- Küçük resim üretilmez; kanıtlar yüklenmeden önce 1920 piksele iner. Gerçek kullanımda indirilen veri ölçülünce yeniden değerlendirilir (Prompt 06 D14).
- Kanıt fotoğrafı `getData` ile, her seferinde kuraldan geçerek okunur; `getDownloadURL` kullanılmaz. İstemci kanıt dosyasını silemez, silme Function'dadır. Ceza fotoğrafları (`penalties/`) aynı kurallara uyar.

### 4.4 Cloud Functions

Tüm Function'lar **`europe-west1`** bölgesinde çalışır. Uygulama bu bölgeyi `core/firebase/firebase_providers.dart` içindeki `functionsRegion` sabitinden, Functions ise `functions/src/config.ts` içindeki `REGION` sabitinden alır; ikisi birlikte değiştirilir. Auth trigger'ları v1 API'siyle (`firebase-functions/v1`), diğerleri v2 ile yazılır. Callable'lar emulator dışında App Check zorlar (`enforceAppCheck`).

| Function | Tür | Görev |
|---|---|---|
| `onUserCreate` | Auth trigger (v1) | Kullanıcı dokümanı oluşturma (idempotent) |
| `onUserDelete` | Auth trigger (v1) | KVKK temizliği: `users/{uid}`, `private/data`, `usernames/{ad}`, `friendships`, avatar dosyası, düello kayıtları (modules/challenges BR-20), kanıtlar ve dosyaları (modules/checkins-review BR-18), ceza fotoğrafları ve genel seri (modules/leaderboard-penalties BR-25), yorumlar, tepkiler ve rozetler (modules/badges-comments BR-19), bildirimler (modules/notifications BR-09), raporlar ve işlem kayıtları (modules/admin BR-25). Bir adımın hatası diğerlerini durdurmaz; diğer koleksiyonlar ilgili prompt'larda eklenir |
| `completeProfile` | Callable | Kullanıcı adı rezervasyonu + profil kurulumu (transaction) |
| `setUserRole` | Callable (admin) | Admin yetkisi verme ve alma: claim ve `users.globalRole` (modules/admin BR-01–03) |
| `moderate` | Callable (admin) | Rapor kararı: içerik kaldırma veya geri açma, uyarı, askı, yasak, engeli kaldırma; raporların kapanması ve işlem kaydı tek transaction'da (modules/admin §8.4) |
| `onReportWrite` | Firestore trigger | Rapor kapanınca bildirene haber |
| `onModerationActionCreate` | Firestore trigger | Uyarı bildirimi; kaldırılan kanıtın ve temizlenen profilin dosyalarını silme |
| `publishChallenge`, `updateChallenge` | Callable | Taslağı yayınlama, bekleyen düelloyu düzenleme (modules/challenges §8.4) |
| `inviteToChallenge`, `withdrawInvite`, `respondToInvite` | Callable | Davet gönderme, geri çekme, yanıtlama |
| `previewChallenge`, `joinChallengeByCode` | Callable | Katılmadan önce önizleme, davet koduyla güvenli katılım |
| `leaveChallenge`, `removeParticipant` | Callable | Ayrılma, oyuncu çıkarma |
| `onChallengeStatusChange` | Firestore trigger | Düello `pending`'den çıkınca davetleri ve kodu, bitince bekleyen hakem davetini kapatma ve düello rozetlerini verme; başlama, bitiş, iptal ve şart değişikliği bildirimleri |
| `onStreakWrite` | Firestore trigger | Genel serinin en uzunu artınca seri rozetlerini verme |
| `onCommentWrite` | Firestore trigger | `commentCount`'u görünür yorumlardan yeniden sayma; yorum bildirimi |
| `onFriendshipWrite`, `onInviteWrite`, `onCheckInWrite`, `onPenaltyWrite`, `onUserBadgeCreate` | Firestore trigger | Uygulama içi bildirimleri kaydın o anki hâline göre oluşturma, yenileme, silme (modules/notifications §8.4) |
| `reactToCheckIn` | Callable | Kanıta tepki verme, değiştirme, kaldırma (modules/badges-comments §8.4) |
| `onUserUpdate` | Firestore trigger | Ad, kullanıcı adı ve avatarı `userSnapshot` alanlarına yayma; hesap yasaklanınca düellolardan çıkarma (modules/admin BR-19) |
| `submitCheckIn`, `updateCheckIn`, `deleteCheckIn`, `addExtraProof`, `appealCheckIn` | Callable | Oyuncunun kanıt işlemleri (modules/checkins-review §8.4) |
| `reviewCheckIn` | Callable | Hakem kararı: check-in durumu ve `checkInReviews` kaydı. Puan, streak ve ceza aynı transaction'da yazılır (modules/leaderboard-penalties §8.4) |
| `submitPenaltyProof`, `resolvePenalty` | Callable | Sosyal ceza kanıtı; hakemin cezayı kapatması veya affetmesi |
| `replaceModerator` | Callable | Aktif düelloda hesabı silinen veya yasaklanan hakemin yerine yenisini çağırma |
| `dailyChallengeTick` | Scheduled (15 dakikada bir) | Süresi biten askıları kaldırma; başlangıcı gelen düelloyu başlatma veya iptal etme; süresi dolan inceleme, ek kanıt ve itirazları sonuçlandırma; reddi kesinleştirme; kaçırılan günleri yazma; düelloyu bitirme (sıra, kazananlar, istatistik) |
| `sendCheckInReminders` | Scheduled; sıklığı Prompt 09b'de | Hatırlatma bildirimi |
| Push gönderimi (Prompt 09b) | Firestore trigger | FCM push. Bildirimler yerinde yenilendiği için yalnızca doküman oluşturmayı dinlemek yetmez |

> Tüm skor/streak/ceza yazmaları **idempotent** olmalı ve **transaction** içinde yapılmalıdır (aynı review iki kez işlenmemeli). Bu yüzden puan artırılmaz, her seferinde oyuncunun bütün kayıtlarından yeniden hesaplanır.
>
> Rozetler bu transaction'ların dışında, trigger'lardan dağıtılır: rozetteki bir hata puanı veya bitişi durdurmaz. Değer her seferinde kayıtlardan bulunur, kayıt belirli ID ile yalnızca `create` edilir (modules/badges-comments BR-14–16).

### 4.5 Firebase Cloud Messaging

- Push, Prompt 09b'dedir; gerçek Firebase projesi gerektirir, emulator'da denenemez.
- Cihaz token'ları `users/{uid}/private/data` dokümanının `fcmTokens` (array) alanında tutulur, logout'ta silinir.
- Bildirim önce `notifications` koleksiyonuna yazılır (modules/notifications); push gönderimi Function'dan yapılır.
- Bildirimler asıl işlemin transaction'ında değil, trigger'lardan yazılır: bildirim hatası kararı veya puanı durdurmaz.

## 5. Hata Yönetimi

- Data katmanı Firebase istisnalarını domain `Failure` tiplerine dönüştürür: `NetworkFailure`, `PermissionFailure`, `NotFoundFailure`, `ValidationFailure`, `UnknownFailure`.
- Presentation katmanı `AsyncValue` ile Loading/Error/Data durumlarını yönetir.
- Kullanıcıya gösterilen mesajlar lokalize edilir; teknik detay Crashlytics'e loglanır.

## 6. Ortamlar

| Ortam | Firebase projesi | Kullanım |
|---|---|---|
| `dev` | `vow-dev` | Geliştirme + Emulator Suite |
| `staging` | `vow-staging` | Test / iç dağıtım |
| `prod` | `vow-prod` | Mağaza sürümü |

- Flavor'lar: `--flavor dev|staging|prod`, ayrı `firebase_options_*.dart`.
- `dev` varsayılan olarak Emulator Suite'e bağlanır (`--dart-define=USE_EMULATOR=false` ile kapatılır); Firebase projesi olmadan `demo-vow` proje kimliğiyle çalışır.
- `--dart-define=ONLINE_HOST=<alan adı>` ile `dev`, emulator'lara internet üzerinden bağlanır (§6.1).
- Gizli yapılandırma dosyaları VCS'e eklenmez (bkz. `.gitignore`).

### 6.1 İnternetten erişilen backend (Prompt 12)

Gerçek Firebase projesi açılana kadar backend geliştiricinin bilgisayarında çalışır ve ngrok ile internete açılır (`cd functions && npm run online`). Veriler de bu bilgisayarda durur; bilgisayar kapalıyken uygulama backend'e ulaşamaz.

```
Telefon ─ Firestore SDK ──────────── TLS ──┐
        └ Auth/Storage/Functions ─► BackendRelay ─ HTTPS ─┴► ngrok ─► gateway.mjs ─► emulator'lar
```

- `core/firebase/backend_relay.dart`: bu üç SDK emulator'a yalnızca şifresiz HTTP ile bağlanır. Aktarıcı istekleri telefonun kendi içinde (`127.0.0.1`) alır, internete HTTPS ile gönderir.
- `functions/scripts/gateway.mjs`: istekleri doğru servise dağıtır. Yönetici anahtarını ve yönetim adreslerini reddeder, reddettiği adresi günlüğe yazar.
- Emulator imzasız token kabul ettiğinden bu yol yalnızca uydurma verilerle ve denemeler için kullanılır, yayın ortamı değildir.

## 7. Test Stratejisi

| Tür | Kapsam | Araç |
|---|---|---|
| Birim | Domain use case; skor/streak hesapları (TS); sıralama ve ceza izinleri (Dart + TS) | `flutter_test`, `jest` |
| Widget | Ekranların state'leri (loading/error/empty/data) | `flutter_test` |
| Security Rules | Her rol için izin/ret senaryoları | `@firebase/rules-unit-testing` |
| Entegrasyon | Auth → düello → check-in → review akışı | `integration_test` + Emulator |

## 8. CI/CD (Planlanan)

- GitHub Actions: `flutter analyze`, `flutter test`, Functions lint/test, Rules testleri.
- `main` dalına merge → staging dağıtımı (Firebase App Distribution).
- Etiket (`v*`) → prod mağaza derlemesi.
