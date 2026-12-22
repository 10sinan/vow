/// Auth-specific failure reasons (modules/auth BR-10). Carried by
/// `Failure.auth`; the UI maps each to a localized message.
enum AuthErrorCode {
  /// Wrong password, unknown user and `invalid-credential` all land here so
  /// the UI never reveals whether an account exists.
  invalidCredentials,
  invalidEmail,
  emailInUse,
  weakPassword,
  tooManyRequests,
  requiresRecentLogin,
  userDisabled,
  usernameTaken,
  emailNotVerified,
  profileAlreadyCompleted,
}
