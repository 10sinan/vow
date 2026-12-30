import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_theme.dart';
import 'package:vow/app/theme/status_colors.dart';
import 'package:vow/app/theme/ticket_colors.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// Text needs 4.5:1 (docs/05 §7).
void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('text can be read, $name', () {
      final scheme = theme.colorScheme;
      final ticket = theme.extension<TicketColors>()!;
      final status = theme.extension<StatusColors>()!;
      final surfaces = {
        'paper': ticket.paper,
        'second paper': ticket.secondPaper,
        'surface': scheme.surface,
        'card': theme.cardTheme.color!,
        'dialog': scheme.surfaceContainerHigh,
        'highest': scheme.surfaceContainerHighest,
      };
      final texts = {
        'ink': ticket.ink,
        'faded': ticket.faded,
        'onSurface': scheme.onSurface,
        'onSurfaceVariant': scheme.onSurfaceVariant,
        'primary': scheme.primary,
        'error': scheme.error,
        'approved': status.approved,
        'pending': status.pending,
        'rejected': status.rejected,
        'missed': status.missed,
        'penalty': status.penalty,
      };
      final pairs = {
        for (final MapEntry(key: on, value: surface) in surfaces.entries)
          for (final MapEntry(key: text, value: color) in texts.entries)
            // Just short of it, so the accent is no text colour there.
            if ((text, on) != ('primary', 'second paper'))
              '$text on $on': (color, surface),
        'on ground': (ticket.onGround, ticket.ground),
        'on nav bar': (ticket.onNavBar, ticket.navBar),
        'accent on nav bar': (ticket.navAccent, ticket.navBar),
        'selected on nav bar': (Colors.white, ticket.navBar),
        'on invite': (ticket.onInvite, ticket.invite),
        'on ink': (ticket.paper, ticket.ink),
        'on primary': (scheme.onPrimary, scheme.primary),
        'on primary container': (
          scheme.onPrimaryContainer,
          scheme.primaryContainer,
        ),
        'on secondary': (scheme.onSecondary, scheme.secondary),
        'on secondary container': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'on tertiary': (scheme.onTertiary, scheme.tertiary),
        'on error': (scheme.onError, scheme.error),
        'on error container': (scheme.onErrorContainer, scheme.errorContainer),
        'snack bar': (scheme.onInverseSurface, scheme.inverseSurface),
        'snack bar action': (scheme.inversePrimary, scheme.inverseSurface),
        'badge': (
          theme.badgeTheme.textColor!,
          theme.badgeTheme.backgroundColor!,
        ),
      };
      expect({
        for (final MapEntry(key: name, value: (a, b)) in pairs.entries)
          if (contrast(a, b) < 4.5) name: contrast(a, b).toStringAsFixed(2),
      }, isEmpty);
    });
  }
}
