# Modül: Kimlik Doğrulama (Auth)

| Alan | Değer |
|---|---|
| Durum | ✅ Onaylandı (v1) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-22 |
| İlgili gereksinimler | FR-AUTH-01 … FR-AUTH-06 |
| İlgili koleksiyonlar | `users`, `users/{uid}/private/data`, `usernames` |
| İlgili ekranlar | S01–S06, S22 (yalnızca hesap bölümü), `/verify-email`, `/blocked` |
| İlgili prompt'lar | [02](../prompts/02-auth-implementation/README.md) (e-posta/şifre), 02b (Google) |

---

## 1. Amaç

Kullanıcı kaydını, e-posta/şifre ve Google ile girişi, e-posta doğrulamayı, şifre sıfırlamayı, ilk profil kurulumunu (kullanıcı adı), oturum yönetimini ve hesap silmeyi tanımlar.

## 2. Kapsam

### 2.1 Dahil
- E-posta/şifre ile kayıt (KVKK onayıyla) ve giriş.
- E-posta doğrulama. Doğrulanmamış hesap uygulamanın içine giremez.
- Şifre sıfırlama e-postası.
- İlk profil kurulumu (S06): benzersiz kullanıcı adı, görünen ad, saat dilimi; isteğe bağlı avatar (kuralları modules/profile-friends'te).
- Oturum durumuna göre yönlendirme (go_router guard'ları).
- `banned` ve `suspended` kullanıcıların engellenmesi.
- Çıkış ve hesap silme. Silme, yeniden kimlik doğrulama gerektirir.
- Cloud Functions: `onUserCreate`, `completeProfile`, `onUserDelete`.
- Google ile giriş. Prompt 02b'de yapılır; gerçek Firebase projesi gerektirir.

### 2.2 Hariç
- **Apple ile giriş.** Ücretli Apple Developer hesabı gerektirir; iOS'ta yayın gündeme gelirse eklenir (docs/06 §1).
- **Avatar yükleme.** Kurulumda isteğe bağlıdır. Storage kuralları gerektirdiği için Prompt 04'te eklenir.
- **Profil düzenleme, bio, bildirim tercihleri ekranı.** Prompt 04'te yapılır.
- **Admin işlemleri.** Askıya alma, yasaklama ve rol atama: [`admin.md`](admin.md) (Prompt 10).
- **Telefon numarasıyla giriş, iki adımlı doğrulama.**

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Misafir | E-posta ve şifreyle kayıt olmak istiyorum, böylece düellolara katılabilirim. | Geçerli e-posta, politikaya uyan şifre ve KVKK onayıyla hesap açılır; doğrulama e-postası gönderilir. |
| US-02 | Misafir | E-postamı doğrulamak istiyorum, böylece hesabım güvenli olur. | Doğrulama linkine tıkladıktan sonra "Doğruladım" butonu kullanıcıyı içeri alır. |
| US-03 | Misafir | Şifremi unuttuğumda sıfırlamak istiyorum. | Kayıtlı olsun ya da olmasın, her e-posta için aynı başarı mesajı gösterilir (hesap varlığı sızdırılmaz). |
| US-04 | Yeni kullanıcı | Benzersiz bir kullanıcı adı seçmek istiyorum, böylece arkadaşlarım beni bulabilir. | Alınmış ad reddedilir; başarılı kurulumdan sonra Ana Sayfa açılır. |
| US-05 | Kullanıcı | Çıkış yapmak ve gerekirse hesabımı silmek istiyorum. | Çıkışta oturum ve yerel önbellek temizlenir. Silme, şifre tekrarı ve onay diyaloğuyla yapılır; veriler silinir. |
| US-06 | Yasaklı kullanıcı | Neden giremediğimi görmek istiyorum. | `banned` veya `suspended` kullanıcı `/blocked` ekranını görür, başka rotaya geçemez. |
| US-07 | Misafir | Google hesabımla giriş yapmak istiyorum. *(02b)* | Google ile ilk girişte hesap oluşturulur ve profil kurulumuna yönlendirilir. |

## 4. İş Kuralları

- **BR-01 Şifre politikası:** En az 8 karakter, en az 1 harf ve 1 rakam (docs/06 §1). İstemci formda doğrular; Firebase password policy aynı kuralı sunucuda uygular.
- **BR-02 E-posta doğrulama:** `emailVerified == false` olan kullanıcı yalnızca `/verify-email` ekranını görür. Bu ekranda doğrulama e-postası tekrar gönderilebilir (60 sn bekleme), "Doğruladım" butonu `reload()` yapar, çıkış yapılabilir. Google hesapları doğrulanmış sayılır.
- **BR-03 Kullanıcı adı:**
  - Küçük harf, rakam ve `_`; 3–20 karakter; harfle başlar. Regex: `^[a-z][a-z0-9_]{2,19}$`.
  - Benzersizlik `usernames/{username}` dokümanıyla sağlanır.
  - Kullanıcı adı bir kez belirlenir; MVP'de değiştirilemez.
- **BR-04 Profil kurulumu sunucuda yapılır.**
  - `completeProfile` callable Function'ı tek transaction içinde `usernames/{username}`'ı oluşturur ve `users/{uid}`'e `username`, `displayName` ve `timezone` yazar. `displayName` 1–40 UTF-16 birimidir (emoji 2 sayılır); Function, uygulama ve Security Rules aynı sayımı kullanır.
  - İstemci bu alanları doğrudan yazamaz.
  - **Karar:** docs/06 §3.3 `usernames` yazımını "sahibi" olarak öngörüyordu. Kurulumun atomik olması ve kullanıcı adının değiştirilememesi için yazma yalnızca Function'a bırakıldı; docs/06 buna göre güncellendi.
- **BR-05 Kullanıcı dokümanı:** `onUserCreate` (Auth trigger), `users/{uid}`'i şu varsayılanlarla oluşturur:
  - `username: null`, `globalRole: "user"`, `status: "active"`
  - `timezone: "Europe/Istanbul"`, `locale: "tr"`
  - `notificationPrefs`: hepsi `true`; `stats`: hepsi `0`
  - `users/{uid}/private/data`: `{ email, fcmTokens: [] }`
- **BR-06 Profil eksik:** `users/{uid}.username == null` ise kullanıcı `/setup-profile`'a yönlendirilir.
- **BR-07 Engelleme:** `status` `banned` veya `suspended` ise kullanıcı `/blocked`'a yönlendirilir (FR-AUTH-06). Çıkış dışında hiçbir işlem yapılamaz. Ekranda engelin nedeni, askıda ayrıca bitiş tarihi yazar; ikisi de `private/data.moderation`'dan okunur. Süresi dolan askıyı zamanlayıcı kaldırır, kişi kendiliğinden uygulamaya döner (admin BR-17, BR-18).
- **BR-08 Çıkış:** Firebase `signOut`, Riverpod state'inin sıfırlanması, Firestore önbelleğinin temizlenmesi (`clearPersistence`). FCM token silme Prompt 09b'de eklenir.
- **BR-09 Hesap silme:**
  1. Şifreyle yeniden kimlik doğrulama yapılır.
  2. Onay diyaloğu gösterilir.
  3. `user.delete()` çağrılır.
  4. `onUserDelete`, `users/{uid}`, `private/data` ve `usernames/{username}`'ı siler.
  - Diğer koleksiyonların temizliği (docs/04 §6) her biri eklendikçe ilgili prompt'ta genişletilir.
- **BR-10 Hata mesajları:**
  - Yanlış şifre ve kullanıcı bulunamadı aynı mesajı verir: "E-posta veya şifre hatalı".
  - Ağ hatası, çok fazla deneme (`too-many-requests`) ve e-posta zaten kullanımda için ayrı lokalize mesajlar gösterilir.
  - Ham Firebase kodu kullanıcıya gösterilmez.

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.1.

| Koleksiyon | Okuma | Yazma | Not |
|---|---|---|---|
| `users/{uid}` | Giriş yapmış herkes | Oluşturma: `onUserCreate`. Güncelleme: sahibi yalnızca `displayName, photoUrl, bio, timezone, locale, notificationPrefs`; `username` yalnızca `completeProfile` | Silme: `onUserDelete` |
| `users/{uid}/private/data` | Sahibi, aktif admin | Oluşturma: `onUserCreate`. Güncelleme: sahibi yalnızca `fcmTokens` | `email` burada tutulur |
| `usernames/{username}` | Giriş yapmış herkes | Yalnızca Function (`completeProfile`, `onUserDelete`) | `{ uid, createdAt }` |

## 6. Akış / Durum Diyagramı

```
               ┌────────────┐
 Uygulama ───► │  /splash   │  auth + users/{uid} durumu yüklenir
               └─────┬──────┘
                     │
     ┌───────────────┼────────────────────────────────────────────┐
     │ oturum yok    │ oturum var                                 │
     ▼               ▼                                            │
 /onboarding    emailVerified? ──hayır──► /verify-email           │
     │               │ evet                                       │
     ▼               ▼                                            │
 /login ⇄ /register  status banned/suspended? ──evet──► /blocked  │
     │               │ hayır                                      │
     ▼               ▼                                            │
 /forgot-password  username == null? ──evet──► /setup-profile ────┘
                     │ hayır                     (completeProfile)
                     ▼
                   /home
```

Redirect öncelik sırası: oturum yok → `/login?from=` · doğrulanmamış → `/verify-email` · engelli → `/blocked` · profil eksik → `/setup-profile`. Bu sıra docs/05 §4.2'deki tablodan farklıdır: engelli kontrolü profil kontrolünden önce gelir, çünkü yasaklı bir kullanıcının profil kurmasına izin verilmemeli. docs/05 de buna göre güncellendi. Misafir rotaları (`/onboarding`, `/login`, `/register`, `/forgot-password`) oturum açıkken `/home`'a yönlendirir.

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md)

| İşlem | Misafir | User | Admin | Kural notu |
|---|:-:|:-:|:-:|---|
| Kayıt / giriş / şifre sıfırlama | ✅ | — | — | Firebase Auth |
| `users/{uid}` okuma | ❌ | ✅ | ✅ | `signedIn()` |
| Kendi profil alanlarını güncelleme | ❌ | ✅ | ✅ | `onlyChanges([...])` |
| `private/data` okuma | ❌ | sahibi | ✅ | Admin `active` olmalıdır |
| `completeProfile` çağırma | ❌ | ✅ (bir kez) | ✅ | `request.auth` + `email_verified` + `username == null` kontrolü |
| Hesap silme | ❌ | kendi | — | re-auth |

## 8. Katman Tasarımı

### 8.1 Domain (`lib/features/auth/domain`, saf Dart)
- **Entities:** `AuthUser { uid, email, emailVerified }`, `AppUser { uid, username?, displayName, photoUrl?, bio?, status, globalRole, timezone, locale, notificationPrefs, stats }`, `UserStatus` enum.
- **Value objects:** `Username` (BR-03 doğrulaması), `Password` (BR-01).
- **Repository arayüzleri:**
  - `AuthRepository`: `authStateChanges`, `signUp`, `signIn`, `sendEmailVerification`, `reloadUser`, `sendPasswordReset`, `reauthenticate`, `signOut`, `deleteAccount`
  - `UserRepository`: `watchUser(uid)`, `completeProfile(...)`
- **Sonuç tipi:** Repository metotları `Result<T>` döner; akışlar `Stream<T>`.
- **Auth hataları:** `Result<T>` yalnızca core `Failure` taşıdığı ve `Failure` sealed olduğu için auth'a özel hatalar ayrı bir domain tipi yerine core'da `Failure.auth(AuthErrorCode)` olarak tutulur (`core/errors/auth_error_code.dart`: `invalidCredentials`, `invalidEmail`, `emailInUse`, `weakPassword`, `tooManyRequests`, `requiresRecentLogin`, `userDisabled`, `usernameTaken`, `emailNotVerified`, `profileAlreadyCompleted`). Ağ ve bilinmeyen hatalar mevcut `Failure.network` / `Failure.unknown` ile gelir. Kullanıcıya gösterilecek metin `core/errors/failure_message.dart` içinde seçilir.

### 8.2 Data (`lib/features/auth/data`)
- **Data source'lar:** `FirebaseAuthDataSource` (FirebaseAuth), `UserFirestoreDataSource` (Firestore `users`), `ProfileFunctionsDataSource` (`cloud_functions` callable).
- **DTO:** `AppUserDto` (freezed + json_serializable, Firestore `Timestamp` dönüştürücüleriyle).
- **Hata dönüşümü:** `mapFirebaseAuthFailure`, auth kodlarını `Failure.auth`'a çevirir; tanımadığı kodları `mapFirebaseFailure`'a bırakır (BR-10). `completeProfile` hataları `UserRepositoryImpl` içinde HttpsError kodu ve mesajına göre eşlenir (`already-exists` → `usernameTaken`, `failed-precondition` + `email-not-verified` / `profile-already-completed`).
- **Oturum akışı:** `authStateChanges`, `FirebaseAuth.userChanges()` üzerine kuruludur ve `reloadUser()` sonucunu da yayar; çünkü `reload()` her platformda akışı tetiklemez. `reloadUser()` ID token'ı da yeniler, böylece `completeProfile` yeni `email_verified` claim'ini görür.
- **Çıkış (BR-08):** `signOut` sonrası Firestore `terminate()` + `clearPersistence()` çağrılır; temizlik başarısız olursa çıkış yine başarılı sayılır.

### 8.3 Presentation (`lib/features/auth/presentation`)
- **Provider'lar:** `authStateProvider` (stream), `currentAppUserProvider` (stream), `authRedirectProvider` (go_router `refreshListenable`), ekran başına `AsyncNotifier` controller'lar.
- **Ekranlar:** Splash (S01), Onboarding (S02, 3 adım), Login (S03), Register (S04), ForgotPassword (S05), SetupProfile (S06), VerifyEmail, Blocked, Settings içinde "Hesap" bölümü (çıkış, hesabı sil).
- **Route guard:** `app/router/auth_redirect.dart` içindeki saf `authRedirect(state, location)` fonksiyonu. Router, `authStateProvider`, `onboardingSeenProvider` ve `currentAppUserProvider`'ın yönlendirmeyi etkileyen alanları (uid, `status`, kurulumun bitmesi) değiştikçe `refreshListenable` ile yeniden değerlendirilir. Doğrulanmış ama `users/{uid}` dokümanı henüz gelmemiş kullanıcı `/splash`'te bekler; gidilmek istenen rota `?from=` ile korunur. `from` yalnızca uygulama içi, giriş akışı dışındaki yollar için kabul edilir.
- **Diğer:** Onboarding'in görüldüğü `shared_preferences`'ta (`onboarding_seen`) tutulur. Profil kurulumundaki varsayılan saat dilimi `flutter_timezone` ile cihazdan alınır; liste aranabilir bir alt sayfadan seçilir.

### 8.4 Cloud Functions (`functions/src`)
- `triggers/onUserCreate.ts`: v1 `auth.user().onCreate`. v2'de Identity Platform gerektirmeyen bir karşılığı yok.
- `triggers/onUserDelete.ts`: v1 `auth.user().onDelete`.
- `callable/completeProfile.ts`: v2 `onCall`, `europe-west1`. Girdi doğrulaması (kullanıcı adı, görünen ad 1–40, geçerli IANA saat dilimi), transaction ve `already-exists` hatası. Engelli kullanıcı `permission-denied` alır. App Check emulator dışında zorunludur.
- `domain/username.ts`: BR-03 doğrulaması (saf fonksiyon, jest ile test edilir).
- `domain/profile.ts`: görünen ad / saat dilimi doğrulaması ve BR-05 varsayılanları.

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Splash | Tam ekran gösterge (L1 istisnası) | Bağlantı hatası + Tekrar dene | — |
| Login / Register / Forgot | Buton içinde spinner, form kilitli (L2) | Alan altı (E3) veya snackbar (E2) | — |
| VerifyEmail | "Doğruladım" butonunda spinner | Snackbar: "Henüz doğrulanmadı" | — |
| SetupProfile | Buton içinde spinner | Kullanıcı adı alanı altında "Bu kullanıcı adı alınmış" | — |
| Hesabı sil | Diyalogda spinner | Diyalogda hata (yanlış şifre) | — |

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `sign_up` | Kayıt başarılı | `method: email\|google` |
| `login` | Giriş başarılı | `method` |
| `profile_completed` | `completeProfile` başarılı | — |
| `account_deleted` | Hesap silindi | — |

## 11. Hata Senaryoları ve Uç Durumlar

- **`users/{uid}` henüz oluşmamış.** Kayıttan hemen sonra `onUserCreate` gecikebilir. Splash ve guard, doküman gelene kadar bekler; 10 sn sonra hâlâ gelmezse hata + tekrar dene gösterilir.
- **Aynı kullanıcı adını aynı anda iki kişi seçer.** Transaction'da biri `already-exists` alır ve UI'da "alınmış" mesajı görür.
- **Doğrulama linki başka cihazda açılır.** "Doğruladım" butonu `reload()` ile durumu günceller.
- **Hesap silmede `requires-recent-login`.** Re-auth adımı zaten önce yapıldığı için oluşmamalı. Oluşursa yeniden şifre istenir.
- **Çevrimdışı giriş denemesi.** Ağ hatası mesajı (E4) gösterilir.
- **Oturum açıkken kullanıcı admin tarafından yasaklanır.** `users/{uid}` akışı değişince guard kullanıcıyı `/blocked`'a taşır.

## 12. Test Planı

- [x] **Birim:** `Username` ve `Password` doğrulaması; auth hata kodu → `Failure` eşlemesi; redirect fonksiyonu (tüm durum kombinasyonları); repository'ler (mocktail + `fake_cloud_firestore`).
- [x] **Widget:** Login, Register, ForgotPassword, SetupProfile, VerifyEmail ve Blocked ekranlarının loading, error ve data durumları (ek olarak Splash ve Ayarlar > Hesap).
- [x] **Functions (jest):** `username.ts` doğrulaması; `completeProfile` (emulator ile) başarılı, alınmış ad, doğrulanmamış e-posta ve ikinci çağrı durumları.
- [x] **Security Rules (`@firebase/rules-unit-testing`):** `users`, `private/data`, `usernames` için sahibi / başkası / misafir senaryoları.
- [x] **Backend uçtan uca (otomatik, emulator):** `functions/scripts/backend-e2e.mjs` (`npm run test:e2e`).
- [x] **Uçtan uca (manuel, emulator):** kayıt → doğrulama linki (emulator log'u) → profil kurulumu → home → çıkış → giriş → hesap silme.

## 13. Açık Sorular

- [ ] Kullanıcı adı ileride değiştirilebilir olacak mı? (MVP: hayır)
- [x] `suspended` için bitiş tarihi tutulur: `users.suspendedUntil`, 1, 7 veya 30 gün (admin BR-15, BR-17, 2026-12-29).

## 14. İlgili Prompt'lar

- [`docs/prompts/02-auth-implementation/`](../prompts/02-auth-implementation/README.md): e-posta/şifre, doğrulama, profil kurulumu, çıkış ve silme
- 02b (yazılmadı): Google ile giriş
- [`docs/prompts/03-database-rules/`](../prompts/03-database-rules/README.md): kalan koleksiyonların kuralları
