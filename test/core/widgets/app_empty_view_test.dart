import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/widgets/app_empty_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows title, description and a working CTA', (tester) async {
    var tapped = false;
    await tester.pumpLocalized(
      AppEmptyView(
        icon: Icons.flag_rounded,
        title: 'Henüz bir düellon yok',
        description: 'İlk düellonu kur.',
        actionLabel: 'Düello Oluştur',
        onAction: () => tapped = true,
      ),
    );

    expect(find.text('Henüz bir düellon yok'), findsOne);
    expect(find.text('İlk düellonu kur.'), findsOne);
    await tester.tap(find.widgetWithText(FilledButton, 'Düello Oluştur'));
    expect(tapped, isTrue);
  });

  testWidgets('renders no button without a CTA', (tester) async {
    await tester.pumpLocalized(
      const AppEmptyView(
        icon: Icons.notifications_none,
        title: 'Her şey sessiz',
      ),
    );
    expect(find.byType(FilledButton), findsNothing);
  });
}
