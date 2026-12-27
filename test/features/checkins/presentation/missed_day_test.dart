import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';
import 'check_in_app.dart';

CheckIn _missed({String userId = 'u1'}) => CheckIn(
  id: CheckIn.idOf('c1', userId, activeDay.addDays(-1)),
  challengeId: 'c1',
  userId: userId,
  day: activeDay.addDays(-1),
  status: CheckInStatus.missed,
  revision: 'x',
  pointsAwarded: -5,
);

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const id = 'c1_u2_20270112';

  testWidgets('calendar and feed: an icon and a word, no photo count', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.checkIns
      ..put([_missed()])
      ..feedPages = [
        Success([_missed(userId: 'u2')]),
      ];
    final l10n = await tester.openApp('/challenges/c1', fakes);
    expect(
      find.bySemanticsLabel(l10n.dayLabel('12 Oca', l10n.checkInStatusMissed)),
      findsOne,
    );
    await tester.tapKey('challenge-feed-tab');
    expect(find.text(l10n.checkInStatusMissed), findsOne);
    expect(find.textContaining(l10n.photoCount(0)), findsNothing);
    expect(find.byType(ProofImage), findsNothing);
  });

  testWidgets('its screen has points, but neither photos nor a report', (
    tester,
  ) async {
    fakes.checkIns.put([_missed(userId: 'u2')]);
    final l10n = await tester.openApp('/check-ins/$id', fakes);
    expect(find.text(l10n.checkInStatusMissed), findsOne);
    expect(find.text(l10n.checkInPoints('-5')), findsOne);
    expect(find.byType(ProofGallery), findsNothing);
    expect(find.text(l10n.checkInHistory), findsNothing);
    expect(tester.byKey('check-in-menu'), findsNothing);
  });

  testWidgets('the review route shows it as everybody sees it', (tester) async {
    fakes = moderatingFakes()..checkIns.put([_missed(userId: 'u2')]);
    final l10n = await tester.openApp('/check-ins/$id/review', fakes);
    expect(find.text(l10n.checkInStatusMissed), findsOne);
    expect(tester.byKey('review-approve'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the edit route says it is closed', (tester) async {
    fakes.checkIns.put([_missed()]);
    final l10n = await tester.openApp('/check-ins/c1_u1_20270112/edit', fakes);
    expect(find.text(l10n.errorCheckInClosed), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an approved one says what it earned', (tester) async {
    fakes.checkIns.put([
      checkIn(
        status: CheckInStatus.approved,
        left: null,
      ).copyWith(pointsAwarded: 11),
    ]);
    final l10n = await tester.openApp('/check-ins/c1_u1_20270113', fakes);
    expect(find.text(l10n.checkInPoints('+11')), findsOne);
  });
}
