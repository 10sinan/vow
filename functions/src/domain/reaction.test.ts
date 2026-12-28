import { CheckInError } from "./checkInError";
import { REACTIONS, reactionFrom, requireCanReact } from "./reaction";

describe("reactions (badges-comments BR-10, BR-11)", () => {
  it("knows five names, and null takes one back", () => {
    expect(REACTIONS).toEqual(["fire", "clap", "strong", "laugh", "wow"]);
    for (const name of REACTIONS) expect(reactionFrom(name)).toBe(name);
    expect(reactionFrom(null)).toBeNull();
  });

  // Leaving it out is a mistake, not a wish to take the reaction back.
  it.each([undefined, "", "🔥", "Fire", 1, {}, ["fire"]])("refuses %p", (value) => {
    expect(() => reactionFrom(value)).toThrow(new CheckInError("invalid-content"));
  });

  const member = { uid: "bob", isMember: true };
  it.each(["active", "completed"])("members react in a challenge that is %s", (status) => {
    expect(() => requireCanReact({ status }, "ali", member)).not.toThrow();
  });
  it.each(["draft", "pending", "frozen", "cancelled"])("not in one that is %s", (status) => {
    expect(() => requireCanReact({ status }, "ali", member)).toThrow("challenge-not-active");
  });
  it("not to one's own proof, and only members; the person comes first", () => {
    expect(() => requireCanReact({ status: "active" }, "bob", member)).toThrow("not-allowed");
    expect(() => requireCanReact({ status: "frozen" }, "ali", { uid: "zed", isMember: false })).toThrow("not-allowed");
  });
});
