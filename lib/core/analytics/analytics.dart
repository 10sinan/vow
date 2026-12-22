import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics.g.dart';

/// Thin analytics facade so features (and tests) do not depend on the SDK.
abstract interface class Analytics {
  Future<void> log(String name, [Map<String, Object>? parameters]);
}

class FirebaseAnalyticsService implements Analytics {
  const new(this._analytics);

  final FirebaseAnalytics _analytics;

  @override
  Future<void> log(String name, [Map<String, Object>? parameters]) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } on Object {
      // Analytics must never break a user flow.
    }
  }
}

@Riverpod(keepAlive: true)
Analytics analytics(Ref ref) =>
    FirebaseAnalyticsService(FirebaseAnalytics.instance);
