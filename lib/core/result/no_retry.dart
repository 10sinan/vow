/// `retry:` for providers whose screen offers "Try again" itself. Riverpod's
/// default would silently repeat the request in the background.
Duration? noRetry(int retryCount, Object error) => null;
