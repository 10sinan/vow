import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] inside a localized MaterialApp (Turkish by default).
  Future<void> pumpLocalized(
    Widget widget, {
    Locale locale = const Locale('tr'),
  }) => pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: widget),
    ),
  );
}
