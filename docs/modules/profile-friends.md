# Modül: Profil ve Arkadaşlık (Profile & Friends)

| Alan | Değer |
|---|---|
| Durum | ✅ Onaylandı (v1) |
| Sahip | _TBD_ |
| Son güncelleme | 2026-12-24 |
| İlgili gereksinimler | FR-AUTH-04 (avatar), FR-AUTH-05 (düzenleme), FR-SOC-01 … FR-SOC-04 |
| İlgili koleksiyonlar | `users`, `friendships`, `reports`; Storage `avatars/` |
| İlgili ekranlar | S06 (yalnızca avatar), S18, S19, S20, S22, alt gezinme çubuğu |
| İlgili prompt'lar | [04](../prompts/04-profile-friends/README.md) |

---

## 1. Amaç

Kullanıcının profilini ve ayarlarını yönetmesini; başka kullanıcıları bulup arkadaş eklemesini, engellemesini ve bildirmesini tanımlar.

## 2. Kapsam

### 2.1 Dahil
- Kendi profilini görme (S20) ve düzenleme: görünen ad, bio, saat dilimi, avatar.
- Profil kurulumunda (S06) isteğe bağlı avatar.
- Ayarlar (S22): bildirim tercihleri, tema, dil; mevcut "Hesap" bölümü korunur.
- Kullanıcı adıyla arama.
- Arkadaşlık isteği: gönderme, geri çekme, kabul, ret; arkadaşlıktan çıkarma.
- Engelleme ve engeli kaldırma.
- Başka kullanıcının profili (S19) ve kullanıcı bildirme.
- Alt gezinme çubuğu: Ana Sayfa, Arkadaşlar, Profil.
- `onUserDelete`: arkadaşlık kayıtları ve avatar temizliği.

### 2.2 Hariç
- **Düellolar sekmesi, (+) butonu, ortak düellolar.** Prompt 05.
- **Global streak, rozet vitrini.** Prompt 07 ve 08 ([badges-comments](badges-comments.md) §8.3). S19 ve S20'de bu bölümler o zamana kadar hiç gösterilmez.
- **Arkadaşlık bildirimleri (FR-NT-01).** [notifications](notifications.md) modülü (Prompt 09). Bildirim tercihleri şimdiden kaydedilir; yalnızca push'u kapatır (Prompt 09b).
- **Check-in ve yorum bildirme (report).** İlgili modülün prompt'unda. `reports` repository'si burada kurulur.
- **Rapor kuyruğu.** [`admin.md`](admin.md) (Prompt 10).
- **Kullanıcı adı değiştirme.** MVP'de yok (modules/auth BR-03).

## 3. Kullanıcı Hikâyeleri

| ID | Rol | Hikâye | Kabul kriteri |
|---|---|---|---|
| US-01 | Kullanıcı | Profilimi düzenlemek istiyorum. | Görünen ad, bio ve saat dilimi kaydedilir; değişiklik Profil sekmesinde hemen görünür. |
| US-02 | Kullanıcı | Profil fotoğrafı eklemek, değiştirmek veya kaldırmak istiyorum. | Fotoğraf kırpılıp küçültülür, ilerleme gösterilir, yükleme iptal edilebilir. Dosya yüklenmeden hata veya iptal olursa eski fotoğraf kalır; sonrasında §11 geçerlidir. |
| US-03 | Kullanıcı | Arkadaşımı kullanıcı adıyla bulmak istiyorum. | En az 3 karakter yazınca adı öyle başlayan kullanıcılar listelenir. |
| US-04 | Kullanıcı | Arkadaşlık isteği göndermek ve gerekirse geri çekmek istiyorum. | İstek karşı tarafın İstekler sekmesinde anında görünür; geri çekilince kaybolur. |
| US-05 | Kullanıcı | Gelen isteği kabul veya reddetmek istiyorum. | Kabulde iki tarafın listesine de eklenir. Rette gönderen yeniden istek atamaz. |
| US-06 | Kullanıcı | Birini arkadaşlıktan çıkarmak veya engellemek istiyorum. | Onay istenir. Engellenen kişi istek ve davet gönderemez. |
| US-07 | Kullanıcı | Engellediğim kişileri görmek ve engeli kaldırmak istiyorum. | Ayarlar > Engellenenler listesinden kaldırılır; arkadaşlık geri gelmez. |
| US-08 | Kullanıcı | Uygunsuz bir profili bildirmek istiyorum. | Gerekçeyle rapor oluşur; bildirilen kişi haberdar edilmez. |
| US-09 | Kullanıcı | Temayı, dili ve bildirimleri ayarlamak istiyorum. | Seçim hemen uygulanır ve uygulama yeniden açılınca korunur. |

## 4. İş Kuralları

- **BR-01 Düzenlenebilir alanlar:**
  - `displayName`: kırpılmış hâliyle 1–40 karakter.
  - `bio`: en fazla 160 karakter; boş metin `null` olarak yazılır.
  - `timezone`: listeden seçilen IANA adı.
  - `locale`, `notificationPrefs`, `photoUrl`.
  - Yalnızca değişen alanlar yazılır. `users` güncellemesinde `updatedAt` yazılmaz; kural kabul etmez (docs/06 §3.1).
- **BR-02 Avatar:**
  - Kamera veya galeriden seçilir; ortadan kare kırpılır, 512×512 JPEG'e (kalite ~80) dönüştürülür. Konum gibi EXIF verileri taşınmaz.
  - Yol `avatars/{uid}/avatar.jpg`, `contentType: image/jpeg`, en fazla 2 MB.
  - Yükleme sırası: dosya → indirme URL'si → `users.photoUrl`. Kaldırma sırası: önce `photoUrl = null`, sonra dosya.
  - Fotoğraf yoksa veya yüklenemezse görünen adın baş harfi gösterilir.
- **BR-03 Kurulumda avatar (S06):** İsteğe bağlıdır, kurulumu engellemez.
  - Kurulum bitmeden `displayName` boş olduğu için kural `photoUrl` yazımını reddeder. Bu yüzden dosya önce yüklenir, `photoUrl` `completeProfile` başarılı olduktan sonra yazılır.
  - `photoUrl` yazılamazsa kurulum yine başarılıdır; kullanıcı fotoğrafı Profil'den ekler.
- **BR-04 Arama:**
  - Girdi kırpılır, küçük harfe çevrilir, baştaki `@` atılır. En az 3 karakterde ve 300 ms beklemeden sonra aranır.
  - `users.username` üzerinde önek sorgusu, en fazla 20 sonuç. Profil kurulumu bitmemiş kullanıcılar (`username == null`) sorguya zaten girmez.
  - Kullanıcının kendisi, `active` olmayanlar ve arada engel bulunanlar sonuçtan çıkarılır.
- **BR-05 Tek kayıt:** Her çift için tek doküman vardır: `friendships/{küçükUid}_{büyükUid}`. Durum ve izin verilen eylemler §6'daki tabloya göredir.
- **BR-06 Ret:** Reddedilen istek sahibi yeniden istek gönderemez. Reddeden kişi "Arkadaş ekle" derse eski kayıt silinir ve yeni istek oluşturulur.
- **BR-07 Engel:**
  - Engel arkadaşlığı bitirir. Yalnızca engelleyen kaldırabilir; kaldırınca ilişki "yok" olur.
  - Daha önce hiç ilişki kurulmamış biri de engellenebilir (D1).
  - Engellenen kişi engelleyeni aramada görmez, profilini açarsa "Kullanıcı bulunamadı" görür (D3). Bu yalnızca arayüz davranışıdır; `users` dokümanı teknik olarak okunabilir kalır.
- **BR-08 Kullanıcı eylemleri çevrimdışı kuyruğa girmez.** Bu modüldeki bütün Firestore yazmaları `runTransaction` ile yapılır. 10 sn içinde sunucuya ulaşılamazsa hata verilir ve sonradan hiçbir şey yazılmaz; yazma bu sürede gönderildiyse gerçek sonucu için 20 sn daha beklenir. Normal `set`/`update` çevrimdışıyken sonuç döndürmez ve yazmayı sonraya bırakır; buton döner kalır, istek beklenmedik bir anda gönderilir.
- **BR-09 Değişen durum:** Eylem sırasında kayıt karşı tarafça değiştirildiyse (`permission-denied`) "Durum değişti" mesajı gösterilir; güncel durum akıştan gelir.
- **BR-10 Silinmiş veya engelli kullanıcı:** `users/{uid}` yoksa ya da `active` değilse listede "Kullanılamayan kullanıcı" olarak görünür; ilişkiyi kaldırma eylemi açık kalır.
- **BR-11 Dil ve tema:**
  - Tema: Sistem / Açık / Koyu. Dil: Cihaz dili / Türkçe / English. İkisi de cihazda (`shared_preferences`) tutulur.
  - Etkin dil ayrıca `users.locale`'e yazılır; sunucu bildirimleri bu dilde gönderir. `onUserCreate` herkes için `tr` yazdığından, profil kurulumu bitince de bir kez eşitlenir.
- **BR-12 Hesap silme:** `onUserDelete`, kullanıcının bütün `friendships` kayıtlarını ve `avatars/{uid}/` dosyalarını siler. İşlem idempotenttir; dosyanın olmaması hata sayılmaz.

## 5. Veri Modeli

> Kaynak: [`04-database-design.md`](../04-database-design.md) §3.1, §3.14, §3.16. Yeni alan yoktur.

| Koleksiyon | Okuma | Yazma | Not |
|---|---|---|---|
| `users/{uid}` | Giriş yapmış herkes | Sahibi (BR-01) | `photoUrl` yalnızca kendi avatar dosyasını gösterebilir (D2) |
| `friendships/{a_b}` | İki taraf | İki taraf (docs/06 §3.3) | Ad ve avatar kopyalanmaz; `users` dokümanından okunur |
| `reports/{id}` | Admin | Oluşturma: aktif kullanıcı | `targetType: user`, `targetId: uid` |
| Storage `avatars/{uid}/avatar.jpg` | Aktif kullanıcı | Sahibi | docs/06 §4 |

**Sorgular:**
- Arkadaşlıklar: `friendships where userIds array-contains uid`. Tek akış; arkadaş, gelen, giden ve engellenen listeleri istemcide ayrılır (D4). Ek filtre konmadığı için bileşik indeks gerekmez.
- Arama: `users orderBy username startAt [q] endAt [q + '\uf8ff'] limit 20`. Tek alan indeksi yeterlidir.

## 6. Akış / Durum Diyagramı

```
                     geri çek (istek sahibi) / sil
        ┌──────────────────────────────────────────────┐
        ▼                                              │
     (yok) ──istek──► pending ──kabul──► accepted ─────┘
        ▲               │                    │
        │               └─ret─► declined     │
        │                          │         │
        ├──sil (yalnızca reddeden)─┘         │
        │                                    ▼
        └────── engeli kaldır ◄────────── blocked ◄── her durumdan*
                (yalnızca engelleyen)

  * declined iken yalnızca reddeden engelleyebilir.
```

| İlişki (kullanıcının gözünden) | Kayıt | Ana eylem | Menü |
|---|---|---|---|
| `none` | yok | Arkadaş ekle | Engelle, Bildir |
| `outgoing` | `pending`, isteyen ben | İsteği geri çek | Engelle, Bildir |
| `incoming` | `pending`, istenen ben | Kabul et / Reddet | Engelle, Bildir |
| `friends` | `accepted` | Arkadaşsınız (arkadaş listesinde gösterilmez) | Arkadaşlıktan çıkar, Engelle, Bildir |
| `declinedByMe` | `declined`, istenen ben | Arkadaş ekle (BR-06) | Engelle, Bildir |
| `declinedByThem` | `declined`, isteyen ben | "İstek gönderilemiyor" (pasif) | Bildir |
| `blockedByMe` | `blocked`, engelleyen ben | Engeli kaldır | Bildir |
| `blockedByThem` | `blocked`, engelleyen o | — ("Kullanıcı bulunamadı") | — |

## 7. Yetkilendirme

> Kaynak: [`06-authentication-authorization.md`](../06-authentication-authorization.md) §2.2, §3.3, §4

| İşlem | Misafir | Kullanıcı | Karşı taraf | Admin | Kural notu |
|---|:-:|:-:|:-:|:-:|---|
| Profil okuma | ❌ | ✅ | ✅ | ✅ | `signedIn` |
| Profil düzenleme | ❌ | kendi | ❌ | kendi | `onlyChanges` |
| Avatar yazma | ❌ | kendi | ❌ | kendi | `image/jpeg`, < 2 MB |
| Arkadaşlık kaydını okuma | ❌ | taraf ise | ✅ | ❌ | `uid in userIds` |
| İstek gönderme | ❌ | ✅ | — | ✅ | doküman yoksa |
| Kabul / ret | ❌ | ❌ (isteyen) | ✅ (istenen) | — | `pending` iken |
| Kullanıcı bildirme | ❌ | ✅ | ✅ | ✅ | `reporterId == uid` |

## 8. Katman Tasarımı

### 8.1 Domain
- **`features/auth/domain`:** `AppUser`'a `photoUrl`, `bio`, `notificationPrefs`, `stats` eklenir. İkinci bir kullanıcı entity'si oluşturulmaz. `NotificationPrefs`, `UserStats` ve `DisplayName` da buradadır; `profile`'da olsalar iki modül birbirine bağımlı olurdu.
- **`features/profile/domain`:**
  - Entity / value object: `ProfileUpdate` (yalnızca değişen alanlar), `Bio`.
  - Repository: `ProfileRepository` — `updateProfile` (`photoUrl` dahil), `uploadAvatar` (ilerleme akışı ve iptal), `removeAvatar`, `discardAvatar` (profile hiç bağlanmamış dosyayı siler).
- **`features/friends/domain`:**
  - Entity: `Friendship`, `FriendRelation` (§6'daki sekiz durum), `FriendAction`.
  - Saf fonksiyonlar: `friendshipId(a, b)`, `relationOf(friendship, me)`, `allowedActions(relation)`.
  - Repository'ler: `FriendshipRepository` — `watchAll(uid)`, `perform(action, me, other)`: her eylem önce kaydın güncel hâlini okur; `UserSearchRepository` — `searchByUsername`.
- **`features/reports/domain`:** `ReportRepository.create(targetType, targetId, reason)`; check-in ve yorum bildirme de bunu kullanır.

### 8.2 Data
- Data source'lar: `AvatarStorageDataSource`, `FriendshipFirestoreDataSource`; mevcut `UserFirestoreDataSource` arama ve güncelleme ile genişler.
- DTO: `FriendshipDto`; `AppUserDto` yeni alanlarla genişler.
- Görsel seçme ve işleme, testte değiştirilebilir bir `AvatarPicker` arayüzünün arkasındadır.
- Hatalar: `mapFirebaseFailure` Storage kodlarıyla genişler (`canceled`, `retry-limit-exceeded`).

### 8.3 Presentation
- **Provider'lar:** `friendshipsProvider` (oturumdaki uid'e bağlı tek akış), ondan türeyen `usersByRelationProvider`, `incomingRequestCountProvider`, `relationWithProvider(uid)`; satır başına `userProfileProvider(uid)`; `themeModeSettingProvider`, `languageSettingProvider`, `languageSyncProvider`.
- **Ekranlar:**

| Ekran | Rota | Gezinme |
|---|---|---|
| Arkadaşlar (S18): Arkadaşlar / İstekler sekmeleri | `/friends` | alt çubuk |
| Kullanıcı arama | `/friends/search` | tam ekran |
| Kullanıcı profili (S19) | `/users/:uid` | tam ekran; kendi uid'i `/profile`'a yönlenir |
| Profilim (S20) | `/profile` | alt çubuk |
| Profili düzenle | `/profile/edit` | tam ekran |
| Ayarlar (S22) | `/settings` | tam ekran; Profil'in üst çubuğundan |
| Engellenenler | `/settings/blocked` | tam ekran |

- **Ortak widget'lar:** `UserAvatar` (URL → baş harf), `UserTile`, `FriendActionButtons`. Eylemler `FriendActionRunner` ile çalışır: onaylanan bir engelleme, satır o sırada listeden kalksa da uygulanır.
- Ayarlar ikonu Ana Sayfa'dan Profil'e taşınır (docs/05 §4.1).

### 8.4 Cloud Functions
- `triggers/onUserDelete.ts`: BR-12. Yeni Function yoktur.

## 9. UI State'leri

| Ekran | Loading | Error | Empty |
|---|---|---|---|
| Arkadaşlar | Skeleton satırlar | `AppErrorView` + Tekrar dene | "Rakip arıyoruz!" + "Arkadaş Bul" |
| İstekler | Skeleton satırlar | `AppErrorView` | "Bekleyen istek yok" + "Arkadaş Bul" |
| Arama | Skeleton satırlar | `AppErrorView` | Yazmadan önce: ipucu. Sonuç yoksa: "Bu adla başlayan kimse yok" |
| Kullanıcı profili | Skeleton | `AppErrorView`; yoksa "Kullanıcı bulunamadı" | — |
| Profilim | Önbellekteki veri; ilk açılışta skeleton | `AppErrorView` | Bio boşsa "Kendinden bahset" bağlantısı |
| Profili düzenle | Buton içinde spinner; avatarda yüzde + iptal | Alan altı veya snackbar | — |
| Engellenenler | Skeleton satırlar | `AppErrorView` | "Engellediğin kimse yok" |

Arkadaşlıktan çıkarma, engelleme ve fotoğraf kaldırma onay diyaloğu ister (docs/05 §6).

## 10. Bildirim ve Analitik Olayları

| Olay | Tetikleyici | Parametreler |
|---|---|---|
| `profile_updated` | Profil kaydedildi | — |
| `avatar_updated` | Avatar yüklendi veya kaldırıldı | `action: set\|remove` |
| `friend_request_sent` | İstek gönderildi | — |
| `friend_request_answered` | İstek yanıtlandı | `answer: accepted\|declined` |
| `user_blocked` | Kullanıcı engellendi | — |
| `user_reported` | Rapor oluşturuldu | — |

Parametrelerde uid, kullanıcı adı veya serbest metin gönderilmez.

## 11. Hata Senaryoları ve Uç Durumlar

- **İki kişi aynı anda birbirine istek gönderir.** Tek doküman olduğu için ikinci yazma reddedilir. BR-09 mesajı gösterilir, akış gelen isteği gösterir.
- **Reddeden kişi yeniden eklemek ister.** Silme ve oluşturma iki ayrı transaction'dır; aynı transaction'da kural bunu güncelleme sayar ve reddeder. İkincisi başarısız olursa ilişki "yok" kalır, kullanıcı tekrar dener.
- **Avatar değişince eski URL geçersiz kalabilir.** Aynı yola yeniden yükleme indirme token'ını değiştirir (emulator'da eski adres 403 döndü). Açık ekranlar `users` akışından yeni URL'yi alır; eski URL baş harfe düşer. Snapshot'ların güncellenmesi Prompt 05'tedir.
- **Dosya yüklendi ama `photoUrl` yazılamadı.** Hata gösterilir; "Tekrar dene" yalnızca doküman adımını yineler. Dosya eskisinin üzerine yazıldığı için, kayıt tamamlanana kadar başkaları baş harfi görür.
- **Kamera veya galeri izni verilmedi.** Açıklayıcı mesaj gösterilir, uygulama çökmez.
- **Android, seçim sırasında uygulamayı kapatır.** Açılışta `retrieveLostData` ile kurtarılır.
- **Çıkış yapılırken akışlar açıktır.** Çıkış Firestore'u `terminate()` ettiği için bütün akışlar oturumdaki uid'e bağlı olmalı ve çıkıştan önce kapanmalıdır.
- **Profil kaydedilirken canlı doküman değişir.** Router yenilenirse aynı andaki geri dönüş geri alınır ve düzenleme ekranı açık kalır. Bu yüzden router yalnızca yönlendirmeyi etkileyen alanlarda (hesap durumu, kurulumun bitmesi) yenilenir.
- **Çevrimdışı kalınca bilinen veri değişmez.** Hiç sunucu yanıtı gelmediyse 10 saniye sonra ağ hatası gösterilir.
- **Kullanıcı kendini arar veya kendi profil bağlantısını açar.** Aramada görünmez; `/users/<kendi uid'i>` `/profile`'a gider.

## 12. Test Planı

- [x] **Birim:** `friendshipId` (sıralama), `relationOf` ve `allowedActions` (sekiz durumun tamamı), `Bio`, `DisplayName`, arama girdisinin normalleştirilmesi, `ProfileUpdate`'in yalnızca değişen alanları vermesi.
- [x] **Data:** `FriendshipRepository` her eylem için; arama filtreleri; avatar yükleme (başarı, iptal, doküman adımının başarısızlığı); hata eşlemesi.
- [x] **Widget:** §9'daki her ekran için loading, error, empty ve data; onay diyalogları; ilişki tablosundaki her durum için doğru buton.
- [x] **Uygulama:** alt çubuk, sekme durumunun korunması, `/users/<ben>` yönlendirmesi, çıkışta akışların kapanması, dil ve temanın kalıcılığı.
- [x] **Security Rules:** D1 (ilişkisiz engelleme) ve D2 (`photoUrl`); mevcut testlerin tamamı.
- [x] **Functions (emulator):** `onUserDelete` arkadaşlıkları ve avatarı siler; ikinci çalıştırma hata vermez; başkalarının kayıtlarına dokunmaz.
- [x] **Uçtan uca (manuel, emulator):** iki kullanıcıyla Prompt 04 §5'teki akış.

## 13. Açık Sorular

- [x] İsteği geri çekip yeniden göndererek üst üste bildirim yaratılabilir. Uygulama içinde tek satır kalır (notifications BR-12, 2026-12-28); push sınırı Prompt 09b'de.

## 14. İlgili Prompt'lar

- [`docs/prompts/04-profile-friends/`](../prompts/04-profile-friends/README.md): bu modülün uygulanması
- [`docs/prompts/03-database-rules/`](../prompts/03-database-rules/README.md): `friendships`, `reports` ve avatar kuralları
- 09 (yazılmadı): arkadaşlık bildirimleri
