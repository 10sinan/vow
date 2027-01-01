# Prompt 06.4 — Functions: kanıt ve inceleme callable'ları

[Prompt 06](../README.md) · ← [Functions: saf mantık](03-functions-saf-mantik.md) · [Functions: yeni hakem](05-functions-yeni-hakem.md) →

```text
4) Functions: kanıt ve inceleme callable'ları — modül §8.4, §11
   - Mevcut callable düzenini kullan: handler (db, auth, data, now), hesap denetimi transaction
     içinde, sabit hata adları. Storage erişimi handler'a dışarıdan verilir ki testte
     değiştirilebilsin.
   - loadChallenge/saveMembership kullanma; yalnızca gereken dokümanları oku. Haftalık düelloda
     haftanın kanıtları aynı transaction'da sorgulanır.
   - proofMedia kaydı yalnızca create ile yazılır, silinen fotoğrafın kaydı removedAt ile kalır
     (modül §5). Başkasının mediaId'si ve silinmiş bir mediaId ile gönderim testleri yaz.
   - storagePath'i Function kurar. Dosyanın varlığı, türü ve boyutu Storage'dan okunur.
   - Yinelenen istek modül §11'deki gibi zararsızdır.
   - Durum, statusDeadline, lastReviewId ve checkInReviews kaydı tek applyDecision fonksiyonundan
     geçer; hakem kararı ve otomatik sonuç aynı yolu kullanır. Prompt 07 puanı buraya ekleyecek.
   - Silinen veya çıkarılan fotoğrafın dosyası transaction'dan sonra silinir. Dosya silinemezse
     istek başarısız sayılmaz, hata kaydedilir.
   - dailyChallengeTick: BR-13. Kanıt başına bir transaction, durum ve süre yeniden okunur;
     yalnızca active düellolar. Başlatma ve sonuçlandırma birbirini durdurmaz; bir kanıtın hatası
     diğerlerini durdurmaz ve sonunda bildirilir. Sayfalama, hatalı kayıtta takılmamalı.
   - onUserDelete: BR-18. TODO(prompt-06)'yı kaldır, prompt-09'u bırak. Bir adımın hatası
     diğerlerini durdurmaz düzenini koru. Silinen hesabın eşzamanlı gönderimi geride kayıt
     bırakmamalı.
```
