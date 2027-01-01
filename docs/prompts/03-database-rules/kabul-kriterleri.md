# Prompt 03 — Firestore & Storage Security Rules: Çıktılar, Kabul ve Doğrulama

[← Prompt 03](README.md)

## 4. Beklenen Çıktılar

- [ ] `firestore.rules`: 16 yeni koleksiyonun kuralları; auth kuralları aynı
- [ ] `storage.rules`: `avatars`, `proofs`, `penalties`, `badges`
- [ ] `rules-tests/test/helpers/` ve konu bazında test dosyaları
- [ ] `rules-tests/package.json`: Firestore + Storage emulator'larıyla `test:emulator`
- [ ] `docs/04` ve `docs/06`: onaylanan kararlar işlenmiş
- [ ] Güncellenmiş `docs/prompts/README.md` ve bu dosyanın §7'si

## 5. Kabul Kriterleri

- [ ] `rules-tests/`: tip kontrolü temiz, bütün testler geçiyor
- [ ] Her koleksiyonun her işlemi için izin ve ret testi var
- [ ] docs/06 §6'daki bütün senaryolar test edilmiş
- [ ] K3–K16'nın her birinin kendi testi var
- [ ] Madde 15'teki liste sorguları üye için geçiyor, üye olmayan için reddediliyor
- [ ] Prompt 02'nin auth testleri, "everything else" bloğu dışında, değişmeden geçiyor
- [ ] Sunucu alanlarını (`score`, `currentStreak`, `pointsAwarded`, sayaçlar) admin dahil hiçbir istemci yazamıyor
- [ ] Tanımsız Firestore ve Storage yolları herkese kapalı
- [ ] Değişiklikler `functions/` ve `lib/` dizinlerine dokunmuyor
- [ ] CI'daki tüm job'lar geçiyor

## 6. Doğrulama Adımları

```bash
# Security Rules (Java 25+)
(cd rules-tests && npm ci && npx tsc --noEmit -p . && npm run test:emulator)

# Mevcut akışlar bozulmadı (Java 25+)
(cd functions && npm ci && npm run build && npm run test:emulator && npm run test:e2e)

# Kapsam kontrolü: çıktı boş olmalı
git diff --name-only origin/main...HEAD -- lib functions firestore.indexes.json

# Gizli dosya kontrolü
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
```
