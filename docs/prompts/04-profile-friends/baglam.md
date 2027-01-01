# Prompt 04 — Profil ve Arkadaşlık: Bağlam ve Kararlar

[← Prompt 04](README.md)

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
