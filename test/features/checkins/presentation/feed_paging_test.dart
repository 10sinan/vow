import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart'
    show feedOfProvider;

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../check_in_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a late page does not undo a refresh', () async {
    SharedPreferences.setMockInitialValues({});
    final fakes = Fakes();
    final old = checkIn(userId: 'u2');
    final fresh = checkIn(userId: 'u3');
    fakes.checkIns
      ..feedPages = [
        Success([old]),
        Success([checkIn(userId: 'u2', day: activeDay.addDays(-1))]),
      ]
      ..morePending = Completer();
    final container = ProviderContainer(
      overrides: fakeOverrides(
        auth: FakeAuthRepository(initial: verifiedUser),
        users: FakeUserRepository()..current = appUser(),
        prefs: await SharedPreferences.getInstance(),
        fakes: fakes,
      ),
    );
    addTearDown(container.dispose);
    final provider = feedOfProvider('u1', 'c1');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);

    final more = container.read(provider.notifier).loadMore();
    fakes.checkIns.feedPages[0] = Success([fresh]);
    container.invalidate(provider);
    await container.read(provider.future);
    fakes.checkIns.morePending!.complete();
    await more;

    final feed = container.read(provider).requireValue;
    expect(feed.items, [fresh]);
    expect(feed.loadingMore, isFalse);
    expect(feed.hasMore, isTrue);
  });
}
