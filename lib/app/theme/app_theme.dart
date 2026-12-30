import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/status_colors.dart';
import 'package:vow/app/theme/ticket_colors.dart';

/// Font families in `assets/fonts` (docs/05 §2).
abstract final class AppFonts {
  static const body = 'Sofia Sans';

  /// Headings and big numbers.
  static const display = 'Sofia Sans Extra Condensed';
}

/// Single theme source (docs/05 §1.5, §2): Material 3, light + dark.
abstract final class AppTheme {
  static final ThemeData light = _build(
    _lightScheme,
    StatusColors.light,
    TicketColors.light,
  );
  static final ThemeData dark = _build(
    _darkScheme,
    StatusColors.dark,
    TicketColors.dark,
  );

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFC4301B),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFE0DB),
    onPrimaryContainer: Color(0xFF171A45),
    secondary: Color(0xFF171A45),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFE0DB),
    onSecondaryContainer: Color(0xFF171A45),
    tertiary: Color(0xFF0C6B47),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFA50F3C),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFD9E0),
    onErrorContainer: Color(0xFF5C0821),
    surface: Color(0xFFFFF6F5),
    onSurface: Color(0xFF171A45),
    onSurfaceVariant: Color(0xFF585A7C),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFF1EF),
    surfaceContainer: Color(0xFFFFECE9),
    surfaceContainerHigh: Color(0xFFFFE8E4),
    surfaceContainerHighest: Color(0xFFFFE3DE),
    outline: Color(0xFF7F7590),
    outlineVariant: Color(0xFFE9C8C5),
    inverseSurface: Color(0xFF171A45),
    onInverseSurface: Color(0xFFFFF6F5),
    inversePrimary: Color(0xFFFF8F78),
    surfaceTint: Colors.transparent,
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFF8F78),
    onPrimary: Color(0xFF2E0912),
    primaryContainer: Color(0xFF6E2433),
    onPrimaryContainer: Color(0xFFFFF0F1),
    secondary: Color(0xFFFFD9D3),
    onSecondary: Color(0xFF171A45),
    secondaryContainer: Color(0xFF6E2433),
    onSecondaryContainer: Color(0xFFFFF0F1),
    tertiary: Color(0xFF6EE0AA),
    onTertiary: Color(0xFF2E0912),
    error: Color(0xFFFFA3B8),
    onError: Color(0xFF2E0912),
    errorContainer: Color(0xFF7D1836),
    onErrorContainer: Color(0xFFFFE3E8),
    surface: Color(0xFF2E0912),
    onSurface: Color(0xFFFFF0F1),
    onSurfaceVariant: Color(0xFFDCB4BA),
    surfaceContainerLowest: Color(0xFF23060D),
    surfaceContainerLow: Color(0xFF3A0F1A),
    surfaceContainer: Color(0xFF41131F),
    surfaceContainerHigh: Color(0xFF511A27),
    surfaceContainerHighest: Color(0xFF642535),
    outline: Color(0xFFB08A93),
    outlineVariant: Color(0xFF7A3A47),
    inverseSurface: Color(0xFFFFF0F1),
    onInverseSurface: Color(0xFF2E0912),
    inversePrimary: Color(0xFFC4301B),
    surfaceTint: Colors.transparent,
  );

  static ThemeData _build(
    ColorScheme scheme,
    StatusColors status,
    TicketColors ticket,
  ) {
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.button)),
    );
    const minButtonSize = Size(
      AppSpacing.minTouchTarget,
      AppSpacing.minTouchTarget,
    );
    const buttonText = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    );
    final isLight = scheme.brightness == Brightness.light;
    final base = ThemeData(colorScheme: scheme, fontFamily: AppFonts.body);
    final text = _textTheme(base.textTheme);
    final onNavBar = ticket.onNavBar;
    return base.copyWith(
      extensions: [status, ticket],
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: ticket.ground,
        foregroundColor: ticket.onGround,
        iconTheme: IconThemeData(color: ticket.onGround),
        actionsIconTheme: IconThemeData(color: ticket.onGround),
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.headlineSmall?.copyWith(color: ticket.onGround),
        // The ground is dark enough for light icons in both themes.
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
      ),
      // Every tab bar sits in an app bar.
      tabBarTheme: TabBarThemeData(
        labelColor: ticket.onGround,
        unselectedLabelColor: ticket.onGround,
        indicatorColor: ticket.onGround,
        dividerColor: Colors.transparent,
        labelStyle: buttonText,
        unselectedLabelStyle: buttonText.copyWith(fontWeight: FontWeight.w500),
      ),
      // White on the ground and on the navigation bar.
      badgeTheme: const BadgeThemeData(
        backgroundColor: Color(0xFFFFFFFF),
        textColor: Color(0xFF171A45),
        textStyle: TextStyle(
          fontFamily: AppFonts.body,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ticket.navBar,
        indicatorColor: ticket.paper,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : onNavBar,
          ),
        ),
        // Five labels next to each other, also on a small phone.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? text.labelMedium?.copyWith(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                )
              : text.labelMedium?.copyWith(fontSize: 12, color: onNavBar),
        ),
      ),
      cardTheme: CardThemeData(
        color: isLight ? Colors.white : ticket.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.card)),
          side: BorderSide(color: scheme.outlineVariant),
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
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          minimumSize: minButtonSize,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          minimumSize: minButtonSize,
          textStyle: buttonText,
        ),
      ),
    );
  }

  /// Headings are narrow, so they can be larger than usual.
  static TextTheme _textTheme(TextTheme base) {
    TextStyle? display(TextStyle? style, double size, [FontWeight? weight]) =>
        style?.copyWith(
          fontFamily: AppFonts.display,
          fontSize: size,
          height: 1.1,
          letterSpacing: 0,
          fontWeight: weight ?? FontWeight.w800,
        );
    return base.copyWith(
      displayLarge: display(base.displayLarge, 96, FontWeight.w900),
      displayMedium: display(base.displayMedium, 50, FontWeight.w900),
      displaySmall: display(base.displaySmall, 44, FontWeight.w900),
      headlineLarge: display(base.headlineLarge, 40),
      headlineMedium: display(base.headlineMedium, 34),
      headlineSmall: display(base.headlineSmall, 30),
      titleLarge: display(base.titleLarge, 24),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 17,
        letterSpacing: 0,
        fontWeight: FontWeight.w700,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 15,
        letterSpacing: 0,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: base.bodyLarge?.copyWith(letterSpacing: 0),
      bodyMedium: base.bodyMedium?.copyWith(letterSpacing: 0),
      labelLarge: base.labelLarge?.copyWith(
        letterSpacing: 0,
        fontWeight: FontWeight.w700,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 13,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
