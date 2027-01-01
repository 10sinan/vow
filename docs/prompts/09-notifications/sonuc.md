# Prompt 09 — Uygulama İçi Bildirimler: Sonuç ve Notlar

[← Prompt 09](README.md)

## 7. Sonuç ve Notlar

**Durum:** Kod, testler ve gerçek telefondaki manuel akış tamam. CI geçti.

### Doğrulananlar
2026-12-29:
- **Uygulama:** `flutter analyze` ve `dart format` temiz, `flutter test` 996/996. Android dev derlemesi geçti.
- **Functions:** lint ve tip denetimi temiz, birim 418/418, emulator 382/382. `test:e2e` 119 kontrolün hepsi geçti; trigger'ların gerçekten bağlı olduğunu gösterir.
- **Security Rules:** 479/479. `firestore.rules` değişmedi.
- **Eşzamanlılık (emulator'da):** aynı anda yedi kanıt, karar ile yeni kanıt, bildirim ile hesap silme. Her üretici iki kez ve ters sırada denendi.
- **Testlerin sınanması:** Okundu yazımındaki `createdAt` karşılaştırması ve silinen kayıttan sonraki yeniden deneme bilerek bozuldu; testler ikisini de yakaladı.
- **Bağımsız inceleme:** Üç ayrı gözle okundu, bulgular ayrıca doğrulandı. Beş bulgunun beşi de düzeltildi (aşağıda).
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.
- **CI:** PR #23'te 7 job'ın hepsi geçti (Flutter, Android, iOS dev/staging/prod, Functions, Security Rules).

**Manuel akış (§5, 10 adım), 2026-12-29:** Android 13 telefon (Infinix X6833B), USB ile bilgisayardaki emulator'lara bağlı; telefon bilgisayardan kumandayla, üç hesapla sırayla kullanıldı. On adımın hepsi beklendiği gibi sonuçlandı; sonuçlar sunucudaki kayıtlardan da denetlendi.
- **Telefonda yapılanlar:** isteği ve iki daveti bildirimden açıp kabul etme, hakemin onayı ve ek kanıt isteği, bildirimlerden kanıt, cezalar, liderlik ve profil ekranlarına geçiş, tümünü okundu yapma, dil değiştirme.
- **Betikle yapılanlar:** hesaplar, düellolar ve kural değişikliği, kanıtlar, ret, itiraz ve reddi, affetme, yorum ve gizlenmesi, `start-now` ve `tick`. Bu sırada zil ve liste telefonda açıkken canlı değişti.
- **İkinci düello:** Ek kanıt dalı ilk düelloda denenemedi (kumanda yanlış yere dokundu), ikinci düelloda baştan yapıldı.
- **Bağlantı kesikken** (ek deneme): Dokununca ekran açıldı, bildirim okunmamış kaldı. "Tümünü okundu yap" 2 saniyede bağlantı hatası gösterdi; bağlantı dönünce kendiliğinden yazılmadı, yeniden basınca çalıştı.

Emulator testleri aynı anda, her parça kendi portunda çalıştırıldı; §6'daki komutlarla aynı testlerdir.

### Doğrulanmayanlar
- [ ] Liste indeksi ve TTL: emulator ikisini de göstermez, ilk gerçek projede denenmeli.
- [ ] TalkBack ile kullanım. Etiketler telefonda erişilebilirlik ağacından okundu ("Okunmadı. …", "Bildirimler, 2 okunmamış"), ekran okuyucuyla denenmedi.
- [ ] 100'den fazla okunmamış bildirimin gerçek ve yavaş bağlantıda topluca okunması.

### İncelemede bulunan ve düzeltilen hatalar
- **Tümünü okundu yap**, dokunuştan sonra ama sorgu bitmeden gelen bildirimi de okundu sayıyordu. Ekran artık gördüğü en yeni bildirimin zamanını iletir, daha yenisi okunmamış kalır.
- **100'lük grup**, okuma başına yaklaşık 300 ms'den yavaş bağlantıda 30 saniyelik sınıra takılıp hiç ilerleyemezdi. Süre sınırı artık her okuma için ayrıdır; çevrimdışıyken yine 10 saniyede vazgeçilir.
- **Zil**, sayı akışı hata verince son sayıyı göstermeyi sürdürüyordu; artık sayısız görünür (§9).
- **Eksik testler:** bildirim hatasında rozet dağıtımı; hesabı silinmiş ama düelloda hâlâ kayıtlı alıcı (karar ve yorum).

### Kararlar ve sapmalar
- **Kuyruk satırı, sayı artınca da yenilenir** (modül §5). Aynı anda gönderilen iki kanıtın trigger'ları ters sırada çalışınca ikincisi haber verilmeden kalıyordu.
- **Eksik `params` alanı `null` yazılır** (modül §5). Yoksa başlığı olmayan bir düello, trigger'ı günlerce yeniden denetirdi.
- **Düellodan ayrılanın bildirimlerine dokunulmaz:** Yeni bildirim oluşmaz, eskisi de silinmez (§11).
- **`markAllRead(uid)` yerine `markAllRead(uid, upTo)`** (modül §8.1): yukarıdaki ilk bulgunun gereği.
- **`onlineWriteAll`** (`lib/core/firebase/online_write.dart`): `onlineWrite`'ın birden çok dokümanlı hâli.
- **Satırda düello adı:** Metninde düello geçmeyen türlerde (karar, yorum) ad, sürenin yanında yazar. Bir haftadan eski bildirimde süre yerine tarih görünür.
- **Bilinen sınır:** İstek geri çekilip trigger çalışmadan yeniden gönderilirse, okunmuş satır okunmuş kalabilir. Arkadaşlık bildirimlerinde `source` olmadığı için iki istek ayırt edilemez; satır yine doğrudur.

### Anlamı değişen testler
§2.5'teki örnek kayıt yeni alanları taşır. Aynı dosyaya bir test eklendi: silinmiş bildirimi okumak "bulunamadı" değil "izin yok" döner. Uygulamadaki yeniden deneme buna dayanır.

### Prompt 09b'ye kalanlar
- FCM token kaydı, çıkışta ve hesap silinince token'ın silinmesi
- Bildirim izni isteme
- Push gönderimi. Bildirim yerinde yenilenir, yani yeni olay her zaman yeni doküman değildir; `createdAt` değişimine bakılmalı. `notificationLocation` push için de kullanılır
- Günlük kanıt hatırlatması (FR-NT-04, FR-CI-08)
- Hakeme gruplanmış push
- Ayarlardaki dört anahtarın etkisi (yalnızca push)
- Geri çekilip yinelenen istek için push sınırı
