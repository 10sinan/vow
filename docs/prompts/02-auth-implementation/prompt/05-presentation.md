# Prompt 02.5 — Presentation

[Prompt 02](../README.md) · ← [Data](04-data.md) · [Router](06-router.md) →

```text
5) Presentation — lib/features/auth/presentation
   - providers: authStateProvider, currentAppUserProvider, ekran controller'ları
     (AsyncNotifier). Çift gönderimi engelle (L2).
   - Ekranlar:
     - SplashScreen (S01)
     - OnboardingScreen (S02, 3 sayfa; görüldüğü bilgisi shared_preferences'ta)
     - LoginScreen (S03)
     - RegisterScreen (S04: e-posta, şifre, şifre tekrar, KVKK onay kutusu)
     - ForgotPasswordScreen (S05: BR-03 hesap varlığını sızdırma)
     - VerifyEmailScreen (tekrar gönder 60 sn bekleme, "Doğruladım", çıkış)
     - SetupProfileScreen (S06: kullanıcı adı, görünen ad, saat dilimi; varsayılan saat
       dilimi cihazdan alınır: `flutter_timezone` paketi)
     - BlockedScreen
     - Settings'e "Hesap" bölümü: çıkış + hesabı sil (re-auth diyaloğu + onay diyaloğu, docs/05 §6)
   - /home placeholder'ı korunur; yalnızca üst çubuğa Ayarlar'a giden ikon eklenir.
   - Formlar: alan altı hatalar, gönderimde ilk hatalı alana odak (E3).
   - Tüm metinler app_tr.arb + app_en.arb (yeni anahtarlar). Sabit metin YOK.
   - Her ekran docs/05 §5 kurallarına ve auth.md §9 tablosuna uyar.
```
