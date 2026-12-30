import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/notifications/data/datasources/notification_firestore_data_source.dart';
import 'package:vow/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

/// Refuses to read a document that is gone, as the rules do, and counts the
/// transactions.
class _StrictFirestore extends FakeFirebaseFirestore {
  /// How many documents each transaction read.
  final reads = <int>[];

  /// Runs before a transaction, with its index.
  Future<void> Function(int index)? before;

  /// Refuses every transaction.
  bool isClosed = false;

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final index = reads.length;
    reads.add(0);
    await before?.call(index);
    return await super.runTransaction(
      (tx) => transactionHandler(_StrictTransaction(tx, this, index)),
    );
  }
}

class _StrictTransaction extends Fake implements Transaction {
  new(this._inner, this._firestore, this._index);

  final Transaction _inner;
  final _StrictFirestore _firestore;
  final int _index;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async {
    final doc = await _inner.get(documentReference);
    if (!doc.exists || _firestore.isClosed) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    _firestore.reads[_index]++;
    return doc;
  }

  @override
  Transaction update(
    DocumentReference documentReference,
    Map<Object, Object?> data,
  ) => _inner.update(documentReference, data);
}

void main() {
  late _StrictFirestore firestore;
  late NotificationRepositoryImpl notifications;
  final start = DateTime.utc(2027, 1, 13, 9);

  setUp(() {
    firestore = _StrictFirestore();
    notifications = NotificationRepositoryImpl(
      NotificationFirestoreDataSource(firestore),
    );
  });

  Future<void> store(
    String id, {
    String type = 'friend_request',
    String userId = 'u1',
    bool isRead = false,
    int minute = 0,
    String? actorId = 'u2',
    String? challengeId,
    String? checkInId,
    Map<String, Object?> params = const {},
  }) => firestore.doc('notifications/$id').set({
    'userId': userId,
    'type': type,
    'actorId': actorId,
    'challengeId': challengeId,
    'checkInId': checkInId,
    'params': params,
    'source': null,
    'isRead': isRead,
    'expiresAt': Timestamp.fromDate(start.add(const Duration(days: 90))),
    'createdAt': Timestamp.fromDate(start.add(Duration(minutes: minute))),
    'updatedAt': Timestamp.fromDate(start),
  });

  Future<List<AppNotification>> all() async =>
      (await notifications.watch('u1', limit: 30).first).items;

  Future<Set<String>> unreadIds() async => {
    for (final doc
        in (await firestore
                .collection('notifications')
                .where('isRead', isEqualTo: false)
                .get())
            .docs)
      doc.id,
  };

  group('reads', () {
    final day = CalendarDay(2027, 1, 13);
    const decided = {'challengeTitle': 'Koşu', 'dayKey': '20270113'};
    final cases = <(String, Map<String, Object?>, NotificationEvent)>[
      (
        'friend_request',
        const {},
        const NotificationEvent.friendRequest(actorId: 'u2'),
      ),
      (
        'friend_accepted',
        const {},
        const NotificationEvent.friendAccepted(actorId: 'u2'),
      ),
      (
        'challenge_invite',
        const {'challengeTitle': 'Koşu'},
        const NotificationEvent.challengeInvite(
          actorId: 'u2',
          challengeId: 'c1',
          title: 'Koşu',
        ),
      ),
      (
        'moderator_invite',
        const {'challengeTitle': 'Koşu'},
        const NotificationEvent.moderatorInvite(
          actorId: 'u2',
          challengeId: 'c1',
          title: 'Koşu',
        ),
      ),
      (
        'challenge_started',
        const {'challengeTitle': 'Koşu'},
        const NotificationEvent.challengeStarted(
          challengeId: 'c1',
          title: 'Koşu',
        ),
      ),
      (
        'challenge_ended',
        const {'challengeTitle': 'Koşu'},
        const NotificationEvent.challengeEnded(
          challengeId: 'c1',
          title: 'Koşu',
        ),
      ),
      (
        'challenge_cancelled',
        const {'challengeTitle': 'Koşu', 'cancelReason': 'not_enough_players'},
        const NotificationEvent.challengeCancelled(
          challengeId: 'c1',
          title: 'Koşu',
          reason: CancelReason.notEnoughPlayers,
        ),
      ),
      (
        'challenge_cancelled',
        const {'challengeTitle': 'Koşu', 'cancelReason': null},
        const NotificationEvent.challengeCancelled(
          challengeId: 'c1',
          title: 'Koşu',
        ),
      ),
      (
        'terms_changed',
        const {'challengeTitle': 'Koşu'},
        const NotificationEvent.termsChanged(challengeId: 'c1', title: 'Koşu'),
      ),
      (
        'review_pending',
        const {'challengeTitle': 'Koşu', 'count': 3},
        const NotificationEvent.reviewPending(
          challengeId: 'c1',
          title: 'Koşu',
          count: 3,
        ),
      ),
      for (final (type, decision) in [
        ('checkin_approved', ReviewDecision.approve),
        ('checkin_approved', ReviewDecision.autoApprove),
        ('checkin_approved', ReviewDecision.appealApprove),
        ('checkin_rejected', ReviewDecision.reject),
        ('checkin_rejected', ReviewDecision.autoReject),
        ('checkin_rejected', ReviewDecision.appealReject),
        ('more_proof_requested', ReviewDecision.requestMoreProof),
      ])
        (
          type,
          {...decided, 'decision': decision.wire},
          NotificationEvent.checkInDecided(
            checkInId: 'k1',
            title: 'Koşu',
            day: day,
            decision: decision,
          ),
        ),
      (
        'penalty_created',
        const {...decided, 'points': 5, 'hasTask': true},
        NotificationEvent.penaltyCreated(
          challengeId: 'c1',
          title: 'Koşu',
          day: day,
          points: 5,
          hasTask: true,
        ),
      ),
      (
        'penalty_waived',
        const {...decided, 'points': 5, 'hasTask': false},
        NotificationEvent.penaltyWaived(
          challengeId: 'c1',
          title: 'Koşu',
          day: day,
        ),
      ),
      (
        'comment',
        const {'challengeTitle': 'Koşu'},
        const NotificationEvent.comment(
          actorId: 'u2',
          checkInId: 'k1',
          title: 'Koşu',
        ),
      ),
      (
        'badge_awarded',
        const {
          'badgeName': {'tr': 'Şampiyon', 'en': 'Champion'},
          'icon': 'emoji_events',
        },
        const NotificationEvent.badgeAwarded(
          name: LocalizedText(tr: 'Şampiyon', en: 'Champion'),
          icon: 'emoji_events',
        ),
      ),
      (
        'warning',
        const {'reason': 'Kaba bir dil kullandın.'},
        const NotificationEvent.warning(reason: 'Kaba bir dil kullandın.'),
      ),
      (
        'report_reviewed',
        const <String, Object?>{},
        const NotificationEvent.reportReviewed(),
      ),
    ];

    test('every type', () async {
      expect(
        {for (final (type, _, _) in cases) type},
        {for (final type in NotificationType.values) type.wire},
      );
      for (final (type, params, event) in cases) {
        await store(
          'n',
          type: type,
          challengeId: 'c1',
          checkInId: 'k1',
          params: params,
        );
        final [found] = await all();
        expect(found.event, event, reason: type);
        expect(found.type.wire, type);
        expect(found.id, 'n');
        expect(found.isRead, isFalse);
        expect(found.createdAt.toUtc(), start);
      }
    });

    test('not one that lacks what its text or target needs', () async {
      for (final (type, params, _) in cases) {
        // Says the same to everybody, so there is nothing it could lack.
        if (type == 'report_reviewed') continue;
        // Fields that are not known are stored as null.
        await store(
          'n',
          type: type,
          actorId: null,
          params: {for (final key in params.keys) key: null},
        );
        expect(await all(), isEmpty, reason: type);
        expect(await notifications.watchUnreadCount('u1').first, 0);
      }
    });
  });

  test('skips types of a newer version, in the list and the count', () async {
    await store('old', minute: 1);
    // Its fields may have another shape, too.
    await store('new', type: 'reminder', minute: 2, params: {'count': 'x'});
    expect([for (final n in await all()) n.id], ['old']);
    expect(await notifications.watchUnreadCount('u1').first, 1);
  });

  test('own ones, the latest first, page by page', () async {
    for (var i = 0; i < 3; i++) {
      await store('n$i', minute: i);
    }
    await store('theirs', userId: 'u2', minute: 9);
    final two = await notifications.watch('u1', limit: 2).first;
    expect([for (final n in two.items) n.id], ['n2', 'n1']);
    expect(two.hasMore, isTrue);
    final three = await notifications.watch('u1', limit: 3).first;
    expect(three.items, hasLength(3));
    expect(three.hasMore, isFalse);
  });

  test('counts the unread ones, up to a hundred', () async {
    await store('read', isRead: true);
    await store('theirs', userId: 'u2');
    for (var i = 0; i < 120; i++) {
      await store('n$i');
    }
    expect(await notifications.watchUnreadCount('u1').first, 100);
  });

  group('marking one read', () {
    test('changes only that', () async {
      await store('n');
      final before = (await firestore.doc('notifications/n').get()).data()!;
      final result = await notifications.markRead((await all()).single);
      expect(result.isSuccess, isTrue);
      final after = (await firestore.doc('notifications/n').get()).data()!;
      expect(after['isRead'], isTrue);
      expect(after['updatedAt'], isNot(before['updatedAt']));
      for (final data in [before, after]) {
        data
          ..remove('isRead')
          ..remove('updatedAt');
      }
      expect(after, before);
    });

    test('leaves it unread if it was renewed meanwhile (BR-20)', () async {
      await store('n');
      final seen = (await all()).single;
      await store('n', minute: 5);
      expect((await notifications.markRead(seen)).isSuccess, isTrue);
      expect(await unreadIds(), {'n'});
    });

    test('of one that is gone fails without a trace', () async {
      await store('n');
      final seen = (await all()).single;
      await firestore.doc('notifications/n').delete();
      expect(await notifications.markRead(seen), isA<Err<void>>());
      expect((await firestore.doc('notifications/n').get()).exists, isFalse);
    });
  });

  group('marking all read', () {
    Future<Result<void>> markAll() => notifications.markAllRead(
      'u1',
      upTo: start.add(const Duration(minutes: 5)),
    );

    test('not what is newer than what the user saw', () async {
      // Already there when the query runs, but not on the screen at the tap.
      await store('seen', minute: 5);
      await store('older', minute: 1);
      await store('newer', minute: 6);
      expect((await markAll()).isSuccess, isTrue);
      expect(await unreadIds(), {'newer'});
    });

    test('in groups of a hundred', () async {
      for (var i = 0; i < 230; i++) {
        await store('n$i');
      }
      await store('theirs', userId: 'u2');
      expect((await markAll()).isSuccess, isTrue);
      expect(firestore.reads, [100, 100, 30]);
      expect(await unreadIds(), {'theirs'});
    });

    test('includes types of a newer version', () async {
      await store('new', type: 'reminder');
      await markAll();
      expect(await unreadIds(), isEmpty);
    });

    test('nothing unread, nothing written', () async {
      await store('n', isRead: true);
      expect((await markAll()).isSuccess, isTrue);
      expect(firestore.reads, isEmpty);
    });

    test('not what arrives or is renewed meanwhile', () async {
      for (var i = 0; i < 101; i++) {
        await store('n${'$i'.padLeft(3, '0')}');
      }
      firestore.before = (index) async {
        if (index != 0) return;
        await store('late', minute: 9);
        await store('n005', minute: 9);
        await store('n100', minute: 9);
      };
      expect((await markAll()).isSuccess, isTrue);
      expect(await unreadIds(), {'late', 'n005', 'n100'});
    });

    test('one that vanishes does not hold up the others', () async {
      for (var i = 0; i < 5; i++) {
        await store('n$i');
      }
      firestore.before = (index) async {
        if (index != 0) return;
        await firestore.doc('notifications/n2').delete();
        // Arrives before the second look, but after the tap.
        await store('late', minute: 9);
        await store('n3', minute: 9);
      };
      expect((await markAll()).isSuccess, isTrue);
      expect(await unreadIds(), {'late', 'n3'});
      expect(firestore.reads, hasLength(2));
    });

    test('gives up when it is refused again and again', () async {
      await store('n');
      firestore.isClosed = true;
      final result = await markAll();
      expect(result, isA<Err<void>>());
      expect((result as Err<void>).failure, isA<PermissionFailure>());
      expect(firestore.reads, hasLength(3));
      expect(await unreadIds(), {'n'});
    });
  });
}
