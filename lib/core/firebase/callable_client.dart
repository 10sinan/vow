import 'package:cloud_functions/cloud_functions.dart';
import 'package:vow/core/firebase/plain_json.dart';

/// Calls Cloud Functions. Throws [FirebaseFunctionsException]s unchanged.
class CallableClient {
  const new(this._functions);

  /// Allows for a cold start; the default is a whole minute.
  static const timeout = Duration(seconds: 30);

  final FirebaseFunctions _functions;

  Future<Map<String, dynamic>> call(
    String name,
    Map<String, Object?> input,
  ) async {
    final result = await _functions
        .httpsCallable(name, options: HttpsCallableOptions(timeout: timeout))
        .call<Object?>(input);
    return plainObject(result.data);
  }
}
