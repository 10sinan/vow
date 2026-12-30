/**
 * Rules for the auth collections (docs/06 §3.3, modules/auth §5).
 * Run: npm run test:emulator (or `npm test` with the emulator already up).
 */
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import { deleteDoc, doc, getDoc, setDoc, setLogLevel, updateDoc } from "firebase/firestore";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

// Denied writes are expected; keep the gRPC warnings out of the output.
setLogLevel("silent");

let env: RulesTestEnvironment;

const profile = (uid: string, overrides: Record<string, unknown> = {}) => ({
  uid,
  username: null,
  displayName: "Ayşe",
  photoUrl: null,
  bio: null,
  globalRole: "user",
  status: "active",
  timezone: "Europe/Istanbul",
  locale: "tr",
  notificationPrefs: { reminders: true, reviews: true, social: true, penalties: true },
  stats: { challengesJoined: 0, challengesWon: 0, totalApproved: 0, totalScore: 0 },
  ...overrides,
});

const alice = () => env.authenticatedContext("alice").firestore();
const bob = () => env.authenticatedContext("bob").firestore();
const admin = () => env.authenticatedContext("root", { role: "admin" }).firestore();
const guest = () => env.unauthenticatedContext().firestore();

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-vow",
    firestore: { rules: readFileSync(resolve(__dirname, "../../firestore.rules"), "utf8") },
  });
});

afterAll(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "users/alice"), profile("alice", { username: "alice" }));
    await setDoc(doc(db, "users/alice/private/data"), { email: "a@x.co", fcmTokens: [] });
    await setDoc(doc(db, "users/bob"), profile("bob"));
    // The claim alone does not make an admin (modules/admin BR-01).
    await setDoc(doc(db, "users/root"), profile("root", { username: "root", globalRole: "admin" }));
    await setDoc(doc(db, "usernames/alice"), { uid: "alice" });
    await setDoc(doc(db, "challenges/c1"), { title: "t" });
  });
});

describe("users/{uid}", () => {
  it("any signed-in user can read a profile", async () => {
    await assertSucceeds(getDoc(doc(alice(), "users/alice")));
    await assertSucceeds(getDoc(doc(bob(), "users/alice")));
  });

  it("guests cannot read", async () => {
    await assertFails(getDoc(doc(guest(), "users/alice")));
  });

  it("nobody creates or deletes from the client", async () => {
    await assertFails(setDoc(doc(env.authenticatedContext("carol").firestore(), "users/carol"), profile("carol")));
    await assertFails(deleteDoc(doc(alice(), "users/alice")));
    await assertFails(deleteDoc(doc(admin(), "users/alice")));
  });

  it("the owner may edit allowed profile fields", async () => {
    await assertSucceeds(
      updateDoc(doc(alice(), "users/alice"), {
        displayName: "Alice",
        bio: "hi",
        timezone: "Europe/Berlin",
        locale: "en",
        notificationPrefs: { reminders: false, reviews: true, social: true, penalties: true },
      }),
    );
  });

  it("another user cannot edit the profile", async () => {
    await assertFails(updateDoc(doc(bob(), "users/alice"), { displayName: "Hacked" }));
  });

  it.each([
    ["username", { username: "renamed" }],
    ["globalRole", { globalRole: "admin" }],
    ["status", { status: "suspended" }],
    ["stats", { stats: { totalScore: 999 } }],
    ["unknown field", { extra: true }],
  ])("the owner cannot write %s", async (_label, change) => {
    await assertFails(updateDoc(doc(alice(), "users/alice"), change));
  });

  it("the owner cannot set the username before completeProfile", async () => {
    await assertFails(updateDoc(doc(bob(), "users/bob"), { username: "bob" }));
  });

  it.each([
    ["empty displayName", { displayName: " " }],
    ["displayName > 40", { displayName: "x".repeat(41) }],
    ["bio > 160", { bio: "x".repeat(161) }],
    ["unsupported locale", { locale: "de" }],
    ["unknown pref", { notificationPrefs: { spam: true } }],
  ])("rejects invalid values: %s", async (_label, change) => {
    await assertFails(updateDoc(doc(alice(), "users/alice"), change));
  });

  it.each([
    ["displayName", 20],
    ["bio", 80],
  ])("%s counts an emoji as two characters (%i fit)", async (field, max) => {
    await assertSucceeds(updateDoc(doc(alice(), "users/alice"), { [field]: "😀".repeat(max) }));
    await assertFails(updateDoc(doc(alice(), "users/alice"), { [field]: "😀".repeat(max + 1) }));
  });

  describe("photoUrl (prompt 04 D2)", () => {
    const FILE = "/o/avatars%2Falice%2Favatar.jpg?alt=media&token=0a1b-2c";
    const LIVE = "https://firebasestorage.googleapis.com/v0/b/demo-vow.appspot.com" + FILE;
    const set = (photoUrl: unknown) => updateDoc(doc(alice(), "users/alice"), { photoUrl });

    it.each([
      ["the live bucket", LIVE],
      ["the port native SDKs add", LIVE.replace(".com/v0", ".com:443/v0")],
      ["the new bucket name", LIVE.replace("appspot.com", "firebasestorage.app")],
      ["a cache-busting parameter", LIVE + "&v=1766400000"],
      ["the emulator on localhost", "http://localhost:9199/v0/b/demo-vow.appspot.com" + FILE],
      ["the emulator from Android", "http://10.0.2.2:9199/v0/b/demo-vow.appspot.com" + FILE],
      ["the emulator on the LAN", "http://192.168.1.20:9199/v0/b/demo-vow.appspot.com" + FILE],
    ])("accepts %s", async (_label, url) => {
      await assertSucceeds(set(url));
      await assertSucceeds(set(null));
    });

    it.each([
      ["another host", LIVE.replace("firebasestorage.googleapis.com", "evil.example")],
      ["a look-alike host", LIVE.replace("googleapis.com", "googleapis.com.evil.example")],
      ["a host with any character for the dot", LIVE.replace("firebasestorage.g", "firebasestoragexg")],
      ["credentials before the host", LIVE.replace("https://", "https://firebasestorage.googleapis.com@evil.example/")],
      ["plain http", LIVE.replace("https", "http")],
      ["a public address on the emulator port", "http://8.8.8.8:9199/v0/b/demo-vow.appspot.com" + FILE],
      ["another project's bucket", LIVE.replace("demo-vow", "evil-project")],
      ["another user's avatar", LIVE.replace("alice", "bob")],
      ["another folder", LIVE.replace("avatars", "proofs")],
      ["a nested path", LIVE.replace("%2Favatar", "%2F..%2Fbob%2Favatar")],
      ["another file", LIVE.replace("avatar.jpg", "evil.svg")],
      ["an unencoded path", LIVE.replaceAll("%2F", "/")],
      ["no query", LIVE.split("?")[0]],
      ["a URL inside the query", LIVE + "&r=https://evil.example"],
      ["a fragment", LIVE + "#x"],
      ["a second line", LIVE + "\nhttps://evil.example"],
      ["a prefix", "x" + LIVE],
      ["an empty string", ""],
      ["a number", 1],
    ])("rejects %s", async (_label, url) => {
      await assertFails(set(url));
    });

    it("does not re-check a photo that is already there", async () => {
      await env.withSecurityRulesDisabled((ctx) =>
        updateDoc(doc(ctx.firestore(), "users/alice"), { photoUrl: "https://lh3.googleusercontent.com/a/x" }),
      );
      await assertSucceeds(updateDoc(doc(alice(), "users/alice"), { bio: "hi" }));
      await assertFails(set("https://lh3.googleusercontent.com/a/y"));
    });
  });

  it("blocked users cannot write (docs/06 §3.1)", async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), "users/alice"), { status: "banned" }),
    );
    await assertFails(updateDoc(doc(alice(), "users/alice"), { displayName: "Still me" }));
  });
});

describe("users/{uid}/private/data", () => {
  it("the owner and admins can read", async () => {
    await assertSucceeds(getDoc(doc(alice(), "users/alice/private/data")));
    await assertSucceeds(getDoc(doc(admin(), "users/alice/private/data")));
  });

  it("other users and guests cannot read", async () => {
    await assertFails(getDoc(doc(bob(), "users/alice/private/data")));
    await assertFails(getDoc(doc(guest(), "users/alice/private/data")));
  });

  it("the owner may update fcmTokens only", async () => {
    await assertSucceeds(updateDoc(doc(alice(), "users/alice/private/data"), { fcmTokens: ["t1"] }));
    await assertFails(updateDoc(doc(alice(), "users/alice/private/data"), { email: "new@x.co" }));
  });

  it("blocked users cannot update their tokens (docs/06 §3.1)", async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), "users/alice"), { status: "suspended" }),
    );
    await assertFails(updateDoc(doc(alice(), "users/alice/private/data"), { fcmTokens: ["t1"] }));
  });

  it("caps the token list", async () => {
    const tokens = Array.from({ length: 11 }, (_, i) => `t${i}`);
    await assertFails(updateDoc(doc(alice(), "users/alice/private/data"), { fcmTokens: tokens }));
  });

  it("nobody else writes, creates or deletes it", async () => {
    await assertFails(updateDoc(doc(bob(), "users/alice/private/data"), { fcmTokens: [] }));
    await assertFails(setDoc(doc(bob(), "users/bob/private/data"), { email: "b@x.co", fcmTokens: [] }));
    await assertFails(deleteDoc(doc(alice(), "users/alice/private/data")));
  });

  it("other private documents are not accessible", async () => {
    await assertFails(getDoc(doc(alice(), "users/alice/private/other")));
  });
});

describe("usernames/{name}", () => {
  it("signed-in users can read (availability check)", async () => {
    await assertSucceeds(getDoc(doc(bob(), "usernames/alice")));
  });

  it("guests cannot read", async () => {
    await assertFails(getDoc(doc(guest(), "usernames/alice")));
  });

  it("only Functions write (BR-04)", async () => {
    await assertFails(setDoc(doc(bob(), "usernames/bob"), { uid: "bob" }));
    await assertFails(deleteDoc(doc(alice(), "usernames/alice")));
    await assertFails(setDoc(doc(admin(), "usernames/x"), { uid: "root" }));
  });
});

describe("undefined paths", () => {
  it("are closed to everyone, admins included", async () => {
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), "unknown/x"), { a: 1 }));
    for (const db of [guest(), alice(), admin()]) {
      await assertFails(getDoc(doc(db, "unknown/x")));
      await assertFails(setDoc(doc(db, "unknown/y"), { a: 1 }));
      await assertFails(deleteDoc(doc(db, "unknown/x")));
    }
  });
});
