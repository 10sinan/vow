import 'package:material_ui/material_ui.dart';

/// Colours of the ticket look that have no place in a [ColorScheme]
/// (docs/05 §2.1).
@immutable
class TicketColors extends ThemeExtension<TicketColors> {
  const new({
    required this.ground,
    required this.onGround,
    required this.slot,
    required this.paper,
    required this.secondPaper,
    required this.ink,
    required this.faded,
    required this.perforation,
    required this.shadow,
    required this.navBar,
    required this.onNavBar,
    required this.navAccent,
    required this.invite,
    required this.onInvite,
  });

  static const light = TicketColors(
    ground: Color(0xFFD23A24),
    onGround: Color(0xFFFFFFFF),
    slot: Color(0xFF7A2215),
    paper: Color(0xFFFFF6F5),
    secondPaper: Color(0xFFFFE0DB),
    ink: Color(0xFF171A45),
    faded: Color(0xFF585A7C),
    perforation: Color(0xFFE9C8C5),
    shadow: Color(0x662A0409),
    navBar: Color(0xFF171A45),
    onNavBar: Color(0xFFC7C9EA),
    navAccent: Color(0xFFFF8F78),
    invite: Color(0xFF171A45),
    onInvite: Color(0xFFFFFFFF),
  );

  static const dark = TicketColors(
    ground: Color(0xFF2E0912),
    onGround: Color(0xFFFFF0F1),
    slot: Color(0xFF17040A),
    paper: Color(0xFF511A27),
    secondPaper: Color(0xFF41131F),
    ink: Color(0xFFFFF0F1),
    faded: Color(0xFFDCB4BA),
    perforation: Color(0xFF7A3A47),
    shadow: Color(0x80120206),
    navBar: Color(0xFF17040A),
    onNavBar: Color(0xFFC9A9B0),
    navAccent: Color(0xFFFF8F78),
    invite: Color(0xFFFFD9D3),
    onInvite: Color(0xFF171A45),
  );

  /// Those of the theme, or the standard ones without it.
  static TicketColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<TicketColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  /// Behind the tickets.
  final Color ground;

  /// Text directly on [ground].
  final Color onGround;

  /// The slit the first ticket comes out of.
  final Color slot;
  final Color paper;
  final Color secondPaper;

  /// Text on either paper.
  final Color ink;

  /// Less important text on either paper.
  final Color faded;

  /// Dashed and thin lines on paper.
  final Color perforation;
  final Color shadow;
  final Color navBar;
  final Color onNavBar;
  final Color navAccent;

  /// The paper of an invite and the text on it.
  final Color invite;
  final Color onInvite;

  @override
  TicketColors copyWith({
    Color? ground,
    Color? onGround,
    Color? slot,
    Color? paper,
    Color? secondPaper,
    Color? ink,
    Color? faded,
    Color? perforation,
    Color? shadow,
    Color? navBar,
    Color? onNavBar,
    Color? navAccent,
    Color? invite,
    Color? onInvite,
  }) => TicketColors(
    ground: ground ?? this.ground,
    onGround: onGround ?? this.onGround,
    slot: slot ?? this.slot,
    paper: paper ?? this.paper,
    secondPaper: secondPaper ?? this.secondPaper,
    ink: ink ?? this.ink,
    faded: faded ?? this.faded,
    perforation: perforation ?? this.perforation,
    shadow: shadow ?? this.shadow,
    navBar: navBar ?? this.navBar,
    onNavBar: onNavBar ?? this.onNavBar,
    navAccent: navAccent ?? this.navAccent,
    invite: invite ?? this.invite,
    onInvite: onInvite ?? this.onInvite,
  );

  @override
  TicketColors lerp(TicketColors? other, double t) {
    if (other == null) return this;
    Color mix(Color Function(TicketColors) of) =>
        Color.lerp(of(this), of(other), t)!;
    return TicketColors(
      ground: mix((c) => c.ground),
      onGround: mix((c) => c.onGround),
      slot: mix((c) => c.slot),
      paper: mix((c) => c.paper),
      secondPaper: mix((c) => c.secondPaper),
      ink: mix((c) => c.ink),
      faded: mix((c) => c.faded),
      perforation: mix((c) => c.perforation),
      shadow: mix((c) => c.shadow),
      navBar: mix((c) => c.navBar),
      onNavBar: mix((c) => c.onNavBar),
      navAccent: mix((c) => c.navAccent),
      invite: mix((c) => c.invite),
      onInvite: mix((c) => c.onInvite),
    );
  }
}
