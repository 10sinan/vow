# Modül: Check-in ve Hakem İncelemesi

| Alan | Değer |
|---|---|
| Durum | 📝 Taslak |
| Sahip | _TBD_ |
| Son güncelleme | _YYYY-MM-DD_ |
| İlgili gereksinimler | FR-CI-01 … FR-CI-09, FR-RV-01 … FR-RV-08, FR-CM-01 … FR-CM-03 |
| İlgili koleksiyonlar | `dailyCheckIns`, `proofMedia`, `checkInReviews`, `comments` |
| İlgili ekranlar | S07, S12–S15 |

---

## 1. Amaç

Günlük fotoğraf/not kanıtı yükleme, medya sıkıştırma ve depolama, hakem inceleme kuyruğu, onay/ret/ek kanıt isteme kararları, otomatik onay ve itiraz akışını tanımlar.

## 2. Kapsam

### 2.1 Dahil
- _..._

### 2.2 Hariç
- _..._

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | _Player_ | _... olarak, ... istiyorum, böylece ..._ | _..._ |

## 4. İş Kuralları

- _BR-01: ..._

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md). Bu bölümde yalnızca modüle özgü ek kararlar yazılır.

| Koleksiyon | Okuma | Yazma | Not |
|---|---|---|---|
| _..._ | _..._ | _..._ | _..._ |

## 6. Akış / Durum Diyagramı

```
_akış buraya_
```

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md)

| İşlem | Player | Moderator | Admin | Kural notu |
|---|:-:|:-:|:-:|---|
| _..._ | | | | |

## 8. Katman Tasarımı

### 8.1 Domain
- Entities: _..._
- Repository arayüzleri: _..._
- Use case'ler: _..._

### 8.2 Data
- Data source'lar: _..._
- DTO / Model: _..._

### 8.3 Presentation
- Controller / Provider'lar: _..._
- Ekranlar ve widget'lar: _..._

### 8.4 Cloud Functions
- _..._

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| _..._ | _..._ | _..._ | _..._ |

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| _..._ | _..._ | _..._ |

## 11. Hata Senaryoları ve Uç Durumlar

- _..._

## 12. Test Planı

- [ ] Birim testleri: _..._
- [ ] Widget testleri: _..._
- [ ] Security Rules testleri: _..._
- [ ] Entegrasyon testleri: _..._

## 13. Açık Sorular

- [ ] _..._

## 14. İlgili Prompt'lar

- _docs/prompts/..._
