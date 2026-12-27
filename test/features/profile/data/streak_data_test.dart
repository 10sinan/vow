import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/profile/data/datasources/streak_firestore_data_source.dart';
import 'package:vow/features/profile/data/repositories/streak_repository_impl.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late StreakRepositoryImpl streaks;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    streaks = StreakRepositoryImpl(StreakFirestoreDataSource(firestore));
  });

  Future<void> store(String id, String uid, String scope, int current) =>
      firestore.doc('streaks/$id').set({
        'userId': uid,
        'scope': scope,
        'current': current,
        'longest': current + 1,
        'lastDayKey': '20270112',
        'runs': [
          {'first': '20270110', 'last': '20270112'},
        ],
      });

  test('the global one of one person', () async {
    await store('global_u1', 'u1', 'global', 3);
    await store('global_u2', 'u2', 'global', 8);
    await store('c1_u1', 'u1', 'challenge', 9);
    final streak = await streaks.watchGlobal('u1').first;
    expect(streak, (current: 3, longest: 4, lastDay: CalendarDay(2027, 1, 12)));
  });

  test('none yet is a streak of nothing', () async {
    final streak = await streaks.watchGlobal('u1').first;
    expect(streak, (current: 0, longest: 0, lastDay: null));
  });
}
