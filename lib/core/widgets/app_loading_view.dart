import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';

/// Placeholder card list shown while a list/card screen loads (docs/05 L1).
/// Wrapped in [DelayedLoading] so short loads never flash (L4).
class AppLoadingView extends StatelessWidget {
  const new({this.itemCount = 4, this.itemHeight = 88, super.key});

  final int itemCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return DelayedLoading(
      child: Semantics(
        label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, _) =>
              Skeleton(height: itemHeight, radius: AppRadius.card),
        ),
      ),
    );
  }
}
