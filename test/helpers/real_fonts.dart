import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the fonts of the app and the icons; tests use boxes otherwise, which
/// are much wider.
Future<void> loadRealFonts() async {
  final flutter = Platform.environment['FLUTTER_ROOT'];
  for (final (family, path) in [
    ('Sofia Sans', 'assets/fonts/sofia_sans/SofiaSans.ttf'),
    (
      'Sofia Sans Extra Condensed',
      'assets/fonts/sofia_sans_extra_condensed/SofiaSansExtraCondensed.ttf',
    ),
    if (flutter != null)
      (
        'MaterialIcons',
        '$flutter/bin/cache/artifacts/material_fonts/'
            'MaterialIcons-Regular.otf',
      ),
  ]) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = file.readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
  }
}
