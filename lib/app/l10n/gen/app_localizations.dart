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

  /// Challenges tab.
  ///
  /// In tr, this message translates to:
  /// **'Düellolar'**
  String get navChallenges;

  /// The (+) button in the bottom bar.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get navCreate;

  /// Opens the wizard.
  ///
  /// In tr, this message translates to:
  /// **'Düello Oluştur'**
  String get challengeCreate;

  /// Opens the code entry.
  ///
  /// In tr, this message translates to:
  /// **'Kodla Katıl'**
  String get challengeJoinWithCode;

  /// Screen reader text of the badge.
  ///
  /// In tr, this message translates to:
  /// **'{count} bekleyen davet'**
  String pendingInvitesLabel(int count);

  /// Challenges tab bar.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get challengesTabActive;

  /// Challenges tab bar.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen'**
  String get challengesTabPending;

  /// Challenges tab bar.
  ///
  /// In tr, this message translates to:
  /// **'Biten'**
  String get challengesTabFinished;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir düellon yok'**
  String get challengesActiveEmptyTitle;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Bir düello kur ya da arkadaşının koduyla katıl.'**
  String get challengesActiveEmptyBody;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen düello yok'**
  String get challengesPendingEmptyTitle;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Davetlerin, taslakların ve başlamamış düelloların burada görünür.'**
  String get challengesPendingEmptyBody;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Henüz biten düellon yok'**
  String get challengesFinishedEmptyTitle;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan ve iptal edilen düellolar burada görünür.'**
  String get challengesFinishedEmptyBody;

  /// End of the list.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi bu kadar'**
  String get challengesEnd;

  /// List header.
  ///
  /// In tr, this message translates to:
  /// **'Davetler'**
  String get sectionInvites;

  /// Header on the home screen.
  ///
  /// In tr, this message translates to:
  /// **'Davetler ({count})'**
  String sectionInvitesCount(int count);

  /// List header.
  ///
  /// In tr, this message translates to:
  /// **'Taslaklar'**
  String get sectionDrafts;

  /// List header.
  ///
  /// In tr, this message translates to:
  /// **'Başlayacaklar'**
  String get sectionUpcoming;

  /// Header on the home screen.
  ///
  /// In tr, this message translates to:
  /// **'Aktif düellolar'**
  String get sectionActive;

  /// Header on somebody's profile.
  ///
  /// In tr, this message translates to:
  /// **'Ortak düellolar'**
  String get sectionShared;

  /// Home empty state.
  ///
  /// In tr, this message translates to:
  /// **'İlk düellonu kur'**
  String get homeEmptyTitle;

  /// Home empty state.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlarını davet et, bir hakem seç ve başlayın.'**
  String get homeEmptyBody;

  /// Challenge status.
  ///
  /// In tr, this message translates to:
  /// **'Taslak'**
  String get statusDraft;

  /// Challenge status.
  ///
  /// In tr, this message translates to:
  /// **'Başlamadı'**
  String get statusPending;

  /// Challenge status.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get statusActive;

  /// Challenge status.
  ///
  /// In tr, this message translates to:
  /// **'Donduruldu'**
  String get statusFrozen;

  /// Challenge status.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get statusCompleted;

  /// Challenge status.
  ///
  /// In tr, this message translates to:
  /// **'İptal edildi'**
  String get statusCancelled;

  /// Why a challenge was cancelled.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıçta kabul etmiş bir hakem olmadığı için iptal oldu.'**
  String get cancelReasonModerator;

  /// Why a challenge was cancelled.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıçta en az iki oyuncu olmadığı için iptal oldu.'**
  String get cancelReasonPlayers;

  /// Why a challenge was cancelled.
  ///
  /// In tr, this message translates to:
  /// **'Düellonun sahibi hesabını sildiği için iptal oldu.'**
  String get cancelReasonOwner;

  /// Cancelled by the owner or an admin.
  ///
  /// In tr, this message translates to:
  /// **'Bu düello iptal edildi.'**
  String get cancelReasonOther;

  /// Banner.
  ///
  /// In tr, this message translates to:
  /// **'Bu düello inceleme için donduruldu.'**
  String get frozenBody;

  /// Date range.
  ///
  /// In tr, this message translates to:
  /// **'{first} – {last}'**
  String challengeDates(String first, String last);

  /// Length.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String challengeDays(int count);

  /// Number of players.
  ///
  /// In tr, this message translates to:
  /// **'{count} oyuncu'**
  String challengePlayers(int count);

  /// Players and seats.
  ///
  /// In tr, this message translates to:
  /// **'{count} / {max} oyuncu'**
  String challengePlayersOf(int count, int max);

  /// Kind of invite.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu daveti'**
  String get inviteAsPlayer;

  /// Kind of invite.
  ///
  /// In tr, this message translates to:
  /// **'Hakemlik daveti'**
  String get inviteAsModerator;

  /// Who sent the invite.
  ///
  /// In tr, this message translates to:
  /// **'{name} davet etti'**
  String inviteFrom(String name);

  /// Name of a deleted account.
  ///
  /// In tr, this message translates to:
  /// **'Silinmiş kullanıcı'**
  String get deletedUser;

  /// Error state.
  ///
  /// In tr, this message translates to:
  /// **'Bu düelloya erişimin yok'**
  String get challengeNoAccess;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön'**
  String get goBack;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Başlama koşulları'**
  String get startConditions;

  /// Explains the start.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde otomatik başlar. Koşullar eksikse iptal olur.'**
  String startsAt(String date);

  /// Between the start and the scheduler.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç zamanı geldi, düello birazdan başlatılacak.'**
  String get startingSoon;

  /// Start condition.
  ///
  /// In tr, this message translates to:
  /// **'Hakem kabul etti'**
  String get conditionModerator;

  /// Start condition.
  ///
  /// In tr, this message translates to:
  /// **'En az iki oyuncu var'**
  String get conditionPlayers;

  /// Screen reader text.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get conditionMet;

  /// Screen reader text.
  ///
  /// In tr, this message translates to:
  /// **'Eksik'**
  String get conditionMissing;

  /// Banner for the owner.
  ///
  /// In tr, this message translates to:
  /// **'Yeni hakem seç'**
  String get moderatorNeededTitle;

  /// Banner for the owner.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin hakem daveti kabul etmedi. Yeni bir hakem olmadan düello başlamaz.'**
  String get moderatorNeededBody;

  /// Banner.
  ///
  /// In tr, this message translates to:
  /// **'Şartlar değişti'**
  String get termsChangedTitle;

  /// Banner.
  ///
  /// In tr, this message translates to:
  /// **'Sahip, sen katıldıktan sonra ayarları değiştirdi. Aşağıdan incele; istersen ayrılabilirsin.'**
  String get termsChangedBody;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Daveti yanıtla'**
  String get answerInvite;

  /// Banner.
  ///
  /// In tr, this message translates to:
  /// **'Bu düellonun hakemi olman isteniyor.'**
  String get askedToModerateBody;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik tek oyuncu sensin. Arkadaşlarını davet et.'**
  String get onlyPlayerBody;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get inviteCodeTitle;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Kodu paylaş'**
  String get inviteCodeShare;

  /// Tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kodu kopyala'**
  String get inviteCodeCopy;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Kod kopyalandı.'**
  String get inviteCodeCopied;

  /// Shared text.
  ///
  /// In tr, this message translates to:
  /// **'Vow\'da \"{title}\" düellosuna katıl! Düellolar > Kodla Katıl bölümüne bu kodu yaz: {code}'**
  String inviteCodeMessage(String title, String code);

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get termsSchedule;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt saatleri'**
  String get termsWindow;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar'**
  String get termsRules;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Ceza'**
  String get termsPenalty;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt'**
  String get termsProof;

  /// Local equivalent.
  ///
  /// In tr, this message translates to:
  /// **'Senin saatinle {time}'**
  String yourTime(String time);

  /// A time on the following day.
  ///
  /// In tr, this message translates to:
  /// **'{time} (ertesi gün)'**
  String nextDay(String time);

  /// Time range.
  ///
  /// In tr, this message translates to:
  /// **'{start}–{end}'**
  String timeRange(String start, String end);

  /// Frequency.
  ///
  /// In tr, this message translates to:
  /// **'Her gün'**
  String get frequencyDaily;

  /// Frequency.
  ///
  /// In tr, this message translates to:
  /// **'Haftada {count} gün'**
  String frequencyWeekly(int count);

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Haftada birkaç gün'**
  String get frequencyWeeklyOption;

  /// Proof.
  ///
  /// In tr, this message translates to:
  /// **'1–3 fotoğraf'**
  String get proofPhotos;

  /// Proof setting.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca kamera'**
  String get proofCameraOnly;

  /// Proof setting.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden fotoğraf seçilemez.'**
  String get proofCameraOnlyBody;

  /// Proof setting.
  ///
  /// In tr, this message translates to:
  /// **'Not zorunlu'**
  String get proofNoteRequired;

  /// Proof setting.
  ///
  /// In tr, this message translates to:
  /// **'Her kanıta kısa bir not eklenir.'**
  String get proofNoteRequiredBody;

  /// Penalty.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırılan her kanıt için {points} puan düşer'**
  String penaltyPoints(int points);

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get penaltyTypePoints;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal ceza'**
  String get penaltyTypeSocial;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'İkisi de'**
  String get penaltyTypeBoth;

  /// Role.
  ///
  /// In tr, this message translates to:
  /// **'Sahip'**
  String get roleOwner;

  /// Role.
  ///
  /// In tr, this message translates to:
  /// **'Hakem'**
  String get roleModerator;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncular'**
  String get rolePlayers;

  /// Shown with the moderator.
  ///
  /// In tr, this message translates to:
  /// **'Hakem de oynuyor'**
  String get roleModeratorPlays;

  /// The moderator has not accepted.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt bekleniyor'**
  String get moderatorWaiting;

  /// Status in the list.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıldı'**
  String get participantLeft;

  /// The user in a list.
  ///
  /// In tr, this message translates to:
  /// **'{name} (sen)'**
  String youLabel(String name);

  /// Action.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get challengeEdit;

  /// Button on a draft.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle ve yayınla'**
  String get draftContinue;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Bu taslağı yalnızca sen görüyorsun.'**
  String get draftBody;

  /// Action.
  ///
  /// In tr, this message translates to:
  /// **'Düelloyu iptal et'**
  String get challengeCancel;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Düello iptal edilsin mi?'**
  String get challengeCancelTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Katılanlar için de iptal olur. Bu işlem geri alınamaz.'**
  String get challengeCancelBody;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Düello iptal edildi.'**
  String get challengeCancelled;

  /// Action.
  ///
  /// In tr, this message translates to:
  /// **'Taslağı sil'**
  String get draftDelete;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Taslak silinsin mi?'**
  String get draftDeleteTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.'**
  String get draftDeleteBody;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Taslak silindi.'**
  String get draftDeleted;

  /// Action.
  ///
  /// In tr, this message translates to:
  /// **'Düellodan ayrıl'**
  String get challengeLeave;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Düellodan ayrılınsın mı?'**
  String get challengeLeaveTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Başlamadan önce kodla yeniden katılabilirsin.'**
  String get challengeLeavePendingBody;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Listede \"ayrıldı\" olarak görünürsün ve geri dönemezsin.'**
  String get challengeLeaveActiveBody;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Düellodan ayrıldın.'**
  String get challengeLeft;

  /// Action.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncuyu çıkar'**
  String get playerRemove;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu çıkarılsın mı?'**
  String get playerRemoveTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'{name} kodla geri dönemez. İstersen yeniden davet edebilirsin.'**
  String playerRemoveBody(String name);

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu çıkarıldı.'**
  String get playerRemoved;

  /// Title and button.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş davet et'**
  String get inviteFriends;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Davet et'**
  String get inviteSend;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Geri çek'**
  String get inviteWithdraw;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Davet gönderildi.'**
  String get inviteSent;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Davet geri çekildi.'**
  String get inviteWithdrawn;

  /// State in the list.
  ///
  /// In tr, this message translates to:
  /// **'Katıldı'**
  String get inviteStateJoined;

  /// State in the list.
  ///
  /// In tr, this message translates to:
  /// **'Davet edildi'**
  String get inviteStatePending;

  /// State in the list.
  ///
  /// In tr, this message translates to:
  /// **'Hakemlik daveti gönderildi'**
  String get inviteStateModerator;

  /// State in the list.
  ///
  /// In tr, this message translates to:
  /// **'Daveti reddetti'**
  String get inviteStateDeclined;

  /// State in the list.
  ///
  /// In tr, this message translates to:
  /// **'Davet sınırı doldu'**
  String get inviteStateLimit;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Davet edecek arkadaşın kalmadı'**
  String get inviteEmptyTitle;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Kodu paylaşarak başkalarını da çağırabilirsin.'**
  String get inviteEmptyBody;

  /// Screen title.
  ///
  /// In tr, this message translates to:
  /// **'Kodla katıl'**
  String get joinTitle;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşının gönderdiği 6 karakterli kodu yaz.'**
  String get joinBody;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get joinCodeLabel;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Kod 6 harf veya rakamdan oluşur.'**
  String get joinCodeInvalid;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Düelloyu göster'**
  String get joinShow;

  /// Screen title.
  ///
  /// In tr, this message translates to:
  /// **'Düelloya bak'**
  String get previewTitle;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get previewJoin;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et'**
  String get previewAccept;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Hakemliği kabul et'**
  String get previewAcceptModerator;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get previewDecline;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Davet reddedilsin mi?'**
  String get previewDeclineTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Aynı rol için yeniden davet edilemezsin.'**
  String get previewDeclineBody;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Düelloya katıldın!'**
  String get previewJoined;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Davet reddedildi.'**
  String get previewDeclined;

  /// Explains the mode.
  ///
  /// In tr, this message translates to:
  /// **'Hakem de oynar. Kendi kanıtlarını inceleyemez; bunlar 48 saat sonra otomatik onaylanır.'**
  String get previewModeratorPlays;

  /// Screen title.
  ///
  /// In tr, this message translates to:
  /// **'Yeni düello'**
  String get wizardNew;

  /// Screen title.
  ///
  /// In tr, this message translates to:
  /// **'Düelloyu düzenle'**
  String get wizardEdit;

  /// Progress.
  ///
  /// In tr, this message translates to:
  /// **'Adım {step} / {count}: {title}'**
  String wizardStepOf(int step, int count, String title);

  /// Step.
  ///
  /// In tr, this message translates to:
  /// **'Temel bilgi'**
  String get wizardStepBasics;

  /// Step.
  ///
  /// In tr, this message translates to:
  /// **'Takvim ve saatler'**
  String get wizardStepSchedule;

  /// Step.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar ve ceza'**
  String get wizardStepRules;

  /// Step.
  ///
  /// In tr, this message translates to:
  /// **'Hakem ve davet'**
  String get wizardStepPeople;

  /// Step when nobody can be invited here.
  ///
  /// In tr, this message translates to:
  /// **'Hakem'**
  String get wizardStepModerator;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get wizardBack;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get wizardNext;

  /// Tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get wizardClose;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Yayınla'**
  String get wizardPublish;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Taslak olarak kaydet'**
  String get wizardSaveDraft;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Taslak kaydedildi.'**
  String get wizardDraftSaved;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Düello yayınlandı!'**
  String get wizardPublished;

  /// The answer to an earlier attempt got lost.
  ///
  /// In tr, this message translates to:
  /// **'Düello daha önce yayınlanmış, son değişikliklerin kaydedilmedi. Özetten düzenleyebilirsin.'**
  String get wizardAlreadyPublished;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler kaydedildi.'**
  String get wizardUpdated;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Değişikliklerden vazgeçilsin mi?'**
  String get wizardLeaveTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Girdiklerin kaydedilmeyecek.'**
  String get wizardLeaveBody;

  /// Dialog button.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get wizardLeave;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get fieldTitle;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (isteğe bağlı)'**
  String get fieldDescription;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get fieldCategory;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'En fazla oyuncu'**
  String get fieldMaxParticipants;

  /// Tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Azalt'**
  String get decrease;

  /// Tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Artır'**
  String get increase;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Sıklık'**
  String get fieldFrequency;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Haftada kaç gün?'**
  String get fieldTimesPerWeek;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Haftalar ilk günden sayılır, süre tam hafta olur.'**
  String get fieldWeeksHint;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'İlk gün'**
  String get fieldFirstDay;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Son gün'**
  String get fieldLastDay;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt başlangıcı'**
  String get fieldWindowStart;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt bitişi'**
  String get fieldWindowEnd;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar'**
  String get fieldRules;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Ne sayılır, fotoğrafta ne görünmeli?'**
  String get fieldRulesHint;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Ceza türü'**
  String get fieldPenalty;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırılan her kanıt için düşen puan'**
  String get fieldPoints;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal ceza'**
  String get fieldSocialText;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Ör. herkese kahve ısmarlar'**
  String get fieldSocialTextHint;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Hakem'**
  String get fieldModerator;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Hakem kanıtları inceler. Kabul edene kadar düello başlamaz.'**
  String get fieldModeratorHint;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Hakem ben olayım'**
  String get moderatorMe;

  /// Switch.
  ///
  /// In tr, this message translates to:
  /// **'Hakem de oynasın'**
  String get moderatorPlays;

  /// Warning.
  ///
  /// In tr, this message translates to:
  /// **'Hakem kendi kanıtlarını inceleyemez; bunlar 48 saat sonra otomatik onaylanır.'**
  String get moderatorPlaysWarning;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimle yalnızca hakem olursun, oynamazsın.'**
  String get moderatorMeNotPlaying;

  /// Section title.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlarını davet et'**
  String get fieldInvitees;

  /// Hint.
  ///
  /// In tr, this message translates to:
  /// **'Davetliler taslakta saklanmaz, yayınlarken seçilir.'**
  String get fieldInviteesDraft;

  /// Shown once that many are chosen.
  ///
  /// In tr, this message translates to:
  /// **'Tek seferde en fazla {count} kişi davet edebilirsin.'**
  String inviteesLimit(int count);

  /// Shown in the last step.
  ///
  /// In tr, this message translates to:
  /// **'Henüz arkadaşın yok'**
  String get noFriendsTitle;

  /// Shown in the last step.
  ///
  /// In tr, this message translates to:
  /// **'Hakem sen olabilir, sonra kodu paylaşabilirsin.'**
  String get noFriendsBody;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'En az {count} karakter yaz.'**
  String settingTooShort(int count);

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {count} karakter yazabilirsin.'**
  String settingTooLong(int count);

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'{min} ile {max} arasında olmalı.'**
  String settingRange(int min, int max);

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Bu saat dilimi desteklenmiyor, başka birini seç.'**
  String get settingUnknownZone;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Düello en erken yarın başlayabilir.'**
  String get settingTooEarly;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Düello en geç {count} gün sonra başlayabilir.'**
  String settingTooLate(int count);

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Süre {min}–{max} gün olmalı.'**
  String settingDays(int min, int max);

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık düello tam hafta sürmeli.'**
  String get settingFullWeeks;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş saati başlangıçtan sonra olmalı.'**
  String get settingWindowOrder;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Bir kategori seç.'**
  String get settingChooseCategory;

  /// Validation.
  ///
  /// In tr, this message translates to:
  /// **'Bir hakem seç.'**
  String get settingChooseModerator;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Kod geçersiz.'**
  String get errorInvalidCode;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Düello dolu.'**
  String get errorChallengeFull;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu düello artık katılıma veya değişikliğe açık değil.'**
  String get errorChallengeNotOpen;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Zaten bu düellodasın.'**
  String get errorAlreadyMember;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu düelloya yeniden katılamazsın.'**
  String get errorRemoved;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Önce hakemlik davetini yanıtla.'**
  String get errorUseModeratorInvite;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu davet artık geçerli değil.'**
  String get errorInviteNotFound;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Şartlar değişti, yeniden incele.'**
  String get errorTermsChanged;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişi artık davet edilemiyor.'**
  String get errorNotFriends;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Tarihler artık uygun değil, yeniden seç.'**
  String get errorInvalidDates;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayar kabul edilmedi, kontrol et.'**
  String get errorInvalidSettings;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategori artık kullanılmıyor, başka birini seç.'**
  String get errorCategoryInactive;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişi hakem olamıyor, başka birini seç.'**
  String get errorModeratorUnavailable;

  /// Check-in status.
  ///
  /// In tr, this message translates to:
  /// **'Hakem incelemesi bekleniyor'**
  String get checkInStatusInReview;

  /// Check-in status.
  ///
  /// In tr, this message translates to:
  /// **'Ek kanıt istendi'**
  String get checkInStatusMoreProof;

  /// Check-in status.
  ///
  /// In tr, this message translates to:
  /// **'Onaylandı'**
  String get checkInStatusApproved;

  /// Check-in status: nobody decided in time.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik onaylandı'**
  String get checkInStatusAutoApproved;

  /// Check-in status.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get checkInStatusRejected;

  /// Check-in status.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz inceleniyor'**
  String get checkInStatusAppealed;

  /// A day without a check-in.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt yok'**
  String get checkInStatusNone;

  /// The time is up; the scheduler decides soon.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçlanıyor'**
  String get checkInSettling;

  /// Remaining time.
  ///
  /// In tr, this message translates to:
  /// **'{time} kaldı'**
  String timeLeft(String time);

  /// A duration of a day or more.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün {hours} sa'**
  String durationDays(int days, int hours);

  /// A duration of an hour or more.
  ///
  /// In tr, this message translates to:
  /// **'{hours} sa {minutes} dk'**
  String durationHours(int hours, int minutes);

  /// A duration under an hour.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String durationMinutes(int minutes);

  /// Home section and card title.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get sectionToday;

  /// Home section: extra proof and appeals.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtını bekleyenler'**
  String get sectionNeedsAnswer;

  /// Home section of a moderator.
  ///
  /// In tr, this message translates to:
  /// **'İncelemen bekleniyor'**
  String get sectionReviews;

  /// Size of a review queue.
  ///
  /// In tr, this message translates to:
  /// **'{count} kanıt bekliyor'**
  String reviewsWaiting(int count);

  /// The check-in window opens later today.
  ///
  /// In tr, this message translates to:
  /// **'Saat {time} itibarıyla açılacak'**
  String todayOpensAt(String time);

  /// Today's card.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın hedefi tamam'**
  String get todayWeekComplete;

  /// Today's card.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün süresi doldu'**
  String get todayClosed;

  /// Today's card.
  ///
  /// In tr, this message translates to:
  /// **'İtirazın inceleniyor'**
  String get todayAppealed;

  /// Weekly target.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta {done} / {target}'**
  String weekProgress(int done, int target);

  /// Remaining time.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz için {time} kaldı'**
  String appealTimeLeft(String time);

  /// Section of the challenge summary.
  ///
  /// In tr, this message translates to:
  /// **'Günlerin'**
  String get calendarTitle;

  /// No description provided for @calendarShowAll.
  ///
  /// In tr, this message translates to:
  /// **'Bütün günler'**
  String get calendarShowAll;

  /// No description provided for @calendarShowLess.
  ///
  /// In tr, this message translates to:
  /// **'Daha az göster'**
  String get calendarShowLess;

  /// Calendar day.
  ///
  /// In tr, this message translates to:
  /// **'Gelecek'**
  String get dayUpcoming;

  /// Calendar day.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get dayToday;

  /// Calendar day.
  ///
  /// In tr, this message translates to:
  /// **'İncelemede'**
  String get dayInReview;

  /// Calendar day.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı'**
  String get dayApproved;

  /// Screen reader text of a calendar day.
  ///
  /// In tr, this message translates to:
  /// **'{day}: {state}'**
  String dayLabel(String day, String state);

  /// Challenge tab.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get challengeTabSummary;

  /// Challenge tab.
  ///
  /// In tr, this message translates to:
  /// **'Akış'**
  String get challengeTabFeed;

  /// Empty feed.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kanıt yok'**
  String get feedEmptyTitle;

  /// Empty feed.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilen kanıtlar burada görünür.'**
  String get feedEmptyBody;

  /// Title and button.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt yükle'**
  String get checkInAdd;

  /// Title and button.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtı düzenle'**
  String get checkInEdit;

  /// Title and button.
  ///
  /// In tr, this message translates to:
  /// **'Ek kanıt yükle'**
  String get checkInAddProof;

  /// Form section.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar'**
  String get checkInPhotos;

  /// Form hint.
  ///
  /// In tr, this message translates to:
  /// **'1–3 fotoğraf ekle.'**
  String get checkInPhotosHint;

  /// Empty form.
  ///
  /// In tr, this message translates to:
  /// **'İlk fotoğrafını ekle'**
  String get checkInFirstPhoto;

  /// Extra proof form.
  ///
  /// In tr, this message translates to:
  /// **'Önceki fotoğrafların değişmez, bunlar onlara eklenir.'**
  String get checkInOldPhotosStay;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get checkInNote;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Not (isteğe bağlı)'**
  String get checkInNoteOptional;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get checkInSend;

  /// Progress after the upload.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor…'**
  String get checkInSending;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtın gönderildi.'**
  String get checkInSent;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtın güncellendi.'**
  String get checkInEdited;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Ek kanıtın gönderildi.'**
  String get checkInProofSent;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Göndermeden çıkılsın mı?'**
  String get checkInLeaveTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Eklediğin fotoğraflar ve not saklanmaz.'**
  String get checkInLeaveBody;

  /// Why nothing can be sent now.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt saatleri {window}'**
  String checkInWindowIs(String window);

  /// Screen title.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt'**
  String get checkInTitle;

  /// Whose check-in, and of which day.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {day}'**
  String checkInOf(String name, String day);

  /// Deleted, or no access.
  ///
  /// In tr, this message translates to:
  /// **'Bu kanıt artık yok'**
  String get checkInGone;

  /// Section.
  ///
  /// In tr, this message translates to:
  /// **'Karar geçmişi'**
  String get checkInHistory;

  /// Rejected, and no appeal is possible.
  ///
  /// In tr, this message translates to:
  /// **'Bu sonuç kesin.'**
  String get checkInFinal;

  /// Label on a photo.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden'**
  String get photoFromGallery;

  /// Screen reader text.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {day} kanıtı, fotoğraf {index} / {count}'**
  String photoLabel(String name, String day, int index, int count);

  /// In place of a photo.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf açılamadı.'**
  String get photoFailed;

  /// Screen reader hint of a photo.
  ///
  /// In tr, this message translates to:
  /// **'Büyüt'**
  String get photoEnlarge;

  /// Menu and button.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtı sil'**
  String get checkInDelete;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt silinsin mi?'**
  String get checkInDeleteTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt saatleri bitmeden yenisini gönderebilirsin.'**
  String get checkInDeleteBody;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt silindi.'**
  String get checkInDeleted;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz et'**
  String get checkInAppeal;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Karara itiraz et'**
  String get checkInAppealTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca bir kez itiraz edebilirsin. Neden kabul edilmesi gerektiğini yaz.'**
  String get checkInAppealBody;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'İtirazın gönderildi.'**
  String get checkInAppealed;

  /// Section.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz gerekçesi'**
  String get checkInAppealReason;

  /// Menu.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtı bildir'**
  String get checkInReport;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Sorunu kısaca anlat. Kanıtın sahibine haber verilmez.'**
  String get checkInReportBody;

  /// Button of the moderator.
  ///
  /// In tr, this message translates to:
  /// **'İncele'**
  String get checkInReview;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'Hakem onayladı'**
  String get decisionApprove;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'Hakem reddetti'**
  String get decisionReject;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'Hakem ek kanıt istedi'**
  String get decisionMoreProof;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu itiraz etti'**
  String get decisionAppeal;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz kabul edildi'**
  String get decisionAppealApprove;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz reddedildi'**
  String get decisionAppealReject;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca otomatik onaylandı'**
  String get decisionAutoApprove;

  /// Log entry.
  ///
  /// In tr, this message translates to:
  /// **'Ek kanıt süresi dolunca reddedildi'**
  String get decisionAutoReject;

  /// Screen title and button.
  ///
  /// In tr, this message translates to:
  /// **'İncelemeler'**
  String get queueTitle;

  /// Empty queue.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen kanıt yok 🎉'**
  String get queueEmpty;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Düelloya dön'**
  String get queueBack;

  /// Instead of the queue.
  ///
  /// In tr, this message translates to:
  /// **'Bu düellonun hakemi değilsin'**
  String get queueNotModerator;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get reviewApprove;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get reviewReject;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Ek kanıt iste'**
  String get reviewMoreProof;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'İtirazı kabul et'**
  String get reviewAppealApprove;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'İtirazı reddet'**
  String get reviewAppealReject;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt reddedilsin mi?'**
  String get reviewRejectTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu gerekçeni görür. Kararın geri alınamaz.'**
  String get reviewRejectBody;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Ek kanıt istensin mi?'**
  String get reviewMoreProofTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncunun 12 saati olur. Bunu bir kanıt için bir kez isteyebilirsin.'**
  String get reviewMoreProofBody;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'İtiraz reddedilsin mi?'**
  String get reviewAppealRejectTitle;

  /// Dialog.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç kesinleşir ve oyuncu gerekçeni görür.'**
  String get reviewAppealRejectBody;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Gerekçe'**
  String get reviewReason;

  /// Field label.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (isteğe bağlı)'**
  String get reviewReasonOptional;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Kararın kaydedildi.'**
  String get reviewDone;

  /// Notice for the owner.
  ///
  /// In tr, this message translates to:
  /// **'Düellonun hakemi yok'**
  String get moderatorGoneTitle;

  /// Notice for the owner.
  ///
  /// In tr, this message translates to:
  /// **'Hakem artık düelloda değil. Yeni bir hakem gelene kadar kanıtlar 48 saat sonra otomatik onaylanır.'**
  String get moderatorGoneBody;

  /// Notice for the owner.
  ///
  /// In tr, this message translates to:
  /// **'Hakemlik davetine yanıt bekleniyor. Kabul edilene kadar kanıtlar 48 saat sonra otomatik onaylanır.'**
  String get moderatorAskedBody;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Başka birini çağır'**
  String get moderatorAskAnother;

  /// Sheet.
  ///
  /// In tr, this message translates to:
  /// **'Yeni hakem bu düelloda oynayamaz.'**
  String get moderatorPickBody;

  /// Empty sheet.
  ///
  /// In tr, this message translates to:
  /// **'Çağırabileceğin arkadaşın yok'**
  String get moderatorNobodyTitle;

  /// Empty sheet.
  ///
  /// In tr, this message translates to:
  /// **'Düelloda yer almış kişiler hakem olamaz.'**
  String get moderatorNobodyBody;

  /// The server has no categories.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kategori yok'**
  String get categoriesEmpty;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Şu an kanıt saatleri dışındasın.'**
  String get errorWindowClosed;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Gün değişti. Kontrol edip yeniden gönder.'**
  String get errorDayChanged;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu düello şu an kanıt kabul etmiyor.'**
  String get errorChallengeNotActive;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün kanıtını zaten gönderdin.'**
  String get errorAlreadySubmitted;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın hedefini tamamladın.'**
  String get errorWeekComplete;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf yüklenemedi, yeniden dene.'**
  String get errorPhotoMissing;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu düelloda yalnızca kamerayla çekilen fotoğraf geçerli.'**
  String get errorCameraRequired;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu düelloda not yazmak zorunlu.'**
  String get errorNoteRequired;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafları ve notu kontrol et.'**
  String get errorInvalidContent;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt bu arada değişti, yeniden bak.'**
  String get errorCheckInChanged;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu kanıt sonuçlandı veya artık değiştirilemez.'**
  String get errorCheckInClosed;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu.'**
  String get errorDeadlinePassed;

  /// How many photos a check-in has.
  ///
  /// In tr, this message translates to:
  /// **'{count} fotoğraf'**
  String photoCount(int count);

  /// A reason that is too short.
  ///
  /// In tr, this message translates to:
  /// **'En az {min} karakter yaz.'**
  String reasonTooShort(int min);

  /// A note or reason that is too long.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {max} karakter yazabilirsin.'**
  String textTooLong(int max);

  /// Form error.
  ///
  /// In tr, this message translates to:
  /// **'En az bir fotoğraf ekle.'**
  String get checkInPhotoRequired;

  /// Position in the photos of a check-in.
  ///
  /// In tr, this message translates to:
  /// **'{index} / {count}'**
  String photoIndex(int index, int count);

  /// Button after a check-in disappeared.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki kanıt'**
  String get reviewNext;

  /// A day the server recorded as missed.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırıldı'**
  String get checkInStatusMissed;

  /// modules/leaderboard-penalties §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu ceza artık yok'**
  String get errorPenaltyNotFound;

  /// §11.
  ///
  /// In tr, this message translates to:
  /// **'Bu ceza sonuçlandı veya artık değiştirilemez'**
  String get errorPenaltyClosed;

  /// Challenge tab.
  ///
  /// In tr, this message translates to:
  /// **'Liderlik'**
  String get challengeTabLeaderboard;

  /// After the last day, before the result (D14).
  ///
  /// In tr, this message translates to:
  /// **'Sonuçlar kesinleşiyor'**
  String get resultsSettling;

  /// Result card and winner rows.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Kazanan} other{Kazananlar}}'**
  String winnerTitle(int count);

  /// Result card.
  ///
  /// In tr, this message translates to:
  /// **'Kazanan yok'**
  String get noWinner;

  /// Above the leaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Henüz sonuçlanan kanıt yok'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardPlayer.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu'**
  String get leaderboardPlayer;

  /// Read for a leaderboard row.
  ///
  /// In tr, this message translates to:
  /// **'{rank}. sıra'**
  String rankLabel(int rank);

  /// Score of a player.
  ///
  /// In tr, this message translates to:
  /// **'{points} puan'**
  String scorePoints(int points);

  /// Streak of a daily challenge.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün seri'**
  String streakDays(int count);

  /// Streak of a weekly challenge.
  ///
  /// In tr, this message translates to:
  /// **'{count} hafta seri'**
  String streakWeeks(int count);

  /// Penalties of a player.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{ceza yok} other{{count} ceza}}'**
  String penaltyTotal(int count);

  /// What one result was worth, with its sign.
  ///
  /// In tr, this message translates to:
  /// **'Puan: {points}'**
  String checkInPoints(String points);

  /// Screen title and the button that opens it.
  ///
  /// In tr, this message translates to:
  /// **'Cezalar'**
  String get penaltiesTitle;

  /// docs/05 M2.
  ///
  /// In tr, this message translates to:
  /// **'Temiz sicil! Bu düelloda ceza yok.'**
  String get penaltiesEmpty;

  /// Why a penalty was given.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırılan gün'**
  String get penaltyReasonMissed;

  /// Why a penalty was given.
  ///
  /// In tr, this message translates to:
  /// **'Reddedilen kanıt'**
  String get penaltyReasonRejected;

  /// Penalty state.
  ///
  /// In tr, this message translates to:
  /// **'Puandan düşüldü'**
  String get penaltyStatusApplied;

  /// Penalty state.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt bekleniyor'**
  String get penaltyStatusPending;

  /// Penalty state.
  ///
  /// In tr, this message translates to:
  /// **'Hakem bakıyor'**
  String get penaltyStatusProofSubmitted;

  /// Penalty state.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get penaltyStatusCompleted;

  /// Penalty state.
  ///
  /// In tr, this message translates to:
  /// **'Affedildi'**
  String get penaltyStatusWaived;

  /// The social task of a penalty.
  ///
  /// In tr, this message translates to:
  /// **'Görev: {task}'**
  String penaltyTask(String task);

  /// Under a waived penalty.
  ///
  /// In tr, this message translates to:
  /// **'Affetme gerekçesi: {reason}'**
  String penaltyWaiveReason(String reason);

  /// Button on an own penalty.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt gönder'**
  String get penaltySendProof;

  /// Moderator button.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get penaltyComplete;

  /// Moderator button.
  ///
  /// In tr, this message translates to:
  /// **'Affet'**
  String get penaltyWaive;

  /// Confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Ceza tamamlandı mı?'**
  String get penaltyCompleteTitle;

  /// Confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Görev yapılmış sayılır ve ceza kapanır. Bu geri alınamaz.'**
  String get penaltyCompleteBody;

  /// Title of the reason dialog.
  ///
  /// In tr, this message translates to:
  /// **'Ceza affedilsin mi?'**
  String get penaltyWaiveTitle;

  /// BR-21.
  ///
  /// In tr, this message translates to:
  /// **'Ceza puanı geri gelir; kaçırma veya retten düşen 5 puan kalır.'**
  String get penaltyWaivePointsBody;

  /// BR-21.
  ///
  /// In tr, this message translates to:
  /// **'Görev kapanır. Puan ve sıralama değişmez.'**
  String get penaltyWaiveTaskBody;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Ceza tamamlandı olarak işaretlendi'**
  String get penaltyCompleted;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Ceza affedildi'**
  String get penaltyWaived;

  /// Screen title.
  ///
  /// In tr, this message translates to:
  /// **'Ceza kanıtı'**
  String get penaltyProofTitle;

  /// Snack bar.
  ///
  /// In tr, this message translates to:
  /// **'Ceza kanıtın gönderildi'**
  String get penaltyProofSent;

  /// Before leaving the proof form.
  ///
  /// In tr, this message translates to:
  /// **'Eklediğin fotoğraflar saklanmaz.'**
  String get penaltyProofLeaveBody;

  /// Instead of the proof form.
  ///
  /// In tr, this message translates to:
  /// **'Bu ceza sana ait değil'**
  String get penaltyNotYours;

  /// Instead of the proof form.
  ///
  /// In tr, this message translates to:
  /// **'Düello donduruldu; şu an kanıt gönderilemez'**
  String get penaltyFrozen;

  /// Screen reader text of a penalty photo.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {day} ceza kanıtı, fotoğraf {index} / {count}'**
  String penaltyPhotoLabel(String name, String day, int index, int count);

  /// On a profile.
  ///
  /// In tr, this message translates to:
  /// **'Genel seri (gün)'**
  String get globalStreak;

  /// Section below a check-in.
  ///
  /// In tr, this message translates to:
  /// **'Yorumlar'**
  String get commentsTitle;

  /// Label of the input.
  ///
  /// In tr, this message translates to:
  /// **'Yorum yaz'**
  String get commentHint;

  /// Button next to the input.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get commentSend;

  /// Button; puts the cursor into the input.
  ///
  /// In tr, this message translates to:
  /// **'İlk yorumu sen yaz'**
  String get commentsEmpty;

  /// Empty, where nobody can write any more.
  ///
  /// In tr, this message translates to:
  /// **'Yorum yok'**
  String get commentsNone;

  /// Instead of the input.
  ///
  /// In tr, this message translates to:
  /// **'Bu düelloda artık yorum yazılamaz'**
  String get commentsClosed;

  /// Button below the list.
  ///
  /// In tr, this message translates to:
  /// **'Daha eski yorumlar'**
  String get commentsOlder;

  /// Tooltip of the menu of one comment.
  ///
  /// In tr, this message translates to:
  /// **'Yorum işlemleri: {name}'**
  String commentMenu(String name);

  /// Menu.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu sil'**
  String get commentDelete;

  /// Asks before deleting.
  ///
  /// In tr, this message translates to:
  /// **'Yorum herkes için kaybolur. Bu işlem geri alınamaz.'**
  String get commentDeleteBody;

  /// Menu of the moderator.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu gizle'**
  String get commentHide;

  /// Asks before hiding.
  ///
  /// In tr, this message translates to:
  /// **'Yorum bütün üyeler için kaybolur. Bu işlem geri alınamaz.'**
  String get commentHideBody;

  /// Confirms hiding.
  ///
  /// In tr, this message translates to:
  /// **'Gizle'**
  String get commentHideAction;

  /// Menu and title of the dialog.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu bildir'**
  String get commentReport;

  /// Report dialog.
  ///
  /// In tr, this message translates to:
  /// **'Sorunu kısaca anlat. Yorumu yazana haber verilmez.'**
  String get commentReportBody;

  /// Screen reader text in the feed.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} yorum}}'**
  String commentCount(int count);

  /// Screen reader text in the feed.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} tepki}}'**
  String reactionCount(int count);

  /// Screen reader text of a reaction button.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {count, plural, other{{count} kişi}}'**
  String reactionLabel(String name, int count);

  /// Reaction.
  ///
  /// In tr, this message translates to:
  /// **'Alev'**
  String get reactionFire;

  /// Reaction.
  ///
  /// In tr, this message translates to:
  /// **'Alkış'**
  String get reactionClap;

  /// Reaction.
  ///
  /// In tr, this message translates to:
  /// **'Güçlü'**
  String get reactionStrong;

  /// Reaction.
  ///
  /// In tr, this message translates to:
  /// **'Kahkaha'**
  String get reactionLaugh;

  /// Reaction.
  ///
  /// In tr, this message translates to:
  /// **'Şaşkın'**
  String get reactionWow;

  /// Section on a profile.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get badgesTitle;

  /// State of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kazanılmadı'**
  String get badgeNotEarned;

  /// Tier of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Bronz'**
  String get badgeTierBronze;

  /// Tier of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Gümüş'**
  String get badgeTierSilver;

  /// Tier of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get badgeTierGold;

  /// How often a badge was earned.
  ///
  /// In tr, this message translates to:
  /// **'×{count}'**
  String badgeTimes(int count);

  /// Badge details and screen reader.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} kez kazanıldı}}'**
  String badgeEarnedTimes(int count);

  /// Badge details.
  ///
  /// In tr, this message translates to:
  /// **'Son kazanma: {date}'**
  String badgeLastEarned(String date);

  /// Button of a dialog that only tells something.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// App bar title (S21) and tooltip of the bell.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notificationsTitle;

  /// Tooltip and screen reader label of the bell; the count may be 99+.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler, {count} okunmamış'**
  String notificationsUnread(String count);

  /// App bar action.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü okundu yap'**
  String get notificationsReadAll;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Her şey sessiz'**
  String get notificationsEmptyTitle;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşların ve düelloların hakkındaki haberler burada görünür.'**
  String get notificationsEmptyBody;

  /// Button at the end of the list.
  ///
  /// In tr, this message translates to:
  /// **'Daha eski bildirimler'**
  String get notificationsOlder;

  /// Screen reader: before an unread notification.
  ///
  /// In tr, this message translates to:
  /// **'Okunmadı'**
  String get notificationUnread;

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{name} sana arkadaşlık isteği gönderdi'**
  String notificationFriendRequest(String name);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{name} arkadaşlık isteğini kabul etti'**
  String notificationFriendAccepted(String name);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni {title} düellosuna davet etti'**
  String notificationChallengeInvite(String name, String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {title} için hakem olmanı istiyor'**
  String notificationModeratorInvite(String name, String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} başladı'**
  String notificationStarted(String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} bitti, sonuçlara bak'**
  String notificationEnded(String title);

  /// Notification: cancelled by the owner.
  ///
  /// In tr, this message translates to:
  /// **'{title} iptal edildi'**
  String notificationCancelled(String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} iptal edildi: başlangıçta kabul etmiş bir hakem yoktu'**
  String notificationCancelledModerator(String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} iptal edildi: başlangıçta en az iki oyuncu yoktu'**
  String notificationCancelledPlayers(String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} iptal edildi: sahibi hesabını sildi'**
  String notificationCancelledOwner(String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} düellosunun şartları değişti'**
  String notificationTermsChanged(String title);

  /// Notification for the moderator.
  ///
  /// In tr, this message translates to:
  /// **'{title}: {count, plural, other{{count} kanıt incelemeni bekliyor}}'**
  String notificationReviewPending(String title, int count);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{day} kanıtın onaylandı'**
  String notificationApproved(String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{day} kanıtın, inceleme süresi dolunca otomatik onaylandı'**
  String notificationAutoApproved(String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'İtirazın kabul edildi, {day} kanıtın onaylandı'**
  String notificationAppealApproved(String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{day} kanıtın reddedildi. İtiraz edebilirsin'**
  String notificationRejected(String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{day} kanıtın, ek fotoğraf süresi dolduğu için reddedildi. İtiraz edebilirsin'**
  String notificationAutoRejected(String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'İtirazın reddedildi, {day} kanıtı için karar kesin'**
  String notificationAppealRejected(String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{day} kanıtın için ek fotoğraf istendi'**
  String notificationMoreProof(String day);

  /// Notification; what is penaltyPoints, penaltyTask or both.
  ///
  /// In tr, this message translates to:
  /// **'{title}: {day} için ceza aldın ({what})'**
  String notificationPenalty(String title, String day, String what);

  /// Part of notificationPenalty.
  ///
  /// In tr, this message translates to:
  /// **'−{points} puan'**
  String notificationPenaltyPoints(int points);

  /// Part of notificationPenalty: the penalty is something to do.
  ///
  /// In tr, this message translates to:
  /// **'görev'**
  String get notificationPenaltyTask;

  /// Part of notificationPenalty.
  ///
  /// In tr, this message translates to:
  /// **'−{points} puan ve görev'**
  String notificationPenaltyBoth(int points);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title}: {day} cezan affedildi'**
  String notificationPenaltyWaived(String title, String day);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{name} kanıtına yorum yaptı'**
  String notificationComment(String name);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{badge} rozetini kazandın'**
  String notificationBadge(String badge);

  /// How long ago: under a minute.
  ///
  /// In tr, this message translates to:
  /// **'az önce'**
  String get timeJustNow;

  /// How long ago.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} dakika önce}}'**
  String timeMinutesAgo(int count);

  /// How long ago.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} saat önce}}'**
  String timeHoursAgo(int count);

  /// How long ago.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} gün önce}}'**
  String timeDaysAgo(int count);

  /// Why a challenge was cancelled: its owner was banned.
  ///
  /// In tr, this message translates to:
  /// **'Bu düello yönetim tarafından iptal edildi.'**
  String get cancelReasonModeration;

  /// Check-in history: an admin removed the content.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim kaldırdı'**
  String get decisionRemove;

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{title} yönetim tarafından iptal edildi'**
  String notificationCancelledModeration(String title);

  /// Notification.
  ///
  /// In tr, this message translates to:
  /// **'{day} kanıtın kurallara aykırı olduğu için kaldırıldı'**
  String notificationRemoved(String day);

  /// Notification. The reason was written by an admin.
  ///
  /// In tr, this message translates to:
  /// **'Yönetimden uyarı: {reason}'**
  String notificationWarning(String reason);

  /// Notification. Does not say what came of it.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimini inceledik. Teşekkürler'**
  String get notificationReportReviewed;

  /// The reported content or account was deleted.
  ///
  /// In tr, this message translates to:
  /// **'Bu içerik artık yok'**
  String get errorTargetNotFound;

  /// The player changed the check-in while the admin looked at it.
  ///
  /// In tr, this message translates to:
  /// **'İçerik değişti, yeniden incele'**
  String get errorContentChanged;

  /// Admins cannot be warned or blocked.
  ///
  /// In tr, this message translates to:
  /// **'Önce admin yetkisini al'**
  String get errorTargetIsAdmin;

  /// Somebody else decided about the account or content meanwhile.
  ///
  /// In tr, this message translates to:
  /// **'Durum değişti'**
  String get errorStateChanged;

  /// The server refused an input of the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Seçimini ve gerekçeyi kontrol et'**
  String get errorInvalidDecision;

  /// Why the own account is blocked, written by an admin.
  ///
  /// In tr, this message translates to:
  /// **'Neden: {reason}'**
  String blockedReason(String reason);

  /// When the suspension ends; it may take some minutes longer.
  ///
  /// In tr, this message translates to:
  /// **'{time} tarihinden sonra yeniden kullanabilirsin.'**
  String blockedUntil(String time);

  /// S23. Title of the admin panel and its row in the settings.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim'**
  String get adminTitle;

  /// Snackbar after somebody without the role was sent to the home screen.
  ///
  /// In tr, this message translates to:
  /// **'Bu sayfayı yalnızca adminler açabilir'**
  String get adminOnly;

  /// S23. The queue of reports.
  ///
  /// In tr, this message translates to:
  /// **'Raporlar'**
  String get adminReports;

  /// S25.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcılar'**
  String get adminUsers;

  /// S24.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get adminCategories;

  /// S24.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get adminBadges;

  /// Below a number on the panel.
  ///
  /// In tr, this message translates to:
  /// **'Açık rapor'**
  String get adminCountReports;

  /// Below a number on the panel.
  ///
  /// In tr, this message translates to:
  /// **'Askıdaki hesap'**
  String get adminCountSuspended;

  /// Below a number on the panel.
  ///
  /// In tr, this message translates to:
  /// **'Yasaklı hesap'**
  String get adminCountBanned;

  /// Below a number on the panel.
  ///
  /// In tr, this message translates to:
  /// **'Aktif düello'**
  String get adminCountChallenges;

  /// Empty queue.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen rapor yok'**
  String get adminReportsEmpty;

  /// Button below the queue.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla rapor'**
  String get adminReportsMore;

  /// Kind of a report.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı bildirimi'**
  String get adminTargetUser;

  /// Kind of a report.
  ///
  /// In tr, this message translates to:
  /// **'Kanıt bildirimi'**
  String get adminTargetCheckIn;

  /// Kind of a report.
  ///
  /// In tr, this message translates to:
  /// **'Yorum bildirimi'**
  String get adminTargetComment;

  /// Section of a report.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim nedeni'**
  String get adminReportReason;

  /// How many open reports have the same target; one decision closes them all.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Tek açık rapor} other{Bu içerik hakkında {count} açık rapor var}}'**
  String adminReportCount(int count);

  /// Shown instead of the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Bu rapor kapatıldı'**
  String get adminReportClosed;

  /// Empty state.
  ///
  /// In tr, this message translates to:
  /// **'Rapor bulunamadı'**
  String get adminReportGone;

  /// Section of a report.
  ///
  /// In tr, this message translates to:
  /// **'Bildirilen içerik'**
  String get adminContent;

  /// The reported content was deleted.
  ///
  /// In tr, this message translates to:
  /// **'Bu içerik artık yok'**
  String get adminContentGone;

  /// A check-in without content, e.g. after an admin removed it.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ve not yok'**
  String get adminContentEmpty;

  /// A photo is newer than the report.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimden sonra fotoğraf değişti'**
  String get adminPhotoChanged;

  /// On a blurred photo that was reported.
  ///
  /// In tr, this message translates to:
  /// **'Görmek için dokun'**
  String get adminReveal;

  /// State of a comment.
  ///
  /// In tr, this message translates to:
  /// **'Bu yorum gizli'**
  String get adminCommentHidden;

  /// State of a comment.
  ///
  /// In tr, this message translates to:
  /// **'Bu yorumu yazan kişi sildi'**
  String get adminCommentDeleted;

  /// Section of a report: whoever wrote the content.
  ///
  /// In tr, this message translates to:
  /// **'İlgili kişi'**
  String get adminSubject;

  /// The account of whoever wrote the content was deleted.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesap artık yok'**
  String get adminSubjectGone;

  /// Section with the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Karar'**
  String get adminDecision;

  /// Instead of the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Kendin hakkında karar veremezsin. Başka bir admin bakmalı.'**
  String get adminOwnSubject;

  /// In the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişi admin. Hesap işlemi için önce admin yetkisini al.'**
  String get adminSubjectIsAdmin;

  /// Group of choices in the decision form.
  ///
  /// In tr, this message translates to:
  /// **'İçerik'**
  String get adminContentAction;

  /// Group of choices in the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get adminAccountAction;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'İçeriğe dokunma'**
  String get adminKeepContent;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafları ve notu kaldır'**
  String get adminRemoveCheckIn;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu gizle'**
  String get adminRemoveComment;

  /// Choice and button.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu geri aç'**
  String get adminRestoreComment;

  /// Choice: photo, bio and display name go.
  ///
  /// In tr, this message translates to:
  /// **'Profili temizle'**
  String get adminCleanProfile;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Hesaba dokunma'**
  String get adminLeaveAccount;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Uyar'**
  String get adminWarn;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Askıya al'**
  String get adminSuspend;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Yasakla'**
  String get adminBan;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Engeli kaldır'**
  String get adminReinstate;

  /// Length of a suspension.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String adminDays(int days);

  /// Field of the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Gerekçe'**
  String get adminReason;

  /// Helper text of the reason.
  ///
  /// In tr, this message translates to:
  /// **'Kişi bu gerekçeyi görür'**
  String get adminReasonShown;

  /// Helper text of the reason.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca adminler görür'**
  String get adminReasonHidden;

  /// Button: closes the report without doing anything.
  ///
  /// In tr, this message translates to:
  /// **'Raporu geçersiz say'**
  String get adminDismiss;

  /// Button of the decision form.
  ///
  /// In tr, this message translates to:
  /// **'Kararı uygula'**
  String get adminApply;

  /// Title of the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Karar uygulansın mı?'**
  String get adminApplyTitle;

  /// In the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar kalıcı silinir. Düello sürüyorsa kanıt reddedilmiş sayılır.'**
  String get adminConfirmRemoveCheckIn;

  /// In the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Yorum gizlenir. Kişinin sayfasından geri açabilirsin.'**
  String get adminConfirmRemoveComment;

  /// In the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ve biyografi kalıcı silinir, görünen ad kullanıcı adına döner.'**
  String get adminConfirmCleanProfile;

  /// In the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Hesap {days} gün kapalı kalır. Kişi düellolarında kalır, yükleyemediği günler kaçırılmış sayılır.'**
  String adminConfirmSuspend(int days);

  /// In the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Hesap süresiz kapanır ve kişi düellolarından çıkar. Engel kalksa da düellolarına dönmez.'**
  String get adminConfirmBan;

  /// In the confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Hesap hemen yeniden açılır.'**
  String get adminConfirmReinstate;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Karar uygulandı'**
  String get adminDone;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Rapor kapatıldı'**
  String get adminDismissed;

  /// State of an account.
  ///
  /// In tr, this message translates to:
  /// **'Hesap açık'**
  String get adminStatusActive;

  /// State of an account.
  ///
  /// In tr, this message translates to:
  /// **'Askıda'**
  String get adminStatusSuspended;

  /// State of an account.
  ///
  /// In tr, this message translates to:
  /// **'Askıda, bitiş: {time}'**
  String adminStatusSuspendedUntil(String time);

  /// State of an account.
  ///
  /// In tr, this message translates to:
  /// **'Yasaklı'**
  String get adminStatusBanned;

  /// Role of an account.
  ///
  /// In tr, this message translates to:
  /// **'Admin'**
  String get adminRole;

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Admin yap'**
  String get adminGrant;

  /// Confirmation.
  ///
  /// In tr, this message translates to:
  /// **'{name} raporlara bakabilecek, hesapları kapatabilecek ve başkalarını admin yapabilecek.'**
  String adminGrantBody(String name);

  /// Button.
  ///
  /// In tr, this message translates to:
  /// **'Admin yetkisini al'**
  String get adminRevoke;

  /// Confirmation.
  ///
  /// In tr, this message translates to:
  /// **'{name} artık yönetim ekranlarını açamayacak.'**
  String adminRevokeBody(String name);

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Yetki değişti'**
  String get adminRoleChanged;

  /// Section of the page of a user.
  ///
  /// In tr, this message translates to:
  /// **'Gizlenmiş yorumlar'**
  String get adminHiddenComments;

  /// Empty section.
  ///
  /// In tr, this message translates to:
  /// **'Gizlenmiş yorum yok'**
  String get adminNoHiddenComments;

  /// Below a hidden comment.
  ///
  /// In tr, this message translates to:
  /// **'Ait olduğu kanıt silindiği için geri açılamaz'**
  String get adminCannotRestore;

  /// Section of the page of a user.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get adminHistory;

  /// Empty section.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yok'**
  String get adminNoHistory;

  /// Button below the history.
  ///
  /// In tr, this message translates to:
  /// **'Daha eski kayıtlar'**
  String get adminHistoryMore;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Uyarıldı'**
  String get adminDidWarn;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün askıya alındı'**
  String adminDidSuspend(int days);

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Yasaklandı'**
  String get adminDidBan;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Engeli kaldırıldı'**
  String get adminDidReinstate;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Admin yapıldı'**
  String get adminDidGrant;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Admin yetkisi alındı'**
  String get adminDidRevoke;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtı kaldırıldı'**
  String get adminDidRemoveCheckIn;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu gizlendi'**
  String get adminDidRemoveComment;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu geri açıldı'**
  String get adminDidRestoreComment;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Profili temizlendi'**
  String get adminDidCleanProfile;

  /// Entry of the history.
  ///
  /// In tr, this message translates to:
  /// **'Hakkındaki rapor geçersiz bulundu'**
  String get adminDidDismiss;

  /// S24, empty list.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok'**
  String get adminCatalogEmpty;

  /// S24, button and title.
  ///
  /// In tr, this message translates to:
  /// **'Kategori ekle'**
  String get adminAddCategory;

  /// S24, button and title.
  ///
  /// In tr, this message translates to:
  /// **'Rozet ekle'**
  String get adminAddBadge;

  /// S24, title.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriyi düzenle'**
  String get adminEditCategory;

  /// S24, title.
  ///
  /// In tr, this message translates to:
  /// **'Rozeti düzenle'**
  String get adminEditBadge;

  /// S24, a category or badge that is switched off.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get adminOff;

  /// S24, unknown slug.
  ///
  /// In tr, this message translates to:
  /// **'Böyle bir kayıt yok'**
  String get adminRecordGone;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Kısa ad (slug)'**
  String get adminSlug;

  /// S24, below the slug.
  ///
  /// In tr, this message translates to:
  /// **'Küçük harf, rakam ve tire. Sonradan değişmez.'**
  String get adminSlugHint;

  /// S24, field error.
  ///
  /// In tr, this message translates to:
  /// **'2–40 küçük harf, rakam veya tire kullan. \"new\" olamaz.'**
  String get adminSlugInvalid;

  /// S24, field error.
  ///
  /// In tr, this message translates to:
  /// **'Bu kısa ad kullanılıyor.'**
  String get adminSlugTaken;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Ad (Türkçe)'**
  String get adminNameTr;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Ad (İngilizce)'**
  String get adminNameEn;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (Türkçe)'**
  String get adminDescriptionTr;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (İngilizce)'**
  String get adminDescriptionEn;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'İkon'**
  String get adminIcon;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get adminColor;

  /// S24, error when no icon or color is chosen.
  ///
  /// In tr, this message translates to:
  /// **'Birini seç.'**
  String get adminChooseOne;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Sıra'**
  String get adminOrder;

  /// S24, below the order.
  ///
  /// In tr, this message translates to:
  /// **'Küçük sayı önce görünür.'**
  String get adminOrderHint;

  /// S24, field error.
  ///
  /// In tr, this message translates to:
  /// **'0 veya daha büyük bir sayı yaz.'**
  String get adminOrderInvalid;

  /// S24, switch.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get adminActive;

  /// S24, below the switch (BR-22).
  ///
  /// In tr, this message translates to:
  /// **'Kapalı kategori yeni düellolarda seçilemez. Yayınlanmış düellolar etkilenmez.'**
  String get adminCategoryOffHint;

  /// S24, below the switch (BR-22).
  ///
  /// In tr, this message translates to:
  /// **'Kapalı rozet dağıtılmaz. Kazananlarda kalır.'**
  String get adminBadgeOffHint;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Seviye'**
  String get adminTier;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Koşul'**
  String get adminCriteria;

  /// S24, below the condition (BR-23).
  ///
  /// In tr, this message translates to:
  /// **'Koşul ve eşik sonradan değişmez. Farklı koşul için yeni rozet aç.'**
  String get adminCriteriaHint;

  /// S24, condition of a badge.
  ///
  /// In tr, this message translates to:
  /// **'En uzun genel seri (gün)'**
  String get adminCriteriaStreak;

  /// S24, condition of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan düello'**
  String get adminCriteriaCompleted;

  /// S24, condition of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Kusursuz düello'**
  String get adminCriteriaPerfect;

  /// S24, condition of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Kazanılan düello'**
  String get adminCriteriaWins;

  /// S24, condition of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Hakemlik yapılan düello'**
  String get adminCriteriaModerated;

  /// S24, condition of a badge.
  ///
  /// In tr, this message translates to:
  /// **'Bu sürümün tanımadığı bir koşul'**
  String get adminCriteriaUnknown;

  /// S24, field.
  ///
  /// In tr, this message translates to:
  /// **'Eşik'**
  String get adminThreshold;

  /// S24, field error.
  ///
  /// In tr, this message translates to:
  /// **'1 ile {max} arasında bir sayı yaz.'**
  String adminThresholdInvalid(int max);

  /// S24, condition of a badge with its threshold.
  ///
  /// In tr, this message translates to:
  /// **'{criteria}: {threshold}'**
  String adminCriteriaValue(String criteria, int threshold);

  /// S24, snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi.'**
  String get adminSaved;

  /// S24, label of an icon to choose, by its stored name.
  ///
  /// In tr, this message translates to:
  /// **'{icon, select, fitness_center{Halter} directions_walk{Yürüyen kişi} directions_run{Koşan kişi} directions_bike{Bisikletli} menu_book{Kitap} alarm{Çalar saat} bedtime{Ay} restaurant{Çatal bıçak} water_drop{Su damlası} school{Mezuniyet kepi} self_improvement{Meditasyon} music_note{Nota} savings{Kumbara} category{Şekiller} flag{Bayrak} local_fire_department{Alev} whatshot{Büyük alev} verified{Onay işareti} emoji_events{Kupa} gavel{Tokmak} star{Yıldız} bolt{Şimşek} favorite{Kalp} military_tech{Madalya} other{Başka ikon}}'**
  String adminIconName(String icon);

  /// S24, label of a color to choose.
  ///
  /// In tr, this message translates to:
  /// **'{color, select, brick{Kiremit} orange{Turuncu} lightGreen{Açık yeşil} green{Yeşil} lightBlue{Açık mavi} blue{Mavi} indigo{Çivit mavisi} purple{Mor} cherry{Vişne} grey{Gri} other{Başka renk}}'**
  String adminColorName(String color);

  /// Top of the home screen.
  ///
  /// In tr, this message translates to:
  /// **'{part, select, morning{Günaydın, {name}} day{İyi günler, {name}} other{İyi akşamlar, {name}}}'**
  String greeting(String part, String name);

  /// Stamp on a ticket, in capitals.
  ///
  /// In tr, this message translates to:
  /// **'ONAYLANDI'**
  String get stampApproved;

  /// Stamp on a ticket, in capitals.
  ///
  /// In tr, this message translates to:
  /// **'REDDEDİLDİ'**
  String get stampRejected;

  /// Which day of the challenge it is.
  ///
  /// In tr, this message translates to:
  /// **'{day}. gün / {total}'**
  String ticketDay(int day, int total);

  /// Short form of ticketDay on the big ticket.
  ///
  /// In tr, this message translates to:
  /// **'{day}/{total} gün'**
  String ticketProgress(int day, int total);

  /// Field on the big ticket.
  ///
  /// In tr, this message translates to:
  /// **'Sıra'**
  String get ticketRankTitle;

  /// Value of the rank field.
  ///
  /// In tr, this message translates to:
  /// **'{rank}.'**
  String ticketRank(String rank);

  /// Field on the big ticket.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get ticketPointsTitle;

  /// Field on the big ticket.
  ///
  /// In tr, this message translates to:
  /// **'Seri'**
  String get ticketStreakTitle;

  /// Streak in a weekly challenge.
  ///
  /// In tr, this message translates to:
  /// **'{count} hafta'**
  String ticketWeeks(int count);

  /// Who decides about the proof.
  ///
  /// In tr, this message translates to:
  /// **'Hakem {name} bakıyor'**
  String ticketModerator(String name);

  /// What the approved proof was worth, with its sign.
  ///
  /// In tr, this message translates to:
  /// **'{points} puan'**
  String ticketGain(String points);

  /// Marks an invite in the pile of tickets.
  ///
  /// In tr, this message translates to:
  /// **'Davet'**
  String get ticketInvite;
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
