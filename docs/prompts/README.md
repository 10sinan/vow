# Prompt Yol Haritası

Bu dosya Vow'un PDD adımlarını sırasıyla listeler. Her prompt'un ayrıntılı metni **sırası gelince** yazılır, böylece önceki adımların sonuçlarını hesaba katar. Bu liste ise toplam işi ve sırayı baştan gösterir. Kurallar için [`AGENTS.md`](../../AGENTS.md).

**Her prompt bir klasördür:**

| Dosya | İçerik |
|---|---|
| `README.md` | Durum, §1 Hedef, bölümlerin listesi, §8 Revizyon geçmişi |
| `baglam.md` | §2 Başlangıçtaki durum, dikkat edilecekler, alınan kararlar |
| `prompt/` | §3 Prompt'un metni, adım adım: `00-gorev.md`, `01-…`, en sonda kurallar |
| `kabul-kriterleri.md` | §4 Beklenen çıktılar, §5 Kabul kriterleri, §6 Doğrulama adımları |
| `sonuc.md` | §7 Yapılanlar, sapmalar, doğrulama sonuçları |

2027-01-01'e kadar her prompt tek dosyaydı. Metinler bölünürken değiştirilmedi; bu yüzden içlerinde `docs/prompts/05-challenges.md §2` gibi eski yollar geçer. Bunlar bugün aynı adlı klasördeki ilgili bölümdür.

**Durum işaretleri:**
- ✅ Tamamlandı
- 🔵 Çalıştırıldı; manuel test veya CI doğrulaması bekleniyor
- 🟡 Prompt yazıldı, çalıştırılmadı
- ⏳ Prompt henüz yazılmadı
- 📄 Önce modül dokümanı yazılmalı

**Kapsam dışı (MVP):** Apple ile giriş. Ücretli Apple Developer hesabı gerektirir; iOS'ta yayın gündeme gelirse eklenir (docs/06 §1).

| # | Prompt | Kapsam | Dayanak | Bağımlılık | Durum |
|---|---|---|---|---|---|
| 01 | [Proje kurulumu](01-project-setup/README.md) | Flutter + Firebase iskeleti, flavor'lar, core katmanı, CI | docs/03, docs/05 | — | ✅ |
| 02 | [Auth (e-posta/şifre)](02-auth-implementation/README.md) | Kayıt, giriş, e-posta doğrulama, şifre sıfırlama, profil kurulumu (S06), çıkış, hesap silme; `onUserCreate`/`completeProfile`/`onUserDelete`; auth koleksiyonlarının kuralları; go_router guard'ları | modules/auth, docs/06, docs/02 §1 | 01 | ✅ |
| 02b | Google ile giriş | `google_sign_in`, hesap bağlama. Gerçek Firebase projesi + SHA-1 gerektirir (`flutterfire configure`) | modules/auth US-07, docs/06 §1 | 02 | ⏳ (Firebase projesi bekleniyor) |
| 03 | [Security Rules](03-database-rules/README.md) | Kalan koleksiyonların Firestore + Storage kuralları ve testleri (auth koleksiyonları 02'de yazıldı) | docs/04, docs/06 §3–4 | 02 | ✅ |
| 04 | [Profil ve arkadaşlık](04-profile-friends/README.md) | Profil düzenleme, avatar (S06'da da), ayarlar, kullanıcı arama, arkadaşlık istekleri, engelleme, kullanıcı bildirme, alt gezinme çubuğu | modules/profile-friends, docs/02 §1–2 | 02, 03 | ✅ |
| 05 | [Düellolar](05-challenges/README.md) | Oluşturma sihirbazı (S09), listeler, detay, davet koduyla katılım (`joinChallengeByCode`), hakem atama | modules/challenges, docs/02 §3 | 04 | ✅ |
| 06 | [Check-in ve hakem incelemesi](06-checkins-review/README.md) | Kanıt yükleme (fotoğraf + not), inceleme kuyruğu, onay/ret/ek kanıt, itiraz, süresi dolanların sonuçlanması; hesabı silinen hakemin yerine yenisi | modules/checkins-review, docs/02 §4–5 | 05 | ✅ |
| 07 | [Puan, seri, ceza, liderlik](07-scoring-penalties-leaderboard/README.md) | Functions'ta puan/seri/ceza hesabı (idempotent), `dailyChallengeTick`'e kaçırılan günler ve düello bitişi, liderlik ve ceza ekranları, profilde genel seri | modules/leaderboard-penalties, docs/02 §6 | 06 | ✅ |
| 08 | [Rozetler, yorumlar, tepkiler](08-badges-comments/README.md) | Rozetlerin otomatik dağıtımı ve vitrini, check-in yorumları (silme, gizleme, bildirme), emoji tepkileri | modules/badges-comments, docs/02 §7–8 | 07 | ✅ |
| 09 | [Uygulama içi bildirimler](09-notifications/README.md) | Zil ve okunmamış sayısı, bildirim listesi, ilgili ekrana geçiş; bildirimleri üreten trigger'lar; 90 gün saklama | modules/notifications, docs/02 §9 | 04–08 | ✅ |
| 09b | Push ve hatırlatmalar | FCM token yönetimi, bildirim izni, push gönderimi, kanıt hatırlatması, hakeme gruplanmış push, tercih anahtarları. Gerçek Firebase projesi gerektirir | modules/notifications, docs/02 §9, FR-CI-08 | 09 | ⏳ (Firebase projesi bekleniyor) |
| 10 | [Admin paneli](10-admin/README.md) | `setUserRole`, kategori/rozet yönetimi, rapor kuyruğu, kullanıcı moderasyonu | modules/admin, docs/02 §10, docs/06 | 03, 04, 06–09 | ✅ |
| 10b | Düello moderasyonu | Dondurma, açma ve iptal; adminin düello ekranı, hakemsiz kalan cezaların kapatılması; dondurulan günlerin telafisi, dondurma bildirimleri | modules/admin §15, FR-AD-04 | 10 | ⏳ |
| 11 | [Bilet arayüzü](11-bilet-ui/README.md) | Uygulamanın yeni görünümü: her düello bir biniş kartı. Tema, ana sayfa, düello, liderlik, kanıt formu; mühür ve yırtılma hareketleri | docs/05, [maket](../design/bilet/index.html) | 05, 06, 07, 09 | ✅ |
| 12 | [İnternetten erişilen backend](12-online-backend/README.md) | Bilgisayardaki backend'e ngrok ile internetten bağlanma: geçit, uygulama içi aktarıcı, `npm run online` | docs/03 §6.1, docs/06 | 01–11 | 🔵 |

## Notlar

- **Numaralar sabittir.** Yeni bir adım araya girerse alt numara alır (ör. `05a-...`), mevcut numaralar kaydırılmaz.
- **Sıra değişebilir.** Bir prompt'un sonucu sırayı etkilerse (ör. 09 daha önce gerekirse) bu tablo ve ilgili prompt'un §2 bölümü güncellenir.
- **📄 işaretli adımlar:** Prompt yazılmadan önce ilgili `docs/modules/*.md` dokümanı, mevcut modül dokümanlarıyla aynı şablonla (§1–8) yazılır.
- Gerçek Firebase projelerinin açılması (`flutterfire configure`) ve mağaza yayını bu listenin dışındadır. İhtiyaç olduğunda ayrı bir prompt olarak eklenir.
