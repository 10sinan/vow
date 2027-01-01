# Prompt 04 — Profil ve Arkadaşlık

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (doğrulanmayanlar için bkz. §7) |
| Tarih | 2026-12-22 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 02, 03 |
| Referans dokümanlar | `docs/modules/profile-friends.md` (birincil), `docs/modules/auth.md`, `docs/05-ui-ux-guidelines.md` §2–7, `docs/06-authentication-authorization.md` §3–4, `docs/04-database-design.md` §3.1, §3.14 |

## 1. Hedef

Profil ve arkadaşlık modülünü Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Profil sekmesi, profil düzenleme, avatar yükleme (kurulumda da)
- Ayarlar: bildirim tercihleri, tema, dil, engellenenler
- Kullanıcı arama, arkadaşlık istekleri, arkadaş listesi, engelleme, kullanıcı bildirme
- Alt gezinme çubuğu: Ana Sayfa, Arkadaşlar, Profil
- `onUserDelete`'in arkadaşlıkları ve avatarı da temizlemesi

**Kapsam dışı:**
- Düellolar sekmesi, (+) butonu, ortak düellolar (Prompt 05)
- Global streak ve rozet vitrini (Prompt 07, 08)
- Bildirim gönderimi (Prompt 09), rapor kuyruğu (Prompt 10)
- Kullanıcı adı değiştirme, Google ile giriş

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Kararları dokümanlara işle](prompt/01-kararlari-dokumanlara-isle.md)
   - [2. Security Rules ve testleri](prompt/02-security-rules-ve-testleri.md)
   - [3. Bağımlılıklar ve platform](prompt/03-bagimliliklar-ve-platform.md)
   - [4. Domain](prompt/04-domain.md)
   - [5. Data](prompt/05-data.md)
   - [6. Presentation](prompt/06-presentation.md)
   - [7. Oturum](prompt/07-oturum.md)
   - [8. Cloud Functions](prompt/08-cloud-functions.md)
   - [9. Testler](prompt/09-testler.md)
   - [10. Dokümantasyon](prompt/10-dokumantasyon.md)
   - [11. Kurallar](prompt/11-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-22 | İlk sürüm: modül dokümanı ve onay bekleyen kararlarla (D1–D8) birlikte yazıldı |
| 2026-12-22 | Uygulandı; doğrulama ve doküman işleri §7'deki listeyle açık |
| 2026-12-24 | İnceleme bulguları düzeltildi, manuel akış yapıldı, kararlar dokümanlara işlendi |
| 2026-12-24 | İkinci incelemenin bulguları düzeltildi, CI geçti, prompt kapatıldı |
