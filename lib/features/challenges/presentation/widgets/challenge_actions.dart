import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/challenges/presentation/providers/challenge_controllers.dart';

typedef Confirmation = ({String title, String body, String action});

/// Runs an action on a challenge for a widget that may disappear meanwhile:
/// leaving a challenge, for example, also ends the access to its screen. What
/// is needed afterwards is therefore captured up front.
class ChallengeActionRunner {
  factory of(BuildContext context, String challengeId) =>
      ChallengeActionRunner._(
        challengeId,
        AppLocalizations.of(context),
        ScaffoldMessenger.of(context),
        ProviderScope.containerOf(context, listen: false),
        Navigator.of(context, rootNavigator: true),
      );

  const new _(
    this._id,
    this._l10n,
    this._messenger,
    this._container,
    this._navigator,
  );

  final String _id;
  final AppLocalizations _l10n;
  final ScaffoldMessengerState _messenger;
  final ProviderContainer _container;
  final NavigatorState _navigator;

  /// Asks for [confirm]ation if given, runs [action] and reports a failure, or
  /// [done] on success. Failures in [silent] are left to the caller. Returns
  /// the outcome; `null` if nothing was done.
  Future<Result<T>?> run<T>(
    Future<Result<T>?> Function(ChallengeController controller) action, {
    Confirmation? confirm,
    String? done,
    Set<ChallengeErrorCode> silent = const {},
  }) async {
    if (confirm != null) {
      if (!_navigator.mounted) return null;
      final confirmed = await confirmDestructive(
        _navigator.context,
        title: confirm.title,
        body: confirm.body,
        action: confirm.action,
      );
      if (!confirmed) return null;
    }
    // Read only now: without a listener it would not outlive the dialog.
    final result = await action(
      _container.read(challengeControllerProvider(_id).notifier),
    );
    final message = switch (result) {
      null => null,
      Success() => done,
      Err(failure: ChallengeFailure(:final code)) when silent.contains(code) =>
        null,
      Err(:final failure) => failureMessage(_l10n, failure),
    };
    if (message != null && _messenger.mounted) {
      _messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    return result;
  }
}
