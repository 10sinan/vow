import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';

/// Round profile photo. Falls back to the first letter of [name] while there is
/// no photo or it cannot be loaded (BR-02).
class UserAvatar extends StatelessWidget {
  const new({
    required this.name,
    this.photoUrl,
    this.photo,
    this.radius = 24,
    super.key,
  });

  final String name;
  final String? photoUrl;

  /// Local photo; takes precedence over [photoUrl].
  final Uint8List? photo;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = radius * 2;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final trimmed = name.trim();
    final initial = ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: trimmed.isEmpty
            ? Icon(
                Icons.person_rounded,
                size: radius,
                color: scheme.onPrimaryContainer,
              )
            : Text(
                // Part of the picture, so it does not follow the text size.
                trimmed.characters.first.toUpperCase(),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: radius * 0.9,
                  color: scheme.onPrimaryContainer,
                ),
              ),
      ),
    );
    final (photo, url) = (this.photo, photoUrl);
    final image = photo != null
        ? Image.memory(
            photo,
            fit: BoxFit.cover,
            cacheWidth: pixels,
            errorBuilder: (_, _, _) => initial,
          )
        : url != null
        ? Image.network(
            url,
            fit: BoxFit.cover,
            cacheWidth: pixels,
            errorBuilder: (_, _, _) => initial,
            frameBuilder: (_, child, frame, sync) =>
                sync || frame != null ? child : initial,
          )
        : initial;
    return Semantics(
      image: true,
      label: trimmed.isEmpty
          ? null
          : AppLocalizations.of(context).avatarOf(trimmed),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(child: image),
      ),
    );
  }
}
