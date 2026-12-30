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

  @override
  String get navChallenges => 'Düellolar';

  @override
  String get navCreate => 'Yeni';

  @override
  String get challengeCreate => 'Düello Oluştur';

  @override
  String get challengeJoinWithCode => 'Kodla Katıl';

  @override
  String pendingInvitesLabel(int count) {
    return '$count bekleyen davet';
  }

  @override
  String get challengesTabActive => 'Aktif';

  @override
  String get challengesTabPending => 'Bekleyen';

  @override
  String get challengesTabFinished => 'Biten';

  @override
  String get challengesActiveEmptyTitle => 'Henüz bir düellon yok';

  @override
  String get challengesActiveEmptyBody =>
      'Bir düello kur ya da arkadaşının koduyla katıl.';

  @override
  String get challengesPendingEmptyTitle => 'Bekleyen düello yok';

  @override
  String get challengesPendingEmptyBody =>
      'Davetlerin, taslakların ve başlamamış düelloların burada görünür.';

  @override
  String get challengesFinishedEmptyTitle => 'Henüz biten düellon yok';

  @override
  String get challengesFinishedEmptyBody =>
      'Tamamlanan ve iptal edilen düellolar burada görünür.';

  @override
  String get challengesEnd => 'Hepsi bu kadar';

  @override
  String get sectionInvites => 'Davetler';

  @override
  String sectionInvitesCount(int count) {
    return 'Davetler ($count)';
  }

  @override
  String get sectionDrafts => 'Taslaklar';

  @override
  String get sectionUpcoming => 'Başlayacaklar';

  @override
  String get sectionActive => 'Aktif düellolar';

  @override
  String get sectionShared => 'Ortak düellolar';

  @override
  String get homeEmptyTitle => 'İlk düellonu kur';

  @override
  String get homeEmptyBody =>
      'Arkadaşlarını davet et, bir hakem seç ve başlayın.';

  @override
  String get statusDraft => 'Taslak';

  @override
  String get statusPending => 'Başlamadı';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusFrozen => 'Donduruldu';

  @override
  String get statusCompleted => 'Tamamlandı';

  @override
  String get statusCancelled => 'İptal edildi';

  @override
  String get cancelReasonModerator =>
      'Başlangıçta kabul etmiş bir hakem olmadığı için iptal oldu.';

  @override
  String get cancelReasonPlayers =>
      'Başlangıçta en az iki oyuncu olmadığı için iptal oldu.';

  @override
  String get cancelReasonOwner =>
      'Düellonun sahibi hesabını sildiği için iptal oldu.';

  @override
  String get cancelReasonOther => 'Bu düello iptal edildi.';

  @override
  String get frozenBody => 'Bu düello inceleme için donduruldu.';

  @override
  String challengeDates(String first, String last) {
    return '$first – $last';
  }

  @override
  String challengeDays(int count) {
    return '$count gün';
  }

  @override
  String challengePlayers(int count) {
    return '$count oyuncu';
  }

  @override
  String challengePlayersOf(int count, int max) {
    return '$count / $max oyuncu';
  }

  @override
  String get inviteAsPlayer => 'Oyuncu daveti';

  @override
  String get inviteAsModerator => 'Hakemlik daveti';

  @override
  String inviteFrom(String name) {
    return '$name davet etti';
  }

  @override
  String get deletedUser => 'Silinmiş kullanıcı';

  @override
  String get challengeNoAccess => 'Bu düelloya erişimin yok';

  @override
  String get goBack => 'Geri dön';

  @override
  String get startConditions => 'Başlama koşulları';

  @override
  String startsAt(String date) {
    return '$date tarihinde otomatik başlar. Koşullar eksikse iptal olur.';
  }

  @override
  String get startingSoon =>
      'Başlangıç zamanı geldi, düello birazdan başlatılacak.';

  @override
  String get conditionModerator => 'Hakem kabul etti';

  @override
  String get conditionPlayers => 'En az iki oyuncu var';

  @override
  String get conditionMet => 'Tamam';

  @override
  String get conditionMissing => 'Eksik';

  @override
  String get moderatorNeededTitle => 'Yeni hakem seç';

  @override
  String get moderatorNeededBody =>
      'Seçtiğin hakem daveti kabul etmedi. Yeni bir hakem olmadan düello başlamaz.';

  @override
  String get termsChangedTitle => 'Şartlar değişti';

  @override
  String get termsChangedBody =>
      'Sahip, sen katıldıktan sonra ayarları değiştirdi. Aşağıdan incele; istersen ayrılabilirsin.';

  @override
  String get answerInvite => 'Daveti yanıtla';

  @override
  String get askedToModerateBody => 'Bu düellonun hakemi olman isteniyor.';

  @override
  String get onlyPlayerBody =>
      'Şimdilik tek oyuncu sensin. Arkadaşlarını davet et.';

  @override
  String get inviteCodeTitle => 'Davet kodu';

  @override
  String get inviteCodeShare => 'Kodu paylaş';

  @override
  String get inviteCodeCopy => 'Kodu kopyala';

  @override
  String get inviteCodeCopied => 'Kod kopyalandı.';

  @override
  String inviteCodeMessage(String title, String code) {
    return 'Vow\'da \"$title\" düellosuna katıl! Düellolar > Kodla Katıl bölümüne bu kodu yaz: $code';
  }

  @override
  String get termsSchedule => 'Takvim';

  @override
  String get termsWindow => 'Kanıt saatleri';

  @override
  String get termsRules => 'Kurallar';

  @override
  String get termsPenalty => 'Ceza';

  @override
  String get termsProof => 'Kanıt';

  @override
  String yourTime(String time) {
    return 'Senin saatinle $time';
  }

  @override
  String nextDay(String time) {
    return '$time (ertesi gün)';
  }

  @override
  String timeRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String get frequencyDaily => 'Her gün';

  @override
  String frequencyWeekly(int count) {
    return 'Haftada $count gün';
  }

  @override
  String get frequencyWeeklyOption => 'Haftada birkaç gün';

  @override
  String get proofPhotos => '1–3 fotoğraf';

  @override
  String get proofCameraOnly => 'Yalnızca kamera';

  @override
  String get proofCameraOnlyBody => 'Galeriden fotoğraf seçilemez.';

  @override
  String get proofNoteRequired => 'Not zorunlu';

  @override
  String get proofNoteRequiredBody => 'Her kanıta kısa bir not eklenir.';

  @override
  String penaltyPoints(int points) {
    return 'Kaçırılan her kanıt için $points puan düşer';
  }

  @override
  String get penaltyTypePoints => 'Puan';

  @override
  String get penaltyTypeSocial => 'Sosyal ceza';

  @override
  String get penaltyTypeBoth => 'İkisi de';

  @override
  String get roleOwner => 'Sahip';

  @override
  String get roleModerator => 'Hakem';

  @override
  String get rolePlayers => 'Oyuncular';

  @override
  String get roleModeratorPlays => 'Hakem de oynuyor';

  @override
  String get moderatorWaiting => 'Yanıt bekleniyor';

  @override
  String get participantLeft => 'Ayrıldı';

  @override
  String youLabel(String name) {
    return '$name (sen)';
  }

  @override
  String get challengeEdit => 'Düzenle';

  @override
  String get draftContinue => 'Düzenle ve yayınla';

  @override
  String get draftBody => 'Bu taslağı yalnızca sen görüyorsun.';

  @override
  String get challengeCancel => 'Düelloyu iptal et';

  @override
  String get challengeCancelTitle => 'Düello iptal edilsin mi?';

  @override
  String get challengeCancelBody =>
      'Katılanlar için de iptal olur. Bu işlem geri alınamaz.';

  @override
  String get challengeCancelled => 'Düello iptal edildi.';

  @override
  String get draftDelete => 'Taslağı sil';

  @override
  String get draftDeleteTitle => 'Taslak silinsin mi?';

  @override
  String get draftDeleteBody => 'Bu işlem geri alınamaz.';

  @override
  String get draftDeleted => 'Taslak silindi.';

  @override
  String get challengeLeave => 'Düellodan ayrıl';

  @override
  String get challengeLeaveTitle => 'Düellodan ayrılınsın mı?';

  @override
  String get challengeLeavePendingBody =>
      'Başlamadan önce kodla yeniden katılabilirsin.';

  @override
  String get challengeLeaveActiveBody =>
      'Listede \"ayrıldı\" olarak görünürsün ve geri dönemezsin.';

  @override
  String get challengeLeft => 'Düellodan ayrıldın.';

  @override
  String get playerRemove => 'Oyuncuyu çıkar';

  @override
  String get playerRemoveTitle => 'Oyuncu çıkarılsın mı?';

  @override
  String playerRemoveBody(String name) {
    return '$name kodla geri dönemez. İstersen yeniden davet edebilirsin.';
  }

  @override
  String get playerRemoved => 'Oyuncu çıkarıldı.';

  @override
  String get inviteFriends => 'Arkadaş davet et';

  @override
  String get inviteSend => 'Davet et';

  @override
  String get inviteWithdraw => 'Geri çek';

  @override
  String get inviteSent => 'Davet gönderildi.';

  @override
  String get inviteWithdrawn => 'Davet geri çekildi.';

  @override
  String get inviteStateJoined => 'Katıldı';

  @override
  String get inviteStatePending => 'Davet edildi';

  @override
  String get inviteStateModerator => 'Hakemlik daveti gönderildi';

  @override
  String get inviteStateDeclined => 'Daveti reddetti';

  @override
  String get inviteStateLimit => 'Davet sınırı doldu';

  @override
  String get inviteEmptyTitle => 'Davet edecek arkadaşın kalmadı';

  @override
  String get inviteEmptyBody =>
      'Kodu paylaşarak başkalarını da çağırabilirsin.';

  @override
  String get joinTitle => 'Kodla katıl';

  @override
  String get joinBody => 'Arkadaşının gönderdiği 6 karakterli kodu yaz.';

  @override
  String get joinCodeLabel => 'Davet kodu';

  @override
  String get joinCodeInvalid => 'Kod 6 harf veya rakamdan oluşur.';

  @override
  String get joinShow => 'Düelloyu göster';

  @override
  String get previewTitle => 'Düelloya bak';

  @override
  String get previewJoin => 'Katıl';

  @override
  String get previewAccept => 'Kabul et';

  @override
  String get previewAcceptModerator => 'Hakemliği kabul et';

  @override
  String get previewDecline => 'Reddet';

  @override
  String get previewDeclineTitle => 'Davet reddedilsin mi?';

  @override
  String get previewDeclineBody => 'Aynı rol için yeniden davet edilemezsin.';

  @override
  String get previewJoined => 'Düelloya katıldın!';

  @override
  String get previewDeclined => 'Davet reddedildi.';

  @override
  String get previewModeratorPlays =>
      'Hakem de oynar. Kendi kanıtlarını inceleyemez; bunlar 48 saat sonra otomatik onaylanır.';

  @override
  String get wizardNew => 'Yeni düello';

  @override
  String get wizardEdit => 'Düelloyu düzenle';

  @override
  String wizardStepOf(int step, int count, String title) {
    return 'Adım $step / $count: $title';
  }

  @override
  String get wizardStepBasics => 'Temel bilgi';

  @override
  String get wizardStepSchedule => 'Takvim ve saatler';

  @override
  String get wizardStepRules => 'Kurallar ve ceza';

  @override
  String get wizardStepPeople => 'Hakem ve davet';

  @override
  String get wizardStepModerator => 'Hakem';

  @override
  String get wizardBack => 'Geri';

  @override
  String get wizardNext => 'İleri';

  @override
  String get wizardClose => 'Kapat';

  @override
  String get wizardPublish => 'Yayınla';

  @override
  String get wizardSaveDraft => 'Taslak olarak kaydet';

  @override
  String get wizardDraftSaved => 'Taslak kaydedildi.';

  @override
  String get wizardPublished => 'Düello yayınlandı!';

  @override
  String get wizardAlreadyPublished =>
      'Düello daha önce yayınlanmış, son değişikliklerin kaydedilmedi. Özetten düzenleyebilirsin.';

  @override
  String get wizardUpdated => 'Değişiklikler kaydedildi.';

  @override
  String get wizardLeaveTitle => 'Değişikliklerden vazgeçilsin mi?';

  @override
  String get wizardLeaveBody => 'Girdiklerin kaydedilmeyecek.';

  @override
  String get wizardLeave => 'Çık';

  @override
  String get fieldTitle => 'Başlık';

  @override
  String get fieldDescription => 'Açıklama (isteğe bağlı)';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldMaxParticipants => 'En fazla oyuncu';

  @override
  String get decrease => 'Azalt';

  @override
  String get increase => 'Artır';

  @override
  String get fieldFrequency => 'Sıklık';

  @override
  String get fieldTimesPerWeek => 'Haftada kaç gün?';

  @override
  String get fieldWeeksHint =>
      'Haftalar ilk günden sayılır, süre tam hafta olur.';

  @override
  String get fieldFirstDay => 'İlk gün';

  @override
  String get fieldLastDay => 'Son gün';

  @override
  String get fieldWindowStart => 'Kanıt başlangıcı';

  @override
  String get fieldWindowEnd => 'Kanıt bitişi';

  @override
  String get fieldRules => 'Kurallar';

  @override
  String get fieldRulesHint => 'Ne sayılır, fotoğrafta ne görünmeli?';

  @override
  String get fieldPenalty => 'Ceza türü';

  @override
  String get fieldPoints => 'Kaçırılan her kanıt için düşen puan';

  @override
  String get fieldSocialText => 'Sosyal ceza';

  @override
  String get fieldSocialTextHint => 'Ör. herkese kahve ısmarlar';

  @override
  String get fieldModerator => 'Hakem';

  @override
  String get fieldModeratorHint =>
      'Hakem kanıtları inceler. Kabul edene kadar düello başlamaz.';

  @override
  String get moderatorMe => 'Hakem ben olayım';

  @override
  String get moderatorPlays => 'Hakem de oynasın';

  @override
  String get moderatorPlaysWarning =>
      'Hakem kendi kanıtlarını inceleyemez; bunlar 48 saat sonra otomatik onaylanır.';

  @override
  String get moderatorMeNotPlaying =>
      'Bu seçimle yalnızca hakem olursun, oynamazsın.';

  @override
  String get fieldInvitees => 'Arkadaşlarını davet et';

  @override
  String get fieldInviteesDraft =>
      'Davetliler taslakta saklanmaz, yayınlarken seçilir.';

  @override
  String inviteesLimit(int count) {
    return 'Tek seferde en fazla $count kişi davet edebilirsin.';
  }

  @override
  String get noFriendsTitle => 'Henüz arkadaşın yok';

  @override
  String get noFriendsBody => 'Hakem sen olabilir, sonra kodu paylaşabilirsin.';

  @override
  String settingTooShort(int count) {
    return 'En az $count karakter yaz.';
  }

  @override
  String settingTooLong(int count) {
    return 'En fazla $count karakter yazabilirsin.';
  }

  @override
  String settingRange(int min, int max) {
    return '$min ile $max arasında olmalı.';
  }

  @override
  String get settingUnknownZone =>
      'Bu saat dilimi desteklenmiyor, başka birini seç.';

  @override
  String get settingTooEarly => 'Düello en erken yarın başlayabilir.';

  @override
  String settingTooLate(int count) {
    return 'Düello en geç $count gün sonra başlayabilir.';
  }

  @override
  String settingDays(int min, int max) {
    return 'Süre $min–$max gün olmalı.';
  }

  @override
  String get settingFullWeeks => 'Haftalık düello tam hafta sürmeli.';

  @override
  String get settingWindowOrder => 'Bitiş saati başlangıçtan sonra olmalı.';

  @override
  String get settingChooseCategory => 'Bir kategori seç.';

  @override
  String get settingChooseModerator => 'Bir hakem seç.';

  @override
  String get errorInvalidCode => 'Kod geçersiz.';

  @override
  String get errorChallengeFull => 'Düello dolu.';

  @override
  String get errorChallengeNotOpen =>
      'Bu düello artık katılıma veya değişikliğe açık değil.';

  @override
  String get errorAlreadyMember => 'Zaten bu düellodasın.';

  @override
  String get errorRemoved => 'Bu düelloya yeniden katılamazsın.';

  @override
  String get errorUseModeratorInvite => 'Önce hakemlik davetini yanıtla.';

  @override
  String get errorInviteNotFound => 'Bu davet artık geçerli değil.';

  @override
  String get errorTermsChanged => 'Şartlar değişti, yeniden incele.';

  @override
  String get errorNotFriends => 'Bu kişi artık davet edilemiyor.';

  @override
  String get errorInvalidDates => 'Tarihler artık uygun değil, yeniden seç.';

  @override
  String get errorInvalidSettings => 'Bu ayar kabul edilmedi, kontrol et.';

  @override
  String get errorCategoryInactive =>
      'Bu kategori artık kullanılmıyor, başka birini seç.';

  @override
  String get errorModeratorUnavailable =>
      'Bu kişi hakem olamıyor, başka birini seç.';

  @override
  String get checkInStatusInReview => 'Hakem incelemesi bekleniyor';

  @override
  String get checkInStatusMoreProof => 'Ek kanıt istendi';

  @override
  String get checkInStatusApproved => 'Onaylandı';

  @override
  String get checkInStatusAutoApproved => 'Otomatik onaylandı';

  @override
  String get checkInStatusRejected => 'Reddedildi';

  @override
  String get checkInStatusAppealed => 'İtiraz inceleniyor';

  @override
  String get checkInStatusNone => 'Kanıt yok';

  @override
  String get checkInSettling => 'Sonuçlanıyor';

  @override
  String timeLeft(String time) {
    return '$time kaldı';
  }

  @override
  String durationDays(int days, int hours) {
    return '$days gün $hours sa';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get sectionToday => 'Bugün';

  @override
  String get sectionNeedsAnswer => 'Yanıtını bekleyenler';

  @override
  String get sectionReviews => 'İncelemen bekleniyor';

  @override
  String reviewsWaiting(int count) {
    return '$count kanıt bekliyor';
  }

  @override
  String todayOpensAt(String time) {
    return 'Saat $time itibarıyla açılacak';
  }

  @override
  String get todayWeekComplete => 'Bu haftanın hedefi tamam';

  @override
  String get todayClosed => 'Bugünün süresi doldu';

  @override
  String get todayAppealed => 'İtirazın inceleniyor';

  @override
  String weekProgress(int done, int target) {
    return 'Bu hafta $done / $target';
  }

  @override
  String appealTimeLeft(String time) {
    return 'İtiraz için $time kaldı';
  }

  @override
  String get calendarTitle => 'Günlerin';

  @override
  String get calendarShowAll => 'Bütün günler';

  @override
  String get calendarShowLess => 'Daha az göster';

  @override
  String get dayUpcoming => 'Gelecek';

  @override
  String get dayToday => 'Bugün';

  @override
  String get dayInReview => 'İncelemede';

  @override
  String get dayApproved => 'Onaylı';

  @override
  String dayLabel(String day, String state) {
    return '$day: $state';
  }

  @override
  String get challengeTabSummary => 'Özet';

  @override
  String get challengeTabFeed => 'Akış';

  @override
  String get feedEmptyTitle => 'Henüz kanıt yok';

  @override
  String get feedEmptyBody => 'Gönderilen kanıtlar burada görünür.';

  @override
  String get checkInAdd => 'Kanıt yükle';

  @override
  String get checkInEdit => 'Kanıtı düzenle';

  @override
  String get checkInAddProof => 'Ek kanıt yükle';

  @override
  String get checkInPhotos => 'Fotoğraflar';

  @override
  String get checkInPhotosHint => '1–3 fotoğraf ekle.';

  @override
  String get checkInFirstPhoto => 'İlk fotoğrafını ekle';

  @override
  String get checkInOldPhotosStay =>
      'Önceki fotoğrafların değişmez, bunlar onlara eklenir.';

  @override
  String get checkInNote => 'Not';

  @override
  String get checkInNoteOptional => 'Not (isteğe bağlı)';

  @override
  String get checkInSend => 'Gönder';

  @override
  String get checkInSending => 'Gönderiliyor…';

  @override
  String get checkInSent => 'Kanıtın gönderildi.';

  @override
  String get checkInEdited => 'Kanıtın güncellendi.';

  @override
  String get checkInProofSent => 'Ek kanıtın gönderildi.';

  @override
  String get checkInLeaveTitle => 'Göndermeden çıkılsın mı?';

  @override
  String get checkInLeaveBody => 'Eklediğin fotoğraflar ve not saklanmaz.';

  @override
  String checkInWindowIs(String window) {
    return 'Kanıt saatleri $window';
  }

  @override
  String get checkInTitle => 'Kanıt';

  @override
  String checkInOf(String name, String day) {
    return '$name · $day';
  }

  @override
  String get checkInGone => 'Bu kanıt artık yok';

  @override
  String get checkInHistory => 'Karar geçmişi';

  @override
  String get checkInFinal => 'Bu sonuç kesin.';

  @override
  String get photoFromGallery => 'Galeriden';

  @override
  String photoLabel(String name, String day, int index, int count) {
    return '$name, $day kanıtı, fotoğraf $index / $count';
  }

  @override
  String get photoFailed => 'Fotoğraf açılamadı.';

  @override
  String get photoEnlarge => 'Büyüt';

  @override
  String get checkInDelete => 'Kanıtı sil';

  @override
  String get checkInDeleteTitle => 'Kanıt silinsin mi?';

  @override
  String get checkInDeleteBody =>
      'Kanıt saatleri bitmeden yenisini gönderebilirsin.';

  @override
  String get checkInDeleted => 'Kanıt silindi.';

  @override
  String get checkInAppeal => 'İtiraz et';

  @override
  String get checkInAppealTitle => 'Karara itiraz et';

  @override
  String get checkInAppealBody =>
      'Yalnızca bir kez itiraz edebilirsin. Neden kabul edilmesi gerektiğini yaz.';

  @override
  String get checkInAppealed => 'İtirazın gönderildi.';

  @override
  String get checkInAppealReason => 'İtiraz gerekçesi';

  @override
  String get checkInReport => 'Kanıtı bildir';

  @override
  String get checkInReportBody =>
      'Sorunu kısaca anlat. Kanıtın sahibine haber verilmez.';

  @override
  String get checkInReview => 'İncele';

  @override
  String get decisionApprove => 'Hakem onayladı';

  @override
  String get decisionReject => 'Hakem reddetti';

  @override
  String get decisionMoreProof => 'Hakem ek kanıt istedi';

  @override
  String get decisionAppeal => 'Oyuncu itiraz etti';

  @override
  String get decisionAppealApprove => 'İtiraz kabul edildi';

  @override
  String get decisionAppealReject => 'İtiraz reddedildi';

  @override
  String get decisionAutoApprove => 'Süre dolunca otomatik onaylandı';

  @override
  String get decisionAutoReject => 'Ek kanıt süresi dolunca reddedildi';

  @override
  String get queueTitle => 'İncelemeler';

  @override
  String get queueEmpty => 'Bekleyen kanıt yok 🎉';

  @override
  String get queueBack => 'Düelloya dön';

  @override
  String get queueNotModerator => 'Bu düellonun hakemi değilsin';

  @override
  String get reviewApprove => 'Onayla';

  @override
  String get reviewReject => 'Reddet';

  @override
  String get reviewMoreProof => 'Ek kanıt iste';

  @override
  String get reviewAppealApprove => 'İtirazı kabul et';

  @override
  String get reviewAppealReject => 'İtirazı reddet';

  @override
  String get reviewRejectTitle => 'Kanıt reddedilsin mi?';

  @override
  String get reviewRejectBody =>
      'Oyuncu gerekçeni görür. Kararın geri alınamaz.';

  @override
  String get reviewMoreProofTitle => 'Ek kanıt istensin mi?';

  @override
  String get reviewMoreProofBody =>
      'Oyuncunun 12 saati olur. Bunu bir kanıt için bir kez isteyebilirsin.';

  @override
  String get reviewAppealRejectTitle => 'İtiraz reddedilsin mi?';

  @override
  String get reviewAppealRejectBody =>
      'Sonuç kesinleşir ve oyuncu gerekçeni görür.';

  @override
  String get reviewReason => 'Gerekçe';

  @override
  String get reviewReasonOptional => 'Açıklama (isteğe bağlı)';

  @override
  String get reviewDone => 'Kararın kaydedildi.';

  @override
  String get moderatorGoneTitle => 'Düellonun hakemi yok';

  @override
  String get moderatorGoneBody =>
      'Hakem artık düelloda değil. Yeni bir hakem gelene kadar kanıtlar 48 saat sonra otomatik onaylanır.';

  @override
  String get moderatorAskedBody =>
      'Hakemlik davetine yanıt bekleniyor. Kabul edilene kadar kanıtlar 48 saat sonra otomatik onaylanır.';

  @override
  String get moderatorAskAnother => 'Başka birini çağır';

  @override
  String get moderatorPickBody => 'Yeni hakem bu düelloda oynayamaz.';

  @override
  String get moderatorNobodyTitle => 'Çağırabileceğin arkadaşın yok';

  @override
  String get moderatorNobodyBody => 'Düelloda yer almış kişiler hakem olamaz.';

  @override
  String get categoriesEmpty => 'Henüz kategori yok';

  @override
  String get errorWindowClosed => 'Şu an kanıt saatleri dışındasın.';

  @override
  String get errorDayChanged => 'Gün değişti. Kontrol edip yeniden gönder.';

  @override
  String get errorChallengeNotActive => 'Bu düello şu an kanıt kabul etmiyor.';

  @override
  String get errorAlreadySubmitted => 'Bugünün kanıtını zaten gönderdin.';

  @override
  String get errorWeekComplete => 'Bu haftanın hedefini tamamladın.';

  @override
  String get errorPhotoMissing => 'Fotoğraf yüklenemedi, yeniden dene.';

  @override
  String get errorCameraRequired =>
      'Bu düelloda yalnızca kamerayla çekilen fotoğraf geçerli.';

  @override
  String get errorNoteRequired => 'Bu düelloda not yazmak zorunlu.';

  @override
  String get errorInvalidContent => 'Fotoğrafları ve notu kontrol et.';

  @override
  String get errorCheckInChanged => 'Kanıt bu arada değişti, yeniden bak.';

  @override
  String get errorCheckInClosed =>
      'Bu kanıt sonuçlandı veya artık değiştirilemez.';

  @override
  String get errorDeadlinePassed => 'Süre doldu.';

  @override
  String photoCount(int count) {
    return '$count fotoğraf';
  }

  @override
  String reasonTooShort(int min) {
    return 'En az $min karakter yaz.';
  }

  @override
  String textTooLong(int max) {
    return 'En fazla $max karakter yazabilirsin.';
  }

  @override
  String get checkInPhotoRequired => 'En az bir fotoğraf ekle.';

  @override
  String photoIndex(int index, int count) {
    return '$index / $count';
  }

  @override
  String get reviewNext => 'Sıradaki kanıt';

  @override
  String get checkInStatusMissed => 'Kaçırıldı';

  @override
  String get errorPenaltyNotFound => 'Bu ceza artık yok';

  @override
  String get errorPenaltyClosed =>
      'Bu ceza sonuçlandı veya artık değiştirilemez';

  @override
  String get challengeTabLeaderboard => 'Liderlik';

  @override
  String get resultsSettling => 'Sonuçlar kesinleşiyor';

  @override
  String winnerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kazananlar',
      one: 'Kazanan',
    );
    return '$_temp0';
  }

  @override
  String get noWinner => 'Kazanan yok';

  @override
  String get leaderboardEmpty => 'Henüz sonuçlanan kanıt yok';

  @override
  String get leaderboardPlayer => 'Oyuncu';

  @override
  String rankLabel(int rank) {
    return '$rank. sıra';
  }

  @override
  String scorePoints(int points) {
    return '$points puan';
  }

  @override
  String streakDays(int count) {
    return '$count gün seri';
  }

  @override
  String streakWeeks(int count) {
    return '$count hafta seri';
  }

  @override
  String penaltyTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ceza',
      zero: 'ceza yok',
    );
    return '$_temp0';
  }

  @override
  String checkInPoints(String points) {
    return 'Puan: $points';
  }

  @override
  String get penaltiesTitle => 'Cezalar';

  @override
  String get penaltiesEmpty => 'Temiz sicil! Bu düelloda ceza yok.';

  @override
  String get penaltyReasonMissed => 'Kaçırılan gün';

  @override
  String get penaltyReasonRejected => 'Reddedilen kanıt';

  @override
  String get penaltyStatusApplied => 'Puandan düşüldü';

  @override
  String get penaltyStatusPending => 'Kanıt bekleniyor';

  @override
  String get penaltyStatusProofSubmitted => 'Hakem bakıyor';

  @override
  String get penaltyStatusCompleted => 'Tamamlandı';

  @override
  String get penaltyStatusWaived => 'Affedildi';

  @override
  String penaltyTask(String task) {
    return 'Görev: $task';
  }

  @override
  String penaltyWaiveReason(String reason) {
    return 'Affetme gerekçesi: $reason';
  }

  @override
  String get penaltySendProof => 'Kanıt gönder';

  @override
  String get penaltyComplete => 'Tamamlandı';

  @override
  String get penaltyWaive => 'Affet';

  @override
  String get penaltyCompleteTitle => 'Ceza tamamlandı mı?';

  @override
  String get penaltyCompleteBody =>
      'Görev yapılmış sayılır ve ceza kapanır. Bu geri alınamaz.';

  @override
  String get penaltyWaiveTitle => 'Ceza affedilsin mi?';

  @override
  String get penaltyWaivePointsBody =>
      'Ceza puanı geri gelir; kaçırma veya retten düşen 5 puan kalır.';

  @override
  String get penaltyWaiveTaskBody =>
      'Görev kapanır. Puan ve sıralama değişmez.';

  @override
  String get penaltyCompleted => 'Ceza tamamlandı olarak işaretlendi';

  @override
  String get penaltyWaived => 'Ceza affedildi';

  @override
  String get penaltyProofTitle => 'Ceza kanıtı';

  @override
  String get penaltyProofSent => 'Ceza kanıtın gönderildi';

  @override
  String get penaltyProofLeaveBody => 'Eklediğin fotoğraflar saklanmaz.';

  @override
  String get penaltyNotYours => 'Bu ceza sana ait değil';

  @override
  String get penaltyFrozen => 'Düello donduruldu; şu an kanıt gönderilemez';

  @override
  String penaltyPhotoLabel(String name, String day, int index, int count) {
    return '$name, $day ceza kanıtı, fotoğraf $index / $count';
  }

  @override
  String get globalStreak => 'Genel seri (gün)';

  @override
  String get commentsTitle => 'Yorumlar';

  @override
  String get commentHint => 'Yorum yaz';

  @override
  String get commentSend => 'Gönder';

  @override
  String get commentsEmpty => 'İlk yorumu sen yaz';

  @override
  String get commentsNone => 'Yorum yok';

  @override
  String get commentsClosed => 'Bu düelloda artık yorum yazılamaz';

  @override
  String get commentsOlder => 'Daha eski yorumlar';

  @override
  String commentMenu(String name) {
    return 'Yorum işlemleri: $name';
  }

  @override
  String get commentDelete => 'Yorumu sil';

  @override
  String get commentDeleteBody =>
      'Yorum herkes için kaybolur. Bu işlem geri alınamaz.';

  @override
  String get commentHide => 'Yorumu gizle';

  @override
  String get commentHideBody =>
      'Yorum bütün üyeler için kaybolur. Bu işlem geri alınamaz.';

  @override
  String get commentHideAction => 'Gizle';

  @override
  String get commentReport => 'Yorumu bildir';

  @override
  String get commentReportBody =>
      'Sorunu kısaca anlat. Yorumu yazana haber verilmez.';

  @override
  String commentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yorum',
    );
    return '$_temp0';
  }

  @override
  String reactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tepki',
    );
    return '$_temp0';
  }

  @override
  String reactionLabel(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kişi',
    );
    return '$name, $_temp0';
  }

  @override
  String get reactionFire => 'Alev';

  @override
  String get reactionClap => 'Alkış';

  @override
  String get reactionStrong => 'Güçlü';

  @override
  String get reactionLaugh => 'Kahkaha';

  @override
  String get reactionWow => 'Şaşkın';

  @override
  String get badgesTitle => 'Rozetler';

  @override
  String get badgeNotEarned => 'Henüz kazanılmadı';

  @override
  String get badgeTierBronze => 'Bronz';

  @override
  String get badgeTierSilver => 'Gümüş';

  @override
  String get badgeTierGold => 'Altın';

  @override
  String badgeTimes(int count) {
    return '×$count';
  }

  @override
  String badgeEarnedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kez kazanıldı',
    );
    return '$_temp0';
  }

  @override
  String badgeLastEarned(String date) {
    return 'Son kazanma: $date';
  }

  @override
  String get close => 'Kapat';

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String notificationsUnread(String count) {
    return 'Bildirimler, $count okunmamış';
  }

  @override
  String get notificationsReadAll => 'Tümünü okundu yap';

  @override
  String get notificationsEmptyTitle => 'Her şey sessiz';

  @override
  String get notificationsEmptyBody =>
      'Arkadaşların ve düelloların hakkındaki haberler burada görünür.';

  @override
  String get notificationsOlder => 'Daha eski bildirimler';

  @override
  String get notificationUnread => 'Okunmadı';

  @override
  String notificationFriendRequest(String name) {
    return '$name sana arkadaşlık isteği gönderdi';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name arkadaşlık isteğini kabul etti';
  }

  @override
  String notificationChallengeInvite(String name, String title) {
    return '$name seni $title düellosuna davet etti';
  }

  @override
  String notificationModeratorInvite(String name, String title) {
    return '$name, $title için hakem olmanı istiyor';
  }

  @override
  String notificationStarted(String title) {
    return '$title başladı';
  }

  @override
  String notificationEnded(String title) {
    return '$title bitti, sonuçlara bak';
  }

  @override
  String notificationCancelled(String title) {
    return '$title iptal edildi';
  }

  @override
  String notificationCancelledModerator(String title) {
    return '$title iptal edildi: başlangıçta kabul etmiş bir hakem yoktu';
  }

  @override
  String notificationCancelledPlayers(String title) {
    return '$title iptal edildi: başlangıçta en az iki oyuncu yoktu';
  }

  @override
  String notificationCancelledOwner(String title) {
    return '$title iptal edildi: sahibi hesabını sildi';
  }

  @override
  String notificationTermsChanged(String title) {
    return '$title düellosunun şartları değişti';
  }

  @override
  String notificationReviewPending(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanıt incelemeni bekliyor',
    );
    return '$title: $_temp0';
  }

  @override
  String notificationApproved(String day) {
    return '$day kanıtın onaylandı';
  }

  @override
  String notificationAutoApproved(String day) {
    return '$day kanıtın, inceleme süresi dolunca otomatik onaylandı';
  }

  @override
  String notificationAppealApproved(String day) {
    return 'İtirazın kabul edildi, $day kanıtın onaylandı';
  }

  @override
  String notificationRejected(String day) {
    return '$day kanıtın reddedildi. İtiraz edebilirsin';
  }

  @override
  String notificationAutoRejected(String day) {
    return '$day kanıtın, ek fotoğraf süresi dolduğu için reddedildi. İtiraz edebilirsin';
  }

  @override
  String notificationAppealRejected(String day) {
    return 'İtirazın reddedildi, $day kanıtı için karar kesin';
  }

  @override
  String notificationMoreProof(String day) {
    return '$day kanıtın için ek fotoğraf istendi';
  }

  @override
  String notificationPenalty(String title, String day, String what) {
    return '$title: $day için ceza aldın ($what)';
  }

  @override
  String notificationPenaltyPoints(int points) {
    return '−$points puan';
  }

  @override
  String get notificationPenaltyTask => 'görev';

  @override
  String notificationPenaltyBoth(int points) {
    return '−$points puan ve görev';
  }

  @override
  String notificationPenaltyWaived(String title, String day) {
    return '$title: $day cezan affedildi';
  }

  @override
  String notificationComment(String name) {
    return '$name kanıtına yorum yaptı';
  }

  @override
  String notificationBadge(String badge) {
    return '$badge rozetini kazandın';
  }

  @override
  String get timeJustNow => 'az önce';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika önce',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saat önce',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün önce',
    );
    return '$_temp0';
  }

  @override
  String get cancelReasonModeration =>
      'Bu düello yönetim tarafından iptal edildi.';

  @override
  String get decisionRemove => 'Yönetim kaldırdı';

  @override
  String notificationCancelledModeration(String title) {
    return '$title yönetim tarafından iptal edildi';
  }

  @override
  String notificationRemoved(String day) {
    return '$day kanıtın kurallara aykırı olduğu için kaldırıldı';
  }

  @override
  String notificationWarning(String reason) {
    return 'Yönetimden uyarı: $reason';
  }

  @override
  String get notificationReportReviewed => 'Bildirimini inceledik. Teşekkürler';

  @override
  String get errorTargetNotFound => 'Bu içerik artık yok';

  @override
  String get errorContentChanged => 'İçerik değişti, yeniden incele';

  @override
  String get errorTargetIsAdmin => 'Önce admin yetkisini al';

  @override
  String get errorStateChanged => 'Durum değişti';

  @override
  String get errorInvalidDecision => 'Seçimini ve gerekçeyi kontrol et';

  @override
  String blockedReason(String reason) {
    return 'Neden: $reason';
  }

  @override
  String blockedUntil(String time) {
    return '$time tarihinden sonra yeniden kullanabilirsin.';
  }

  @override
  String get adminTitle => 'Yönetim';

  @override
  String get adminOnly => 'Bu sayfayı yalnızca adminler açabilir';

  @override
  String get adminReports => 'Raporlar';

  @override
  String get adminUsers => 'Kullanıcılar';

  @override
  String get adminCategories => 'Kategoriler';

  @override
  String get adminBadges => 'Rozetler';

  @override
  String get adminCountReports => 'Açık rapor';

  @override
  String get adminCountSuspended => 'Askıdaki hesap';

  @override
  String get adminCountBanned => 'Yasaklı hesap';

  @override
  String get adminCountChallenges => 'Aktif düello';

  @override
  String get adminReportsEmpty => 'Bekleyen rapor yok';

  @override
  String get adminReportsMore => 'Daha fazla rapor';

  @override
  String get adminTargetUser => 'Kullanıcı bildirimi';

  @override
  String get adminTargetCheckIn => 'Kanıt bildirimi';

  @override
  String get adminTargetComment => 'Yorum bildirimi';

  @override
  String get adminReportReason => 'Bildirim nedeni';

  @override
  String adminReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu içerik hakkında $count açık rapor var',
      one: 'Tek açık rapor',
    );
    return '$_temp0';
  }

  @override
  String get adminReportClosed => 'Bu rapor kapatıldı';

  @override
  String get adminReportGone => 'Rapor bulunamadı';

  @override
  String get adminContent => 'Bildirilen içerik';

  @override
  String get adminContentGone => 'Bu içerik artık yok';

  @override
  String get adminContentEmpty => 'Fotoğraf ve not yok';

  @override
  String get adminPhotoChanged => 'Bildirimden sonra fotoğraf değişti';

  @override
  String get adminReveal => 'Görmek için dokun';

  @override
  String get adminCommentHidden => 'Bu yorum gizli';

  @override
  String get adminCommentDeleted => 'Bu yorumu yazan kişi sildi';

  @override
  String get adminSubject => 'İlgili kişi';

  @override
  String get adminSubjectGone => 'Bu hesap artık yok';

  @override
  String get adminDecision => 'Karar';

  @override
  String get adminOwnSubject =>
      'Kendin hakkında karar veremezsin. Başka bir admin bakmalı.';

  @override
  String get adminSubjectIsAdmin =>
      'Bu kişi admin. Hesap işlemi için önce admin yetkisini al.';

  @override
  String get adminContentAction => 'İçerik';

  @override
  String get adminAccountAction => 'Hesap';

  @override
  String get adminKeepContent => 'İçeriğe dokunma';

  @override
  String get adminRemoveCheckIn => 'Fotoğrafları ve notu kaldır';

  @override
  String get adminRemoveComment => 'Yorumu gizle';

  @override
  String get adminRestoreComment => 'Yorumu geri aç';

  @override
  String get adminCleanProfile => 'Profili temizle';

  @override
  String get adminLeaveAccount => 'Hesaba dokunma';

  @override
  String get adminWarn => 'Uyar';

  @override
  String get adminSuspend => 'Askıya al';

  @override
  String get adminBan => 'Yasakla';

  @override
  String get adminReinstate => 'Engeli kaldır';

  @override
  String adminDays(int days) {
    return '$days gün';
  }

  @override
  String get adminReason => 'Gerekçe';

  @override
  String get adminReasonShown => 'Kişi bu gerekçeyi görür';

  @override
  String get adminReasonHidden => 'Yalnızca adminler görür';

  @override
  String get adminDismiss => 'Raporu geçersiz say';

  @override
  String get adminApply => 'Kararı uygula';

  @override
  String get adminApplyTitle => 'Karar uygulansın mı?';

  @override
  String get adminConfirmRemoveCheckIn =>
      'Fotoğraflar kalıcı silinir. Düello sürüyorsa kanıt reddedilmiş sayılır.';

  @override
  String get adminConfirmRemoveComment =>
      'Yorum gizlenir. Kişinin sayfasından geri açabilirsin.';

  @override
  String get adminConfirmCleanProfile =>
      'Fotoğraf ve biyografi kalıcı silinir, görünen ad kullanıcı adına döner.';

  @override
  String adminConfirmSuspend(int days) {
    return 'Hesap $days gün kapalı kalır. Kişi düellolarında kalır, yükleyemediği günler kaçırılmış sayılır.';
  }

  @override
  String get adminConfirmBan =>
      'Hesap süresiz kapanır ve kişi düellolarından çıkar. Engel kalksa da düellolarına dönmez.';

  @override
  String get adminConfirmReinstate => 'Hesap hemen yeniden açılır.';

  @override
  String get adminDone => 'Karar uygulandı';

  @override
  String get adminDismissed => 'Rapor kapatıldı';

  @override
  String get adminStatusActive => 'Hesap açık';

  @override
  String get adminStatusSuspended => 'Askıda';

  @override
  String adminStatusSuspendedUntil(String time) {
    return 'Askıda, bitiş: $time';
  }

  @override
  String get adminStatusBanned => 'Yasaklı';

  @override
  String get adminRole => 'Admin';

  @override
  String get adminGrant => 'Admin yap';

  @override
  String adminGrantBody(String name) {
    return '$name raporlara bakabilecek, hesapları kapatabilecek ve başkalarını admin yapabilecek.';
  }

  @override
  String get adminRevoke => 'Admin yetkisini al';

  @override
  String adminRevokeBody(String name) {
    return '$name artık yönetim ekranlarını açamayacak.';
  }

  @override
  String get adminRoleChanged => 'Yetki değişti';

  @override
  String get adminHiddenComments => 'Gizlenmiş yorumlar';

  @override
  String get adminNoHiddenComments => 'Gizlenmiş yorum yok';

  @override
  String get adminCannotRestore =>
      'Ait olduğu kanıt silindiği için geri açılamaz';

  @override
  String get adminHistory => 'Geçmiş';

  @override
  String get adminNoHistory => 'Kayıt yok';

  @override
  String get adminHistoryMore => 'Daha eski kayıtlar';

  @override
  String get adminDidWarn => 'Uyarıldı';

  @override
  String adminDidSuspend(int days) {
    return '$days gün askıya alındı';
  }

  @override
  String get adminDidBan => 'Yasaklandı';

  @override
  String get adminDidReinstate => 'Engeli kaldırıldı';

  @override
  String get adminDidGrant => 'Admin yapıldı';

  @override
  String get adminDidRevoke => 'Admin yetkisi alındı';

  @override
  String get adminDidRemoveCheckIn => 'Kanıtı kaldırıldı';

  @override
  String get adminDidRemoveComment => 'Yorumu gizlendi';

  @override
  String get adminDidRestoreComment => 'Yorumu geri açıldı';

  @override
  String get adminDidCleanProfile => 'Profili temizlendi';

  @override
  String get adminDidDismiss => 'Hakkındaki rapor geçersiz bulundu';

  @override
  String get adminCatalogEmpty => 'Henüz kayıt yok';

  @override
  String get adminAddCategory => 'Kategori ekle';

  @override
  String get adminAddBadge => 'Rozet ekle';

  @override
  String get adminEditCategory => 'Kategoriyi düzenle';

  @override
  String get adminEditBadge => 'Rozeti düzenle';

  @override
  String get adminOff => 'Kapalı';

  @override
  String get adminRecordGone => 'Böyle bir kayıt yok';

  @override
  String get adminSlug => 'Kısa ad (slug)';

  @override
  String get adminSlugHint => 'Küçük harf, rakam ve tire. Sonradan değişmez.';

  @override
  String get adminSlugInvalid =>
      '2–40 küçük harf, rakam veya tire kullan. \"new\" olamaz.';

  @override
  String get adminSlugTaken => 'Bu kısa ad kullanılıyor.';

  @override
  String get adminNameTr => 'Ad (Türkçe)';

  @override
  String get adminNameEn => 'Ad (İngilizce)';

  @override
  String get adminDescriptionTr => 'Açıklama (Türkçe)';

  @override
  String get adminDescriptionEn => 'Açıklama (İngilizce)';

  @override
  String get adminIcon => 'İkon';

  @override
  String get adminColor => 'Renk';

  @override
  String get adminChooseOne => 'Birini seç.';

  @override
  String get adminOrder => 'Sıra';

  @override
  String get adminOrderHint => 'Küçük sayı önce görünür.';

  @override
  String get adminOrderInvalid => '0 veya daha büyük bir sayı yaz.';

  @override
  String get adminActive => 'Açık';

  @override
  String get adminCategoryOffHint =>
      'Kapalı kategori yeni düellolarda seçilemez. Yayınlanmış düellolar etkilenmez.';

  @override
  String get adminBadgeOffHint =>
      'Kapalı rozet dağıtılmaz. Kazananlarda kalır.';

  @override
  String get adminTier => 'Seviye';

  @override
  String get adminCriteria => 'Koşul';

  @override
  String get adminCriteriaHint =>
      'Koşul ve eşik sonradan değişmez. Farklı koşul için yeni rozet aç.';

  @override
  String get adminCriteriaStreak => 'En uzun genel seri (gün)';

  @override
  String get adminCriteriaCompleted => 'Tamamlanan düello';

  @override
  String get adminCriteriaPerfect => 'Kusursuz düello';

  @override
  String get adminCriteriaWins => 'Kazanılan düello';

  @override
  String get adminCriteriaModerated => 'Hakemlik yapılan düello';

  @override
  String get adminCriteriaUnknown => 'Bu sürümün tanımadığı bir koşul';

  @override
  String get adminThreshold => 'Eşik';

  @override
  String adminThresholdInvalid(int max) {
    return '1 ile $max arasında bir sayı yaz.';
  }

  @override
  String adminCriteriaValue(String criteria, int threshold) {
    return '$criteria: $threshold';
  }

  @override
  String get adminSaved => 'Kaydedildi.';

  @override
  String adminIconName(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'fitness_center': 'Halter',
      'directions_walk': 'Yürüyen kişi',
      'directions_run': 'Koşan kişi',
      'directions_bike': 'Bisikletli',
      'menu_book': 'Kitap',
      'alarm': 'Çalar saat',
      'bedtime': 'Ay',
      'restaurant': 'Çatal bıçak',
      'water_drop': 'Su damlası',
      'school': 'Mezuniyet kepi',
      'self_improvement': 'Meditasyon',
      'music_note': 'Nota',
      'savings': 'Kumbara',
      'category': 'Şekiller',
      'flag': 'Bayrak',
      'local_fire_department': 'Alev',
      'whatshot': 'Büyük alev',
      'verified': 'Onay işareti',
      'emoji_events': 'Kupa',
      'gavel': 'Tokmak',
      'star': 'Yıldız',
      'bolt': 'Şimşek',
      'favorite': 'Kalp',
      'military_tech': 'Madalya',
      'other': 'Başka ikon',
    });
    return '$_temp0';
  }

  @override
  String adminColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'brick': 'Kiremit',
      'orange': 'Turuncu',
      'lightGreen': 'Açık yeşil',
      'green': 'Yeşil',
      'lightBlue': 'Açık mavi',
      'blue': 'Mavi',
      'indigo': 'Çivit mavisi',
      'purple': 'Mor',
      'cherry': 'Vişne',
      'grey': 'Gri',
      'other': 'Başka renk',
    });
    return '$_temp0';
  }

  @override
  String greeting(String part, String name) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'Günaydın, $name',
      'day': 'İyi günler, $name',
      'other': 'İyi akşamlar, $name',
    });
    return '$_temp0';
  }

  @override
  String get stampApproved => 'ONAYLANDI';

  @override
  String get stampRejected => 'REDDEDİLDİ';

  @override
  String ticketDay(int day, int total) {
    return '$day. gün / $total';
  }

  @override
  String ticketProgress(int day, int total) {
    return '$day/$total gün';
  }

  @override
  String get ticketRankTitle => 'Sıra';

  @override
  String ticketRank(String rank) {
    return '$rank.';
  }

  @override
  String get ticketPointsTitle => 'Puan';

  @override
  String get ticketStreakTitle => 'Seri';

  @override
  String ticketWeeks(int count) {
    return '$count hafta';
  }

  @override
  String ticketModerator(String name) {
    return 'Hakem $name bakıyor';
  }

  @override
  String ticketGain(String points) {
    return '$points puan';
  }

  @override
  String get ticketInvite => 'Davet';
}
