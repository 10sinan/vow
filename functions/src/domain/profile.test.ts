import { buildNewUserDocuments, isValidDisplayName, isValidTimezone } from "./profile";

describe("isValidDisplayName", () => {
  it("accepts 1–40 characters after trimming", () => {
    expect(isValidDisplayName("A")).toBe(true);
    expect(isValidDisplayName("ş".repeat(40))).toBe(true);
    // Two UTF-16 units each, as in firestore.rules.
    expect(isValidDisplayName("😀".repeat(20))).toBe(true);
    expect(isValidDisplayName("😀".repeat(21))).toBe(false);
    expect(isValidDisplayName("  Ayşe  ")).toBe(true);
  });

  it("rejects empty, blank, too long and non-strings", () => {
    expect(isValidDisplayName("")).toBe(false);
    expect(isValidDisplayName("   ")).toBe(false);
    expect(isValidDisplayName("a".repeat(41))).toBe(false);
    expect(isValidDisplayName(null)).toBe(false);
  });
});

describe("isValidTimezone", () => {
  it.each(["Europe/Istanbul", "America/New_York", "UTC", "Asia/Tokyo"])("accepts %s", (tz) => {
    expect(isValidTimezone(tz)).toBe(true);
  });

  it.each(["", "Mars/Olympus", "not a zone", 3])("rejects %s", (tz) => {
    expect(isValidTimezone(tz)).toBe(false);
  });
});

describe("buildNewUserDocuments (BR-05)", () => {
  it("uses the documented defaults", () => {
    const { user, privateData } = buildNewUserDocuments("u1", "a@b.co", null, "NOW");
    expect(user).toMatchObject({
      uid: "u1",
      username: null,
      displayName: "",
      globalRole: "user",
      status: "active",
      timezone: "Europe/Istanbul",
      locale: "tr",
      notificationPrefs: { reminders: true, reviews: true, social: true, penalties: true },
      stats: { challengesJoined: 0, challengesWon: 0, totalApproved: 0, totalScore: 0 },
      createdAt: "NOW",
    });
    expect(user).not.toHaveProperty("email");
    expect(privateData).toEqual({ email: "a@b.co", fcmTokens: [] });
  });
});
