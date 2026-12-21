import 'package:material_ui/material_ui.dart';

/// Check-in / penalty status colours (docs/05 §2). Always pair these with an
/// icon and a label: colour alone must not carry meaning (docs/05 §1.3).
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const new({
    required this.approved,
    required this.pending,
    required this.rejected,
    required this.missed,
    required this.penalty,
  });

  static const light = StatusColors(
    approved: Color(0xFF2E7D32),
    pending: Color(0xFFF9A825),
    rejected: Color(0xFFC62828),
    missed: Color(0xFF757575),
    penalty: Color(0xFFEF6C00),
  );

  static const dark = StatusColors(
    approved: Color(0xFF81C784),
    pending: Color(0xFFFFD54F),
    rejected: Color(0xFFE57373),
    missed: Color(0xFFBDBDBD),
    penalty: Color(0xFFFFB74D),
  );

  final Color approved;
  final Color pending;
  final Color rejected;
  final Color missed;
  final Color penalty;

  @override
  StatusColors copyWith({
    Color? approved,
    Color? pending,
    Color? rejected,
    Color? missed,
    Color? penalty,
  }) => StatusColors(
    approved: approved ?? this.approved,
    pending: pending ?? this.pending,
    rejected: rejected ?? this.rejected,
    missed: missed ?? this.missed,
    penalty: penalty ?? this.penalty,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      approved: Color.lerp(approved, other.approved, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      rejected: Color.lerp(rejected, other.rejected, t)!,
      missed: Color.lerp(missed, other.missed, t)!,
      penalty: Color.lerp(penalty, other.penalty, t)!,
    );
  }
}
