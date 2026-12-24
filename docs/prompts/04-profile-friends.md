# Prompt 04 — Profil ve Arkadaşlık

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (doğrulanmayanlar için bkz. §7) |
| Tarih | 2026-12-22 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 02, 03 |
| Referans dokümanlar | `docs/modules/profile-friends.md` (birincil), `docs/modules/auth.md`, `docs/05-ui-ux-guidelines.md` §2–7, `docs/06-authentication-authorization.md` §3–4, `docs/04-database-design.md` §3.1, §3.14 |

---

## 1. Hedef

Profil ve arkadaşlık modülünü Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Profil sekmesi, profil düzenleme, avatar yükleme (kurulumda da)
- Ayarlar: bildirim tercihleri, tema, dil, engellenenler
- Kullanıcı arama, arkadaşlık istekleri, arkadaş listesi, engelleme, kullanıcı bildirme
- Alt gezinme çubuğu: Ana Sayfa, Arkadaşlar, Profil
- `onUserDelete`'in arkadaşlıkları ve avatarı da temizlemesi

**Kapsam dışı:**
- Düellolar sekmesi, (+) butonu, ortak düellolar (Prompt 05)
- Global streak ve rozet vitrini (Prompt 07, 08)
- Bildirim gönderimi (Prompt 09), rapor kuyruğu (Prompt 10)
- Kullanıcı adı değiştirme, Google ile giriş

## 2. Bağlam

### 2.1 Mevcut durum

- **Kurallar hazır:** `users`, `friendships`, `reports` ve `avatars/` kuralları Prompt 02 ve 03'te yazıldı. Bu prompt yalnızca D1 ve D2 için kural değiştirir.
- **Kullanıcı verisi:** `AppUser`, `AppUserDto`, `UserRepository` ve `currentAppUserProvider` `features/auth` altında. `photoUrl`, `bio`, `notificationPrefs` ve `stats` Firestore'da var, modelde yok.
- **Ekranlar:** `HomeScreen` yer tutucu ve Ayarlar'a giden ikonu var (`home-settings`; `app_smoke_test.dart` kullanıyor). `SettingsScreen` yalnızca "Hesap" bölümünü içeriyor. Router'da alt çubuk yok.
- **Dil:** `VowApp` cihaz dilini kullanıyor, seçilebilir dil veya tema yok.
- **Yeniden kullanılacaklar:** `ServerFieldError`, `validateAndFocus`, `showTimezonePicker`, `SubmitButton`, `asyncFromResult`, `showSnack`, `failureMessage`, `AppLoadingView`, `AppErrorView`, `AppEmptyView`, `DelayedLoading`; testlerde `pumpScreen`, `fakeOverrides`.
- **Functions:** `onUserDelete` içinde `TODO(prompt-04)` var. `test:e2e` Storage emulator'ını başlatmıyor.

### 2.2 Dikkat edilecek noktalar

- **Kurulum bitmeden `photoUrl` yazılamaz.** `onUserCreate` boş `displayName` yazar, kural ise dolu ister (modül BR-03).
- **Kurulum ekranı ortada kapanır.** `completeProfile` başarılı olur olmaz guard `/home`'a yönlendirir ve ekranın controller'ı kapanabilir. Sonrasındaki `photoUrl` ve `locale` yazımı ekranın yaşamına bağlı olmamalı.
- **Çevrimdışı yazma:** Firestore'da `set`/`update` çevrimdışıyken tamamlanmaz ve kuyruğa girer. Bu modülde yazmalar transaction ile yapılır (modül BR-08).
- **`users` ile diğer koleksiyonlar farklıdır:** `users` güncellemesine `updatedAt` eklenirse kural reddeder. `friendships` ve `reports` yazmalarında ise `createdAt`/`updatedAt` için `serverTimestamp()` zorunludur.
- **Sorgu kuralı kanıtlamalı:** `friendships` sorgusu `userIds array-contains uid` içermek zorundadır; yalnızca `addresseeId == uid` ile yapılan sorgu reddedilir.
- **`fake_cloud_firestore` Security Rules'u uygulamaz.** Yazılan alan kümesi testte ayrıca doğrulanır; kuralla uyum emulator'da denenir.
- **Çıkış Firestore'u `terminate()` eder.** Açık kalan akışlar hata üretir.

### 2.3 Kararlar (D1–D8 önerildiği gibi onaylandı, 2026-12-22)

**Öneri** sütunu varsayılandır; prompt başlatılmadan önce onaylanır veya değiştirilir.

| # | Konu | Neden soruluyor | Öneri |
|---|---|---|---|
| D1 | Hiç ilişkisi olmayan birini engelleme | FR-SOC-03 belirsiz; kural şu an yalnızca var olan kaydı engelliyor | **Engellenebilsin.** `friendships` oluştururken `status: blocked` ve `blockedBy == uid` da kabul edilir. |
| D2 | `photoUrl` içeriği | Kural herhangi bir adresi kabul ediyor. Kullanıcı kendi sunucusundaki bir resmi koyup profilini açanların IP adresini toplayabilir | `photoUrl` değişirken yalnızca `null` veya kullanıcının kendi avatar dosyasının Storage adresi kabul edilir. Emulator adresi de geçerlidir. |
| D3 | Engellenen kişi ne görür? | Dokümanda yok | Aramada engelleyeni görmez, profilini açarsa "Kullanıcı bulunamadı" yazar. Engellendiği söylenmez. |
| D4 | Arkadaş listesinde sayfalama | docs/03 §4.2 her listede 20'şerli sayfalama istiyor | Arkadaşlıklar **tek canlı akışla** gelir, kullanıcı bilgisi satır göründükçe yüklenir. Bileşik indeks gerekmez; bu ölçekte yeterlidir. |
| D5 | Reddedilen kişi ne görür? | K7 yeniden istek göndermesini engelliyor | Pasif "İstek gönderilemiyor" butonu. Reddedildiği ayrıca bildirilmez. |
| D6 | Alt gezinme çubuğu | docs/05 §4.1 beş öğe istiyor, Düellolar henüz yok | Şimdi üç sekme: Ana Sayfa, Arkadaşlar, Profil. Düellolar ve (+) Prompt 05'te eklenir; boş sekme gösterilmez. |
| D7 | Ayarlar'ın kapsamı | Yol haritasında adı geçmiyor, modules/auth §2.2 bildirim tercihlerini 04'e bırakmış | Bildirim tercihleri, tema ve dil bu prompt'ta yapılır. |
| D8 | Kullanıcı bildirme | FR-SOC-04 (P1), yol haritasında açık değil | Kullanıcı bildirme bu prompt'ta. Check-in ve yorum bildirme kendi modüllerinde. |

## 3. Prompt

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/profile-friends.md         (birincil: BR-01…12, §6 ilişki tablosu, §8, §9)
  - docs/prompts/04-profile-friends.md §2   (mevcut durum, tuzaklar, D1–D8)
  - docs/05-ui-ux-guidelines.md             (§2–§7)
  - docs/06-authentication-authorization.md (§3.1, §3.3, §4)
  - docs/04-database-design.md              (§3.1, §3.14, §3.16)
  - docs/prompts/02-auth-implementation.md §7 ve 03-database-rules.md §7

GÖREV: docs/modules/profile-friends.md'yi uçtan uca uygula. Düello, streak, rozet ve
bildirim gönderimi YAZMA; bunlar için boş bölüm veya sekme de gösterme.

1) Kararları dokümanlara işle
   - Onaylanan D1–D8'i docs/02 (FR-SOC-03), docs/03 §4.2 (D4), docs/05 §3–4 (D6, yeni rotalar)
     ve docs/06 §3.3'e (D1, D2) yaz. Modül dokümanının Durum alanını "Onaylandı" yap.

2) Security Rules ve testleri
   - friendships create: mevcut pending yolu aynı kalır. D1 için status == 'blocked',
     blockedBy == uid ve requesterId == uid olan ikinci bir yol ekle; ID, userIds, zaman
     damgası ve kullanıcının varlığı aynı şekilde denetlenir.
   - users update: photoUrl DEĞİŞİYORSA null veya kendi avatars/{uid}/avatar.jpg dosyasının
     indirme adresi olmalı (D2). Değişmiyorsa eski değeri doğrulama; ileride Google'dan gelen
     bir fotoğraf diğer alanların düzenlenmesini engellememeli.
   - rules-tests/: her iki değişiklik için izin ve ret testleri; başkasının avatarı, başka
     sunucu, yol hilesi (%2F, .., @) dahil. Mevcut testler değişmeden geçmeli.

3) Bağımlılıklar ve platform
   - image_picker, flutter_image_compress. Başka görsel veya önbellek paketi ekleme.
   - iOS Info.plist: kamera ve fotoğraf arşivi açıklamaları (TR + EN InfoPlist.strings).
     Android'de yalnızca paketin gerektirdiği izinler.

4) Domain (saf Dart) — modül §8.1
   - AppUser'ı genişlet; NotificationPrefs, UserStats, Bio, DisplayName, ProfileUpdate.
   - friendshipId, relationOf, allowedActions saf fonksiyonları; §6'daki tablo tek doğruluk
     kaynağı. UI hangi butonu göstereceğini yalnızca allowedActions'tan öğrenir.
   - completeProfile'daki görünen ad doğrulaması ile DisplayName aynı kuralı kullanmalı.

5) Data — modül §8.2
   - Bütün istemci yazmaları runTransaction + 10 sn zaman aşımı (BR-08).
     Zaman aşımı ve 'unavailable' → Failure.network.
   - users'a updatedAt YAZMA; friendships ve reports'a serverTimestamp ZORUNLU.
   - Avatar: seç → ortadan kare kırp → 512×512 JPEG → yükle (contentType: image/jpeg) →
     photoUrl. EXIF taşınmadığını testle doğrula. İlerleme ve iptal desteği.
   - Android'de retrieveLostData.
   - declinedByMe durumunda "Arkadaş ekle": önce silen, sonra oluşturan iki transaction.
   - Arama BR-04'e göre; girdiyi normalleştiren fonksiyon saf ve testli olmalı.

6) Presentation — modül §8.3, §9
   - Router: StatefulShellRoute ile /home, /friends, /profile sekmeleri; diğer rotalar tam
     ekran. Bütün yeni rotalar authRedirect ile korunur. /users/<ben> → /profile.
   - Arkadaşlar sekmesinde bekleyen gelen istek sayısı rozet olarak gösterilir.
   - Ayarlar ikonu Home'dan Profil'e taşınır; smoke testini güncelle.
   - S06'ya isteğe bağlı avatar (BR-03): dosya önce yüklenir; photoUrl ve locale,
     completeProfile'dan sonra ekranın yaşamına bağlı olmadan yazılır.
   - Ayarlar: Bildirimler (4 anahtar), Görünüm (tema), Dil, Engellenenler, mevcut Hesap.
     Bildirim anahtarı hemen değişir; yazma başarısız olursa eski hâline döner.
   - Skeleton için ortak bir widget yoksa core/widgets altında bir tane yaz (L1) ve
     "azaltılmış hareket" ayarına uy. Yeni paket ekleme.
   - Her ekran Loading / Error / Empty / Data durumlarını ele alır. Yıkıcı eylemler onay ister.
   - Tüm metinler app_tr.arb + app_en.arb. Avatarların Semantics etiketi olur.

7) Oturum
   - friendshipsProvider ve türevleri oturumdaki uid'e bağlıdır. Çıkışta ve kullanıcı
     değişince akışlar kapanır; önceki kullanıcının verisi bir an bile görünmez.
   - Çıkış akışının (terminate + clearPersistence) açık arkadaş akışlarıyla da hatasız
     bittiğini test et.

8) Cloud Functions
   - onUserDelete: friendships (array-contains uid, 500'lük gruplar) ve avatars/{uid}/.
     Idempotent; bir adımın hatası diğerlerini engellemez ama Function hatayla biter ki
     sorun görünür olsun. İlgili TODO'yu kaldır, diğerlerini bırak.
   - test:emulator ve test:e2e: Storage emulator'ını ekle, yeni temizliği doğrula.

9) Testler
   - Modül §12'deki plan. İlişki tablosunun sekiz satırı için hem birim hem widget testi.
   - fake_cloud_firestore kuralları uygulamadığı için yazılan alanların tam kümesini doğrula.

10) Dokümantasyon
   - Bu dosyanın §7'si, Durum alanı, docs/prompts/README.md.
   - modules/auth.md: S06 avatarı ve AppUser değişikliği.
   - docs/03: yeni paketler ve klasörler. README "Başlarken": iki kullanıcıyla deneme adımları.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Kullanıcıya ham Firebase hatası gösterme. Analitiğe uid, kullanıcı adı veya serbest metin
  gönderme.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```

## 4. Beklenen Çıktılar

- [x] `lib/features/{profile,friends,reports}/{domain,data,presentation}/`
- [x] `lib/features/auth/`: genişletilmiş `AppUser`, S06'da avatar
- [x] `lib/features/settings/`: bildirim, görünüm, dil, engellenenler
- [x] `lib/app/router/`: alt çubuk ve yeni rotalar; `lib/app/app.dart`: tema ve dil seçimi
- [x] `lib/core/widgets/`: `UserAvatar`, skeleton
- [x] `firestore.rules` (D1, D2) ve `rules-tests/`
- [x] `functions/src/triggers/onUserDelete.ts`, emulator ve uçtan uca testleri
- [x] iOS ve Android izin tanımları; TR + EN ARB anahtarları
- [x] Güncellenmiş dokümanlar (madde 1 ve 10)

## 5. Kabul Kriterleri

- [x] `flutter analyze` sıfır sorun, `dart format` temiz, `flutter test` geçiyor
- [x] `functions/` ve `rules-tests/` testlerinin tamamı geçiyor
- [x] İlişki tablosunun sekiz durumu birim ve widget testleriyle doğrulanmış
- [x] Domain katmanında Flutter/Firebase import'u yok; metinler ARB'den geliyor
- [x] Emulator'da iki kullanıcıyla (A ve B) manuel akış çalışıyor:
  1. A, avatarla kayıt olur; B avatarsız kayıt olur
  2. A, B'yi kullanıcı adıyla bulur ve istek gönderir; B'de rozet görünür
  3. B kabul eder; ikisinin listesi de güncellenir
  4. A adını ve fotoğrafını değiştirir; B'nin listesinde yenilenir
  5. B, A'yı engeller; A aramada B'yi bulamaz
  6. B engeli kaldırır; A yeniden istek gönderir, B reddeder, A yeniden gönderemez
  7. A çevrimdışıyken istek göndermeyi dener: ağ hatası görür, bağlantı gelince istek **gitmez**
  8. A temayı ve dili değiştirir, uygulamayı yeniden açar; seçimler korunur
  9. A hesabını siler; B'nin listesinden ve Storage'dan silinir
- [x] CI'daki tüm job'lar geçiyor

## 6. Doğrulama Adımları

```bash
# Flutter
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --flavor dev -t lib/main_dev.dart --debug

# Security Rules ve Functions (Java 25+)
(cd rules-tests && npm ci && npx tsc --noEmit -p . && npm run test:emulator)
(cd functions && npm ci && npm run lint && npm run build && npm test && npm run test:emulator && npm run test:e2e)

# Uçtan uca (manuel): iki emulator veya bir emulator + bir cihaz
npx firebase-tools emulators:start --project demo-vow
flutter run --flavor dev -t lib/main_dev.dart

# Gizli dosya ve domain saflığı
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
grep -rlE "package:(flutter|firebase_|cloud_)" lib/features/*/domain || echo "domain temiz"
```

iOS derlemesi yalnızca CI'da doğrulanır; kamera izni metinleri gerçek cihazda ayrıca denenmelidir.

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, bağımsız inceleme ve manuel akış tamam; CI geçti.

### Doğrulananlar
- `flutter analyze` ve `dart format` temiz; `flutter test` 334/334.
- Security Rules 636/636. D1 ve D2 koşullarına tek tek 11 bozulma uygulandı, testler hepsini yakaladı.
- Functions: birim 27/27, emulator 20/20, `test:e2e` geçti (avatar ve arkadaşlık temizliği dahil).
- **Manuel akış (§5, 9 adım):** Android 15 sanal cihazı ve Firebase emulator'ları. Tek cihaz vardı: A uygulamadaydı, B'nin işlemleri kendi oturumuyla, kurallardan geçen bir betikle yapıldı. Alan tarafın ekranları (rozet, kabul) roller değiştirilerek, B'nin arkadaş listesi aynı cihazda hesap değiştirilerek görüldü. Adım 9'da A'nın hesabı betikle silindi, B'nin açık listesinden anında düştü; uygulamadan silme B'nin hesabıyla denendi. Akış, `30b145a` commit'indeki düzeltmelerden önce yapıldı.
- **JPEG çıktısı (cihazda):** EXIF'inde GPS ve 90° dönüş olan fotoğraf 512×512, dik ve EXIF'siz yüklendi.
- **Açık akışlarla çıkış (cihazda):** `terminate()` + `clearPersistence()` hatasız; ardından giren B yalnızca kendi verisini gördü.

### Doğrulanmayanlar
- [ ] iOS'ta çalışma: CI yalnızca derler. İzin metinlerinin Türkçe/İngilizce görünmesi cihazda denenmedi.
- [ ] Kamerayla çekim ve izin reddi: cihazda yalnızca galeri denendi, kalanı birim ve widget testinde.
- [ ] Uygulamanın GPU ile çizimi: bu bilgisayarda Android emulator'ı uygulama açılınca çöktüğü için yazılımla çizim kullanıldı. Çökme emulator sürecinde (SIGILL/SIGSEGV), uygulamada değil.
- [ ] `photoUrl` kuralı gerçek projede (`request.auth.token.aud`, bkz. docs/06 §3.3).

### Bulunan ve düzeltilen hatalar
- **İnceleme:** kurulumda vazgeçilen fotoğrafın yine de yayınlanması; satır listeden kalkınca onaylanan engellemenin kaybolması; bildirim tercihi ve dil yazımlarının birbirini ezmesi; kurtarılan fotoğrafın başka hesaba geçebilmesi; çevrimdışıyken arkadaşın silinmiş görünmesi; bucket ayarı yoksa hesap temizliğinin hiç çalışmaması; iptalin yok sayılabilmesi; büyük yazıda taşan pencereler.
- **İkinci inceleme (düzeltmeler ve dokümanlar):** yarım kalan yüklemeden sonra profile geçersiz fotoğraf adresi yazılabilmesi; geciken silmenin yeni fotoğrafı silebilmesi; düzenleme formunun başka cihazda yapılan değişikliği geri alması; açılış ekranında "Tekrar dene"nin tepkisiz görünmesi. Bunlar manuel akıştan sonra düzeltildi; yalnızca testlerle doğrulandı.
- **Manuel akış:** (1) Örnek Firebase anahtarının biçimi geçersizdi, Android SDK'sı `completeProfile` çağrısını göndermeden reddediyordu. (2) Profil kaydedilince düzenleme ekranı kapanmıyordu (router yenilemesi). (3) Çevrimdışı kalınca bilinen boş liste ağ hatasına dönüyordu.

### Kararlar ve sapmalar
- **Uzunluk sayımı:** Kurallar UTF-16 birimi sayıyor (emoji = 2). `completeProfile` kod noktası sayıyordu; 21–40 emojili bir ad kabul ediliyor, sonra hiçbir profil alanı güncellenemiyordu. Function, uygulama ve kurallar aynı sayıma getirildi.
- **Dil eşitleme:** `users.locale`, S06'dan değil `languageSync`'ten yazılır: oturum başlayınca ve dil değişince bir kez. Uzaktan gelen değişikliğe tepki vermez; aksi hâlde iki cihaz birbirini ezerdi.
- **S06 avatarı:** Seçilince hemen yüklenir; `photoUrl` `completeProfile`'dan sonra yazılır.
- **Modeller:** `NotificationPrefs`, `UserStats` ve `DisplayName` `auth/domain` altında; `AppUser` bunlara ihtiyaç duyduğu için `profile`'da olsalardı döngü oluşurdu.
- **Arkadaşlık eylemleri:** Repository'de ayrı metotlar yerine tek `perform(FriendAction)` var.
- **Geçiş animasyonu:** Splash ve alt çubuk kabuğu animasyonsuz; hızlı geçişte aynı `GlobalKey` iki kez ağaca giriyordu.

### CI
`30b145a` commit'inde 7 job'ın hepsi geçti: Flutter, Android, iOS (dev, staging, prod), Functions, Security Rules. Sonraki kapanış commit'i yalnızca doküman değiştirir.

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-22 | İlk sürüm: modül dokümanı ve onay bekleyen kararlarla (D1–D8) birlikte yazıldı |
| 2026-12-22 | Uygulandı; doğrulama ve doküman işleri §7'deki listeyle açık |
| 2026-12-24 | İnceleme bulguları düzeltildi, manuel akış yapıldı, kararlar dokümanlara işlendi |
| 2026-12-24 | İkinci incelemenin bulguları düzeltildi, CI geçti, prompt kapatıldı |
