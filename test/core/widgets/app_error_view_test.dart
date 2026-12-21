import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/widgets/app_error_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows generic message and calls onRetry on "Tekrar dene"', (
    tester,
  ) async {
    var retried = 0;
    await tester.pumpLocalized(AppErrorView(onRetry: () => retried++));

    expect(find.text('Bir şeyler ters gitti. Lütfen tekrar dene.'), findsOne);
    await tester.tap(find.text('Tekrar dene'));
    expect(retried, 1);
  });

  testWidgets('hides the retry button when onRetry is null', (tester) async {
    await tester.pumpLocalized(const AppErrorView(onRetry: null));
    expect(find.text('Tekrar dene'), findsNothing);
  });
}
