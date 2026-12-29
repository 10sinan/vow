import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/admin/presentation/screens/reports_screen.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../admin_samples.dart';
import 'admin_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = Fakes()..now = reportedAt.add(const Duration(hours: 2)));

  Finder inCount(WidgetTester tester, AdminCount what, Finder matching) => find
      .descendant(of: tester.byKey('count-${what.name}'), matching: matching);

  group('panel', () {
    testWidgets('each number loads and fails by itself', (tester) async {
      fakes.moderation.counts
        ..[AdminCount.openReports] = const Success(3)
        ..[AdminCount.suspendedUsers] = null
        ..[AdminCount.bannedUsers] = const Err(Failure.network());
      final l10n = await tester.openAdmin('/admin', fakes);
      expect(inCount(tester, AdminCount.openReports, find.text('3')), findsOne);
      expect(
        inCount(tester, AdminCount.suspendedUsers, find.byType(Skeleton)),
        findsOne,
      );
      expect(inCount(tester, AdminCount.bannedUsers, find.text('—')), findsOne);
      fakes.moderation.counts[AdminCount.bannedUsers] = const Success(1);
      final reads = fakes.moderation.countReads;
      await tester.tap(
        inCount(tester, AdminCount.bannedUsers, find.text(l10n.retry)),
      );
      await tester.settle();
      expect(inCount(tester, AdminCount.bannedUsers, find.text('1')), findsOne);
      expect(fakes.moderation.countReads, reads + 1);
      // The ways in do not wait for the numbers.
      await tester.tapKey('admin-reports');
      expect(tester.byKey('reports'), findsOne);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.useLargeText();
      await tester.openAdmin('/admin', fakes);
      expect(tester.takeException(), isNull);
      expect(tester.byKey('admin'), findsOne);
    });
  });

  group('queue', () {
    testWidgets('loading, error and retry, empty', (tester) async {
      fakes.moderation.queue.clear();
      final l10n = await tester.openAdmin('/admin/reports', fakes);
      expect(find.byType(Skeleton), findsWidgets);
      fakes.moderation.queue.fail(const Failure.network());
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.moderation.queue.emit([]);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text(l10n.adminReportsEmpty), findsOne);
    });

    testWidgets('kinds, reasons, and a page at a time', (tester) async {
      tester.useTallScreen();
      fakes.moderation.put([
        report(type: ReportTargetType.user, targetId: 'u2', reason: 'Sahte'),
        for (var i = 2; i <= ReportsScreen.pageSize + 1; i++)
          report(
            id: 'r$i',
            reason: 'Neden $i',
            at: reportedAt.add(Duration(minutes: i)),
          ),
      ]);
      final l10n = await tester.openAdmin('/admin/reports', fakes);
      expect(find.text(l10n.adminTargetUser), findsOne);
      expect(find.text('Sahte'), findsOne);
      expect(find.text('Neden 21'), findsNothing);
      await tester.tapKey('reports-more');
      expect(find.text('Neden 21'), findsOne);
      expect(tester.byKey('reports-more'), findsNothing);
      expect(fakes.moderation.limits, [20, 40]);
      // Somebody else closed one.
      fakes.moderation.put([report(id: 'r2', reason: 'Neden 2')]);
      await tester.settle();
      expect(find.text('Sahte'), findsNothing);
      expect(find.text('Neden 2'), findsOne);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.useLargeText();
      fakes.moderation.put([report(reason: 'a' * 500)]);
      await tester.openAdmin('/admin/reports', fakes);
      expect(tester.takeException(), isNull);
      expect(find.byType(ListTile), findsOne);
    });
  });
}
