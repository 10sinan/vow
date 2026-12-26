import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/core/time/time_zones.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/timezone_picker.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/validate_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';
import 'package:vow/features/challenges/presentation/widgets/wizard_fields.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart'
    show FriendRelation;
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';

/// What a step shows and how it reports changes. The screen keeps the values,
/// so they survive going back and forth.
class WizardForm {
  const new({
    required this.settings,
    required this.errors,
    required this.nodes,
    required this.onChanged,
  });

  final ChallengeSettings settings;

  /// Messages to show, by field.
  final Map<SettingField, String> errors;

  /// One per field, to move to the first error (docs/05 E3).
  final Map<SettingField, FocusNode> nodes;

  /// Takes the new settings and the field that was touched.
  final void Function(SettingField field, ChallengeSettings settings) onChanged;

  Widget field(SettingField field, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Focus(
      focusNode: nodes[field],
      canRequestFocus: false,
      skipTraversal: true,
      child: child,
    ),
  );
}

class BasicsStep extends StatelessWidget {
  const new({required this.form, required this.current, super.key});

  final WizardForm form;

  /// The challenge being edited.
  final Challenge? current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = form.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        form.field(
          SettingField.title,
          TextFormField(
            key: const Key('wizard-title'),
            initialValue: s.title,
            maxLength: SettingLimits.titleMax,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.fieldTitle,
              errorText: form.errors[SettingField.title],
            ),
            onChanged: (v) =>
                form.onChanged(SettingField.title, s.copyWith(title: v)),
          ),
        ),
        form.field(
          SettingField.description,
          TextFormField(
            key: const Key('wizard-description'),
            initialValue: s.description,
            maxLength: SettingLimits.descriptionMax,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.fieldDescription,
              errorText: form.errors[SettingField.description],
            ),
            onChanged: (v) => form.onChanged(
              SettingField.description,
              s.copyWith(description: v),
            ),
          ),
        ),
        form.field(
          SettingField.categoryId,
          _Categories(form: form, current: current),
        ),
        form.field(
          SettingField.maxParticipants,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CounterField(
                label: l10n.fieldMaxParticipants,
                value: s.maxParticipants,
                min: SettingLimits.participantsMin,
                max: SettingLimits.participantsMax,
                onChanged: (v) => form.onChanged(
                  SettingField.maxParticipants,
                  s.copyWith(maxParticipants: v),
                ),
              ),
              FieldErrorText(form.errors[SettingField.maxParticipants]),
            ],
          ),
        ),
      ],
    );
  }
}

class _Categories extends ConsumerWidget {
  const new({required this.form, required this.current});

  final WizardForm form;
  final Challenge? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final s = form.settings;
    final Widget body;
    if (categories.isLoading && !categories.hasValue) {
      body = const Skeleton(height: 48);
    } else if (categories.value?.isEmpty ?? true) {
      final error = categories.error;
      body = AppErrorView(
        icon: error == null
            ? Icons.category_rounded
            : Icons.error_outline_rounded,
        message: error == null
            ? l10n.categoriesEmpty
            : failureMessage(l10n, error),
        onRetry: () => ref.invalidate(categoriesProvider),
      );
    } else {
      final kept = current;
      body = Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final (id, snapshot) in [
            for (final c in categories.requireValue) (c.id, c.snapshot),
            // A published challenge may keep a category that was retired.
            if (kept != null &&
                kept.status == ChallengeStatus.pending &&
                !categories.requireValue.any(
                  (c) => c.id == kept.settings.categoryId,
                ))
              (kept.settings.categoryId, kept.category),
          ])
            ChoiceChip(
              key: Key('category-$id'),
              avatar: Icon(categoryIcon(snapshot.icon)),
              label: Text(snapshot.name(l10n.localeName)),
              selected: s.categoryId == id,
              onSelected: (_) => form.onChanged(
                SettingField.categoryId,
                s.copyWith(categoryId: id),
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.fieldCategory),
        body,
        FieldErrorText(form.errors[SettingField.categoryId]),
      ],
    );
  }
}

class ScheduleStep extends ConsumerWidget {
  const new({required this.form, super.key});

  final WizardForm form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ChallengeFormat.of(context);
    final s = form.settings;
    final weekly = s.frequency.isWeekly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        form.field(
          SettingField.frequency,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(l10n.fieldFrequency),
              RadioGroup<bool>(
                groupValue: weekly,
                onChanged: (v) => _setFrequency(
                  v! ? const Frequency(timesPerWeek: 3) : const Frequency(),
                ),
                child: Column(
                  children: [
                    RadioListTile(
                      key: const Key('frequency-daily'),
                      contentPadding: EdgeInsets.zero,
                      value: false,
                      title: Text(l10n.frequencyDaily),
                    ),
                    RadioListTile(
                      key: const Key('frequency-weekly'),
                      contentPadding: EdgeInsets.zero,
                      value: true,
                      title: Text(l10n.frequencyWeeklyOption),
                    ),
                  ],
                ),
              ),
              if (weekly) ...[
                CounterField(
                  label: l10n.fieldTimesPerWeek,
                  value: s.frequency.timesPerWeek!,
                  min: 1,
                  max: SettingLimits.timesPerWeekMax,
                  onChanged: (v) => _setFrequency(Frequency(timesPerWeek: v)),
                ),
                Text(l10n.fieldWeeksHint),
              ],
              FieldErrorText(form.errors[SettingField.frequency]),
            ],
          ),
        ),
        form.field(
          SettingField.firstDay,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PickerField(
                key: const Key('wizard-first-day'),
                icon: Icons.event_rounded,
                label: l10n.fieldFirstDay,
                value: format.day(s.firstDay),
                onTap: () => _pickFirstDay(context, ref),
              ),
              FieldErrorText(form.errors[SettingField.firstDay]),
            ],
          ),
        ),
        form.field(
          SettingField.lastDay,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PickerField(
                key: const Key('wizard-last-day'),
                icon: Icons.event_available_rounded,
                label: l10n.fieldLastDay,
                value:
                    '${format.day(s.lastDay)} · '
                    '${l10n.challengeDays(s.schedule.days)}',
                onTap: () => _pickLastDay(context),
              ),
              FieldErrorText(form.errors[SettingField.lastDay]),
            ],
          ),
        ),
        form.field(
          SettingField.checkInWindow,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PickerField(
                key: const Key('wizard-window-start'),
                icon: Icons.access_time_rounded,
                label: l10n.fieldWindowStart,
                value: format.minute(s.checkInWindow.startMinute),
                onTap: () => _pickTime(context, start: true),
              ),
              PickerField(
                key: const Key('wizard-window-end'),
                icon: Icons.timer_off_outlined,
                label: l10n.fieldWindowEnd,
                value: format.minute(s.checkInWindow.endMinute),
                onTap: () => _pickTime(context, start: false),
              ),
              FieldErrorText(form.errors[SettingField.checkInWindow]),
            ],
          ),
        ),
        form.field(
          SettingField.timezone,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PickerField(
                key: const Key('wizard-timezone'),
                icon: Icons.public_rounded,
                label: l10n.timezoneLabel,
                value: s.timezone,
                onTap: () => _pickTimezone(context),
              ),
              FieldErrorText(form.errors[SettingField.timezone]),
            ],
          ),
        ),
      ],
    );
  }

  void _setFrequency(Frequency frequency) {
    final s = form.settings;
    form.onChanged(
      SettingField.frequency,
      s.copyWith(
        frequency: frequency,
        lastDay: frequency.isWeekly
            ? s.firstDay.addDays(_fullWeeks(s.schedule.days) * 7 - 1)
            : s.lastDay,
      ),
    );
  }

  /// The number of weeks closest to [days] from above, within BR-02.
  static int _fullWeeks(int days) =>
      ((days + 6) ~/ 7).clamp(1, SettingLimits.daysMax ~/ 7);

  Future<void> _pickFirstDay(BuildContext context, WidgetRef ref) async {
    final s = form.settings;
    final today = CalendarDay.at(ref.read(clockProvider)(), s.timezone);
    final picked = await _pickDay(
      context,
      selected: s.firstDay,
      first: today.addDays(1),
      last: today.addDays(SettingLimits.maxLeadDays),
    );
    if (picked == null) return;
    // Moves the whole challenge.
    form.onChanged(
      SettingField.firstDay,
      s.copyWith(
        firstDay: picked,
        lastDay: picked.addDays(s.firstDay.daysUntil(s.lastDay)),
      ),
    );
  }

  Future<void> _pickLastDay(BuildContext context) async {
    final s = form.settings;
    final weekly = s.frequency.isWeekly;
    final (min, max) = weekly
        ? (7, SettingLimits.daysMax ~/ 7 * 7)
        : (SettingLimits.daysMin, SettingLimits.daysMax);
    final picked = await _pickDay(
      context,
      selected: s.lastDay,
      first: s.firstDay.addDays(min - 1),
      last: s.firstDay.addDays(max - 1),
      allowed: weekly
          ? (day) => (s.firstDay.daysUntil(day) + 1) % 7 == 0
          : null,
    );
    if (picked != null) {
      form.onChanged(SettingField.lastDay, s.copyWith(lastDay: picked));
    }
  }

  static Future<CalendarDay?> _pickDay(
    BuildContext context, {
    required CalendarDay selected,
    required CalendarDay first,
    required CalendarDay last,
    bool Function(CalendarDay day)? allowed,
  }) async {
    CalendarDay of(DateTime d) => CalendarDay(d.year, d.month, d.day);
    final fits =
        !(selected < first) &&
        !(selected > last) &&
        (allowed?.call(selected) ?? true);
    final picked = await showDatePicker(
      context: context,
      initialDate: (fits ? selected : first).toLocalDate(),
      firstDate: first.toLocalDate(),
      lastDate: last.toLocalDate(),
      selectableDayPredicate: allowed == null ? null : (d) => allowed(of(d)),
    );
    return picked == null ? null : of(picked);
  }

  Future<void> _pickTime(BuildContext context, {required bool start}) async {
    final s = form.settings;
    final window = s.checkInWindow;
    final minute = start ? window.startMinute : window.endMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (picked == null) return;
    final chosen = picked.hour * 60 + picked.minute;
    form.onChanged(
      SettingField.checkInWindow,
      s.copyWith(
        checkInWindow: start
            ? window.copyWith(startMinute: chosen)
            : window.copyWith(endMinute: chosen),
      ),
    );
  }

  Future<void> _pickTimezone(BuildContext context) async {
    final s = form.settings;
    final picked = await showTimezonePicker(
      context,
      selected: s.timezone,
      supported: TimeZones.isKnown,
    );
    // The days stay the same (BR-04).
    if (picked != null) {
      form.onChanged(SettingField.timezone, s.copyWith(timezone: picked));
    }
  }
}

class RulesStep extends StatelessWidget {
  const new({required this.form, super.key});

  final WizardForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = form.settings;
    final penalty = s.penaltyRule;
    void setPenalty(PenaltyRule p) =>
        form.onChanged(SettingField.penaltyRule, s.copyWith(penaltyRule: p));
    final error = form.errors[SettingField.penaltyRule];
    // One field for the server, two for the reader.
    final pointsAreWrong =
        penalty.type.hasPoints &&
        (penalty.points < 0 || penalty.points > SettingLimits.pointsMax);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        form.field(
          SettingField.rules,
          TextFormField(
            key: const Key('wizard-rules'),
            initialValue: s.rules,
            maxLength: SettingLimits.rulesMax,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.fieldRules,
              helperText: l10n.fieldRulesHint,
              helperMaxLines: 3,
              errorText: form.errors[SettingField.rules],
            ),
            onChanged: (v) =>
                form.onChanged(SettingField.rules, s.copyWith(rules: v)),
          ),
        ),
        form.field(
          SettingField.proofRequirements,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(l10n.termsProof),
              Text(l10n.proofPhotos),
              SwitchListTile(
                key: const Key('wizard-camera-only'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.proofCameraOnly),
                subtitle: Text(l10n.proofCameraOnlyBody),
                value: s.cameraOnly,
                onChanged: (v) => form.onChanged(
                  SettingField.proofRequirements,
                  s.copyWith(cameraOnly: v),
                ),
              ),
              SwitchListTile(
                key: const Key('wizard-note-required'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.proofNoteRequired),
                subtitle: Text(l10n.proofNoteRequiredBody),
                value: s.noteRequired,
                onChanged: (v) => form.onChanged(
                  SettingField.proofRequirements,
                  s.copyWith(noteRequired: v),
                ),
              ),
              FieldErrorText(form.errors[SettingField.proofRequirements]),
            ],
          ),
        ),
        SectionHeader(l10n.fieldPenalty),
        RadioGroup<PenaltyType>(
          groupValue: penalty.type,
          onChanged: (v) => setPenalty(penalty.copyWith(type: v!)),
          child: Column(
            children: [
              for (final (type, label) in [
                (PenaltyType.points, l10n.penaltyTypePoints),
                (PenaltyType.social, l10n.penaltyTypeSocial),
                (PenaltyType.both, l10n.penaltyTypeBoth),
              ])
                RadioListTile(
                  key: Key('penalty-${type.name}'),
                  contentPadding: EdgeInsets.zero,
                  value: type,
                  title: Text(label),
                ),
            ],
          ),
        ),
        form.field(
          SettingField.penaltyRule,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (penalty.type.hasPoints)
                TextFormField(
                  key: const Key('wizard-points'),
                  initialValue: penalty.points < 0 ? '' : '${penalty.points}',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.fieldPoints,
                    errorText: pointsAreWrong || !penalty.type.hasSocial
                        ? error
                        : null,
                  ),
                  // Empty is not zero.
                  onChanged: (v) => setPenalty(
                    penalty.copyWith(points: int.tryParse(v) ?? -1),
                  ),
                ),
              if (penalty.type.hasSocial)
                TextFormField(
                  key: const Key('wizard-social'),
                  initialValue: penalty.socialText,
                  maxLength: SettingLimits.socialTextMax,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.fieldSocialText,
                    hintText: l10n.fieldSocialTextHint,
                    errorText: pointsAreWrong ? null : error,
                  ),
                  onChanged: (v) => setPenalty(penalty.copyWith(socialText: v)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PeopleStep extends ConsumerWidget {
  const new({
    required this.form,
    required this.invitees,
    required this.inviteeErrors,
    required this.onInvitees,
    super.key,
  });

  final WizardForm form;

  /// `null` once the challenge is published: people are invited on their own
  /// screen then (BR-05).
  final Set<String>? invitees;
  final Map<String, String> inviteeErrors;
  final ValueChanged<Set<String>> onInvitees;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(activeUidProvider);
    final relations = ref.watch(usersByRelationProvider);
    final s = form.settings;
    final invitees = this.invitees;
    if (me == null || (relations.isLoading && !relations.hasValue)) {
      return const Column(
        spacing: AppSpacing.sm,
        children: [
          Skeleton(height: 56),
          Skeleton(height: 56),
          Skeleton(height: 56),
        ],
      );
    }
    final friends = relations.value?[FriendRelation.friends] ?? const [];
    // Also the current one, who may not be a friend any more.
    final moderators = {
      me,
      if (s.moderatorId.isNotEmpty) s.moderatorId,
      ...friends,
    };
    final candidates = [
      for (final uid in friends)
        if (uid != s.moderatorId) uid,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        form.field(
          SettingField.moderatorId,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(l10n.fieldModerator),
              Text(l10n.fieldModeratorHint),
              RadioGroup<String>(
                groupValue: s.moderatorId,
                onChanged: (uid) => form.onChanged(
                  SettingField.moderatorId,
                  s.copyWith(moderatorId: uid!),
                ),
                child: Column(
                  children: [
                    for (final uid in moderators)
                      RadioListTile(
                        key: Key('moderator-$uid'),
                        contentPadding: EdgeInsets.zero,
                        value: uid,
                        title: PersonLabel(uid),
                      ),
                  ],
                ),
              ),
              FieldErrorText(form.errors[SettingField.moderatorId]),
            ],
          ),
        ),
        form.field(
          SettingField.allowModeratorAsPlayer,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                key: const Key('wizard-moderator-plays'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.moderatorPlays),
                subtitle: Text(l10n.moderatorPlaysWarning),
                value: s.allowModeratorAsPlayer,
                onChanged: (v) => form.onChanged(
                  SettingField.allowModeratorAsPlayer,
                  s.copyWith(allowModeratorAsPlayer: v),
                ),
              ),
              if (s.moderatorId == me && !s.allowModeratorAsPlayer)
                InfoRow(Icons.info_outline_rounded, [
                  l10n.moderatorMeNotPlaying,
                ]),
              FieldErrorText(form.errors[SettingField.allowModeratorAsPlayer]),
            ],
          ),
        ),
        if (relations.hasError && !relations.hasValue)
          AppErrorView(
            message: failureMessage(l10n, relations.error!),
            onRetry: () => ref.invalidate(friendshipsOfProvider(me)),
          )
        else if (friends.isEmpty)
          NoticeCard(
            icon: Icons.group_add_rounded,
            title: l10n.noFriendsTitle,
            body: l10n.noFriendsBody,
            actionLabel: l10n.friendsFind,
            onAction: () => context.push(AppRoutes.userSearch),
          )
        else if (invitees != null && candidates.isNotEmpty) ...[
          SectionHeader(l10n.fieldInvitees),
          Text(l10n.fieldInviteesDraft),
          if (invitees.length >= SettingLimits.maxInvitees)
            Text(l10n.inviteesLimit(SettingLimits.maxInvitees)),
          for (final uid in candidates)
            CheckboxListTile(
              key: Key('invitee-$uid'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: PersonLabel(uid, error: inviteeErrors[uid]),
              value: invitees.contains(uid),
              onChanged:
                  invitees.length < SettingLimits.maxInvitees ||
                      invitees.contains(uid)
                  ? (chosen) => onInvitees({
                      for (final other in invitees)
                        if (other != uid) other,
                      if (chosen!) uid,
                    })
                  : null,
            ),
        ],
      ],
    );
  }
}
