/// Account status of `users/{uid}` (docs/04 §3.1).
enum UserStatus {
  active,
  suspended,
  banned;

  /// Unknown values are treated as [active] only when missing; any
  /// unrecognized value is treated as [banned] to fail closed.
  static UserStatus parse(String? value) => switch (value) {
    null || 'active' => active,
    'suspended' => suspended,
    _ => banned,
  };

  bool get isBlocked => this != active;
}

/// Global role mirrored from the `role` custom claim (docs/06 §2.1).
enum GlobalRole {
  user,
  admin;

  static GlobalRole parse(String? value) => value == 'admin' ? admin : user;
}
