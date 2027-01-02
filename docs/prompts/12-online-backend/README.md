# Prompt 12 — İnternetten Erişilen Backend (ngrok)

| Alan | Değer |
|---|---|
| Durum | 🔵 Çalıştırıldı, telefonda denendi; CI doğrulaması bekleniyor |
| Tarih | 2027-01-02 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 01–11 |
| Referans dokümanlar | `docs/03-technical-architecture.md`, `docs/06-authentication-authorization.md` |

## 1. Hedef

Uygulama, USB kablosu ve aynı ağ olmadan, internet üzerinden bilgisayarda çalışan backend'e bağlanabilsin.

**Kapsam dışı:** Ekranlar, veri modeli, Security Rules ve Functions iş kuralları. Gerçek Firebase projesine geçiş.

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2)
2. Prompt (§3): [0. Görev](prompt/00-gorev.md) · [1. Uygulama](prompt/01-uygulama.md) · [2. Bilgisayar](prompt/02-bilgisayar.md) · [3. Kurallar](prompt/03-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7)

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2027-01-02 | İlk sürüm; ngrok yolu seçildi |
| 2027-01-02 | Telefon denemesi: Android'in kullandığı eski Auth adresleri geçitte açıldı |
