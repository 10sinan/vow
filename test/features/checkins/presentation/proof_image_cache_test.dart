import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/checkins/presentation/providers/proof_image_providers.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keeps the photos used last', () {
    final cache = ProofImageCache();
    for (var i = 0; i < ProofImageCache.maxPhotos; i++) {
      cache['$i'] = onePixelPng;
    }
    // Used again, so the second one is the oldest now.
    expect(cache['0'], isNotNull);
    cache['new'] = onePixelPng;
    expect(cache.length, ProofImageCache.maxPhotos);
    expect(cache['0'], isNotNull);
    expect(cache['1'], isNull);
  });

  group('photos', () {
    late Fakes fakes;
    late FakeAuthRepository auth;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      fakes = Fakes();
      auth = FakeAuthRepository(initial: verifiedUser);
      container = ProviderContainer(
        overrides: fakeOverrides(
          auth: auth,
          users: FakeUserRepository()..current = appUser(),
          prefs: await SharedPreferences.getInstance(),
          fakes: fakes,
        ),
      );
      addTearDown(container.dispose);
      container.listen(activeUidProvider, (_, _) {});
      await pumpEventQueue();
    });

    Future<void> show(String path) async {
      final shown = container.listen(proofImageProvider(path), (_, _) {});
      await pumpEventQueue();
      shown.close();
      await pumpEventQueue();
    }

    test('are downloaded once', () async {
      await show('a');
      await show('a');
      expect(fakes.proofPhotos.loads, ['a']);
    });

    test('are forgotten with the session (§8.2)', () async {
      await show('a');
      expect(container.read(proofImageCacheProvider).length, 1);
      auth.emit(null);
      await pumpEventQueue();
      expect(container.read(proofImageCacheProvider).length, 0);
      await show('a');
      // Nobody is signed in who could read it.
      expect(fakes.proofPhotos.loads, ['a']);
    });

    test('leave the memory at once, whoever asks next', () async {
      await show('a');
      final cache = container.read(proofImageCacheProvider);
      auth.emit(null);
      await pumpEventQueue();
      expect(cache.length, 0);
      // A download that ends after signing out.
      cache['b'] = onePixelPng;
      expect(cache.length, 0);
    });

    test('are not kept if they do not open', () async {
      fakes.proofPhotos.loadFailures['a'] = const Failure.network();
      await show('a');
      fakes.proofPhotos.loadFailures.clear();
      await show('a');
      expect(fakes.proofPhotos.loads, ['a', 'a']);
      expect(container.read(proofImageCacheProvider)['a'], isNotNull);
    });
  });
}
