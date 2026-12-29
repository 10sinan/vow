import 'dart:async';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/repositories/catalog_repository.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/admin/domain/repositories/role_repository.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import 'fake_challenges.dart';

/// The outcome of the next writes; success once used up.
mixin _Outcomes {
  final failures = <Failure?>[];
  Completer<void>? pending;

  Future<Result<void>> outcome() async {
    await pending?.future;
    final failure = failures.isEmpty ? null : failures.removeAt(0);
    return failure == null ? const Success(null) : Err(failure);
  }
}

class FakeModerationRepository with _Outcomes implements ModerationRepository {
  /// `null` keeps loading.
  final counts = <AdminCount, Result<int>?>{
    for (final what in AdminCount.values) what: const Success(0),
  };
  int countReads = 0;

  /// The open ones, the oldest first.
  final queue = FakeLive<List<Report>>(const []);
  final limits = <int>[];
  final _reports = <String, FakeLive<Report>>{};
  final _comments = <String, FakeLive<ModeratedComment>>{};
  final photoTimes = FakeLive<Map<String, DateTime>>(const {});
  final hidden = FakeLive<List<ModeratedComment>>(const []);
  final history = FakeLive<List<ModerationAction>>(const []);
  final requests = <ModerationRequest>[];
  int _ids = 0;

  FakeLive<Report> report(String id) => _reports[id] ??= FakeLive();
  FakeLive<ModeratedComment> comment(String id) => _comments[id] ??= FakeLive();

  /// Puts open reports on record.
  void put(List<Report> reports) {
    queue.emit(reports);
    for (final r in reports) {
      report(r.id).emit(r);
    }
  }

  @override
  Future<Result<int>> count(AdminCount what) async {
    countReads++;
    return counts[what] ?? await Completer<Result<int>>().future;
  }

  @override
  Stream<ReportPage> watchReports({required int limit}) {
    limits.add(limit);
    return queue.watch().map(
      (all) => (items: all.take(limit).toList(), hasMore: all.length > limit),
    );
  }

  @override
  Stream<Report> watchReport(String id) => report(id).watch();

  @override
  Stream<List<Report>> watchOpenReportsOf(
    ReportTargetType type,
    String targetId,
  ) => queue.watch().map(
    (all) => [
      for (final r in all)
        if (r.targetType == type && r.targetId == targetId) r,
    ],
  );

  @override
  Stream<ModeratedComment> watchComment(String id) => comment(id).watch();

  @override
  Stream<Map<String, DateTime>> watchPhotoTimes(
    String challengeId,
    String checkInId,
  ) => photoTimes.watch();

  @override
  Stream<List<ModeratedComment>> watchHiddenComments(String uid) =>
      hidden.watch();

  @override
  Stream<List<ModerationAction>> watchHistory(
    String uid, {
    required int limit,
  }) => history.watch().map((all) => all.take(limit).toList());

  @override
  String newActionId() => 'action-${++_ids}';

  @override
  Future<Result<void>> moderate(ModerationRequest request) {
    requests.add(request);
    return outcome();
  }
}

class FakeRoleRepository with _Outcomes implements RoleRepository {
  Result<void> access = const Success(null);
  Completer<void>? accessPending;
  int accessChecks = 0;
  final calls = <(String, bool, String)>[];

  @override
  Future<Result<void>> prepareAccess() async {
    accessChecks++;
    await accessPending?.future;
    return access;
  }

  @override
  Future<Result<void>> setAdmin(
    String userId, {
    required bool isAdmin,
    required String actionId,
  }) {
    calls.add((userId, isAdmin, actionId));
    return outcome();
  }
}

class FakeCatalogRepository with _Outcomes implements CatalogRepository {
  final categories = FakeLive<List<CategoryDraft>>(const []);
  final badges = FakeLive<List<BadgeDraft>>(const []);
  final savedCategories = <(CategoryDraft, bool)>[];
  final savedBadges = <(BadgeDraft, bool)>[];

  @override
  Stream<List<CategoryDraft>> watchCategories() => categories.watch();

  @override
  Stream<List<BadgeDraft>> watchBadges() => badges.watch();

  @override
  Future<Result<void>> saveCategory(
    CategoryDraft draft, {
    required bool isNew,
  }) {
    savedCategories.add((draft, isNew));
    return outcome();
  }

  @override
  Future<Result<void>> saveBadge(BadgeDraft draft, {required bool isNew}) {
    savedBadges.add((draft, isNew));
    return outcome();
  }
}
