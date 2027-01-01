# Prompt 07 — Puan, Seri, Ceza ve Liderlik

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-27 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 05, 06 |
| Referans dokümanlar | `docs/modules/leaderboard-penalties.md` (birincil), `docs/modules/checkins-review.md`, `docs/modules/challenges.md`, `docs/02-functional-requirements.md` §6, `docs/04-database-design.md` §3.3, §3.5–3.10, §5–6, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–6 |

## 1. Hedef

Kanıt kararından düellonun kazananına kadar olan akışı Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Onayın puana ve seriye, kaçırılan günün ve kesin reddin ceza puanına dönüşmesi
- Sosyal cezanın fotoğrafla kanıtlanması; hakemin tamamlaması veya affetmesi
- Düellonun kendiliğinden bitmesi, sıra ve kazananlar
- Liderlik sekmesi, sonuç kartı, cezalar ekranı, takvimde kaçırılan gün
- Profilde genel seri, onay animasyonu
- Hesap silinince ceza fotoğraflarının ve genel serinin temizlenmesi

**Kapsam dışı:**
- Rozet, yorum, tepki (Prompt 08); bildirim ve hatırlatma (Prompt 09)
- Dondurulan günlerin telafisi, ikinci retten sonra admin'e başvuru, admin ekranı (Prompt 10)
- Ceza katlanması (FR-SC-04, P2)

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Functions: saf hesap](prompt/01-functions-saf-hesap.md)
   - [2. Functions: karar puanı yazar, ret kesinleşir](prompt/02-functions-karar-puani-yazar-ret-kesinlesir.md)
   - [3. Functions: gün kapanışı ve bitiş](prompt/03-functions-gun-kapanisi-ve-bitis.md)
   - [4. Functions ve kurallar: ceza işlemleri](prompt/04-functions-ve-kurallar-ceza-islemleri.md)
   - [5. Functions: hesap silme](prompt/05-functions-hesap-silme.md)
   - [6. Domain ve data](prompt/06-domain-ve-data.md)
   - [7. Ekranlar: liderlik, sonuç, kaçırılan gün](prompt/07-ekranlar-liderlik-sonuc-kacirilan-gun.md)
   - [8. Ekranlar: cezalar ve genel seri](prompt/08-ekranlar-cezalar-ve-genel-seri.md)
   - [9. Testler](prompt/09-testler.md)
   - [10. Dokümantasyon](prompt/10-dokumantasyon.md)
   - [11. Kurallar](prompt/11-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-27 | İlk sürüm: modül dokümanıyla birlikte yazıldı. D1–D11 önerildiği gibi onaylandı, kararlar docs/02–06'ya işlendi |
| 2026-12-27 | Dört bağımsız incelemenin bulguları işlendi; D12–D15 onaya sunuldu |
| 2026-12-27 | D12–D15 önerildiği gibi onaylandı ve dokümanlara işlendi; uygulama başladı |
| 2026-12-27 | Uygulandı, iki aşamada dört bağımsız incelemenin bulguları işlendi |
| 2026-12-27 | Telefondaki manuel akış yapıldı, avatar kusuru düzeltildi; tamamlandı |
