# Prompt 05.2 — Security Rules ve testleri

[Prompt 05](../README.md) · ← [Kararları dokümanlara işle](01-kararlari-dokumanlara-isle.md) · [Functions: ortak mantık](03-functions-ortak-mantik.md) →

```text
2) Security Rules ve testleri
   - challenges read: uid() in resource.data.memberIds seçeneğini ekle; mevcutları koru.
   - challenges update (sahip): ayarlar yalnızca draft iken; draft→cancelled. pending iken
     yalnızca status + updatedAt ile pending→cancelled. draft→pending istemciye kapanır.
     Admin geçişleri değişmez.
   - challengeParticipants ve challengeInvites: istemci yazması tamamen kapanır, okuma
     kuralları değişmez. Kullanılmayan yardımcıları sil.
   - inviteCodes: herkese kapalı (varsayılan ret); testini yaz.
   - rules-tests: yalnızca D1 yüzünden anlamı değişen testleri güncelle, hangilerini neden
     değiştirdiğini §7'ye yaz. Kapanan her yol için ret testi; memberIds sorguları için izin ve
     ret testi. Diğer testler değişmeden geçmeli.
```
