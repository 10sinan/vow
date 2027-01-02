# Prompt 12 — İnternetten Erişilen Backend: Sonuç ve Notlar

[← Prompt 12](README.md)

## 7. Sonuç ve Notlar (2027-01-02)

**Yapılanlar**

- `core/firebase/backend_relay.dart`, `AppConfig.onlineHost` ve `bootstrap.dart`: `ONLINE_HOST` verilince uygulama backend'e internetten bağlanır. Verilmezse davranış değişmez.
- `functions/scripts/gateway.mjs` ve `online.mjs`: `npm run online` emulator'ları, geçidi, tüneli ve zamanlayıcıyı birlikte açar; kapanırken veriyi kaydeder.

**Denemelerde çıkan sorunlar**

- Android'in Auth kütüphanesi kayıt ve girişte eski `identitytoolkit/v3/relyingparty` adreslerini kullanır. Geçitte kapalı oldukları için telefonda kayıt "Bir şeyler ters gitti" ile bitti. Uygulamanın kullandığı adresler açıldı; hesap dışa/içe aktarma ve proje ayarı adresleri kapalı kaldı. Geçit artık reddettiği adresi günlüğe yazar.
- ngrok, gövdesiz gRPC yanıtlarındaki durum kodunu kaybediyor: reddedilen yazma uygulamaya "yetki yok" yerine "iç hata" olarak geliyordu. Geçit bu kodu yanıtın sonunda gönderir.

**Bilinen sınırlar**

- Backend ve veriler bulutta değil, geliştiricinin bilgisayarındadır. Bilgisayar ya da internet kapalıysa uygulama çalışmaz.
- Emulator imzasız token kabul eder; adresi bilen biri sahte oturum üretebilir. Yalnızca uydurma veri kullanılır.
- Emulator e-posta göndermez; doğrulama bağlantısı bilgisayardaki terminal çıktısından açılır.

**Doğrulama**

- Telefon (Android, kablosuz ağ kapalı, mobil veri): kayıt, e-posta doğrulama, profil, davet ve bildirimin canlı gelmesi, daveti kabul, kanıt fotoğrafı, çıkış, hakem hesabıyla giriş, fotoğrafın görüntülenmesi ve onay. Telefon yükleme ve günlük için USB'ye bağlıydı, `adb reverse` kullanılmadı.
- Düelloyu uydurma bir hesap adına betik kurdu, `start-now` bugün başlattı. Düello kurma ekranı bu denemede kullanılmadı.
- Bilgisayardan, tünel üzerinden: kayıt, giriş, token yenileme, canlı güncelleme, fotoğraf yükleme ve indirme; oturumsuz istek, yönetici anahtarı ve kapalı adresler reddedildi; yeniden açılışta veriler durdu.
- `dart format`, `flutter analyze`: temiz. `flutter test`: 1192 test geçti.
- `functions/`: lint, derleme ve 459 birim testi geçti. Emulator testleri (500), uçtan uca deneme ve `rules-tests/` (520) geçti.

**Doğrulanmadı**

- `ONLINE_HOST` verilmeden gerçek telefonda USB ile çalışma bu değişiklikten sonra yeniden denenmedi; o yolun kodu değişmedi.
- iOS: CI'da derlendi (PR #29), internet üzerinden denenmedi.
