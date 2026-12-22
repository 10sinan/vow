import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// How long a user-triggered request may take before it counts as offline.
const onlineTimeout = Duration(seconds: 10);

/// Reads [read] and lets [write] act on it in one transaction.
///
/// Plain Firestore writes never complete while offline and are sent whenever
/// the connection returns, which would e.g. deliver a friend request hours
/// after the user gave up. Transactions need the server, so they fail instead
/// (modules/profile-friends BR-08).
///
/// The native transaction cannot be cancelled. After [timeout] the read may
/// still come back, so nothing is written once the caller has seen a failure.
Future<T> onlineWrite<T>(
  FirebaseFirestore firestore, {
  required DocumentReference<Map<String, dynamic>> read,
  required T Function(
    Transaction tx,
    DocumentSnapshot<Map<String, dynamic>> current,
  )
  write,
  Duration timeout = onlineTimeout,
}) {
  var expired = false;
  return firestore
      .runTransaction<T>((tx) async {
        final current = await tx.get(read);
        if (expired) throw TimeoutException('onlineWrite', timeout);
        return write(tx, current);
      }, timeout: timeout)
      .timeout(
        timeout,
        onTimeout: () {
          expired = true;
          throw TimeoutException('onlineWrite', timeout);
        },
      );
}
