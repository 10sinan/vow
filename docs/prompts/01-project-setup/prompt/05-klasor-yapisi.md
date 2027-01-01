# Prompt 01.5 — Klasör yapısı

[Prompt 01](../README.md) · ← [Analiz ve kod üretimi](04-analiz-ve-kod-uretimi.md) · [Core katmanı](06-core-katmani.md) →

```text
5) Klasör yapısı (docs/03 §3.2 ile birebir)
   lib/
     main_dev.dart, main_staging.dart, main_prod.dart, bootstrap.dart
     app/   app.dart, config/, router/, theme/, l10n/
     core/  errors/, result/, utils/, widgets/, firebase/
     features/ auth, profile, friends, challenges, checkins, reviews, leaderboard,
               penalties, badges, comments, notifications, admin
       -> her feature altında data/, domain/, presentation/ klasörleri; boş klasörlerde
          yalnızca .gitkeep olsun (README veya örnek kod ekleme).
```
