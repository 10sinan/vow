# AGENTS.md — Vow

Bu dosya, bu repoda çalışan yapay zekâ ajanları (Claude Code, Codex, Cursor vb.) için kalıcı kuralları içerir. İnsanlar için giriş noktası [`README.md`](README.md).

## Proje

Vow, arkadaşların süreli alışkanlık düelloları kurup her gün fotoğraflı kanıt yüklediği, bir hakemin bu kanıtları onayladığı sosyal bir mobil uygulamadır. Teknoloji: Flutter (iOS + Android) ve Firebase. Ayrıntılar için [`docs/01-project-overview.md`](docs/01-project-overview.md).

## PDD (Prompt Driven Development) kuralları

1. **`docs/` tek doğruluk kaynağıdır.** Kod ile doküman çelişirse doküman geçerlidir.
2. **Kod yalnızca bir prompt'a dayanarak yazılır.** Her uygulama adımı `docs/prompts/NN-*/` klasöründe tanımlıdır. Prompt'un kapsamı dışına çıkılmaz.
3. **Dokümanla çelişen bir karar gerekirse uygulamadan önce kullanıcıya sorulur.**
4. **Prompt bittiğinde:**
   - Klasördeki `README.md` dosyasının "Durum" alanı güncellenir.
   - `sonuc.md` dosyasına (§7 "Sonuç ve Notlar") kararlar, prompt'tan sapmalar (gerekçeleriyle) ve doğrulama sonuçları yazılır.
   - Kalıcı kararlar ilgili dokümana (`docs/0x-*.md`, `docs/modules/*.md`) geri işlenir.
   - [`docs/prompts/README.md`](docs/prompts/README.md) yol haritasındaki durum güncellenir.
5. **Doğrulanamayan bir şey "tamamlandı" diye raporlanmaz.** Durumu açıkça yazılır: "doğrulanmadı" ya da "CI'da doğrulanacak".

### Prompt yazma

- Prompt'lar sırası gelince, tek tek yazılır. Böylece önceki prompt'ların sonuçlarını hesaba katarlar. Genel sıra yol haritasında durur.
- Her prompt bir klasördür: `README.md` (Durum, §1 Hedef, bölüm listesi, §8 Revizyon Geçmişi) · `baglam.md` (§2) · `prompt/` (§3; her adım ayrı dosya, `00-gorev.md` ile başlar, kurallarla biter) · `kabul-kriterleri.md` (§4 Beklenen Çıktılar, §5 Kabul Kriterleri, §6 Doğrulama Adımları) · `sonuc.md` (§7). Örnek olarak [`05-challenges/`](docs/prompts/05-challenges/README.md) kullanılabilir.
- Bir prompt'un dayandığı modül dokümanı yoksa önce o doküman yazılır.

## Kod kuralları

- **Mimari:** Feature-first katmanlı yapı (`lib/features/<modül>/{data,domain,presentation}`). Ayrıntı için [`docs/03`](docs/03-technical-architecture.md) §3.
- **`domain` katmanı saf Dart'tır.** Flutter ve Firebase import'u içermez. Firebase yalnızca `data` katmanında kullanılır.
- **State ve DI:** Riverpod, kod üretimiyle (`@riverpod`). Firebase instance'larına `core/firebase/firebase_providers.dart` üzerinden erişilir.
- **Modeller:** `freezed` + `json_serializable`. Firestore alanları camelCase yazılır (docs/04).
- **Hatalar:** Firebase istisnaları `core/errors` içinde `Failure`'a çevrilir. Kullanıcıya ham hata metni gösterilmez.
- **UI:**
  - Material, `package:material_ui/material_ui.dart` üzerinden import edilir (Flutter 3.50'den beri ayrı paket).
  - Her ekran Loading / Error / Empty / Data durumlarının dördünü de ele alır. Bunun için `core/widgets` altındaki ortak widget'lar kullanılır (docs/05 §5).
  - Aralık, köşe yarıçapı ve durum renkleri için `AppSpacing`, `AppRadius` ve `StatusColors` kullanılır.
- **Metinler:** Kullanıcıya görünen her metin `lib/app/l10n/app_tr.arb` (şablon) ve `app_en.arb` dosyalarından gelir. Kodda sabit metin yazılmaz.
- **Dil:** Kod, tanımlayıcılar ve kod yorumları İngilizce. Dokümanlar ve commit mesajları Türkçe.
- **Testler:** Her yeni domain mantığı için birim testi, her ekran için en az bir widget testi yazılır. Firestore için `fake_cloud_firestore`, mock için `mocktail` kullanılır.

## Doğrulama komutları

```bash
dart run build_runner build
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
(cd functions && npm run lint && npm run build && npm test)
(cd functions && npm run test:emulator && npm run test:e2e)   # Java 25+
(cd rules-tests && npm ci && npm run test:emulator)          # Java 25+
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo temiz
```

Kodlama işi bitti denmeden önce bunların hepsi geçmelidir.

## Ortam notları

- **Java:** Gradle/Android derlemesi JDK 21 ile yapılır (`flutter config --jdk-dir`). Güncel `firebase-tools` emulator'ları ise Java 25+ ister.
- **Firebase emulator'ları:** `npx firebase-tools emulators:start --project demo-vow`. `dev` flavor'ı varsayılan olarak bu emulator'lara bağlanır.
- **Firebase seçenek dosyaları:** `lib/firebase_options_{dev,staging,prod}.dart` **asla commit'lenmez** (`.gitignore`). Yoksa `lib/firebase_options.example.dart`'tan kopyalanır.
- **Uygulamayı çalıştırma:** `flutter run --flavor dev -t lib/main_dev.dart`. iOS, Linux'ta derlenemez; CI'daki macOS job'unda doğrulanır.

## Git akışı

- Her prompt ayrı bir branch'te çalıştırılır ve sonunda **draft PR** açılır.
- `main`'e doğrudan push yapılmaz, force-push yapılmaz, merge kararını kullanıcı verir.
- **GitHub'a yazılan her şey Türkçedir:** commit mesajları, PR başlıkları ve açıklamaları, issue'lar, yorumlar, inceleme notları, etiketler ve sürüm notları.
  - Commit mesajları ve PR başlıkları conventional formattadır. Örnek: `feat(auth): e-posta ile giriş`.
  - Branch adlarının açıklama kısmı da Türkçedir, Türkçe karakter kullanılmaz. Örnek: `feat/bilet-arayuzu`.
  - Olduğu gibi kalanlar: `feat`, `fix`, `docs` gibi ön ekler, kod ve dosya adları, araçların eklediği imza satırları (`Co-Authored-By` vb.).
