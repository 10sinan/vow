# Prompt 02 — Auth Uygulaması (E-posta/Şifre)

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-21 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 01 |
| Referans dokümanlar | `docs/modules/auth.md` (birincil), `docs/06-authentication-authorization.md`, `docs/05-ui-ux-guidelines.md` §3–5, `docs/04-database-design.md` §3.1 |

## 1. Hedef

Firebase Emulator ile uçtan uca çalışan e-posta/şifre kimlik doğrulama modülünü kurmak:

- Kayıt (KVKK onayıyla), giriş, e-posta doğrulama, şifre sıfırlama
- İlk profil kurulumu: kullanıcı adı, görünen ad, saat dilimi
- Oturum durumuna göre go_router yönlendirmeleri: oturum yok, doğrulanmamış, engelli, profil eksik
- Çıkış ve hesap silme (re-auth ile)
- Cloud Functions: `onUserCreate`, `completeProfile`, `onUserDelete`
- `users`, `users/{uid}/private/data` ve `usernames` için Security Rules ve testleri

**Kapsam dışı:**
- Google ile giriş (Prompt 02b)
- Apple ile giriş (MVP dışı)
- Avatar yükleme ve profil düzenleme (Prompt 04)
- Diğer koleksiyonların kuralları (Prompt 03)
- FCM token işlemleri (Prompt 09)

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Bağımlılıklar](prompt/01-bagimliliklar.md)
   - [2. Bootstrap](prompt/02-bootstrap.md)
   - [3. Domain](prompt/03-domain.md)
   - [4. Data](prompt/04-data.md)
   - [5. Presentation](prompt/05-presentation.md)
   - [6. Router](prompt/06-router.md)
   - [7. Cloud Functions](prompt/07-cloud-functions.md)
   - [8. Security Rules](prompt/08-security-rules.md)
   - [9. Testler](prompt/09-testler.md)
   - [10. Dokümantasyon](prompt/10-dokumantasyon.md)
   - [11. Kurallar](prompt/11-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-21 | İlk sürüm: kapsam kararlarıyla birlikte yazıldı |
| 2026-12-22 | Çalıştırıldı; §7 sonuçları işlendi; manuel test ve CI sonrası tamamlandı |
