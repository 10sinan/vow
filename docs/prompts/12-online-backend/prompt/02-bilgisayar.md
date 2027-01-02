# 2. Bilgisayar

- `functions/scripts/gateway.mjs`: HTTP/2 geçidi. Firestore gRPC isteklerini 8080'e, diğerlerini `x-vow-service` başlığına göre 9099, 9199 ve 5001'e iletir. Yalnızca uygulamanın kullandığı yollar açıktır; `Bearer owner` reddedilir.
- `functions/scripts/online.mjs` (`npm run online`): emulator'ları kayıtlı veriyle açar, kategori ve rozetleri ekler, geçidi ve ngrok'u başlatır, zamanlayıcıyı 15 dakikada bir çalıştırır. Ctrl+C ile veriyi kaydedip hepsini kapatır.
