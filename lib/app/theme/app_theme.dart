import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/status_colors.dart';

/// Single theme source (docs/05 §1.5, §2): Material 3, light + dark.
abstract final class AppTheme {
  static const Color seed = Color(0xFF5B4BDB);

  static ThemeData get light => _build(Brightness.light, StatusColors.light);
  static ThemeData get dark => _build(Brightness.dark, StatusColors.dark);

  static ThemeData _build(Brightness brightness, StatusColors status) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.button)),
    );
    const minButtonSize = Size(
      AppSpacing.minTouchTarget,
      AppSpacing.minTouchTarget,
    );
    return ThemeData(
      colorScheme: scheme,
      extensions: [status],
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
        ),
      ),
      chipTheme: const ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.chip)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          minimumSize: minButtonSize,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          minimumSize: minButtonSize,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          minimumSize: minButtonSize,
        ),
      ),
    );
  }
}
