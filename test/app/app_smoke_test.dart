import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/app.dart';
import 'package:vow/app/config/flavor.dart';

void main() {
  testWidgets('app starts on /splash without initializing Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(
              flavor: Flavor.dev,
              appName: 'Vow Dev',
              useEmulator: false,
            ),
          ),
        ],
        child: const VowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('splash')), findsOne);
    expect(find.text('Vow'), findsOne);
  });
}
