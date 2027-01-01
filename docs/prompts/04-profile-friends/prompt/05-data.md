# Prompt 04.5 — Data

[Prompt 04](../README.md) · ← [Domain](04-domain.md) · [Presentation](06-presentation.md) →

```text
5) Data — modül §8.2
   - Bütün istemci yazmaları runTransaction + 10 sn zaman aşımı (BR-08).
     Zaman aşımı ve 'unavailable' → Failure.network.
   - users'a updatedAt YAZMA; friendships ve reports'a serverTimestamp ZORUNLU.
   - Avatar: seç → ortadan kare kırp → 512×512 JPEG → yükle (contentType: image/jpeg) →
     photoUrl. EXIF taşınmadığını testle doğrula. İlerleme ve iptal desteği.
   - Android'de retrieveLostData.
   - declinedByMe durumunda "Arkadaş ekle": önce silen, sonra oluşturan iki transaction.
   - Arama BR-04'e göre; girdiyi normalleştiren fonksiyon saf ve testli olmalı.
```
