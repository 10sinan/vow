# Prompt 03.14 — storage.rules

[Prompt 03](../README.md) · ← [notifications, reports](13-notifications-reports.md) · [Testler](15-testler.md) →

```text
14) storage.rules
   - avatars/{uid}/avatar.jpg: aktif kullanıcı okur; sahibi yazar ve siler;
     image/*, < 2 MB.
   - proofs/{cid}/{uid}/{checkInId}/{file}: üye ve admin okur; aktif oyuncu yalnızca kendi
     klasöründe oluşturur; image/*, < 5 MB. Üzerine yazma yok, silme K10'a göre.
   - penalties/{cid}/{uid}/{penaltyId}/{file}: aynı ilke; oluşturma ve silme yalnızca kendi
     cezası pending iken.
   - badges/{file}: aktif kullanıcı okur, admin yazar.
   - Diğer her yol reddedilir. Firestore erişim sınırı bir koşulu engellerse sessizce atlama:
     yasaklı kullanıcı ve üyelik kontrolünü koru, atlananı §7'ye yaz.
```
