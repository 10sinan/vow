import { CODE_ALPHABET, generateInviteCode, normalizeInviteCode } from "./inviteCode";

it("generates 6 characters without I, O, 0 and 1", () => {
  expect(CODE_ALPHABET).toHaveLength(32);
  const codes = Array.from({ length: 500 }, generateInviteCode);
  for (const code of codes) {
    expect(code).toMatch(/^[A-HJ-NP-Z2-9]{6}$/);
    expect(normalizeInviteCode(code)).toBe(code);
  }
  expect(new Set(codes).size).toBeGreaterThan(490);
});

it.each([
  ["abc234", "ABC234"],
  [" ab c2\t34\n", "ABC234"],
  ["ABC23", null],
  ["ABC2345", null],
  ["ABC10O", null],
  ["ABÇ234", null],
  ["x/y234", null],
  ["", null],
  [null, null],
  [123456, null],
])("normalizes %p to %p", (input, expected) => {
  expect(normalizeInviteCode(input)).toBe(expected);
});
