import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/widgets/delayed_loading.dart';

void main() {
  testWidgets('child appears only after 300 ms', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: DelayedLoading(child: Text('loading')),
      ),
    );
    expect(find.text('loading'), findsNothing);

    await tester.pump(const Duration(milliseconds: 299));
    expect(find.text('loading'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('loading'), findsOne);
  });
}
