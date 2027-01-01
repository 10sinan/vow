# Prompt 04 — Profil ve Arkadaşlık: Sonuç ve Notlar

[← Prompt 04](README.md)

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
