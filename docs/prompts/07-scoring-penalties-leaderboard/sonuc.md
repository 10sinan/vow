# Prompt 07 — Puan, Seri, Ceza ve Liderlik: Sonuç ve Notlar

[← Prompt 07](README.md)

## 7. Sonuç ve Notlar

**Durum:** Kod, testler, bağımsız incelemeler ve gerçek telefondaki manuel akış tamam. CI geçti.

### Doğrulananlar
2026-12-27:
- **Uygulama:** `flutter analyze` ve `dart format` temiz, `flutter test` 889/889. Android dev derlemesi geçti.
- **Functions:** lint ve build temiz, birim 372/372, emulator 286/286. `test:e2e` 78 kontrolün hepsi geçti.
- **Security Rules:** 468/468.
- **Puan hesabı:** Modül dokümanından ayrıca yazılan ikinci bir hesapla 6000 rastgele zaman çizgisinde karşılaştırıldı (günlük ve haftalık, 12 saat dilimi); sonuçlar aynı. Karşılaştırma aşağıdaki iki sunucu düzeltmesinden önce yapıldı. Geç başlama sınırı bu yöntemle sınanamadı, ayrı birim testleri var.
- **Eşzamanlılık (emulator'da):** itiraz ile kesinleşme, gönderim ve ayrılma ile gün kapanışı, tamamlandı ile affetme, affetme ile bitiş, iki düellodan aynı anda gelen onay.
- Gizli dosya yok; domain katmanında Flutter/Firebase import'u yok.
- **CI:** PR #18'de ve birleşmeden sonra `main`'de 7 job'ın hepsi geçti (Flutter, Android, iOS dev/staging/prod, Functions, Security Rules).

**Manuel akış (§5, 9 adım), 2026-12-27:** Android 13 telefon (Infinix Note 30), USB ile bilgisayardaki emulator'lara bağlı. Dokuz adımın hepsi beklendiği gibi sonuçlandı; puan, sıra ve cezalar sunucudaki kayıtlardan da denetlendi. Telefon baştan sona bilgisayardan kumandayla kullanıldı.
- **Telefonda yapılanlar:** düelloyu kurma ve yayınlama, A'nın kanıtı ve ceza kanıtı (kamera), hakemin "tamamlandı" ve iki "affet" kararı. 10 karakterden kısa gerekçe kabul edilmedi.
- **Betikle yapılanlar:** hesaplar ve arkadaşlıkları, davet kabulleri, B'nin kanıtı, ilk kanıtların onayı ve reddi, günlerin ilerletilmesi (`tick`).
- **Onay animasyonu:** ekran kaydında oynadığı görüldü.
- **Kamera açıkken kapanan uygulama:** ceza kanıtında çekilen fotoğraf, form yeniden açılınca geldi ve gönderildi.
- **"Sonuçlar kesinleşiyor":** son günü geçmiş, bir kanıtı incelemede olan ikinci düello (kayıtları kopyalanarak hazırlandı) `tick`'te bitmedi, onaydan sonraki `tick`'te bitti. Bu sırada "Ayrıl" menüsü yoktu.
- **%200 yazı boyutu:** yeni ekranlarda kesilme veya taşma görülmedi.

### Doğrulanmayanlar
- [ ] Telefonda TalkBack ile kullanım, ceza kanıtını bağlantı kesikken gönderme ve açık tema.
- [ ] Liderlikteki avatar düzeltmesi (aşağıda) telefonda yeniden denenmedi; widget testi var.
- [ ] Zamanlayıcının 15 dakikada bir çalışması ve yeni bileşik indeks (`challenges`: `status`, `endDate`): ilk gerçek projede denenmeli.

### Bulunan ve düzeltilen hatalar
- **Sunucu incelemesi:**
  - Hesap silinirken çalışan gün kapanışı, silinen oyuncuya kaçırma ve ceza yazabiliyordu.
  - Saatin gece yarısı ileri alındığı yerlerde geç başlama sınırı bir saat erken doluyordu.
- **Arayüz incelemesi:**
  - Üçüncü sekmeyle birlikte sekme adları büyük yazıda kesiliyordu.
  - Yanıtı kaybolan ceza kanıtı, form meşgulken sunucuda görünürse form kapanmıyordu.
  - Affedilen ceza hâlâ "−5 puan" gösteriyordu; "Hakem bakıyor" yerine başka metin yazıyordu.
- **Manuel akış:** Liderlikte kendi satırının dolgu rengi avatarla aynıydı, avatarın dairesi görünmüyordu. Satır artık çerçeveyle vurgulanıyor.
- İki incelemede de bozuk kodu fark etmeyen testler bulundu ve sıkılaştırıldı.

### Kararlar ve sapmalar
- `ScoringRules` ilk sayılan günü de taşır; kısaltılmış haftalık hedef (D15) tek yerde hesaplanır (`closing.ts`).
- Ceza fotoğrafının kaydında `checkInId` yerine `penaltyId` vardır. Ceza ile kanıtın ID'si aynı olduğu için kamera hedefi `penalty:<id>` biçimindedir.
- Bir oyuncunun son saniyedeki gönderimi gün kapanışıyla çakışırsa o tur hata bildirebilir; sonraki tur tamamlar, yanlış veri oluşmaz.
- Ceza listesinde adlar Türkçe alfabeye göre sıralanmaz (Ç ve Ş sonda).

### Onay bekleyen seçimler
Dokümanda yazmıyordu, uygulanırken seçildi:
- Affedilen cezada puan gösterilmez. Düello bittikten sonra affedilen `both` cezasında puan aslında düşülmüş kalır (D4), ama kart bunu yazmaz: kayıt, affın bitişten önce mi sonra mı olduğunu söylemiyor.
- Genel seride "bugün", profil sahibinin saat dilimindeki gündür.

### Bilinen eksikler
- Ceza ID'sini bilen, üye olmayan bir kullanıcı hata mesajından cezanın var olup olmadığını anlayabilir; içeriğini göremez. Check-in callable'ları da böyle olduğu için bırakıldı.
- Onay animasyonu, bugün kartının üstünde bir pencere açıkken arkada oynayabilir; başka ekrandan dönüldükten sonraki yarım saniyede gelen onayda oynamaz.
- Kanıt formunda (Prompt 06) da, yanıtı kaybolan gönderim form meşgulken sunucuda görünürse form açık kalabilir. Ceza formundaki düzeltme oraya taşınmadı: bu prompt'un kapsamı dışında.

### Sonraki prompt'lara kalanlar
- **Prompt 08:** Rozetin nereden dağıtılacağı. Bitiş `completeChallenge`'ın tek transaction'ıdır; `onChallengeStatusChange` bitişi de görür.
- **Prompt 09:** Ceza ve bitiş bildirimleri; `onUserDelete` içindeki `TODO(prompt-09)`.
- **Prompt 10:** Dondurulan günlerin telafisi (bugün kaçırılmış sayılır), admin'in ceza düğmeleri (sunucu hazır), hakemsiz kalan bitmiş düellonun açık cezaları.

### Anlamı değişen kural testleri (madde 4)

| Dosya | Eski beklenti | Yeni beklenti ve neden |
|---|---|---|
| `rules-tests/test/penalties.test.ts` | Oyuncu ceza kanıtı gönderir, hakem veya admin tamamlar ya da affeder; alan denetimleri | Üçü de yazamaz: bu işler `submitPenaltyProof` ve `resolvePenalty`'dedir. Alan ve izin denetimleri Functions testlerine taşındı |
| `rules-tests/test/penalties.test.ts` | Oyuncu ceza fotoğrafı kaydını açar ve `pending` iken siler | `proofMedia` istemciye kapalı: kaydı Function açar |
| `rules-tests/test/penalties.test.ts` | Düello serisini sahibi, üyeler ve admin okur (S3) | Yalnızca `scope == global` okunur: düello serisi kaydı artık tutulmuyor (D11) |
| `rules-tests/test/storage.test.ts` | Cezalı oyuncu `pending` iken ceza fotoğrafını siler | Kimse silemez ve listeleyemez: denetlenmiş bir yol yeniden boşalmamalı |
| `rules-tests/test/banned-users.test.ts` | Engelli hakem cezayı sonuçlandıramaz | Yazma herkese kapalı olduğu için örnek "cezayı okuyamaz" oldu |
