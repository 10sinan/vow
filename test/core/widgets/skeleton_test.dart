import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/widgets/skeleton.dart';

void main() {
  for (final reduced in [true, false]) {
    testWidgets('reduced motion $reduced', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: const Skeleton(height: 10),
          ),
        ),
      );
      double opacity() => tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(Skeleton),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value;
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacity(), reduced ? 1 : lessThan(1));
    });
  }
}
