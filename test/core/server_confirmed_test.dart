import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/firebase/server_confirmed.dart';

void main() {
  late StreamController<String> source;
  late List<Object> seen;
  late StreamSubscription<String> subscription;

  setUp(() {
    source = StreamController();
    seen = [];
    subscription = serverConfirmed(
      source.stream,
      unconfirmed: (s) => s.startsWith('cache'),
      timeout: const Duration(milliseconds: 30),
    ).listen(seen.add, onError: seen.add);
  });
  tearDown(() => subscription.cancel());

  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  test('holds back what only the empty cache says', () async {
    source.add('cache: missing');
    await wait(5);
    expect(seen, isEmpty);
    source.add('server: there');
    await wait(60);
    expect(seen, ['server: there']);
  });

  test('gives up after the timeout, but still delivers later data', () async {
    source.add('cache: missing');
    await wait(60);
    expect(seen, [isA<TimeoutException>()]);
    source.add('server: there');
    await wait(5);
    expect(seen.last, 'server: there');
  });

  test(
    'going offline later does not turn a known answer into an error',
    () async {
      source.add('server: empty');
      await wait(5);
      source.add('cache: empty');
      await wait(60);
      expect(seen, ['server: empty']);
    },
  );

  test('cancelling stops the timer and the source', () async {
    source.add('cache: missing');
    await wait(5);
    await subscription.cancel();
    expect(source.hasListener, isFalse);
    await wait(60);
    expect(seen, isEmpty);
  });
}
