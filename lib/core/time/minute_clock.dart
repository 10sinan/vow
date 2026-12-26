import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/time/clock.dart';

part 'minute_clock.g.dart';

/// The current time, renewed at the start of every minute and when the app
/// comes to the front. Check-in windows and days change on full minutes, so
/// whatever watches this never shows an outdated one.
@riverpod
DateTime minuteClock(Ref ref) {
  final now = ref.watch(clockProvider)();
  final untilNext =
      Duration.millisecondsPerMinute -
      now.millisecondsSinceEpoch % Duration.millisecondsPerMinute;
  final timer = Timer(Duration(milliseconds: untilNext), ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
  return now;
}
