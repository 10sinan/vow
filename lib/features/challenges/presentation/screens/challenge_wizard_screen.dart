import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/core/time/time_zones.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/app_loading_view.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/data/challenges_data_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/challenge_rules.dart';
import 'package:vow/features/challenges/domain/services/validate_settings.dart';
import 'package:vow/features/challenges/presentation/providers/challenge_controllers.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_actions.dart';
import 'package:vow/features/challenges/presentation/widgets/setting_messages.dart';
import 'package:vow/features/challenges/presentation/widgets/wizard_steps.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart'
    show FriendRelation;
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';

/// S09: creates a challenge, continues a draft or changes a pending challenge.
class ChallengeWizardScreen extends ConsumerWidget {
  const new({this.id, this.firstStep, super.key});

  /// `null` creates a new one.
  final String? id;
  final WizardStep? firstStep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = this.id;
    final me = ref.watch(activeUserProvider);
    if (me == null) return _page(l10n, const AppLoadingView());
    if (id == null) {
      return _Wizard(
        initial: ChallengeSettings.initial(
          now: ref.watch(clockProvider)(),
          timezone: TimeZones.isKnown(me.timezone)
              ? me.timezone
              : defaultTimezone,
        ),
        firstStep: WizardStep.basics,
      );
    }
    final challenge = ref.watch(challengeProvider(id));
    final error = challenge.isLoading ? null : challenge.error;
    if (error is PermissionFailure || error is NotFoundFailure) {
      return _page(l10n, _Closed(l10n.challengeNoAccess));
    }
    final current = challenge.value;
    if (current == null) {
      return _page(
        l10n,
        error == null
            ? const AppLoadingView()
            : AppErrorView(
                message: failureMessage(l10n, error),
                onRetry: () => ref.invalidate(challengeOfProvider(me.uid, id)),
              ),
      );
    }
    final canEdit = allowedActions(
      current,
      me: me.uid,
      now: ref.watch(clockProvider)(),
    ).contains(ChallengeAction.edit);
    // The wizard stays while its own action publishes the challenge.
    if (!canEdit) return _page(l10n, _Closed(l10n.errorChallengeNotOpen));
    return _Wizard(
      current: current,
      initial: current.settings,
      firstStep: firstStep ?? WizardStep.basics,
    );
  }

  Widget _page(AppLocalizations l10n, Widget body) => Scaffold(
    key: const Key('wizard'),
    appBar: AppBar(title: Text(l10n.wizardEdit)),
    body: body,
  );
}

class _Closed extends StatelessWidget {
  const new(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) => AppEmptyView(
    icon: Icons.lock_outline_rounded,
    title: reason,
    actionLabel: AppLocalizations.of(context).goBack,
    onAction: () => closeOrShowChallenges(context),
  );
}

class _Wizard extends ConsumerStatefulWidget {
  const new({required this.initial, required this.firstStep, this.current});

  final Challenge? current;
  final ChallengeSettings initial;
  final WizardStep firstStep;

  @override
  ConsumerState<_Wizard> createState() => _WizardState();
}

class _WizardState extends ConsumerState<_Wizard> {
  /// Made once: trying again must not create a second challenge (§11).
  late final String _id =
      widget.current?.id ?? ref.read(challengeRepositoryProvider).newId();

  /// Kept from the start: publishing changes the live challenge while the
  /// answer is still on its way.
  late final bool _published =
      widget.current?.status == ChallengeStatus.pending;
  late final ChallengeSettings _initial = widget.initial;
  late ChallengeSettings _settings = _initial;
  late WizardStep _step = widget.firstStep;
  var _invitees = <String>{};

  /// Steps whose errors are shown: those the user tried to leave.
  final _checked = <WizardStep>{};

  /// What the server objected to, until the field changes.
  final _serverErrors = <SettingField, String>{};
  var _inviteeErrors = <String, String>{};

  /// What the last attempt tried to publish.
  (ChallengeSettings, String)? _sent;

  final Map<SettingField, FocusNode> _nodes = {
    for (final f in SettingField.values) f: FocusNode(debugLabel: f.name),
  };
  final _scroll = ScrollController();

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  /// Without those who stopped being friends while this screen is open: they
  /// have no row any more, and the server would refuse them.
  Set<String> get _friendInvitees {
    final friends = ref
        .read(usersByRelationProvider)
        .value?[FriendRelation.friends];
    return friends == null
        ? _invitees
        : _invitees.where(friends.contains).toSet();
  }

  bool get _dirty => _settings != _initial || _invitees.isNotEmpty;

  ChallengeCategory? get _category => ref
      .read(categoriesProvider)
      .value
      ?.where((c) => c.id == _settings.categoryId)
      .firstOrNull;

  /// What keeps [step] from being complete. Not what the server objected to:
  /// another step may have solved that, so it only gets shown.
  Map<SettingField, String> _errorsOf(AppLocalizations l10n, WizardStep step) {
    final errors = validateSettings(
      _settings,
      now: ref.read(clockProvider)(),
      step: step,
    );
    return {
      for (final MapEntry(:key, :value) in errors.entries)
        key: settingMessage(l10n, key, value, _settings),
      // A draft must not use a category that was retired.
      if (step == WizardStep.basics &&
          !_published &&
          _settings.categoryId.isNotEmpty &&
          _category == null)
        SettingField.categoryId: l10n.settingChooseCategory,
    };
  }

  void _change(SettingField field, ChallengeSettings settings) => setState(() {
    _settings = settings;
    _serverErrors.remove(field);
    // The server calls every problem with the days the same.
    if (field.step == WizardStep.schedule) {
      _serverErrors.remove(SettingField.firstDay);
    }
    if (field == SettingField.moderatorId) {
      _invitees = {
        for (final uid in _invitees)
          if (uid != settings.moderatorId) uid,
      };
    }
  });

  /// Shows [step], and its first problem if there is one.
  void _goTo(WizardStep step, {SettingField? problem}) {
    setState(() => _step = step);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (problem == null) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
        return;
      }
      final node = _nodes[problem]!;
      node.traversalDescendants.firstOrNull?.requestFocus();
      final target = node.context;
      if (target != null) await Scrollable.ensureVisible(target);
    });
  }

  /// Whether [step] is complete; otherwise it opens at the first problem.
  bool _check(WizardStep step) {
    final errors = _errorsOf(AppLocalizations.of(context), step);
    setState(() => _checked.add(step));
    if (errors.isEmpty) return true;
    _goTo(step, problem: SettingField.values.firstWhere(errors.containsKey));
    return false;
  }

  void _next() {
    if (_check(_step)) _goTo(WizardStep.values[_step.index + 1]);
  }

  void _back() => _goTo(WizardStep.values[_step.index - 1]);

  Future<void> _close() async {
    if (ref.read(challengeControllerProvider(_id)).isLoading) return;
    if (_dirty) {
      final l10n = AppLocalizations.of(context);
      final leave = await confirmDestructive(
        context,
        title: l10n.wizardLeaveTitle,
        body: l10n.wizardLeaveBody,
        action: l10n.wizardLeave,
      );
      if (!leave || !mounted) return;
    }
    closeOrShowChallenges(context);
  }

  Future<void> _submit({required bool publish}) async {
    final l10n = AppLocalizations.of(context);
    // All of them: time has passed, and editing may start at the last step.
    if (!WizardStep.values.every(_check)) return;
    final settings = _settings.normalized();
    final category = _category;
    final invitees = _friendInvitees.toList()..sort();
    setState(() {
      _inviteeErrors = {};
      _serverErrors.clear();
    });
    final attempt = (settings, invitees.join(','));
    final repeated = attempt == _sent;
    if (publish) _sent = attempt;
    final result = await ChallengeActionRunner.of(context, _id).run<Object?>(
      (controller) => _published
          ? controller.updateSettings(settings)
          : publish
          ? controller.publish(settings, category, invitees)
          : controller.saveDraft(settings, category),
    );
    if (!mounted) return;
    switch (result) {
      case Success(:final value):
        showSnack(
          context,
          _published
              ? l10n.wizardUpdated
              // An earlier attempt had published it, with what it was given.
              : value == false && !(publish && repeated)
              ? l10n.wizardAlreadyPublished
              : publish
              ? l10n.wizardPublished
              : l10n.wizardDraftSaved,
        );
        // Editing starts at the summary, which is still there.
        if (widget.current != null && context.canPop()) {
          context.pop();
        } else {
          context.pushReplacement(AppRoutes.challenge(_id));
        }
      case Err(:final ChallengeFailure failure):
        _showProblem(l10n, failure);
      case _:
        break;
    }
  }

  /// Goes back to whatever the server rejected (§11).
  void _showProblem(AppLocalizations l10n, ChallengeFailure failure) {
    final message = challengeErrorMessage(l10n, failure.code);
    final userId = failure.userId;
    if (userId != null && _invitees.contains(userId)) {
      setState(() {
        _inviteeErrors = {userId: message};
        _step = WizardStep.people;
      });
      return;
    }
    final field = switch (failure.code) {
      ChallengeErrorCode.invalidDates => SettingField.firstDay,
      ChallengeErrorCode.categoryInactive => SettingField.categoryId,
      // Whoever moderates now takes a seat, or gives the owner one (§6.3).
      ChallengeErrorCode.challengeFull ||
      ChallengeErrorCode.moderatorUnavailable ||
      ChallengeErrorCode.notFriends ||
      ChallengeErrorCode.inviteDeclined ||
      ChallengeErrorCode.inviteLimit => SettingField.moderatorId,
      ChallengeErrorCode.invalidSettings => SettingField.parse(failure.field),
      _ => null,
    };
    if (field == null) return;
    setState(() => _serverErrors[field] = message);
    _goTo(field.step, problem: field);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(challengeControllerProvider(_id)).isLoading;
    ref
      ..watch(categoriesProvider)
      ..watch(usersByRelationProvider);
    final form = WizardForm(
      settings: _settings,
      errors: {
        ..._serverErrors,
        if (_checked.contains(_step)) ..._errorsOf(l10n, _step),
      },
      nodes: _nodes,
      onChanged: _change,
    );
    final isFirst = _step == WizardStep.values.first;
    final isLast = _step == WizardStep.values.last;
    final title = switch (_step) {
      WizardStep.basics => l10n.wizardStepBasics,
      WizardStep.schedule => l10n.wizardStepSchedule,
      WizardStep.rules => l10n.wizardStepRules,
      WizardStep.people =>
        _published ? l10n.wizardStepModerator : l10n.wizardStepPeople,
    };
    return PopScope(
      canPop: isFirst && !_dirty && !busy,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || busy) return;
        // The back button of the phone goes one step back.
        isFirst ? _close() : _back();
      },
      child: Scaffold(
        key: const Key('wizard'),
        appBar: AppBar(
          leading: IconButton(
            key: const Key('wizard-close'),
            tooltip: l10n.wizardClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: busy ? null : _close,
          ),
          title: Text(
            widget.current == null ? l10n.wizardNew : l10n.wizardEdit,
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              LinearProgressIndicator(
                value: (_step.index + 1) / WizardStep.values.length,
                semanticsLabel: title,
              ),
              Expanded(
                // Nothing may change while it is being sent.
                child: AbsorbPointer(
                  absorbing: busy,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.wizardStepOf(
                            _step.index + 1,
                            WizardStep.values.length,
                            title,
                          ),
                          key: const Key('wizard-step'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        KeyedSubtree(
                          key: ValueKey(_step),
                          child: switch (_step) {
                            WizardStep.basics => BasicsStep(
                              form: form,
                              current: widget.current,
                            ),
                            WizardStep.schedule => ScheduleStep(form: form),
                            WizardStep.rules => RulesStep(form: form),
                            WizardStep.people => PeopleStep(
                              form: form,
                              invitees: _published ? null : _friendInvitees,
                              inviteeErrors: _inviteeErrors,
                              onInvitees: (v) => setState(() {
                                _invitees = v;
                                _inviteeErrors = {};
                              }),
                            ),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.xs,
                  children: [
                    if (!isLast)
                      SubmitButton(
                        key: const Key('wizard-next'),
                        label: l10n.wizardNext,
                        onPressed: _next,
                      )
                    else ...[
                      SubmitButton(
                        key: const Key('wizard-submit'),
                        label: _published ? l10n.save : l10n.wizardPublish,
                        loading: busy,
                        onPressed: () => _submit(publish: true),
                      ),
                      if (!_published)
                        OutlinedButton(
                          key: const Key('wizard-save-draft'),
                          onPressed: busy
                              ? null
                              : () => _submit(publish: false),
                          child: Text(l10n.wizardSaveDraft),
                        ),
                    ],
                    if (!isFirst)
                      TextButton(
                        key: const Key('wizard-back'),
                        onPressed: busy ? null : _back,
                        child: Text(l10n.wizardBack),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
