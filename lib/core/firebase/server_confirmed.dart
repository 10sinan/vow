import 'dart:async';

import 'package:vow/core/firebase/online_write.dart';

/// Holds back snapshots that are [unconfirmed].
///
/// While offline Firestore reports what is not in the cache as missing. Taken
/// at face value, a friend would look deleted and a friend list empty. Such a
/// snapshot therefore counts as "still loading" and, if the server does not
/// answer within [timeout], as a network failure. Later snapshots still come
/// through.
///
/// Once the server has answered, going offline changes nothing: what is known
/// stays as it is.
Stream<S> serverConfirmed<S>(
  Stream<S> snapshots, {
  required bool Function(S snapshot) unconfirmed,
  Duration timeout = onlineTimeout,
}) {
  late final StreamController<S> controller;
  StreamSubscription<S>? subscription;
  Timer? timer;
  var confirmed = false;
  controller = StreamController<S>(
    onListen: () => subscription = snapshots.listen(
      (snapshot) {
        if (unconfirmed(snapshot)) {
          if (confirmed) return;
          timer ??= Timer(
            timeout,
            () => controller.addError(
              TimeoutException('no answer from the server', timeout),
            ),
          );
          return;
        }
        confirmed = true;
        timer?.cancel();
        timer = null;
        controller.add(snapshot);
      },
      onError: controller.addError,
      onDone: controller.close,
    ),
    onCancel: () {
      timer?.cancel();
      return subscription?.cancel();
    },
  );
  return controller.stream;
}
