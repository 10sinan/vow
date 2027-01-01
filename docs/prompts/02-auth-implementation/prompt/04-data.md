# Prompt 02.4 — Data

[Prompt 02](../README.md) · ← [Domain](03-domain.md) · [Presentation](05-presentation.md) →

```text
4) Data — lib/features/auth/data
   - datasources/: FirebaseAuthDataSource, UserFirestoreDataSource,
     ProfileFunctionsDataSource (`completeProfile` callable).
   - models/: AppUserDto (freezed + json_serializable, Timestamp dönüştürücü),
     toDomain() eşlemesi.
   - repositories/: AuthRepositoryImpl, UserRepositoryImpl. FirebaseAuthException
     kodlarını AuthFailure'a çevir (BR-10: wrong-password, user-not-found ve
     invalid-credential aynı invalidCredentials'a gider).
```
