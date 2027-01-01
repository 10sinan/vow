# Prompt 04.6 — Presentation

[Prompt 04](../README.md) · ← [Data](05-data.md) · [Oturum](07-oturum.md) →

```text
6) Presentation — modül §8.3, §9
   - Router: StatefulShellRoute ile /home, /friends, /profile sekmeleri; diğer rotalar tam
     ekran. Bütün yeni rotalar authRedirect ile korunur. /users/<ben> → /profile.
   - Arkadaşlar sekmesinde bekleyen gelen istek sayısı rozet olarak gösterilir.
   - Ayarlar ikonu Home'dan Profil'e taşınır; smoke testini güncelle.
   - S06'ya isteğe bağlı avatar (BR-03): dosya önce yüklenir; photoUrl ve locale,
     completeProfile'dan sonra ekranın yaşamına bağlı olmadan yazılır.
   - Ayarlar: Bildirimler (4 anahtar), Görünüm (tema), Dil, Engellenenler, mevcut Hesap.
     Bildirim anahtarı hemen değişir; yazma başarısız olursa eski hâline döner.
   - Skeleton için ortak bir widget yoksa core/widgets altında bir tane yaz (L1) ve
     "azaltılmış hareket" ayarına uy. Yeni paket ekleme.
   - Her ekran Loading / Error / Empty / Data durumlarını ele alır. Yıkıcı eylemler onay ister.
   - Tüm metinler app_tr.arb + app_en.arb. Avatarların Semantics etiketi olur.
```
