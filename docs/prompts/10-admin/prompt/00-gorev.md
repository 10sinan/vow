# Prompt 10.0 — Görev ve okunacaklar

[Prompt 10](../README.md) · [Kurallar ve indeksler](01-kurallar-ve-indeksler.md) →

```text
Sen kıdemli bir Flutter + Firebase geliştiricisisin. Bu repo "Vow" uygulamasıdır ve PDD ile
geliştirilir. Önce şu dosyaları oku:
  - AGENTS.md
  - docs/modules/admin.md               (birincil: BR-01…25, §5–§11)
  - docs/prompts/10-admin.md §2         (mevcut durum, tuzaklar, D1–D16, değişecek testler)
  - docs/06-authentication-authorization.md
  - docs/modules/challenges.md          (BR-16–20, §6.3)
  - docs/modules/checkins-review.md     (BR-10–18)
  - docs/modules/leaderboard-penalties.md (BR-01, BR-02, BR-07, BR-11, BR-17)
  - docs/modules/notifications.md       (BR-01, BR-02, §5, §6)
  - docs/05-ui-ux-guidelines.md         (§3–§7)

GÖREV: docs/modules/admin.md'yi §15 hariç uçtan uca uygula. Düello dondurma, iptal ve adminin
düello ekranını YAZMA; adminStatusChange kuralına dokunma. Yeni paket ekleme.

Sırayı koru: önce kurallar ve Functions (1–5), testleri geçtikten sonra uygulama (6–8). Her
maddede önce testi yaz, başarısız olduğunu gör, sonra uygula. Her madde ayrı commit'tir.

0) Dokümanlar
   - §2.4'teki değişiklikleri işle.
```
