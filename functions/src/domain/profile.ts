export const DISPLAY_NAME_MAX = 40;

/**
 * 1–40 characters after trimming (modules/auth, prompt 02). Counts UTF-16
 * units like the Security Rules and the app do: a longer name would make every
 * later profile update fail in the rules.
 */
export function isValidDisplayName(input: unknown): input is string {
  if (typeof input !== "string") return false;
  const length = input.trim().length;
  return length >= 1 && length <= DISPLAY_NAME_MAX;
}

/** True for IANA zone names the runtime knows (e.g. `Europe/Istanbul`). */
export function isValidTimezone(input: unknown): input is string {
  if (typeof input !== "string" || input.length === 0 || input.length > 64) {
    return false;
  }
  try {
    new Intl.DateTimeFormat("en-US", { timeZone: input });
    return true;
  } catch {
    return false;
  }
}

export interface NewUserDocuments {
  user: Record<string, unknown>;
  privateData: Record<string, unknown>;
}

/** BR-05 defaults for `users/{uid}` and `users/{uid}/private/data`. */
export function buildNewUserDocuments(
  uid: string,
  email: string | null | undefined,
  displayName: string | null | undefined,
  now: unknown,
): NewUserDocuments {
  return {
    user: {
      uid,
      username: null,
      displayName: (displayName ?? "").trim().slice(0, DISPLAY_NAME_MAX),
      photoUrl: null,
      bio: null,
      globalRole: "user",
      status: "active",
      timezone: "Europe/Istanbul",
      locale: "tr",
      notificationPrefs: {
        reminders: true,
        reviews: true,
        social: true,
        penalties: true,
      },
      stats: {
        challengesJoined: 0,
        challengesWon: 0,
        totalApproved: 0,
        totalScore: 0,
      },
      createdAt: now,
      updatedAt: now,
    },
    privateData: {
      email: email ?? null,
      fcmTokens: [],
    },
  };
}
