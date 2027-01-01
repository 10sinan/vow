# Prompt 01 — Proje Kurulumu

| Alan | Değer |
|---|---|
| Durum | ✅ Çalıştırıldı (2026-12-21) |
| Tarih | 2026-12-21 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | — |
| Referans dokümanlar | `README.md`, `docs/03-technical-architecture.md`, `docs/05-ui-ux-guidelines.md` |

## 1. Hedef

Boş repoda, `docs/03-technical-architecture.md` dosyasındaki mimariye uygun, **derlenen ve çalışan** bir Flutter + Firebase proje iskeleti kurmak:

- Flutter projesi (yalnızca iOS + Android), `dev` / `staging` / `prod` flavor'ları
- Feature-first katmanlı klasör yapısı (içi boş modüller)
- Paket bağımlılıkları, sıkı lint, kod üretimi (`build_runner`) yapılandırması
- Tema, lokalizasyon (TR + EN), `go_router` iskeleti, ortak Loading/Error/Empty widget'ları
- Firebase başlatma (flavor bazlı), Emulator Suite yapılandırması, `functions/` TypeScript iskeleti
- Varsayılan-reddet Firestore/Storage kuralları (gerçek kurallar Prompt 03'te)
- GitHub Actions CI

**Kapsam dışı:** Auth ekranları ve akışı (Prompt 02), gerçek Security Rules (Prompt 03), herhangi bir iş özelliği ekranı.

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Flutter projesi](prompt/01-flutter-projesi.md)
   - [2. Flavor'lar](prompt/02-flavor-lar.md)
   - [3. Bağımlılıklar](prompt/03-bagimliliklar.md)
   - [4. Analiz ve kod üretimi](prompt/04-analiz-ve-kod-uretimi.md)
   - [5. Klasör yapısı](prompt/05-klasor-yapisi.md)
   - [6. Core katmanı](prompt/06-core-katmani.md)
   - [7. Uygulama kabuğu](prompt/07-uygulama-kabugu.md)
   - [8. Firebase](prompt/08-firebase.md)
   - [9. Cloud Functions iskeleti](prompt/09-cloud-functions-iskeleti.md)
   - [10. CI](prompt/10-ci.md)
   - [11. Testler](prompt/11-testler.md)
   - [12. Dokümantasyon](prompt/12-dokumantasyon.md)
   - [13. Kurallar](prompt/13-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-21 | İlk sürüm: proje kurulum prompt'u yazıldı |
| 2026-12-21 | Prompt çalıştırıldı; sonuçlar ve sapmalar §7'ye işlendi |
| 2026-12-21 | §6: `build_runner`'ın artık desteklemediği `--delete-conflicting-outputs` bayrağı kaldırıldı |
