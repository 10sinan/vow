# 1. Uygulama

- `AppConfig.onlineHost`: `--dart-define=ONLINE_HOST=<ad>.ngrok-free.dev`.
- `core/firebase/backend_relay.dart`: telefonda `127.0.0.1`'in 9099, 9199 ve 5001 portlarını dinler, istekleri `https://<onlineHost>` adresine iletir ve hangi servis olduğunu `x-vow-service` başlığıyla bildirir. Yöntem, yol, başlıklar ve gövde korunur. Tünele ulaşılamazsa 502 döner.
- Firestore: `Settings(host: '<onlineHost>:443', sslEnabled: true)`.
