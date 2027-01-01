# Prompt 02.8 — Security Rules

[Prompt 02](../README.md) · ← [Cloud Functions](07-cloud-functions.md) · [Testler](09-testler.md) →

```text
8) Security Rules
   - firestore.rules: docs/06 §3.2'deki yardımcı fonksiyonlardan gerekenleri ekle.
     users, users/{uid}/private/data, usernames kurallarını docs/06 §3.3 + auth.md §5'e
     göre yaz. Diğer her şey reddedilmeye devam eder.
   - rules-tests/: her kural için sahibi / başka kullanıcı / misafir / izin verilmeyen
     alan senaryoları. CI'a `rules` job'u ekle: firebase emulators:exec + jest.
     Bu job Java 25 kullansın.
```
