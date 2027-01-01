# Prompt 01 — Proje Kurulumu: Bağlam ve Kararlar

[← Prompt 01](README.md)

## 2. Bağlam

- Repo şu an yalnızca `README.md`, `.gitignore` ve `docs/` içeriyor.
- Mimari kararlar `docs/03-technical-architecture.md` dosyasındadır ve **tek doğruluk kaynağıdır**; prompt ile doküman çelişirse doküman geçerlidir.
- Firebase platform yapılandırma dosyaları (`google-services.json`, `GoogleService-Info.plist`, `lib/firebase_options*.dart`) `.gitignore` ile dışlanmıştır; repoya eklenmez.
- Firebase projeleri (`vow-dev`, `vow-staging`, `vow-prod`) Firebase konsolunda geliştirici tarafından oluşturulur. Bu prompt, projeler yoksa bile `dev` flavor'ının **emulator** ile çalışabilmesini sağlamalıdır.
- Kod ve tanımlayıcılar İngilizce, kullanıcıya görünen metinler ARB dosyalarında (TR varsayılan).
