# Prompt 02.3 — Domain

[Prompt 02](../README.md) · ← [Bootstrap](02-bootstrap.md) · [Data](04-data.md) →

```text
3) Domain — lib/features/auth/domain (saf Dart; Flutter/Firebase import YOK)
   - entities/: AuthUser, AppUser, UserStatus (active|suspended|banned).
   - value_objects/: Username (BR-03 regex ^[a-z][a-z0-9_]{2,19}$), Password (BR-01).
     Her biri geçersiz girdide ValidationFailure döndürür.
   - repositories/: AuthRepository, UserRepository (metotlar auth.md §8.1'deki gibi;
     işlemler Result<T>, akışlar Stream<T>).
   - Ek Failure gerekirse core'daki Failure'ı değiştirme; auth'a özel durumlar için
     domain'de `AuthFailure` (freezed sealed) tanımla: invalidCredentials, emailInUse,
     weakPassword, tooManyRequests, requiresRecentLogin, usernameTaken, network, unknown.
```
