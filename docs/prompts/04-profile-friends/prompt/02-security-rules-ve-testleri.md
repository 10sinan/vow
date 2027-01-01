# Prompt 04.2 — Security Rules ve testleri

[Prompt 04](../README.md) · ← [Kararları dokümanlara işle](01-kararlari-dokumanlara-isle.md) · [Bağımlılıklar ve platform](03-bagimliliklar-ve-platform.md) →

```text
2) Security Rules ve testleri
   - friendships create: mevcut pending yolu aynı kalır. D1 için status == 'blocked',
     blockedBy == uid ve requesterId == uid olan ikinci bir yol ekle; ID, userIds, zaman
     damgası ve kullanıcının varlığı aynı şekilde denetlenir.
   - users update: photoUrl DEĞİŞİYORSA null veya kendi avatars/{uid}/avatar.jpg dosyasının
     indirme adresi olmalı (D2). Değişmiyorsa eski değeri doğrulama; ileride Google'dan gelen
     bir fotoğraf diğer alanların düzenlenmesini engellememeli.
   - rules-tests/: her iki değişiklik için izin ve ret testleri; başkasının avatarı, başka
     sunucu, yol hilesi (%2F, .., @) dahil. Mevcut testler değişmeden geçmeli.
```
