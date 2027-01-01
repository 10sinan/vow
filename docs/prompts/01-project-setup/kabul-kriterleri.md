# Prompt 01 — Proje Kurulumu: Çıktılar, Kabul ve Doğrulama

[← Prompt 01](README.md)

## 4. Beklenen Çıktılar

- [ ] `pubspec.yaml`, `analysis_options.yaml`, `build.yaml`, `l10n.yaml`
- [ ] `lib/main_{dev,staging,prod}.dart`, `lib/bootstrap.dart`
- [ ] `lib/app/` — `app.dart`, `config/flavor.dart`, `router/app_router.dart`, `theme/`, `l10n/*.arb`
- [ ] `lib/core/` — `errors/`, `result/`, `firebase/firebase_providers.dart`, `widgets/` (Loading/Error/Empty/Offline)
- [ ] `lib/features/<12 modül>/{data,domain,presentation}/.gitkeep`
- [ ] `lib/firebase_options.example.dart`
- [ ] Android ve iOS flavor yapılandırması
- [ ] `firebase.json`, `.firebaserc`, `firestore.rules`, `storage.rules`, `firestore.indexes.json`
- [ ] `functions/` TypeScript iskeleti
- [ ] `.github/workflows/ci.yml`
- [ ] `test/` altında birim, widget ve smoke testleri
- [ ] Güncellenmiş `README.md` "Başlarken" bölümü

## 5. Kabul Kriterleri

- [ ] `flutter analyze` sıfır uyarı/hata
- [ ] `dart format --set-exit-if-changed .` temiz
- [ ] `flutter test` tüm testler geçiyor
- [ ] `flutter run --flavor dev -t lib/main_dev.dart` Android emulator'da açılıyor ve placeholder ana ekranı gösteriyor (Firebase emulator'ları çalışırken)
- [ ] `flutter build apk --flavor prod -t lib/main_prod.dart --debug` başarılı
- [ ] `functions/` içinde `npm run lint && npm run build && npm test` başarılı
- [ ] Klasör yapısı `docs/03-technical-architecture.md` §3.2 ile birebir aynı
- [ ] Domain katmanında Flutter/Firebase import'u yok
- [ ] Repoda gizli Firebase yapılandırma dosyası yok (`git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_'` boş döner)
- [ ] Uygulama metinlerinin tamamı ARB dosyalarından geliyor

## 6. Doğrulama Adımları

```bash
# Bağımlılıklar ve kod üretimi
flutter pub get
dart run build_runner build
flutter gen-l10n

# Statik kontroller ve testler
dart format --set-exit-if-changed .
flutter analyze
flutter test

# Derleme
flutter build apk --flavor dev -t lib/main_dev.dart --debug
flutter build apk --flavor prod -t lib/main_prod.dart --debug

# Cloud Functions
(cd functions && npm ci && npm run lint && npm run build && npm test)

# Emulator ile çalıştırma
firebase emulators:start --project demo-vow   # gerçek dev projesiyle: --project dev
flutter run --flavor dev -t lib/main_dev.dart

# Gizli dosya kontrolü
git ls-files | grep -E 'google-services|GoogleService-Info|firebase_options_' || echo "temiz"
```
