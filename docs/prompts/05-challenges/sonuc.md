# Prompt 05 — Düellolar: Sonuç ve Notlar

[← Prompt 05](README.md)

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, bağımsız inceleme ve manuel akış tamam. CI geçti.

D1–D14 kararlarının tamamı 2026-12-24'te önerildiği gibi onaylandı.

### Doğrulananlar
- `flutter analyze` ve `dart format` temiz; `flutter test` 524/524. Android dev derlemesi geçti.
- Security Rules: 640/640.
- Functions: birim 195/195, emulator 127/127, `test:e2e` geçti (taslak → yayın → davet → kod → başlatma → hesap silme).
- Son yer için paralel katılımda tam bir kişi kabul ediliyor; başlatmayla çakışan düzenleme reddediliyor (emulator).
- Dart'ın yazdığı taslak ve başlangıç kategorileri gerçek kurallardan geçiyor (`rules-tests`).
- **Manuel akış (§5, 11 adım):** Android 15 sanal cihazı ve Firebase emulator'ları, `ef9e1da` commit'i, uygulama İngilizce. Tek cihaz vardı. A'nın adımları uygulamada yapıldı; B'nin rozeti, önizlemesi, kabulü ve "Şartlar değişti" bandı ile H'nin 11. adımdaki ekranları aynı cihazda hesap değiştirilerek görüldü.
- **Çevrimdışı (cihazda):** hem taslak yazımı hem Function çağrısı 2 saniyede ağ hatası gösteriyor, girilenler duruyor. Bağlantı dönerken yapılan ilk yayınlama denemesinde taslak yazıldı ama düello yayınlanmadı. O andaki mesaj görülmedi, nedeni belirlenemedi. Yeniden deneme aynı taslağı yayınladı, ikinci düello oluşmadı; senaryonun tekrarında ilk deneme başarılı oldu. "Taslak yazıldı, yayınlama ağ hatası verdi" yolu widget testinde ayrıca denetleniyor.

**Manuel akışta betikle yapılanlar:** A'nın 3. ve 4. adımdaki ceza değişiklikleri; H'nin reddi ve kodla katılması; C'nin bütün işlemleri; B'nin ad değişikliği ve ayrılması. Ad değişikliği dışındakiler kişinin kendi oturumuyla callable üzerinden, ad değişikliği doğrudan veritabanına yazılarak yapıldı. H'nin davet rozeti görülmedi, daveti sunucudan doğrulandı.

### Doğrulanmayanlar
- [ ] iOS'ta çalışma: CI yalnızca derler. Çevrimdışı callable'ın iOS'ta da ağ hatası verdiği denenmedi.
- [ ] Zamanlayıcının gerçekten 15 dakikada bir çalışması ve bileşik indeksler: emulator ikisini de uygulamaz, ilk gerçek projede denenmeli.

**Sonradan gerçek telefonda doğrulananlar (2026-12-26):** Android 13 telefon, USB ile bilgisayardaki emulator'lara bağlı (PR #14), iki test hesabı.
- [x] Panoya kopyalama ve paylaşma penceresi (deneyen kişi onayladı).
- [x] Uygulamanın GPU ile çizimi (Impeller, OpenGLES).
- [x] Kayıt, e-posta doğrulama, profil fotoğrafı, arkadaşlık, düello kurma ve yayınlama, hakemliği kabul, şart değişikliği, başlama. Başlangıç `run-tick` betiğiyle tetiklendi; açık ekran kendiliğinden Aktif'e geçti ve kod kayboldu.
- "Şartlar değişti" bandının telefonda göründüğü ayrıca teyit edilmedi; sanal cihazda görülmüştü.
- **Bulunan küçük hata:** hiç kategori yokken sihirbaz "Kategoriler yüklenemedi" diyor. Prompt 06'da düzeltilecek.

### Bulunan ve düzeltilen hatalar
- **Sunucu incelemesi:** saat dilimi adlarının cihaz ve sunucuda farklı kabul edilmesi; geç gelen reddin aynı kişinin yeni rol davetini reddetmesi; başlamış düelloyu düzenlerken yanlış hata; çıkarılmış ama hakemliğe çağrılmış kişinin daveti görememesi.
- **Arayüz incelemesi:** ayrılınca ekranın "erişimin yok"ta kalması; yayın yanıtı kaybolduktan sonra atılan değişikliklerin "kaydedildi" denmesi; sunucunun reddinin sihirbazı kilitlemesi; artık arkadaş olmayan davetlinin gizli kalıp her yayını düşürmesi; biten düellolar yenilenemeyince yakalanmayan hata; davet yanıtlanınca aynı özetin iki kez açılması; reddeden hakemin "Yanıt bekleniyor" görünmesi; %200 yazıda kesilen sekme adı; yerel saatin yaz saati geçişinden sonra yanlış kalması.
- **Manuel akış:** düzeltme gerektiren bir hata çıkmadı; nedeni belirlenemeyen tek durum yukarıdaki yayınlama denemesi.

### Kararlar ve sapmalar
- **Taslağı atanan hakem okuyabilir.** Uygulama taslağı hakeme göstermez ama kural okumaya izin verir (K11, BR-05). §5'teki "yalnızca A'da görünür" arayüz için geçerlidir.
- **Değişen Rules testleri (D1):** Yayınlanmış düelloyu düzenleme, `draft→pending`, ayrılma ve davet oluşturma/yanıtlama/silme testleri "istemci yazamaz" testlerine dönüştü. Düzenleme durumları taslağa taşındı. "Üyeden az kontenjan" kuralda anlamsızlaştığı için silindi, Function'da test ediliyor.
- **Hata kodları:** Yetkisiz işlem için `not-allowed` eklendi. Kapalı kod, katılmada da `invalid-code` döner.
- **Davet reddi rolü taşır** (`role`); modül §8.4 ve §11'e işlendi.
- **Saat dilimleri:** Sunucu yalnızca uygulamanın veri setindeki adları kabul eder; `functions/src/domain/timezones.json` Dart paketinden üretildi, bir test iki listeyi karşılaştırır.
- **Yeni düellonun varsayılanları:** yarından başlayan 28 gün, 10 oyuncu, 5 ceza puanı.
- **Davetli sınırı** (yayında 20) sihirbazda da denetlenir. Ana Sayfa en çok 3 bekleyen düello gösterir. Biten sekmesi canlı değildir, çekerek yenilenir.
- **Trigger'lar** hata alınca yeniden denenir (`retry: true`); ilk deploy'da `firebase deploy` onay ister.

### CI
`03ab87d` commit'inde 7 job'ın hepsi geçti: Flutter, Android, iOS (dev, staging, prod), Functions, Security Rules. Sonraki kapanış commit'i yalnızca doküman değiştirir.

### Sonraki prompt'lara kalanlar
- **Prompt 06:** check-in ve inceleme; `dailyChallengeTick`'e otomatik onay; oyuncu-hakemin kanıtları için 48 saat kuralı; hesabı silinen hakemin yerine yenisi (modül §13).
- **Prompt 07:** kaçırılan günler (`startedAt` esas alınır), puan, düello bitişi; oyuncu sayısı 1'e düşerse ne olacağı (modül §13).
- **Prompt 09:** davet, hakemlik ve şart değişikliği bildirimleri.
