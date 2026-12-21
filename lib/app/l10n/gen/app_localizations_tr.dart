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
}
