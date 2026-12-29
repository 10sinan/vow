import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// Part of a screen that loads and fails by itself (modules/admin §9).
class AsyncSection<T> extends StatelessWidget {
  const new({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T value) builder;

  @override
  Widget build(BuildContext context) => value.hasValue
      ? builder(value.requireValue)
      : value.isLoading
      ? const DelayedLoading(
          child: Skeleton(height: 72, radius: AppRadius.card),
        )
      : InlineError(
          message: failureMessage(AppLocalizations.of(context), value.error!),
          onRetry: onRetry,
        );
}
