# Prompt 01.6 — Core katmanı

[Prompt 01](../README.md) · ← [Klasör yapısı](05-klasor-yapisi.md) · [Uygulama kabuğu](07-uygulama-kabugu.md) →

```text
6) Core katmanı
   - core/errors/failure.dart: freezed sealed class Failure { network, permission,
     notFound, validation, unknown } (+ mesaj alanı).
   - core/errors/firebase_failure_mapper.dart: FirebaseException / FirebaseAuthException
     kodlarını Failure'a çeviren fonksiyon (permission-denied, unavailable, not-found,
     varsayılan unknown).
   - core/result/result.dart: sealed class Result<T> { Success<T>, Err<T>(Failure) }.
   - core/firebase/firebase_providers.dart: FirebaseAuth, FirebaseFirestore,
     FirebaseStorage instance'ları için Riverpod provider'ları (test için override
     edilebilir).
   - core/widgets/: AppLoadingView (skeleton/shimmer yerine şimdilik basit
     placeholder kart listesi), AppErrorView (ikon + mesaj + "Tekrar dene" callback),
     AppEmptyView (ikon + başlık + açıklama + opsiyonel CTA), OfflineBanner.
     docs/05 §5'teki L1–L5, E1–E7, M1–M2 kurallarına uygun API tasarla;
     300 ms altı yüklemede loading göstermeyen DelayedLoading sarmalayıcısını ekle.
```
