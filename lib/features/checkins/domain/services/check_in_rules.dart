import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/services/check_in_window.dart';

/// What somebody can do with a check-in (modules/checkins-review §6.2).
enum CheckInAction {
  edit,
  delete,
  approve,
  reject,
  requestMoreProof,
  addProof,
  appeal,
  approveAppeal,
  rejectAppeal,
  report,
}

/// Whether [uid] plays in a challenge that has started. The participant record
/// says the same: from the start on, the only member who does not play is a
/// moderator without `allowModeratorAsPlayer`.
bool isPlaying(Challenge challenge, String uid) =>
    challenge.memberIds.contains(uid) &&
    (challenge.moderatorId != uid || challenge.settings.allowModeratorAsPlayer);

/// BR-09. Whether it is somebody else's check-in is a separate question.
bool isModerating(Challenge challenge, String uid) =>
    challenge.moderatorId == uid && challenge.moderatorAccepted;

/// The one table both the app and the server follow
/// (functions/src/domain/checkIn.ts). The UI takes its buttons from here, so
/// none is offered that the server rejects.
Set<CheckInAction> checkInActions(
  CheckIn checkIn,
  Challenge challenge, {
  required String me,
  required DateTime now,
}) {
  final isMine = checkIn.userId == me;
  final active = challenge.status == ChallengeStatus.active;
  final overdue = checkIn.isOverdue(now);
  final plays = isMine && active && isPlaying(challenge, me);
  final reviews = !isMine && active && !overdue && isModerating(challenge, me);
  final status = checkIn.status;
  return {
    if (plays) ...{
      if (status == CheckInStatus.pendingReview &&
          checkIn.lastReviewId == null &&
          _isOpenOn(challenge.settings, checkIn.day, now)) ...{
        CheckInAction.edit,
        CheckInAction.delete,
      },
      if (status == CheckInStatus.needsMoreProof && !overdue)
        CheckInAction.addProof,
      // Without a deadline the rejection is final.
      if (status == CheckInStatus.rejected &&
          !checkIn.appealUsed &&
          checkIn.deadline != null &&
          !overdue)
        CheckInAction.appeal,
    },
    if (reviews && status == CheckInStatus.pendingReview) ...{
      CheckInAction.approve,
      CheckInAction.reject,
      if (!checkIn.extraProofUsed) CheckInAction.requestMoreProof,
    },
    if (reviews && status == CheckInStatus.appealed) ...{
      CheckInAction.approveAppeal,
      CheckInAction.rejectAppeal,
    },
    // A missed day has no content to report.
    if (!isMine &&
        status != CheckInStatus.missed &&
        challenge.memberIds.contains(me))
      CheckInAction.report,
  };
}

/// Whether comments and reactions are open (modules/badges-comments BR-02).
bool takesFeedback(Challenge challenge) =>
    challenge.status == ChallengeStatus.active ||
    challenge.status == ChallengeStatus.completed;

/// Members, but nobody to their own check-in (modules/badges-comments BR-11).
bool canReact(CheckIn checkIn, Challenge challenge, {required String me}) =>
    checkIn.userId != me &&
    challenge.memberIds.contains(me) &&
    takesFeedback(challenge);

bool _isOpenOn(ChallengeSettings settings, CalendarDay day, DateTime now) {
  final window = windowState(settings, now);
  return window.day == day && window.phase == WindowPhase.open;
}

/// Whether the owner has to call in somebody new because the account of the
/// moderator is gone (BR-17).
bool canReplaceModerator(
  Challenge challenge, {
  required String me,
  required DateTime now,
}) =>
    challenge.status == ChallengeStatus.active &&
    challenge.ownerId == me &&
    challenge.memberIds.contains(me) &&
    !challenge.moderatorAccepted &&
    now.isBefore(challenge.endDate);

// ---- Weeks ------------------------------------------------------------------

/// The first and last day of the week [day] is in; weeks count from the first
/// day of the challenge (BR-05).
(CalendarDay, CalendarDay) weekOf(CalendarDay firstDay, CalendarDay day) {
  final first = firstDay.addDays((firstDay.daysUntil(day) / 7).floor() * 7);
  return (first, first.addDays(6));
}

typedef WeekProgress = ({int done, int target});

/// How much of the weekly target the check-ins in the week of [day] fill
/// (BR-05); `null` if the challenge asks for every day.
WeekProgress? weekProgress(
  ChallengeSettings settings,
  Iterable<CheckIn> checkIns,
  CalendarDay day,
) {
  final target = settings.frequency.timesPerWeek;
  if (target == null) return null;
  final (first, last) = weekOf(settings.firstDay, day);
  final done = checkIns.where(
    (c) =>
        !(c.day < first) &&
        !(c.day > last) &&
        c.status != CheckInStatus.rejected &&
        c.status != CheckInStatus.missed,
  );
  return (done: done.length, target: target);
}

/// [weekProgress] of the week it is in the challenge now.
WeekProgress? currentWeek(
  Challenge challenge,
  Iterable<CheckIn> checkIns,
  DateTime now,
) => weekProgress(
  challenge.settings,
  checkIns,
  CalendarDay.at(now, challenge.settings.timezone),
);

// ---- Calendar ---------------------------------------------------------------

/// §9.2. A day is missed only if the server recorded it; the app never tells
/// that from the date.
enum DayState { upcoming, today, inReview, approved, rejected, missed, none }

typedef ChallengeDay = ({CalendarDay day, DayState state, CheckIn? checkIn});

/// Every day of the challenge with what the player did on it.
List<ChallengeDay> calendarDays(
  Challenge challenge,
  Iterable<CheckIn> checkIns,
  DateTime now,
) {
  final settings = challenge.settings;
  final today = CalendarDay.at(now, settings.timezone);
  final byDay = {for (final c in checkIns) c.day: c};
  return [
    for (var i = 0; i < settings.schedule.days; i++)
      _dayOf(settings.firstDay.addDays(i), today, byDay),
  ];
}

ChallengeDay _dayOf(
  CalendarDay day,
  CalendarDay today,
  Map<CalendarDay, CheckIn> byDay,
) {
  final checkIn = byDay[day];
  final state = switch (checkIn?.status) {
    CheckInStatus.pendingReview ||
    CheckInStatus.needsMoreProof ||
    CheckInStatus.appealed => DayState.inReview,
    CheckInStatus.approved || CheckInStatus.autoApproved => DayState.approved,
    CheckInStatus.rejected => DayState.rejected,
    CheckInStatus.missed => DayState.missed,
    null =>
      day == today
          ? DayState.today
          : day > today
          ? DayState.upcoming
          : DayState.none,
  };
  return (day: day, state: state, checkIn: checkIn);
}

// ---- Today ------------------------------------------------------------------

enum TodayState {
  notOpenYet,
  open,
  weekComplete,
  inReview,
  needsMoreProof,
  approved,
  rejected,
  appealed,
  closed,
}

/// [until]: when the window opens or closes, or how long the player can still
/// answer; `null` if nothing is left to do.
typedef TodayCard = ({TodayState state, CheckIn? checkIn, DateTime? until});

/// §9.1; `null` if there is nothing to do for [me] today at all.
TodayCard? todayCard(
  Challenge challenge,
  Iterable<CheckIn> checkIns, {
  required String me,
  required DateTime now,
}) {
  final settings = challenge.settings;
  final window = windowState(settings, now);
  if (challenge.status != ChallengeStatus.active ||
      !isPlaying(challenge, me) ||
      window.day < settings.firstDay ||
      window.day > settings.lastDay) {
    return null;
  }
  final checkIn = checkIns.where((c) => c.day == window.day).firstOrNull;
  if (checkIn != null && checkIn.status != CheckInStatus.missed) {
    final actions = checkInActions(checkIn, challenge, me: me, now: now);
    return (
      checkIn: checkIn,
      state: switch (checkIn.status) {
        CheckInStatus.pendingReview => TodayState.inReview,
        CheckInStatus.needsMoreProof => TodayState.needsMoreProof,
        CheckInStatus.appealed => TodayState.appealed,
        CheckInStatus.rejected || CheckInStatus.missed => TodayState.rejected,
        CheckInStatus.approved ||
        CheckInStatus.autoApproved => TodayState.approved,
      },
      until: needsAnswer(actions) ? checkIn.deadline : null,
    );
  }
  final week = weekProgress(settings, checkIns, window.day);
  if (week != null && week.done >= week.target) {
    return (state: TodayState.weekComplete, checkIn: null, until: null);
  }
  return switch (window.phase) {
    WindowPhase.notOpenYet => (
      state: TodayState.notOpenYet,
      checkIn: null,
      until: window.next,
    ),
    WindowPhase.open => (
      state: TodayState.open,
      checkIn: null,
      until: window.next,
    ),
    WindowPhase.closed => (
      state: TodayState.closed,
      checkIn: null,
      until: null,
    ),
  };
}

/// Whether the player is asked for something before the deadline.
bool needsAnswer(Set<CheckInAction> actions) =>
    actions.contains(CheckInAction.addProof) ||
    actions.contains(CheckInAction.appeal);
