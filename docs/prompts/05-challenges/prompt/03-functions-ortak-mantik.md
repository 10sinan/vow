# Prompt 05.3 — Functions: ortak mantık

[Prompt 05](../README.md) · ← [Security Rules ve testleri](02-security-rules-ve-testleri.md) · [Functions: callable, trigger, zamanlayıcı](04-functions-callable-trigger-zamanlayici.md) →

```text
3) Functions: ortak mantık (functions/src/domain, saf ve birim testli)
   - calendar.ts: dayKeyOf(ms, tz), startOfDay(dayKey, tz), dayCount. Yalnızca Intl; paket ekleme.
     dayKey biçimi yyyyMMdd'dir (docs/04 §1).
   - challengeSettings.ts: BR-01–04. validSettings'ten gevşek olamaz; BR daha darsa BR geçerlidir
     (ör. haftada 1–6 gün, tam hafta). Bunun için kuralı değiştirme.
     Uzunluklar UTF-16 birimiyle sayılır (Prompt 04 §7).
   - membership.ts: participantCount, memberIds ve modül §6.3'teki hakem değişikliği tablosu.
   - inviteCode.ts: crypto.randomInt ile üretim, normalleştirme.
```
