# §2 Bağlam ve kararlar

Uygulama bugüne kadar yalnızca yerel Firebase Emulator Suite'e, USB ya da sanal cihaz üzerinden bağlandı. Ders, internetten erişilen bir backend istiyor. Cloud Functions için gereken Blaze planı ödeme aşamasında 2.500 TL ön ödeme istediğinden bu adımda gerçek Firebase projesi açılmadı.

| # | Karar | Gerekçe |
|---|---|---|
| D1 | Backend bilgisayarda kalır, ngrok ile HTTPS üzerinden açılır | Kod ve kurallar aynı kalır |
| D2 | Tek adres; bilgisayardaki geçit istekleri dört servise dağıtır | ngrok'un ücretsiz planı tek alan adı verir; TCP tüneli kart ister |
| D3 | Firestore tünele doğrudan TLS ile, Auth/Storage/Functions uygulama içindeki yerel aktarıcı üzerinden bağlanır | Bu üç SDK emulator'a yalnızca şifresiz HTTP ile bağlanabilir; aktarıcı sayesinde internette yalnızca HTTPS kullanılır |
| D4 | Geçit, emulator'un yönetici anahtarını ve yönetim adreslerini dışarıya kapatır | `Bearer owner` Security Rules'u atlar |
| D5 | Yalnızca sahte veri kullanılır | Emulator imzasız token kabul eder; adresi bilen biri sahte token üretebilir |
