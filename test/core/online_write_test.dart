import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/firebase/online_write.dart';

/// Like the SDK while offline: the read in the transaction hangs until
/// [connection] completes.
class _SlowFirestore extends FakeFirebaseFirestore {
  final connection = Completer<void>();

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) => super.runTransaction((tx) async {
    await connection.future;
    return await transactionHandler(tx);
  });
}

/// The read is quick, but the commit hangs until [commit] completes.
class _SlowCommitFirestore extends FakeFirebaseFirestore {
  final commit = Completer<void>();

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final result = await super.runTransaction(transactionHandler);
    await commit.future;
    return result;
  }
}

void main() {
  test('a write that is already on its way reports its real outcome', () async {
    final firestore = _SlowCommitFirestore();
    final ref = firestore.doc('friendships/a_b');
    final write = onlineWrite(
      firestore,
      read: ref,
      timeout: const Duration(milliseconds: 40),
      write: (tx, _) {
        tx.set(ref, {'x': 1});
        return 'done';
      },
    );
    // Past the first timeout, within the longer one.
    await Future<void>.delayed(const Duration(milliseconds: 60));
    firestore.commit.complete();
    expect(await write, 'done');
  });

  test('fails after the timeout and never writes later (BR-08)', () async {
    final firestore = _SlowFirestore();
    final ref = firestore.doc('friendships/a_b');
    var wrote = false;
    final write = onlineWrite(
      firestore,
      read: ref,
      timeout: const Duration(milliseconds: 20),
      write: (tx, _) {
        wrote = true;
        tx.set(ref, {'x': 1});
      },
    );
    await expectLater(write, throwsA(isA<TimeoutException>()));

    // The connection comes back after the user has seen the error.
    firestore.connection.complete();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(wrote, isFalse);
    expect((await ref.get()).exists, isFalse);
  });

  test('timeouts and Storage retries read as a network failure', () {
    expect(mapFirebaseFailure(TimeoutException('x')), isA<NetworkFailure>());
    expect(
      mapFirebaseFailure(
        FirebaseException(plugin: 'storage', code: 'retry-limit-exceeded'),
      ),
      isA<NetworkFailure>(),
    );
    expect(
      mapFirebaseFailure(
        FirebaseException(plugin: 'storage', code: 'canceled'),
      ),
      isA<CancelledFailure>(),
    );
  });
}
