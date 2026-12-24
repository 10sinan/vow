import 'package:vow/features/auth/domain/value_objects/username.dart';

/// What the user typed into the username search (BR-04).
sealed class UserSearchQuery {
  const new();

  factory parse(String input) {
    // Dart lowercases İ to "i" plus a combining dot, which never matches.
    var v = Username.normalize(input.replaceAll('İ', 'i'));
    if (v.startsWith('@')) v = v.substring(1).trimLeft();
    if (v.length < minLength) return const SearchTooShort();
    final possible =
        v.length <= Username.maxLength &&
        RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(v);
    return possible ? SearchPrefix(v) : const SearchImpossible();
  }

  static const minLength = 3;
}

final class SearchTooShort extends UserSearchQuery {
  const new();
}

/// No username can start like this, so there is nothing to ask the server.
final class SearchImpossible extends UserSearchQuery {
  const new();
}

final class SearchPrefix extends UserSearchQuery {
  const new(this.value);

  final String value;
}
