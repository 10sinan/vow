import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/validate_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../challenge_samples.dart';
import 'challenge_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = fakesWithFriends());

  void expectStep(AppLocalizations l10n, WizardStep step) => expect(
    find.text(
      l10n.wizardStepOf(step.index + 1, 4, switch (step) {
        WizardStep.basics => l10n.wizardStepBasics,
        WizardStep.schedule => l10n.wizardStepSchedule,
        WizardStep.rules => l10n.wizardStepRules,
        WizardStep.people => l10n.wizardStepPeople,
      }),
    ),
    findsOne,
  );

  /// Fills everything that has no default, up to the last step.
  Future<void> fill(WidgetTester tester, {String moderator = 'mod'}) async {
    await tester.enterText(tester.byKey('wizard-title'), ' Sabah koşusu ');
    await tester.tapKey('category-fitness');
    await tester.tapKey('wizard-next');
    await tester.tapKey('wizard-next');
    await tester.enterText(tester.byKey('wizard-rules'), 'Ekranı göster');
    await tester.tapKey('wizard-next');
    await tester.tapKey('moderator-$moderator');
  }

  final draft = challenge(status: ChallengeStatus.draft, inviteCode: null);

  testWidgets('four steps, then publishes with the chosen friends', (
    tester,
  ) async {
    fakes.challenges.put(challenge(id: 'new1'));
    final l10n = await tester.openApp('/challenges/new', fakes);
    expectStep(l10n, WizardStep.basics);
    await fill(tester);
    expectStep(l10n, WizardStep.people);
    // The moderator is not invited to play as well (BR-11).
    expect(tester.byKey('invitee-mod'), findsNothing);
    await tester.tapKey('invitee-u2');
    await tester.tapKey('wizard-submit');

    expect(
      fakes.challenges.calls,
      containsAllInOrder(['saveDraft:new1', 'publish:new1:u2']),
    );
    final saved = fakes.challenges.saved!;
    expect(saved.title, 'Sabah koşusu');
    expect(saved.moderatorId, 'mod');
    expect(saved.firstDay, CalendarDay(2027, 1, 11));
    expect(saved.timezone, 'Europe/Istanbul');
    expect(fakes.challenges.savedCategory, categories.first);
    expect(tester.byKey('challenge'), findsOne);
    expect(find.text(l10n.wizardPublished), findsOne);

    expect(fakes.analytics.events.last, 'challenge_published');
    expect(fakes.analytics.parameters.last, {
      'days': 28,
      'frequency': 'daily',
      'penalty_type': 'points',
      'invite_count': 1,
    });
  });

  testWidgets('a draft is saved without publishing', (tester) async {
    fakes.challenges.put(challenge(id: 'new1', status: ChallengeStatus.draft));
    await tester.openApp('/challenges/new', fakes);
    await fill(tester);
    await tester.tapKey('wizard-save-draft');
    expect(fakes.challenges.calls, contains('saveDraft:new1'));
    expect(
      fakes.challenges.calls.where((c) => c.startsWith('publish')),
      isEmpty,
    );
    expect(fakes.analytics.events, contains('challenge_draft_saved'));
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('each step holds back until it is complete', (tester) async {
    final l10n = await tester.openApp('/challenges/new', fakes);
    await tester.tapKey('wizard-next');
    expectStep(l10n, WizardStep.basics);
    expect(find.text(l10n.validationRequired), findsOne);
    expect(find.text(l10n.settingChooseCategory), findsOne);
    await tester.enterText(tester.byKey('wizard-title'), 'ab');
    await tester.pump();
    expect(find.text(l10n.settingTooShort(3)), findsOne);
    await tester.enterText(tester.byKey('wizard-title'), 'abc');
    await tester.tapKey('category-reading');
    await tester.tapKey('wizard-next');
    expectStep(l10n, WizardStep.schedule);
    await tester.tapKey('wizard-next');
    await tester.tapKey('wizard-next');
    expectStep(l10n, WizardStep.rules);
    expect(find.text(l10n.validationRequired), findsOne);
    await tester.enterText(tester.byKey('wizard-rules'), 'Kural');
    await tester.tapKey('penalty-both');
    await tester.enterText(tester.byKey('wizard-points'), '101');
    await tester.tapKey('wizard-next');
    expect(find.text(l10n.settingRange(0, 100)), findsOne);
    await tester.enterText(tester.byKey('wizard-points'), '10');
    await tester.tapKey('wizard-next');
    expect(find.text(l10n.validationRequired), findsOne);
    await tester.enterText(tester.byKey('wizard-social'), 'Kahve');
    await tester.tapKey('wizard-next');
    expectStep(l10n, WizardStep.people);
    await tester.tapKey('wizard-submit');
    expect(find.text(l10n.settingChooseModerator), findsOne);
    expect(fakes.challenges.saved, isNull);
  });

  testWidgets('going back keeps what was entered', (tester) async {
    final l10n = await tester.openApp('/challenges/new', fakes);
    await fill(tester);
    for (final step in [
      WizardStep.rules,
      WizardStep.schedule,
      WizardStep.basics,
    ]) {
      await tester.tapKey('wizard-back');
      expectStep(l10n, step);
      if (step == WizardStep.rules) {
        expect(find.text('Ekranı göster'), findsOne);
      }
    }
    expect(find.text(' Sabah koşusu '), findsOne);
  });

  testWidgets('leaving with changes asks, without changes it does not', (
    tester,
  ) async {
    final l10n = await tester.openApp('/challenges/new', fakes);
    await tester.tapKey('wizard-close');
    expect(tester.byKey('challenges'), findsOne);

    goTo(tester, '/challenges/new');
    await tester.settle();
    await tester.enterText(tester.byKey('wizard-title'), 'Yarım');
    await tester.tapKey('wizard-close');
    expect(find.text(l10n.wizardLeaveTitle), findsOne);
    await tester.tap(find.text(l10n.cancel));
    await tester.settle();
    expect(find.text('Yarım'), findsOne);
    // The back button of the phone asks as well.
    await tester.binding.handlePopRoute();
    await tester.settle();
    await tester.tapKey('confirm-action');
    expect(tester.byKey('challenges'), findsOne);
  });

  testWidgets('weekly challenges last whole weeks', (tester) async {
    fakes.challenges.put(draft);
    final l10n = await tester.openApp('/challenges/c1/edit', fakes);
    await tester.tapKey('wizard-next');
    // 7 days already; 10 are rounded up.
    await tester.tapKey('wizard-last-day');
    await tester.tap(find.text('20'));
    await tester.settle();
    await tester.tap(find.text('Tamam'));
    await tester.settle();
    expect(find.textContaining(l10n.challengeDays(10)), findsOne);
    await tester.tapKey('frequency-weekly');
    expect(find.textContaining(l10n.challengeDays(14)), findsOne);
    expect(find.text(l10n.fieldWeeksHint), findsOne);
  });

  testWidgets('moving the first day moves the whole challenge', (tester) async {
    fakes.challenges.put(draft);
    final l10n = await tester.openApp('/challenges/c1/edit', fakes);
    await tester.tapKey('wizard-next');
    await tester.tapKey('wizard-first-day');
    await tester.tap(find.text('15'));
    await tester.settle();
    await tester.tap(find.text('Tamam'));
    await tester.settle();
    expect(find.text('15 Oca 2027'), findsOne);
    expect(find.text('21 Oca 2027 · ${l10n.challengeDays(7)}'), findsOne);
  });

  testWidgets('the 48 hours are explained next to the choice', (tester) async {
    final l10n = await tester.openApp('/challenges/new', fakes);
    await fill(tester, moderator: 'u1');
    expect(find.text(l10n.moderatorPlaysWarning), findsOne);
    expect(find.text(l10n.moderatorMeNotPlaying), findsOne);
    await tester.tapKey('wizard-moderator-plays');
    expect(find.text(l10n.moderatorMeNotPlaying), findsNothing);
  });

  testWidgets('no more invitees than the server takes', (tester) async {
    fakes.friendships.records = [
      for (var i = 0; i < 22; i++) friendshipWith('f$i'),
    ];
    fakes.challenges.put(
      challenge(
        status: ChallengeStatus.draft,
        settings: sampleSettings.copyWith(moderatorId: 'f0'),
      ),
    );
    final l10n = await tester.openApp('/challenges/c1/edit?step=people', fakes);
    for (var i = 1; i <= 20; i++) {
      await tester.tapKey('invitee-f$i');
    }
    expect(find.text(l10n.inviteesLimit(20)), findsOne);
    await tester.tapKey('invitee-f21');
    await tester.tapKey('wizard-submit');
    final call = fakes.challenges.calls.last;
    expect(call.split(':').last.split(','), hasLength(20));
    expect(call, isNot(contains('f21')));
  });

  testWidgets('without friends there is still a way', (tester) async {
    fakes.friendships.records = const [];
    final l10n = await tester.openApp('/challenges/new', fakes);
    await fill(tester, moderator: 'u1');
    expect(find.text(l10n.noFriendsTitle), findsOne);
    await tester.ensureVisible(find.text(l10n.friendsFind));
    await tester.tap(find.text(l10n.friendsFind));
    await tester.settle();
    expect(tester.byKey('user-search'), findsOne);
  });

  testWidgets('offline: what was entered stays, and it can be sent again', (
    tester,
  ) async {
    fakes.challenges.failures.add(const Failure.network());
    final l10n = await tester.openApp('/challenges/new', fakes);
    await fill(tester);
    await tester.tapKey('invitee-u2');
    await tester.tapKey('wizard-submit');
    expect(find.text(l10n.errorNetwork), findsOne);
    expectStep(l10n, WizardStep.people);
    fakes.challenges.put(challenge(id: 'new1'));
    await tester.tapKey('wizard-submit');
    // The same challenge, not a second one (§11).
    expect(fakes.challenges.calls.where((c) => c.contains('new')), [
      'saveDraft:new1',
      'saveDraft:new1',
      'publish:new1:u2',
    ]);
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('the draft gets through but publishing does not', (tester) async {
    fakes.challenges.failures.addAll([null, const Failure.network()]);
    final l10n = await tester.openApp('/challenges/new', fakes);
    await fill(tester);
    await tester.tapKey('invitee-u2');
    await tester.tapKey('wizard-submit');
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(find.text(l10n.wizardPublished), findsNothing);
    expectStep(l10n, WizardStep.people);
    fakes.challenges.put(challenge(id: 'new1'));
    await tester.tapKey('wizard-submit');
    expect(fakes.challenges.calls.where((c) => c.contains('new')), [
      'saveDraft:new1',
      'publish:new1:u2',
      'saveDraft:new1',
      'publish:new1:u2',
    ]);
    expect(find.text(l10n.wizardPublished), findsOne);
    expect(tester.byKey('challenge'), findsOne);
  });

  group('the server rejects', () {
    Future<AppLocalizations> submit(
      WidgetTester tester,
      Failure failure,
    ) async {
      fakes.challenges.put(draft);
      final l10n = await tester.openApp(
        '/challenges/c1/edit?step=people',
        fakes,
      );
      await tester.tapKey('invitee-u2');
      fakes.challenges.failures.add(failure);
      await tester.tapKey('wizard-submit');
      return l10n;
    }

    for (final (name, failure, step) in [
      (
        'the dates',
        const Failure.challenge(ChallengeErrorCode.invalidDates),
        WizardStep.schedule,
      ),
      (
        'the category',
        const Failure.challenge(ChallengeErrorCode.categoryInactive),
        WizardStep.basics,
      ),
      (
        'one setting',
        const Failure.challenge(
          ChallengeErrorCode.invalidSettings,
          field: 'rules',
        ),
        WizardStep.rules,
      ),
      (
        'the moderator',
        const Failure.challenge(
          ChallengeErrorCode.moderatorUnavailable,
          userId: 'mod',
        ),
        WizardStep.people,
      ),
    ]) {
      testWidgets('$name: that step opens with the reason', (tester) async {
        final l10n = await submit(tester, failure);
        expectStep(l10n, step);
        final message = switch (step) {
          WizardStep.schedule => l10n.errorInvalidDates,
          WizardStep.basics => l10n.errorCategoryInactive,
          WizardStep.rules => l10n.errorInvalidSettings,
          WizardStep.people => l10n.errorModeratorUnavailable,
        };
        // In the snackbar and at the field.
        expect(find.text(message), findsNWidgets(2));
      });
    }

    testWidgets('an invitee: the reason is in their row', (tester) async {
      final l10n = await submit(
        tester,
        const Failure.challenge(ChallengeErrorCode.notFriends, userId: 'u2'),
      );
      expect(
        find.descendant(
          of: tester.byKey('invitee-u2'),
          matching: find.text(l10n.errorNotFriends),
        ),
        findsOne,
      );
    });
  });

  testWidgets('a rejected field can be corrected and sent again', (
    tester,
  ) async {
    fakes.challenges
      ..put(draft)
      ..failures.add(
        const Failure.challenge(
          ChallengeErrorCode.invalidSettings,
          field: 'rules',
        ),
      );
    final l10n = await tester.openApp('/challenges/c1/edit?step=people', fakes);
    await tester.tapKey('wizard-submit');
    await tester.enterText(tester.byKey('wizard-rules'), 'Yeni');
    await tester.settle();
    await tester.tapKey('wizard-next');
    expectStep(l10n, WizardStep.people);
    await tester.tapKey('wizard-submit');
    expect(fakes.challenges.calls, contains('publish:c1:'));
  });

  testWidgets('no seat for the new moderator: that can be undone', (
    tester,
  ) async {
    fakes.challenges
      ..put(challenge())
      ..failures.add(const Failure.challenge(ChallengeErrorCode.challengeFull));
    final l10n = await tester.openApp('/challenges/c1/edit?step=people', fakes);
    await tester.tapKey('wizard-moderator-plays');
    await tester.tapKey('wizard-submit');
    expect(find.text(l10n.errorChallengeFull), findsNWidgets(2));
    // The way back and forth stays open, once the snack bar is gone.
    await tester.pump(const Duration(seconds: 5));
    await tester.settle();
    await tester.tapKey('wizard-back');
    await tester.tapKey('wizard-next');
    await tester.tapKey('wizard-moderator-plays');
    await tester.tapKey('wizard-submit');
    expect(fakes.challenges.saved!.allowModeratorAsPlayer, isFalse);
    expect(find.text(l10n.wizardUpdated), findsOne);
  });

  testWidgets('somebody who is no longer a friend is not invited', (
    tester,
  ) async {
    fakes.challenges.put(draft);
    await tester.openApp('/challenges/c1/edit?step=people', fakes);
    await tester.tapKey('invitee-u2');
    await tester.tapKey('invitee-u3');
    fakes.friendships.emit([friendshipWith('mod'), friendshipWith('u3')]);
    await tester.tapKey('wizard-submit');
    expect(fakes.challenges.calls, contains('publish:c1:u3'));
  });

  group('an earlier attempt had published it, but its answer was lost', () {
    Future<AppLocalizations> lose(WidgetTester tester) async {
      fakes.challenges
        ..put(draft)
        ..failures.addAll([null, const Failure.network()]);
      final l10n = await tester.openApp(
        '/challenges/c1/edit?step=people',
        fakes,
      );
      await tester.tapKey('wizard-submit');
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(fakes.challenges.calls, contains('publish:c1:'));
      fakes.challenges.alreadyPublished = true;
      return l10n;
    }

    testWidgets('the same again is simply published', (tester) async {
      final l10n = await lose(tester);
      await tester.tapKey('wizard-submit');
      expect(find.text(l10n.wizardPublished), findsOne);
      expect(tester.byKey('challenge'), findsOne);
    });

    testWidgets('changes made since are not called saved', (tester) async {
      final l10n = await lose(tester);
      await tester.tapKey('invitee-u2');
      await tester.tapKey('wizard-submit');
      expect(find.text(l10n.wizardAlreadyPublished), findsOne);
      expect(tester.byKey('challenge'), findsOne);
    });

    testWidgets('it is not a draft any more', (tester) async {
      final l10n = await lose(tester);
      await tester.tapKey('wizard-save-draft');
      expect(find.text(l10n.wizardAlreadyPublished), findsOne);
      expect(fakes.analytics.events, isNot(contains('challenge_draft_saved')));
    });
  });

  testWidgets('a pending challenge is updated, without inviting here', (
    tester,
  ) async {
    fakes.challenges.put(challenge());
    final l10n = await tester.openApp('/challenges/c1/edit', fakes);
    await tester.enterText(tester.byKey('wizard-title'), 'Akşam koşusu');
    await tester.tapKey('wizard-next');
    await tester.tapKey('wizard-next');
    await tester.tapKey('wizard-next');
    expect(
      find.text(l10n.wizardStepOf(4, 4, l10n.wizardStepModerator)),
      findsOne,
    );
    expect(tester.byKey('invitee-u2'), findsNothing);
    expect(tester.byKey('wizard-save-draft'), findsNothing);
    await tester.tapKey('wizard-submit');
    expect(fakes.challenges.calls, contains('update:c1'));
    expect(fakes.challenges.saved!.title, 'Akşam koşusu');
    expect(find.text(l10n.wizardUpdated), findsOne);
  });

  testWidgets('a retired category is kept once published, not in a draft', (
    tester,
  ) async {
    final old = sampleSettings.copyWith(categoryId: 'old');
    fakes.challenges.put(challenge(settings: old));
    final l10n = await tester.openApp('/challenges/c1/edit', fakes);
    expect(tester.byKey('category-old'), findsOne);
    await tester.tapKey('wizard-next');
    expectStep(l10n, WizardStep.schedule);

    await tester.pumpWidget(const SizedBox());
    fakes = fakesWithFriends();
    fakes.challenges.put(
      challenge(settings: old, status: ChallengeStatus.draft),
    );
    await tester.openApp('/challenges/c1/edit', fakes);
    expect(tester.byKey('category-old'), findsNothing);
    await tester.tapKey('wizard-next');
    expect(find.text(l10n.settingChooseCategory), findsOne);
  });

  testWidgets('what cannot be edited says so', (tester) async {
    fakes.challenges.put(challenge(status: ChallengeStatus.active));
    final l10n = await tester.openApp('/challenges/c1/edit', fakes);
    expect(find.text(l10n.errorChallengeNotOpen), findsOne);
    fakes.challenges.live('c1').fail(const Failure.permission());
    await tester.settle();
    expect(find.text(l10n.challengeNoAccess), findsOne);
  });

  testWidgets('categories: loading, error with retry, none', (tester) async {
    fakes.categories.live.clear();
    final l10n = await tester.openApp('/challenges/new', fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.categories.live.fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.categories.live.emit(const []);
    await tester.ensureVisible(find.text(l10n.retry));
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(find.text(l10n.categoriesFailed), findsOne);
    fakes.categories.live.emit(categories);
    await tester.settle();
    expect(tester.byKey('category-fitness'), findsOne);
  });

  testWidgets('sends once, and cannot be left meanwhile', (tester) async {
    fakes.challenges
      ..put(draft)
      ..pending = Completer();
    await tester.openApp('/challenges/c1/edit?step=people', fakes);
    await tester.tapKey('wizard-submit');
    await tester.tapKey('wizard-submit');
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(tester.byKey('wizard'), findsOne);
    fakes.challenges.pending!.complete();
    await tester.settle();
    expect(
      fakes.challenges.calls.where((c) => c.startsWith('publish')),
      hasLength(1),
    );
  });

  testWidgets('every step fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.challenges.put(
      challenge(
        status: ChallengeStatus.draft,
        settings: sampleSettings.copyWith(
          frequency: const Frequency(timesPerWeek: 3),
          penaltyRule: const PenaltyRule(
            type: PenaltyType.both,
            socialText: 'Kahve',
          ),
        ),
      ),
    );
    await tester.openApp('/challenges/c1/edit', fakes);
    for (var i = 0; i < 3; i++) {
      expect(tester.takeException(), isNull);
      await tester.tapKey('wizard-next');
    }
    expect(tester.byKey('wizard-submit'), findsOne);
    expect(tester.takeException(), isNull);
  });
}
