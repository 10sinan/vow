# Prompt 02.6 — Router

[Prompt 02](../README.md) · ← [Presentation](05-presentation.md) · [Cloud Functions](07-cloud-functions.md) →

```text
6) Router — lib/app/router
   - Rotalar: /splash, /onboarding, /login, /register, /forgot-password, /verify-email,
     /setup-profile, /blocked, /home, /settings.
   - redirect'i saf, test edilebilir bir fonksiyon olarak yaz:
     `String? authRedirect({required AuthSnapshot state, required Uri location})`
     Öncelik sırası auth.md §6'daki gibi. Oturum yoksa korumalı rotadan
     `/login?from=<rota>`'ya; giriş sonrası `from`'a geri dön.
   - Auth ve kullanıcı dokümanı akışlarını `refreshListenable` ile router'a bağla.
   - users/{uid} henüz yoksa (onUserCreate gecikmesi) splash'te bekle;
     10 sn'de gelmezse AppErrorView + Tekrar dene.
```
