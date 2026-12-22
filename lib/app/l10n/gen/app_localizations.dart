import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Application name.
  ///
  /// In tr, this message translates to:
  /// **'Vow'**
  String get appTitle;

  /// Retry button label in error views.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// Fallback, human-friendly error message.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti. Lütfen tekrar dene.'**
  String get genericError;

  /// Persistent banner shown while offline.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışısın'**
  String get offlineBanner;

  /// Fallback empty-state title; screens should pass a context-specific one.
  ///
  /// In tr, this message translates to:
  /// **'Burada henüz bir şey yok'**
  String get emptyDefaultTitle;

  /// Onboarding page 1 title.
  ///
  /// In tr, this message translates to:
  /// **'Düello kur'**
  String get onboardingTitle1;

  /// Onboarding page 1 body.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlarınla süreli bir alışkanlık düellosu başlat ve bir hakem seç.'**
  String get onboardingBody1;

  /// Onboarding page 2 title.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt yükle'**
  String get onboardingTitle2;

  /// Onboarding page 2 body.
  ///
  /// In tr, this message translates to:
  /// **'Her gün fotoğraflı kanıtını yükle; hakemin onaylasın.'**
  String get onboardingBody2;

  /// Onboarding page 3 title.
  ///
  /// In tr, this message translates to:
  /// **'Kazan'**
  String get onboardingTitle3;

  /// Onboarding page 3 body.
  ///
  /// In tr, this message translates to:
  /// **'Puan topla, serini koru, rozetleri kap. Kaybeden cezayı çeker!'**
  String get onboardingBody3;

  /// Onboarding next button.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get onboardingNext;

  /// Onboarding skip button.
  ///
  /// In tr, this message translates to:
  /// **'Geç'**
  String get onboardingSkip;

  /// Onboarding final button.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get onboardingStart;

  /// E-mail field label.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get emailLabel;

  /// Password field label.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get passwordLabel;

  /// Password confirmation field label.
  ///
  /// In tr, this message translates to:
  /// **'Şifre (tekrar)'**
  String get passwordConfirmLabel;

  /// Tooltip of the show-password toggle.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi göster'**
  String get showPassword;

  /// Tooltip of the hide-password toggle.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi gizle'**
  String get hidePassword;

  /// Login screen title and button.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get loginTitle;

  /// Login screen subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Düellolarına kaldığın yerden devam et.'**
  String get loginSubtitle;

  /// Link to the forgot-password screen.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get loginForgotPassword;

  /// Link from login to register.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get loginNoAccount;

  /// Register screen title and button.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ol'**
  String get registerTitle;

  /// Register screen subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç saniyede hesabını oluştur.'**
  String get registerSubtitle;

  /// Link from register to login.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı? Giriş yap'**
  String get registerHaveAccount;

  /// KVKK consent checkbox label.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Aydınlatma Metni\'ni okudum ve kişisel verilerimin işlenmesini kabul ediyorum.'**
  String get registerKvkkConsent;

  /// Error when the KVKK box is not checked.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için onay vermelisin.'**
  String get registerKvkkRequired;

  /// Forgot password screen title.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get forgotPasswordTitle;

  /// Forgot password screen subtitle.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı gir, sana bir sıfırlama bağlantısı gönderelim.'**
  String get forgotPasswordSubtitle;

  /// Forgot password submit button.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı gönder'**
  String get forgotPasswordSubmit;

  /// Shown after any reset request (does not reveal whether the account exists).
  ///
  /// In tr, this message translates to:
  /// **'Bu e-postaya kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi. Gelen kutunu kontrol et.'**
  String get forgotPasswordSent;

  /// Back to login button.
  ///
  /// In tr, this message translates to:
  /// **'Girişe dön'**
  String get backToLogin;

  /// Verify e-mail screen title.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı doğrula'**
  String get verifyEmailTitle;

  /// Verify e-mail screen body.
  ///
  /// In tr, this message translates to:
  /// **'{email} adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkla, sonra aşağıdaki butona bas.'**
  String verifyEmailBody(String email);

  /// Button that reloads the user.
  ///
  /// In tr, this message translates to:
  /// **'Doğruladım'**
  String get verifyEmailConfirm;

  /// Resend verification e-mail button.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder'**
  String get verifyEmailResend;

  /// Resend button during cooldown.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder ({seconds} sn)'**
  String verifyEmailResendIn(int seconds);

  /// Snackbar after resending.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama e-postası tekrar gönderildi.'**
  String get verifyEmailResent;

  /// Snackbar when the e-mail is still unverified.
  ///
  /// In tr, this message translates to:
  /// **'Henüz doğrulanmadı. Bağlantıya tıkladığından emin ol.'**
  String get verifyEmailNotYet;

  /// Sign out action.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get signOut;

  /// Setup profile screen title.
  ///
  /// In tr, this message translates to:
  /// **'Profilini oluştur'**
  String get setupProfileTitle;

  /// Setup profile subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşların seni kullanıcı adınla bulacak. Kullanıcı adı sonradan değiştirilemez.'**
  String get setupProfileSubtitle;

  /// Username field label.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı'**
  String get usernameLabel;

  /// Username helper text.
  ///
  /// In tr, this message translates to:
  /// **'3–20 karakter; küçük harf, rakam ve _'**
  String get usernameHelper;

  /// Display name field label.
  ///
  /// In tr, this message translates to:
  /// **'Görünen ad'**
  String get displayNameLabel;

  /// Time zone field label.
  ///
  /// In tr, this message translates to:
  /// **'Saat dilimi'**
  String get timezoneLabel;

  /// Hint in the time zone picker search field.
  ///
  /// In tr, this message translates to:
  /// **'Saat dilimi ara'**
  String get timezoneSearchHint;

  /// Empty state of the time zone picker.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen saat dilimi yok'**
  String get timezoneNoResults;

  /// Setup profile submit button.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve başla'**
  String get setupProfileSubmit;

  /// Blocked screen title.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın kullanıma kapalı'**
  String get blockedTitle;

  /// Blocked screen body for suspended users.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın geçici olarak askıya alındı. Bu sürede uygulamayı kullanamazsın.'**
  String get blockedBodySuspended;

  /// Blocked screen body for banned users.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın topluluk kurallarını ihlal ettiği için kapatıldı.'**
  String get blockedBodyBanned;

  /// Splash error when the user document does not arrive in time.
  ///
  /// In tr, this message translates to:
  /// **'Hesap bilgilerin yüklenemedi. Bağlantını kontrol edip tekrar dene.'**
  String get splashLoadFailed;

  /// Settings screen title.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// Account section header in settings.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get settingsAccountSection;

  /// Delete account action.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get deleteAccount;

  /// Re-auth dialog title.
  ///
  /// In tr, this message translates to:
  /// **'Şifreni doğrula'**
  String get deleteAccountReauthTitle;

  /// Re-auth dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Hesabını silmek için şifreni tekrar gir.'**
  String get deleteAccountReauthBody;

  /// Delete confirmation dialog title.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silinsin mi?'**
  String get deleteAccountConfirmTitle;

  /// Delete confirmation dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Profilin ve kullanıcı adın kalıcı olarak silinecek. Bu işlem geri alınamaz.'**
  String get deleteAccountConfirmBody;

  /// Snackbar after the account is deleted.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silindi.'**
  String get deleteAccountDone;

  /// Cancel button.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// Continue button.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get continueLabel;

  /// Destructive delete button.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// Generic required-field error.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan zorunlu.'**
  String get validationRequired;

  /// Invalid e-mail format.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi gir.'**
  String get validationEmailInvalid;

  /// BR-01.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 8 karakter olmalı.'**
  String get validationPasswordTooShort;

  /// BR-01.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az bir harf içermeli.'**
  String get validationPasswordLetter;

  /// BR-01.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az bir rakam içermeli.'**
  String get validationPasswordDigit;

  /// Password confirmation mismatch.
  ///
  /// In tr, this message translates to:
  /// **'Şifreler eşleşmiyor.'**
  String get validationPasswordMismatch;

  /// BR-03.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı en az 3 karakter olmalı.'**
  String get validationUsernameTooShort;

  /// BR-03.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı en fazla 20 karakter olabilir.'**
  String get validationUsernameTooLong;

  /// BR-03.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı harfle başlamalı.'**
  String get validationUsernameStart;

  /// BR-03.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca küçük harf, rakam ve _ kullanabilirsin.'**
  String get validationUsernameChars;

  /// Display name length.
  ///
  /// In tr, this message translates to:
  /// **'Görünen ad 1–40 karakter olmalı.'**
  String get validationDisplayNameLength;

  /// BR-10: wrong password / unknown user.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı.'**
  String get errorInvalidCredentials;

  /// BR-10.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta ile zaten bir hesap var.'**
  String get errorEmailInUse;

  /// Server rejected the password.
  ///
  /// In tr, this message translates to:
  /// **'Bu şifre yeterince güçlü değil.'**
  String get errorWeakPassword;

  /// BR-10.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yaptın. Biraz bekleyip tekrar dene.'**
  String get errorTooManyRequests;

  /// requires-recent-login.
  ///
  /// In tr, this message translates to:
  /// **'Güvenliğin için şifreni tekrar girmen gerekiyor.'**
  String get errorRequiresRecentLogin;

  /// user-disabled.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesap devre dışı bırakılmış.'**
  String get errorUserDisabled;

  /// completeProfile already-exists.
  ///
  /// In tr, this message translates to:
  /// **'Bu kullanıcı adı alınmış.'**
  String get errorUsernameTaken;

  /// completeProfile failed-precondition.
  ///
  /// In tr, this message translates to:
  /// **'Önce e-postanı doğrulamalısın.'**
  String get errorEmailNotVerified;

  /// Network failure.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.'**
  String get errorNetwork;

  /// Permission failure (E5).
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için yetkin yok.'**
  String get errorPermission;

  /// BR-09: the record changed before the action.
  ///
  /// In tr, this message translates to:
  /// **'Durum değişti, liste güncellendi. Gerekirse tekrar dene.'**
  String get errorConflict;

  /// Camera/gallery permission denied.
  ///
  /// In tr, this message translates to:
  /// **'Kamera veya fotoğraf izni verilmedi. Cihaz ayarlarından izin verebilirsin.'**
  String get errorPhotoAccess;

  /// Bottom navigation: home.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get navHome;

  /// Bottom navigation: friends; also the screen title.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlar'**
  String get navFriends;

  /// Bottom navigation: profile; also the screen title.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// Requests tab.
  ///
  /// In tr, this message translates to:
  /// **'İstekler'**
  String get friendsRequestsTab;

  /// Requests tab with the number of incoming requests.
  ///
  /// In tr, this message translates to:
  /// **'İstekler ({count})'**
  String friendsRequestsTabCount(int count);

  /// Accessibility label of the badge on the Friends tab.
  ///
  /// In tr, this message translates to:
  /// **'{count} bekleyen istek'**
  String pendingRequestsLabel(int count);

  /// CTA and search tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş Bul'**
  String get friendsFind;

  /// Empty friends list (docs/05 §5.3).
  ///
  /// In tr, this message translates to:
  /// **'Rakip arıyoruz!'**
  String get friendsEmptyTitle;

  /// Empty friends list body.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlarını kullanıcı adlarıyla bul ve ekle.'**
  String get friendsEmptyBody;

  /// Empty requests tab.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen istek yok'**
  String get requestsEmptyTitle;

  /// Empty requests tab body.
  ///
  /// In tr, this message translates to:
  /// **'Birine istek gönderdiğinde ya da sana istek geldiğinde burada görünür.'**
  String get requestsEmptyBody;

  /// Section header.
  ///
  /// In tr, this message translates to:
  /// **'Gelen istekler'**
  String get requestsIncoming;

  /// Section header.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilen istekler'**
  String get requestsOutgoing;

  /// User search field hint.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı ara'**
  String get searchHint;

  /// Clear button tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get searchClear;

  /// Before typing.
  ///
  /// In tr, this message translates to:
  /// **'Kimi arıyorsun?'**
  String get searchPromptTitle;

  /// Before typing.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adının en az ilk 3 karakterini yaz.'**
  String get searchPromptBody;

  /// No results.
  ///
  /// In tr, this message translates to:
  /// **'Bu adla başlayan kimse yok'**
  String get searchEmptyTitle;

  /// No results body.
  ///
  /// In tr, this message translates to:
  /// **'Yazımı kontrol et ya da arkadaşından kullanıcı adını iste.'**
  String get searchEmptyBody;

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş ekle'**
  String get friendAdd;

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'İsteği geri çek'**
  String get friendWithdraw;

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et'**
  String get friendAccept;

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get friendDecline;

  /// Relation label.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşsınız'**
  String get friendAlready;

  /// D5: the other side declined.
  ///
  /// In tr, this message translates to:
  /// **'İstek gönderilemiyor'**
  String get friendRequestUnavailable;

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlıktan çıkar'**
  String get friendRemove;

  /// Confirmation title.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlıktan çıkarılsın mı?'**
  String get friendRemoveTitle;

  /// Confirmation body.
  ///
  /// In tr, this message translates to:
  /// **'{name} arkadaş listenden çıkarılacak. İstersen sonra yeniden ekleyebilirsin.'**
  String friendRemoveBody(String name);

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get userBlock;

  /// Confirmation title.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişi engellensin mi?'**
  String get userBlockTitle;

  /// Confirmation body.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni bulamayacak, sana istek veya davet gönderemeyecek. Arkadaşsanız arkadaşlığınız biter. Engellendiği söylenmez.'**
  String userBlockBody(String name);

  /// Friend action.
  ///
  /// In tr, this message translates to:
  /// **'Engeli kaldır'**
  String get userUnblock;

  /// Report action.
  ///
  /// In tr, this message translates to:
  /// **'Bildir'**
  String get userReport;

  /// Report dialog title.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcıyı bildir'**
  String get userReportTitle;

  /// Report dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Sorunu kısaca anlat. Bildirdiğin kişiye haber verilmez.'**
  String get userReportBody;

  /// Report reason field.
  ///
  /// In tr, this message translates to:
  /// **'Gerekçe'**
  String get userReportReason;

  /// Report submit.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get userReportSend;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin alındı. Teşekkürler.'**
  String get userReportSent;

  /// Overflow menu tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Diğer işlemler'**
  String get userMenu;

  /// BR-10: deleted or suspended account in a list.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılamayan kullanıcı'**
  String get userUnavailable;

  /// List row whose profile could not be loaded.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı yüklenemedi'**
  String get userLoadFailed;

  /// Unknown, unavailable or blocking user.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı bulunamadı'**
  String get userNotFound;

  /// User not found body.
  ///
  /// In tr, this message translates to:
  /// **'Bu profil silinmiş ya da artık görüntülenemiyor olabilir.'**
  String get userNotFoundBody;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'İstek gönderildi.'**
  String get friendSnackSent;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'İstek geri çekildi.'**
  String get friendSnackWithdrawn;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Artık arkadaşsınız!'**
  String get friendSnackAccepted;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'İstek reddedildi.'**
  String get friendSnackDeclined;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlıktan çıkarıldı.'**
  String get friendSnackRemoved;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı engellendi.'**
  String get friendSnackBlocked;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Engel kaldırıldı.'**
  String get friendSnackUnblocked;

  /// Accessibility label.
  ///
  /// In tr, this message translates to:
  /// **'{name} profil fotoğrafı'**
  String avatarOf(String name);

  /// Profile statistic.
  ///
  /// In tr, this message translates to:
  /// **'Katıldığı düello'**
  String get statJoined;

  /// Profile statistic.
  ///
  /// In tr, this message translates to:
  /// **'Kazandığı düello'**
  String get statWon;

  /// Profile statistic.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı kanıt'**
  String get statApproved;

  /// Profile statistic.
  ///
  /// In tr, this message translates to:
  /// **'Toplam puan'**
  String get statScore;

  /// Button and screen title.
  ///
  /// In tr, this message translates to:
  /// **'Profili düzenle'**
  String get profileEdit;

  /// Link shown while the bio is empty.
  ///
  /// In tr, this message translates to:
  /// **'Kendinden bahset'**
  String get profileBioEmpty;

  /// Bio field label.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get bioLabel;

  /// BR-01.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 160 karakter yazabilirsin.'**
  String get validationBioLength;

  /// Save button.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Profilin güncellendi.'**
  String get profileSaved;

  /// Avatar button.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get photoAdd;

  /// Avatar button.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get photoChange;

  /// Avatar source.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf çek'**
  String get photoCamera;

  /// Avatar source.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get photoGallery;

  /// Avatar action.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get photoRemove;

  /// Confirmation title.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf kaldırılsın mı?'**
  String get photoRemoveTitle;

  /// Confirmation body.
  ///
  /// In tr, this message translates to:
  /// **'Yerine adının baş harfi görünecek.'**
  String get photoRemoveBody;

  /// Avatar progress.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf hazırlanıyor…'**
  String get photoPreparing;

  /// Avatar progress.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor: %{percent}'**
  String photoUploading(int percent);

  /// Avatar progress.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get photoSaving;

  /// Unreadable image.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya açılamadı. Başka bir fotoğraf seç.'**
  String get photoInvalid;

  /// BR-03 snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Profilin hazır, ama fotoğraf eklenemedi. Profil sekmesinden tekrar ekleyebilirsin.'**
  String get setupPhotoFailed;

  /// Settings section.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get settingsNotificationsSection;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatmalar'**
  String get prefReminders;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kanıtını yüklemeyi unutma'**
  String get prefRemindersBody;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Hakem kararları'**
  String get prefReviews;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Onay, ret ve inceleme istekleri'**
  String get prefReviewsBody;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal'**
  String get prefSocial;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlık istekleri, davetler ve yorumlar'**
  String get prefSocialBody;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Cezalar'**
  String get prefPenalties;

  /// Notification preference.
  ///
  /// In tr, this message translates to:
  /// **'Yeni cezalar ve sonuçları'**
  String get prefPenaltiesBody;

  /// Settings section.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm ve dil'**
  String get settingsAppearanceSection;

  /// Theme setting.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get themeLabel;

  /// Theme option.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// Theme option.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// Theme option.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// Language setting.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get languageLabel;

  /// Language option.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz dili'**
  String get languageDevice;

  /// Settings section.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get settingsPrivacySection;

  /// Blocked users screen.
  ///
  /// In tr, this message translates to:
  /// **'Engellenenler'**
  String get blockedUsers;

  /// Empty blocked list.
  ///
  /// In tr, this message translates to:
  /// **'Engellediğin kimse yok'**
  String get blockedUsersEmptyTitle;

  /// Empty blocked list body.
  ///
  /// In tr, this message translates to:
  /// **'Birini engellersen buradan geri alabilirsin.'**
  String get blockedUsersEmptyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
