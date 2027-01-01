# Prompt 02 — Auth Uygulaması (E-posta/Şifre): Bağlam ve Kararlar

[← Prompt 02](README.md)

## 2. Bağlam

- **Tek doğruluk kaynağı:** İş kuralları (BR-01…10), akış, katman tasarımı ve test planı `docs/modules/auth.md` dosyasındadır. Prompt ile doküman çelişirse doküman geçerlidir.
- **Prompt 01'in kurduğu temel ve gerçekleri:**
  - Material `package:material_ui/material_ui.dart` üzerinden import edilir.
  - Riverpod kod üretimiyle (`@riverpod`) kullanılır; `riverpod_lint` analyzer plugin olarak açıktır.
  - Hata altyapısı: `core/errors/failure.dart` (freezed `Failure`), `core/errors/firebase_failure_mapper.dart`, `core/result/result.dart`.
  - Firebase instance'ları `core/firebase/firebase_providers.dart` üzerinden alınır.
  - Ortak widget'lar: `AppLoadingView`, `AppErrorView`, `AppEmptyView`, `OfflineBanner`, `DelayedLoading`. Tema sabitleri: `AppSpacing`, `AppRadius`, `StatusColors`.
  - `app/router/app_router.dart` içinde `/splash` ve `/home` placeholder'ları ile boş bir `_redirect` ve `TODO(prompt-02)` var.
  - `dev` flavor'ı `demo-vow` emulator'larına bağlanır (Auth 9099, Firestore 8080, Storage 9199). Functions emulator portu 5001; `bootstrap.dart`'a eklenmesi gerekiyor.
  - iOS en düşük sürümü 15, Android minSdk 24.
  - Emulator'lar Java 25 ister; Gradle JDK 21 ile çalışır.
- **Mevcut kurallar:** `firestore.rules` şu an her şeyi reddediyor. Bu prompt yalnızca auth koleksiyonlarının kurallarını açar; geri kalan her şey reddedilmeye devam eder.
- **Auth trigger'ları:** firebase-functions v2'de `onCreate`/`onDelete` auth trigger'ı yok; Identity Platform gerektirmeyen tek yol v1 API'si (`firebase-functions/v1`). Callable'lar v2 `onCall` ile yazılır.
- **Kurallar:** `AGENTS.md` (kod kuralları, doğrulama komutları, git akışı).
