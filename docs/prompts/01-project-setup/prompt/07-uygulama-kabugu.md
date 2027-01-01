# Prompt 01.7 — Uygulama kabuğu

[Prompt 01](../README.md) · ← [Core katmanı](06-core-katmani.md) · [Firebase](08-firebase.md) →

```text
7) Uygulama kabuğu
   - app/theme/: Material 3, ColorScheme.fromSeed, açık + koyu tema, docs/05 §2'deki
     spacing (AppSpacing), köşe yarıçapı (AppRadius) ve durum renkleri
     (StatusColors: approved, pending, rejected, missed, penalty) ThemeExtension olarak.
   - app/l10n/: app_tr.arb (şablon), app_en.arb; l10n.yaml ile gen-l10n
     (synthetic-package: false, output-dir: lib/app/l10n/gen). Başlangıç anahtarları:
     appTitle, retry, genericError, offlineBanner, emptyDefaultTitle.
   - app/router/app_router.dart: go_router provider'ı; rotalar şimdilik yalnızca
     /splash ve /home (ikisi de basit placeholder Scaffold). docs/05 §4.2'deki
     redirect kuralları için boş bir redirect fonksiyonu ve TODO(prompt-02) yorumu.
   - app/app.dart: ProviderScope altında MaterialApp.router, tema, lokalizasyon.
```
