# Prompt 01.2 — Flavor'lar

[Prompt 01](../README.md) · ← [Flutter projesi](01-flutter-projesi.md) · [Bağımlılıklar](03-bagimliliklar.md) →

```text
2) Flavor'lar (dev, staging, prod)
   - Android: productFlavors; applicationIdSuffix ".dev" / ".staging", uygulama adı
     "Vow Dev" / "Vow Staging" / "Vow".
   - iOS: her flavor için scheme + Debug/Release/Profile build configuration, bundle id
     com.vowapp.vow(.dev|.staging).
   - Giriş noktaları: lib/main_dev.dart, lib/main_staging.dart, lib/main_prod.dart.
     Hepsi ortak lib/bootstrap.dart içindeki bootstrap(Flavor) fonksiyonunu çağırır.
   - lib/app/config/flavor.dart: enum Flavor { dev, staging, prod } ve AppConfig
     (flavor, appName, useEmulator).
```
