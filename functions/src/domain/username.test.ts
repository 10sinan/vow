import { isValidUsername, normalizeUsername } from "./username";

describe("isValidUsername (BR-03)", () => {
  it.each(["abc", "a_b", "user123", "a".repeat(20), "z_9"])("accepts %s", (name) => {
    expect(isValidUsername(name)).toBe(true);
  });

  it.each([
    ["too short", "ab"],
    ["too long", "a".repeat(21)],
    ["starts with digit", "1abc"],
    ["starts with underscore", "_abc"],
    ["uppercase", "Abc"],
    ["dash", "ab-c"],
    ["space", "ab c"],
    ["non-ascii", "çağrı"],
    ["empty", ""],
  ])("rejects %s", (_label, name) => {
    expect(isValidUsername(name)).toBe(false);
  });

  it("rejects non-strings", () => {
    expect(isValidUsername(undefined)).toBe(false);
    expect(isValidUsername(42)).toBe(false);
  });
});

describe("normalizeUsername", () => {
  it("trims and lowercases", () => {
    expect(normalizeUsername("  Ali_Veli ")).toBe("ali_veli");
  });
});
