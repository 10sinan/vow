# Prompt 03 — Firestore & Storage Security Rules

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-22 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 01, 02 |
| Referans dokümanlar | `docs/06-authentication-authorization.md` §2–4, §6 (birincil), `docs/04-database-design.md` §3, §5, `docs/02-functional-requirements.md` §2–7, `docs/03-technical-architecture.md` §4.3 |

## 1. Hedef

Prompt 02'de açılmayan bütün koleksiyonların Firestore kurallarını ve Storage kurallarını yazmak, her kuralı emulator'da test etmek:

- **Firestore:** `roles`, `challengeCategories`, `badges`, `challenges`, `challengeParticipants`, `challengeInvites`, `dailyCheckIns`, `proofMedia`, `checkInReviews`, `penalties`, `streaks`, `userBadges`, `comments`, `friendships`, `notifications`, `reports`
- **Storage:** `avatars/`, `proofs/`, `penalties/`, `badges/`
- **Testler:** her koleksiyonun her işlemi için izin ve ret senaryoları, liste sorguları dahil
- **Dokümanlar:** §2.3'te onaylanan kararların docs/04 ve docs/06'ya işlenmesi

**Kapsam dışı:**
- Cloud Functions (trigger ve callable'lar ilgili modülün prompt'unda yazılır)
- Flutter kodu ve ekranlar
- `firestore.indexes.json` (indeksler, sorguyu kullanan prompt'ta eklenir)
- `users`, `users/{uid}/private/data` ve `usernames` kurallarının davranışını değiştirmek (Prompt 02'de tamamlandı)
- Kuralları gerçek bir Firebase projesine deploy etmek

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Kararları dokümanlara işle](prompt/01-kararlari-dokumanlara-isle.md)
   - [2. Yardımcı fonksiyonlar](prompt/02-yardimci-fonksiyonlar.md)
   - [3. Referans verisi](prompt/03-referans-verisi.md)
   - [4. challenges](prompt/04-challenges.md)
   - [5. challengeParticipants](prompt/05-challengeparticipants.md)
   - [6. challengeInvites](prompt/06-challengeinvites.md)
   - [7. dailyCheckIns](prompt/07-dailycheckins.md)
   - [8. proofMedia](prompt/08-proofmedia.md)
   - [9. checkInReviews](prompt/09-checkinreviews.md)
   - [10. penalties, streaks, userBadges](prompt/10-penalties-streaks-userbadges.md)
   - [11. comments](prompt/11-comments.md)
   - [12. friendships](prompt/12-friendships.md)
   - [13. notifications, reports](prompt/13-notifications-reports.md)
   - [14. storage.rules](prompt/14-storage-rules.md)
   - [15. Testler](prompt/15-testler.md)
   - [16. Dokümantasyon](prompt/16-dokumantasyon.md)
   - [17. Kurallar](prompt/17-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-22 | İlk sürüm: kapsam ve onay bekleyen kararlarla (K1–K17) birlikte yazıldı |
| 2026-12-22 | K1–K17 onaylandı, prompt çalıştırıldı; §7 sonuçları işlendi |
| 2026-12-22 | İnceleme sonrası kararlar (S1–S5) onaylandı ve uygulandı |
