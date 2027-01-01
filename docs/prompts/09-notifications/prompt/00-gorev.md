# Prompt 09.0 — Görev ve okunacaklar

[Prompt 09](../README.md) · [İndeks, TTL ve ortak yazma](01-indeks-ttl-ve-ortak-yazma.md) →

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/notifications.md       (birincil: BR-01…21, §5, §6, §8, §9, §11)
  - docs/prompts/09-notifications.md §2 (mevcut durum, tuzaklar, D1–D14)
  - docs/modules/challenges.md          (BR-09, BR-11, BR-15–18, §6.3)
  - docs/modules/checkins-review.md     (BR-07, BR-11–18)
  - docs/modules/badges-comments.md     (BR-05–08, BR-16)
  - docs/05-ui-ux-guidelines.md         (§3–§7)
  - docs/prompts/08-badges-comments.md §7

GÖREV: docs/modules/notifications.md'yi uçtan uca uygula. Push, bildirim izni, FCM token'ı,
hatırlatma ve ayar anahtarlarıyla ilgili kod YAZMA. firebase_messaging'i çağırma, yeni paket
ekleme.

Sırayı koru: önce Functions (1–4), testleri geçtikten sonra uygulama (5–6). Her maddede önce
testi yaz, başarısız olduğunu gör, sonra uygula. Her madde ayrı commit'tir.
```
