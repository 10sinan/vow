# Prompt 06.5 — Functions: yeni hakem

[Prompt 06](../README.md) · ← [Functions: kanıt ve inceleme callable'ları](04-functions-kanit-ve-inceleme-callable-lari.md) · [Betikler](06-betikler.md) →

```text
5) Functions: yeni hakem (D4 onaylanmadıysa atla) — BR-17
   - replaceModerator; respondToInvite ve previewChallenge aktif düelloda YALNIZCA bekleyen
     hakem davetine açılır. Oyuncu daveti ve kod aktif düelloda kapalı kalır.
   - Yalnızca moderatorAccepted false iken. Var olan katılımcı kayıtları değişmez.
   - Bekleyen hakem daveti düellonun durumu ne olursa olsun reddedilebilir.
   - onUserDelete, active ve frozen düellodaki hakem için moderatorAccepted: false yazar.
   - membership.ts'teki pending davranışı değişmemeli; mevcut testleri aynen geçmeli.
```
