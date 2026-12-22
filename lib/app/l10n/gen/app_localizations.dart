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

  /// Settings icon tooltip on home.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get homeSettingsTooltip;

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
