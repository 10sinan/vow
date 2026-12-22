// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Vow';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get genericError => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String get offlineBanner => 'Çevrimdışısın';

  @override
  String get emptyDefaultTitle => 'Burada henüz bir şey yok';

  @override
  String get onboardingTitle1 => 'Düello kur';

  @override
  String get onboardingBody1 =>
      'Arkadaşlarınla süreli bir alışkanlık düellosu başlat ve bir hakem seç.';

  @override
  String get onboardingTitle2 => 'Kanıt yükle';

  @override
  String get onboardingBody2 =>
      'Her gün fotoğraflı kanıtını yükle; hakemin onaylasın.';

  @override
  String get onboardingTitle3 => 'Kazan';

  @override
  String get onboardingBody3 =>
      'Puan topla, serini koru, rozetleri kap. Kaybeden cezayı çeker!';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingSkip => 'Geç';

  @override
  String get onboardingStart => 'Başlayalım';

  @override
  String get emailLabel => 'E-posta';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String get passwordConfirmLabel => 'Şifre (tekrar)';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get loginTitle => 'Giriş yap';

  @override
  String get loginSubtitle => 'Düellolarına kaldığın yerden devam et.';

  @override
  String get loginForgotPassword => 'Şifremi unuttum';

  @override
  String get loginNoAccount => 'Hesabın yok mu? Kayıt ol';

  @override
  String get registerTitle => 'Kayıt ol';

  @override
  String get registerSubtitle => 'Birkaç saniyede hesabını oluştur.';

  @override
  String get registerHaveAccount => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get registerKvkkConsent =>
      'KVKK Aydınlatma Metni\'ni okudum ve kişisel verilerimin işlenmesini kabul ediyorum.';

  @override
  String get registerKvkkRequired => 'Devam etmek için onay vermelisin.';

  @override
  String get forgotPasswordTitle => 'Şifremi unuttum';

  @override
  String get forgotPasswordSubtitle =>
      'E-postanı gir, sana bir sıfırlama bağlantısı gönderelim.';

  @override
  String get forgotPasswordSubmit => 'Bağlantı gönder';

  @override
  String get forgotPasswordSent =>
      'Bu e-postaya kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi. Gelen kutunu kontrol et.';

  @override
  String get backToLogin => 'Girişe dön';

  @override
  String get verifyEmailTitle => 'E-postanı doğrula';

  @override
  String verifyEmailBody(String email) {
    return '$email adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkla, sonra aşağıdaki butona bas.';
  }

  @override
  String get verifyEmailConfirm => 'Doğruladım';

  @override
  String get verifyEmailResend => 'Tekrar gönder';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Tekrar gönder ($seconds sn)';
  }

  @override
  String get verifyEmailResent => 'Doğrulama e-postası tekrar gönderildi.';

  @override
  String get verifyEmailNotYet =>
      'Henüz doğrulanmadı. Bağlantıya tıkladığından emin ol.';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get setupProfileTitle => 'Profilini oluştur';

  @override
  String get setupProfileSubtitle =>
      'Arkadaşların seni kullanıcı adınla bulacak. Kullanıcı adı sonradan değiştirilemez.';

  @override
  String get usernameLabel => 'Kullanıcı adı';

  @override
  String get usernameHelper => '3–20 karakter; küçük harf, rakam ve _';

  @override
  String get displayNameLabel => 'Görünen ad';

  @override
  String get timezoneLabel => 'Saat dilimi';

  @override
  String get timezoneSearchHint => 'Saat dilimi ara';

  @override
  String get timezoneNoResults => 'Eşleşen saat dilimi yok';

  @override
  String get setupProfileSubmit => 'Kaydet ve başla';

  @override
  String get blockedTitle => 'Hesabın kullanıma kapalı';

  @override
  String get blockedBodySuspended =>
      'Hesabın geçici olarak askıya alındı. Bu sürede uygulamayı kullanamazsın.';

  @override
  String get blockedBodyBanned =>
      'Hesabın topluluk kurallarını ihlal ettiği için kapatıldı.';

  @override
  String get splashLoadFailed =>
      'Hesap bilgilerin yüklenemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsAccountSection => 'Hesap';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountReauthTitle => 'Şifreni doğrula';

  @override
  String get deleteAccountReauthBody =>
      'Hesabını silmek için şifreni tekrar gir.';

  @override
  String get deleteAccountConfirmTitle => 'Hesabın silinsin mi?';

  @override
  String get deleteAccountConfirmBody =>
      'Profilin ve kullanıcı adın kalıcı olarak silinecek. Bu işlem geri alınamaz.';

  @override
  String get deleteAccountDone => 'Hesabın silindi.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get continueLabel => 'Devam';

  @override
  String get delete => 'Sil';

  @override
  String get validationRequired => 'Bu alan zorunlu.';

  @override
  String get validationEmailInvalid => 'Geçerli bir e-posta adresi gir.';

  @override
  String get validationPasswordTooShort => 'Şifre en az 8 karakter olmalı.';

  @override
  String get validationPasswordLetter => 'Şifre en az bir harf içermeli.';

  @override
  String get validationPasswordDigit => 'Şifre en az bir rakam içermeli.';

  @override
  String get validationPasswordMismatch => 'Şifreler eşleşmiyor.';

  @override
  String get validationUsernameTooShort =>
      'Kullanıcı adı en az 3 karakter olmalı.';

  @override
  String get validationUsernameTooLong =>
      'Kullanıcı adı en fazla 20 karakter olabilir.';

  @override
  String get validationUsernameStart => 'Kullanıcı adı harfle başlamalı.';

  @override
  String get validationUsernameChars =>
      'Yalnızca küçük harf, rakam ve _ kullanabilirsin.';

  @override
  String get validationDisplayNameLength => 'Görünen ad 1–40 karakter olmalı.';

  @override
  String get errorInvalidCredentials => 'E-posta veya şifre hatalı.';

  @override
  String get errorEmailInUse => 'Bu e-posta ile zaten bir hesap var.';

  @override
  String get errorWeakPassword => 'Bu şifre yeterince güçlü değil.';

  @override
  String get errorTooManyRequests =>
      'Çok fazla deneme yaptın. Biraz bekleyip tekrar dene.';

  @override
  String get errorRequiresRecentLogin =>
      'Güvenliğin için şifreni tekrar girmen gerekiyor.';

  @override
  String get errorUserDisabled => 'Bu hesap devre dışı bırakılmış.';

  @override
  String get errorUsernameTaken => 'Bu kullanıcı adı alınmış.';

  @override
  String get errorEmailNotVerified => 'Önce e-postanı doğrulamalısın.';

  @override
  String get errorNetwork =>
      'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.';

  @override
  String get errorPermission => 'Bu işlem için yetkin yok.';

  @override
  String get errorConflict =>
      'Durum değişti, liste güncellendi. Gerekirse tekrar dene.';

  @override
  String get errorPhotoAccess =>
      'Kamera veya fotoğraf izni verilmedi. Cihaz ayarlarından izin verebilirsin.';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navFriends => 'Arkadaşlar';

  @override
  String get navProfile => 'Profil';

  @override
  String get friendsRequestsTab => 'İstekler';

  @override
  String friendsRequestsTabCount(int count) {
    return 'İstekler ($count)';
  }

  @override
  String pendingRequestsLabel(int count) {
    return '$count bekleyen istek';
  }

  @override
  String get friendsFind => 'Arkadaş Bul';

  @override
  String get friendsEmptyTitle => 'Rakip arıyoruz!';

  @override
  String get friendsEmptyBody =>
      'Arkadaşlarını kullanıcı adlarıyla bul ve ekle.';

  @override
  String get requestsEmptyTitle => 'Bekleyen istek yok';

  @override
  String get requestsEmptyBody =>
      'Birine istek gönderdiğinde ya da sana istek geldiğinde burada görünür.';

  @override
  String get requestsIncoming => 'Gelen istekler';

  @override
  String get requestsOutgoing => 'Gönderilen istekler';

  @override
  String get searchHint => 'Kullanıcı adı ara';

  @override
  String get searchClear => 'Aramayı temizle';

  @override
  String get searchPromptTitle => 'Kimi arıyorsun?';

  @override
  String get searchPromptBody =>
      'Kullanıcı adının en az ilk 3 karakterini yaz.';

  @override
  String get searchEmptyTitle => 'Bu adla başlayan kimse yok';

  @override
  String get searchEmptyBody =>
      'Yazımı kontrol et ya da arkadaşından kullanıcı adını iste.';

  @override
  String get friendAdd => 'Arkadaş ekle';

  @override
  String get friendWithdraw => 'İsteği geri çek';

  @override
  String get friendAccept => 'Kabul et';

  @override
  String get friendDecline => 'Reddet';

  @override
  String get friendAlready => 'Arkadaşsınız';

  @override
  String get friendRequestUnavailable => 'İstek gönderilemiyor';

  @override
  String get friendRemove => 'Arkadaşlıktan çıkar';

  @override
  String get friendRemoveTitle => 'Arkadaşlıktan çıkarılsın mı?';

  @override
  String friendRemoveBody(String name) {
    return '$name arkadaş listenden çıkarılacak. İstersen sonra yeniden ekleyebilirsin.';
  }

  @override
  String get userBlock => 'Engelle';

  @override
  String get userBlockTitle => 'Bu kişi engellensin mi?';

  @override
  String userBlockBody(String name) {
    return '$name seni bulamayacak, sana istek veya davet gönderemeyecek. Arkadaşsanız arkadaşlığınız biter. Engellendiği söylenmez.';
  }

  @override
  String get userUnblock => 'Engeli kaldır';

  @override
  String get userReport => 'Bildir';

  @override
  String get userReportTitle => 'Kullanıcıyı bildir';

  @override
  String get userReportBody =>
      'Sorunu kısaca anlat. Bildirdiğin kişiye haber verilmez.';

  @override
  String get userReportReason => 'Gerekçe';

  @override
  String get userReportSend => 'Gönder';

  @override
  String get userReportSent => 'Bildirimin alındı. Teşekkürler.';

  @override
  String get userMenu => 'Diğer işlemler';

  @override
  String get userUnavailable => 'Kullanılamayan kullanıcı';

  @override
  String get userLoadFailed => 'Kullanıcı yüklenemedi';

  @override
  String get userNotFound => 'Kullanıcı bulunamadı';

  @override
  String get userNotFoundBody =>
      'Bu profil silinmiş ya da artık görüntülenemiyor olabilir.';

  @override
  String get friendSnackSent => 'İstek gönderildi.';

  @override
  String get friendSnackWithdrawn => 'İstek geri çekildi.';

  @override
  String get friendSnackAccepted => 'Artık arkadaşsınız!';

  @override
  String get friendSnackDeclined => 'İstek reddedildi.';

  @override
  String get friendSnackRemoved => 'Arkadaşlıktan çıkarıldı.';

  @override
  String get friendSnackBlocked => 'Kullanıcı engellendi.';

  @override
  String get friendSnackUnblocked => 'Engel kaldırıldı.';

  @override
  String avatarOf(String name) {
    return '$name profil fotoğrafı';
  }

  @override
  String get statJoined => 'Katıldığı düello';

  @override
  String get statWon => 'Kazandığı düello';

  @override
  String get statApproved => 'Onaylı kanıt';

  @override
  String get statScore => 'Toplam puan';

  @override
  String get profileEdit => 'Profili düzenle';

  @override
  String get profileBioEmpty => 'Kendinden bahset';

  @override
  String get bioLabel => 'Hakkında';

  @override
  String get validationBioLength => 'En fazla 160 karakter yazabilirsin.';

  @override
  String get save => 'Kaydet';

  @override
  String get profileSaved => 'Profilin güncellendi.';

  @override
  String get photoAdd => 'Fotoğraf ekle';

  @override
  String get photoChange => 'Fotoğrafı değiştir';

  @override
  String get photoCamera => 'Fotoğraf çek';

  @override
  String get photoGallery => 'Galeriden seç';

  @override
  String get photoRemove => 'Fotoğrafı kaldır';

  @override
  String get photoRemoveTitle => 'Fotoğraf kaldırılsın mı?';

  @override
  String get photoRemoveBody => 'Yerine adının baş harfi görünecek.';

  @override
  String get photoPreparing => 'Fotoğraf hazırlanıyor…';

  @override
  String photoUploading(int percent) {
    return 'Yükleniyor: %$percent';
  }

  @override
  String get photoSaving => 'Kaydediliyor…';

  @override
  String get photoInvalid => 'Bu dosya açılamadı. Başka bir fotoğraf seç.';

  @override
  String get setupPhotoFailed =>
      'Profilin hazır, ama fotoğraf eklenemedi. Profil sekmesinden tekrar ekleyebilirsin.';

  @override
  String get settingsNotificationsSection => 'Bildirimler';

  @override
  String get prefReminders => 'Hatırlatmalar';

  @override
  String get prefRemindersBody => 'Günlük kanıtını yüklemeyi unutma';

  @override
  String get prefReviews => 'Hakem kararları';

  @override
  String get prefReviewsBody => 'Onay, ret ve inceleme istekleri';

  @override
  String get prefSocial => 'Sosyal';

  @override
  String get prefSocialBody => 'Arkadaşlık istekleri, davetler ve yorumlar';

  @override
  String get prefPenalties => 'Cezalar';

  @override
  String get prefPenaltiesBody => 'Yeni cezalar ve sonuçları';

  @override
  String get settingsAppearanceSection => 'Görünüm ve dil';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get languageLabel => 'Dil';

  @override
  String get languageDevice => 'Cihaz dili';

  @override
  String get settingsPrivacySection => 'Gizlilik';

  @override
  String get blockedUsers => 'Engellenenler';

  @override
  String get blockedUsersEmptyTitle => 'Engellediğin kimse yok';

  @override
  String get blockedUsersEmptyBody =>
      'Birini engellersen buradan geri alabilirsin.';
}
