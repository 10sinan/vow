import 'package:cloud_functions/cloud_functions.dart';

/// Calls the `completeProfile` callable (BR-04). Throws
/// [FirebaseFunctionsException]s unchanged.
class ProfileFunctionsDataSource {
  const new(this._functions);

  final FirebaseFunctions _functions;

  Future<void> completeProfile({
    required String username,
    required String displayName,
    required String timezone,
  }) async {
    await _functions.httpsCallable('completeProfile').call<Object?>({
      'username': username,
      'displayName': displayName,
      'timezone': timezone,
    });
  }
}
