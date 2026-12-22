/** BR-03: lowercase letter first, then lowercase letters, digits or `_`; 3–20 chars. */
export const USERNAME_PATTERN = /^[a-z][a-z0-9_]{2,19}$/;

/** Trim + lowercase, exactly like the app's `Username.normalize`. */
export function normalizeUsername(input: string): string {
  return input.trim().toLowerCase();
}

/** Validates an already-normalized username against BR-03. */
export function isValidUsername(input: unknown): input is string {
  return typeof input === "string" && USERNAME_PATTERN.test(input);
}
