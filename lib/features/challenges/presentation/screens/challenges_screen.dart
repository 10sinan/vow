import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/app_loading_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/create_actions.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_bell.dart';

const _listPadding = EdgeInsets.symmetric(
  horizontal: AppSpacing.md,
  vertical: AppSpacing.sm,
);

/// S08: the challenges of the signed-in user.
class ChallengesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        key: const Key('challenges'),
        appBar: AppBar(
          title: Text(l10n.navChallenges),
          actions: const [NotificationBell()],
          bottom: TabBar(
            // Labels do not wrap: with large text they need more than a third.
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(text: l10n.challengesTabActive),
              Tab(
                key: const Key('challenges-pending-tab'),
                text: l10n.challengesTabPending,
              ),
              Tab(
                key: const Key('challenges-finished-tab'),
                text: l10n.challengesTabFinished,
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_ActiveTab(), _PendingTab(), _FinishedTab()],
        ),
      ),
    );
  }
}

/// Starts the streams of the lists again after a failure.
void retryMyChallenges(WidgetRef ref) {
  final me = ref.read(activeUidProvider);
  if (me == null) return;
  ref
    ..invalidate(currentChallengesOfProvider(me))
    ..invalidate(draftsOfProvider(me))
    ..invalidate(pendingInvitesOfProvider(me));
}

/// The first of [values] that has nothing to show: loading, or why it failed.
/// `null` once all have data. Data that is already there stays on screen when
/// a refresh fails (docs/05 L5).
Widget? loadingOrError(
  BuildContext context,
  List<AsyncValue<Object?>> values, {
  required VoidCallback onRetry,
  Widget loading = const AppLoadingView(),
}) {
  final missing = values.where((v) => !v.hasValue);
  if (missing.isEmpty) return null;
  // Loading first: while retrying, the old error is still there.
  if (missing.any((v) => v.isLoading)) return loading;
  return AppErrorView(
    message: failureMessage(AppLocalizations.of(context), missing.first.error!),
    onRetry: onRetry,
  );
}

class _ActiveTab extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final challenges = ref.watch(myChallengesProvider);
    final waiting = loadingOrError(context, [
      challenges,
    ], onRetry: () => retryMyChallenges(ref));
    if (waiting != null) return waiting;
    final active = [
      for (final c in challenges.requireValue)
        if (c.status != ChallengeStatus.pending) c,
    ];
    if (active.isEmpty) {
      return NoChallengesView(
        title: l10n.challengesActiveEmptyTitle,
        body: l10n.challengesActiveEmptyBody,
      );
    }
    return ListView.builder(
      key: const PageStorageKey('challenges-active'),
      padding: _listPadding,
      itemCount: active.length,
      itemBuilder: (_, i) => ChallengeCard(active[i]),
    );
  }
}

class _PendingTab extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final challenges = ref.watch(myChallengesProvider);
    final drafts = ref.watch(myDraftsProvider);
    final invites = ref.watch(pendingInvitesProvider);
    final waiting = loadingOrError(context, [
      challenges,
      drafts,
      invites,
    ], onRetry: () => retryMyChallenges(ref));
    if (waiting != null) return waiting;
    final pending = [
      for (final c in challenges.requireValue)
        if (c.status == ChallengeStatus.pending) c,
    ];
    final open = invites.requireValue;
    final rows = <Widget Function()>[
      if (open.isNotEmpty) () => SectionHeader(l10n.sectionInvites),
      for (final i in open) () => InviteCard(i),
      if (drafts.requireValue.isNotEmpty)
        () => SectionHeader(l10n.sectionDrafts),
      for (final c in drafts.requireValue) () => ChallengeCard(c),
      if (pending.isNotEmpty) () => SectionHeader(l10n.sectionUpcoming),
      for (final c in pending) () => ChallengeCard(c),
    ];
    if (rows.isEmpty) {
      return NoChallengesView(
        icon: Icons.hourglass_empty_rounded,
        title: l10n.challengesPendingEmptyTitle,
        body: l10n.challengesPendingEmptyBody,
      );
    }
    return ListView.builder(
      key: const PageStorageKey('challenges-pending'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[i](),
    );
  }
}

class _FinishedTab extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(activeUidProvider);
    if (me == null) return const AppLoadingView();
    final provider = finishedChallengesOfProvider(me);
    final finished = ref.watch(provider);
    final waiting = loadingOrError(context, [
      finished,
    ], onRetry: () => ref.invalidate(provider));
    if (waiting != null) return waiting;
    final page = finished.requireValue;
    if (page.items.isEmpty) {
      return AppEmptyView(
        icon: Icons.flag_rounded,
        title: l10n.challengesFinishedEmptyTitle,
        description: l10n.challengesFinishedEmptyBody,
      );
    }
    // A page at a time, so finished challenges are not live: pull to refresh.
    return RefreshIndicator(
      onRefresh: () async {
        try {
          ref.invalidate(provider);
          await ref.read(provider.future);
        } on Failure catch (failure) {
          // The list that is already there stays (docs/05 L5).
          if (context.mounted) {
            showSnack(context, failureMessage(l10n, failure));
          }
        }
      },
      child: ListView.builder(
        key: const PageStorageKey('challenges-finished'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _listPadding,
        itemCount: page.items.length + 1,
        itemBuilder: (_, i) => i < page.items.length
            ? ChallengeCard(page.items[i])
            : _PageEnd(page: page, provider: provider),
      ),
    );
  }
}

/// Below the last row: fetches the next page as soon as it is reached, or says
/// that there is none.
class _PageEnd extends ConsumerWidget {
  const new({required this.page, required this.provider});

  final FinishedChallenges page;
  final FinishedChallengesOfProvider provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = page.moreFailure;
    void more() => ref.read(provider.notifier).loadMore();
    if (page.hasMore && failure == null && !page.loadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) more();
      });
    }
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: !page.hasMore
            ? Text(l10n.challengesEnd)
            : failure == null
            ? const CircularProgressIndicator()
            : Column(
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    failureMessage(l10n, failure),
                    textAlign: TextAlign.center,
                  ),
                  OutlinedButton(
                    key: const Key('finished-retry'),
                    onPressed: more,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
      ),
    );
  }
}
