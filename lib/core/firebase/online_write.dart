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
/// The native transaction cannot be cancelled. If the read comes back after
/// [timeout], nothing is written any more. Once the write has been handed over
/// its real outcome is awaited (up to twice as long again), so that something
/// reported as failed is not delivered after all.
Future<T> onlineWrite<T>(
  FirebaseFirestore firestore, {
  required DocumentReference<Map<String, dynamic>> read,
  required T Function(
    Transaction tx,
    DocumentSnapshot<Map<String, dynamic>> current,
  )
  write,
  Duration timeout = onlineTimeout,
}) => onlineWriteAll(
  firestore,
  read: [read],
  write: (tx, current) => write(tx, current.single),
  timeout: timeout,
);

/// [onlineWrite] for several documents. They are read one after the other, so
/// [timeout] is for each of them, and all together get a second more for every
/// further one. Offline it still fails after a single [timeout].
Future<T> onlineWriteAll<T>(
  FirebaseFirestore firestore, {
  required List<DocumentReference<Map<String, dynamic>>> read,
  required T Function(
    Transaction tx,
    List<DocumentSnapshot<Map<String, dynamic>>> current,
  )
  write,
  Duration timeout = onlineTimeout,
}) {
  final total = timeout + const Duration(seconds: 1) * (read.length - 1);
  var expired = false;
  var handedOver = false;
  Never giveUp() {
    expired = true;
    throw TimeoutException('onlineWrite', timeout);
  }

  final outcome = firestore.runTransaction<T>((tx) async {
    final current = <DocumentSnapshot<Map<String, dynamic>>>[];
    for (final ref in read) {
      current.add(await tx.get(ref).timeout(timeout));
      if (expired) giveUp();
    }
    final result = write(tx, current);
    handedOver = true;
    return result;
  }, timeout: total + timeout * 2);
  return outcome.timeout(
    total,
    onTimeout: () =>
        handedOver ? outcome.timeout(timeout * 2, onTimeout: giveUp) : giveUp(),
  );
}
