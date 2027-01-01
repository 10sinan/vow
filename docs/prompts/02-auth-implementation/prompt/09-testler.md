# Prompt 02.9 — Testler

[Prompt 02](../README.md) · ← [Security Rules](08-security-rules.md) · [Dokümantasyon](10-dokumantasyon.md) →

```text
9) Testler (auth.md §12)
   - test/features/auth/domain: Username, Password.
   - test/features/auth/data: repository'ler (mocktail + fake_cloud_firestore), hata eşlemesi.
   - test/app/router: authRedirect için tüm durum kombinasyonları (tablo testi).
   - test/features/auth/presentation: Login, Register, ForgotPassword, VerifyEmail,
     SetupProfile, Blocked ekranları için widget testleri (loading, error, başarı).
   - functions: username.ts birim testleri; completeProfile için
     firebase-functions-test ile testler (başarılı, alınmış ad, doğrulanmamış,
     ikinci çağrı).
   - Mevcut smoke testi güncelle: oturum yokken /splash → /onboarding.
```
