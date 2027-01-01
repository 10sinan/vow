# Prompt 03 — Firestore & Storage Security Rules: Sonuç ve Notlar

[← Prompt 03](README.md)

## 7. Sonuç ve Notlar

Çalıştırma tarihi: 2026-12-22. Ortam: Node 22, Java 25, firebase-tools 16, Linux (Fedora). Dal: `feat/prompt-03-rules`.

### Üretilen çıktı

- **`firestore.rules`:** 16 yeni koleksiyonun kuralları. Auth koleksiyonlarının kuralları değişmedi.
- **`storage.rules`:** `avatars`, `proofs`, `penalties`, `badges`.
- **`rules-tests/`:** ortak test dünyası (`test/helpers/world.ts`), konu bazında 10 yeni test dosyası; `test:emulator` artık Firestore ve Storage emulator'larını başlatıyor.
- **`docs/04`, `docs/06`:** K1–K17 kararları işlendi.

### Bağımsız inceleme

Kurallar yazıldıktan sonra üç ayrı inceleme (veri bütünlüğü saldırıları; okuma, sınırlar ve Storage; şartname ve mutasyon testi) ve bulguları çürütmeye çalışan bir doğrulama turu emulator üzerinde yapıldı. Onaylı kararlarla uyumlu olan şu açıklar kapatıldı, her birine test eklendi:

- **Kullanımdaki kanıtın silinmesi:** Fotoğraf silinip aynı yola başkası yüklenebiliyordu; check-in kanıtsız da kalabiliyordu (K5 ve K10'u deliyordu). Artık fotoğraf önce `mediaIds`'ten çıkarılır ya da check-in silinir. Batch içinde "gönder ve sil" de kapalı (`getAfter`).
- **Boş `newStatus`:** Hakem, tanımsız bir kararı `newStatus: ""` ile değiştirilemez kayda yazabiliyordu.
- **Aynı fotoğrafın iki kez sayılması:** `"1"` ve `1` farklı ID sayılıyordu.
- **Engellenen kullanıcı:** Düello daveti ve hakem ataması üzerinden engelleyene ulaşabiliyordu (FR-SOC-03).
- **Eski hakem daveti:** Hakem değiştikten sonra eski davet kabul edilebiliyordu.
- **Bozuk içerik türü:** `image/jpeg, text/html` gibi birleşik değerler kabul ediliyordu.
- **Zayıf testler:** Yanlış sebepten geçen veya eksik olan testler düzeltildi (özellikle referans verisi güncellemeleri, engelli kullanıcı ve sunucu zamanı kontrolleri).

### Prompt'tan sapmalar ve ek kararlar

- **`challengeId` yalnızca harf ve rakam.** ID; bileşik ID'lerin, Storage yollarının ve kural desenlerinin parçası. Firestore'un otomatik ID'leri uyuyor.
- **`isSystem` değiştirilemez.** Aksi halde admin önce `false` yapıp sistem rolünü silebilirdi.
- **Engel yalnızca silinerek kalkar.** `blocked` kaydı başka duruma çevrilemez. Reddedilen istek sahibi de engelleyemez; "engelle, sil, yeniden iste" yolu K7'yi delerdi.
- **`proofMedia` oluşturma** karara bağlanmış check-in için reddediliyor (K10); `cameraOnly` düelloda galeri fotoğrafı da reddediliyor (FR-CI-03).
- **`maxParticipants`,** mevcut katılımcı sayısının altına indirilemez.
- **Dokümanda olmayan üst sınırlar:** `penaltyRule.points` ≤ 100, `socialText` ≤ 200, rozet dosyası < 2 MB. docs/04 ve docs/06'ya işlendi.
- **Storage'da düello durumu denetlenmiyor:** Bir değerlendirmede en fazla 2 Firestore dokümanı okunabiliyor. Bu iki hak kullanıcı durumuna ve üyeliğe ayrıldı; düellonun `active` olmasını `proofMedia` kuralı denetliyor.
- **`env.clearStorage()` kullanılmadı.** Kütüphane yalnızca kök dizindeki dosyaları siliyor; testlerde özyinelemeli temizlik var.

### İnceleme sonrası kararlar (2026-12-22'de onaylandı ve uygulandı)

İnceleme, dokümanla veya onaylı bir kararla çelişen beş nokta daha buldu. Onaydan sonra kurallara, testlere ve dokümanlara işlendi:

| # | Sorun | Karar |
|---|---|---|
| S1 | Hakem karar verdikten sonra, Function `lastReviewId`'yi yazana kadar oyuncu check-in'i değiştirebiliyordu. | İlk kararın doküman ID'si check-in ID'sidir; kural kararı anında görür. |
| S2 | Geçmiş bir günün check-in'i karar verilene kadar değiştirilebiliyordu. | Düzenleme ve silme günle birlikte kapanır (K3'ü daraltır). Ek kanıt ve itiraz etkilenmez. |
| S3 | Düello `streaks` kayıtlarını üye olmayanlar okuyabiliyordu. | `scope: challenge` kayıtlarını yalnızca sahibi, üyeler ve admin okur. |
| S4 | Düello bitince bekleyen sosyal cezanın kanıtı kaydedilemiyordu. | Ceza kanıtı `completed` düelloda da kaydedilir. |
| S5 | `image/*`, betik içerebilen SVG'yi de kapsıyordu. | Kanıt ve avatarda yalnızca JPEG; rozette PNG, WebP veya JPEG. |

**S2'nin sınırı:** Rules saat dilimini bilmediği için gün denetimi kabadır. Türkiye saatiyle bir günün check-in'i ertesi gün 15.00'e kadar açık kalabilir. Kesin sınırı Prompt 06'daki Function uygular.

### Function'lara ve sonraki prompt'lara bırakılanlar

- **Prompt 04 (arkadaşlık):** Hiç ilişkisi olmayan bir kullanıcı doğrudan engellenemiyor; FR-SOC-03'ün bunu kapsayıp kapsamadığına karar verilmeli.
- **Prompt 05 (düellolar):**
  - `inviteCode`, `participantCount` ve katılımcı kayıtlarını Function yazar. Hakem daveti kabul edilince `moderatorAccepted` güncellenir; kabul eden hâlâ `moderatorId` mi diye bakılır.
  - `moderatorId == ownerId` ise kabulü Function verir. Sahip bunu istemciden yapamaz (K13).
  - Kesin 3–90 gün hesabı ve `startDate`'in geçmişte olmaması.
  - Davetli, katılmadan düelloyu okuyamıyor; önizleme için davet ID'sini kabul eden bir callable veya davette snapshot gerekir. Reddedilen davetin tekrar tekrar gönderilmesi de burada sınırlanır.
- **Prompt 06 (check-in):**
  - `onCheckInCreate`: kesin gün, düello tarih aralığı, `checkInWindow` ve her `storagePath`'te dosyanın gerçekten bulunması (düzenleme ve ek kanıtta da).
  - Check-in güncellenince de kesin gün kontrolü (S2). Otomatik onay kaydı ilk karar ise `{checkInId}` ID'siyle yazılır (S1).
  - Ek kanıttan sonra `pending_review`'a dönüş. Silinen check-in'in günü geçmişse `missed` üretilmesi.
  - `onReviewCreate`: transaction içinde yalnızca `previousStatus` güncel durumla aynıysa uygular; check-in silinmiş veya değişmiş olabilir.
- **Prompt 08 (yorumlar):** `reactions` yazma yöntemi (K17). Gizlenen ve silinen yorumların metni üyelere hâlâ açık; metni Function taşımalı ya da okuma `visible` ile sınırlanmalı.
- **Sorgu yazan her prompt:** Üyelikle korunan koleksiyonlarda `challengeId ==` filtresi zorunlu (docs/06 §3.1). Bileşik indeksler `firestore.indexes.json`'a eklenir; emulator eksik indeksi bildirmez.
- **Gerçek projeye ilk deploy:** Storage kurallarının Firestore'u okuması için Firebase CLI'ın istediği IAM izni verilmeli. Erişim sınırları emulator dışında denenmedi.

### Doğrulama sonuçları

- ✅ `rules-tests/`: `npx tsc --noEmit -p .` temiz; 596/596 test geçti (11 dosya)
- ✅ Mutasyon kontrolü: kurallara tek tek 57 bozulma uygulandı, testler hepsini yakaladı
- ✅ Erişim sınırı: en ağır istek (5 yeni fotoğraflı ek kanıt) 9 doküman okuyor, sınır 10
- ✅ `functions/`: `npm run test:emulator` 17/17 ve `npm run test:e2e` geçti
- ✅ Kapsam: `lib/`, `functions/` ve `firestore.indexes.json` değişmedi; gizli dosya yok
- ✅ **CI** (PR #9): Flutter, Android prod APK, iOS dev/staging/prod, Functions ve Rules job'larının hepsi geçti.
