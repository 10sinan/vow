/**
 * Who becomes an admin and who stops being one, against the Firestore
 * emulator: `npm run test:emulator`. There is no Auth emulator here, so the
 * claims are a map; scripts/backend-e2e.mjs shows that the real ones work.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";
import { setUserRoleHandler } from "./callable/setUserRole";
import { AdminClaims, grantFirstAdmin } from "./data/adminRole";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT });
const db = getFirestore();
const NOW = Date.parse("2027-01-12T09:00:00Z");

/** uid → has the claim. Accounts that are missing here do not exist in Auth. */
const claimed = new Map<string, boolean>();
const unverified = new Set<string>();
let failNextWrite = false;
/** Runs once, right before the next claim is written. */
let beforeWrite: (() => Promise<unknown>) | null = null;
const claims: AdminClaims = {
  isVerified: async (uid) => claimed.has(uid) && !unverified.has(uid),
  write: async (uid, isAdmin) => {
    if (failNextWrite) {
      failNextWrite = false;
      throw new Error("Auth is down");
    }
    const meanwhile = beforeWrite;
    beforeWrite = null;
    await meanwhile?.();
    claimed.set(uid, isAdmin);
  },
};

const user = (uid: string, change: object = {}) => {
  claimed.set(uid, false);
  return db.doc(`users/${uid}`).set({
    uid,
    username: uid,
    displayName: `Name ${uid}`,
    photoUrl: null,
    status: "active",
    globalRole: "user",
    ...change,
  });
};
const admin = async (uid: string) => {
  await user(uid, { globalRole: "admin" });
  claimed.set(uid, true);
};
const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const roleOf = async (uid: string) => (await get(`users/${uid}`))?.globalRole;
/** Counts as an admin everywhere (BR-01). */
const isAdmin = async (uid: string) => (await roleOf(uid)) === "admin" && claimed.get(uid) === true;
const actions = async () => (await db.collection("moderationActions").get()).docs.map((d) => ({ id: d.id, ...d.data() }));

/** With the token somebody has right now; `token` overrides it, as an old one would. */
const setRole = (uid: string, userId: string, role: unknown, actionId = "act1", token?: object) =>
  setUserRoleHandler(
    { db, claims },
    { uid, token: { email_verified: true, ...(token ?? (claimed.get(uid) ? { role: "admin" } : {})) } as never },
    { userId, role, actionId },
    NOW,
  );
const errorOf = async (p: Promise<unknown>) => {
  try {
    await p;
  } catch (error) {
    if (!(error instanceof HttpsError)) throw error;
    return error.message;
  }
  return null;
};

beforeEach(async () => {
  claimed.clear();
  unverified.clear();
  failNextWrite = false;
  beforeWrite = null;
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all([admin("root"), admin("ada"), user("ali"), user("bob")]);
});
afterAll(() => Promise.all(getApps().map((app) => deleteApp(app))));

describe("setUserRole (modules/admin BR-01–BR-03)", () => {
  it("makes somebody an admin and records it", async () => {
    await setRole("root", "ali", "admin");
    expect(await isAdmin("ali")).toBe(true);
    expect(await actions()).toMatchObject([
      {
        id: "act1",
        adminId: "root",
        subjectId: "ali",
        targetType: "user",
        targetId: "ali",
        content: "none",
        account: "grant_admin",
        days: null,
        reason: null,
        reportCount: 0,
      },
    ]);
  });

  it("takes the role away and records it", async () => {
    await setRole("root", "ada", "user");
    expect([await roleOf("ada"), claimed.get("ada")]).toEqual(["user", false]);
    expect(await actions()).toMatchObject([{ subjectId: "ada", account: "revoke_admin" }]);
  });

  it.each([
    ["nobody without the role", "ali", undefined],
    ["the role without the claim", "root", {}],
    ["the claim without the role", "ali", { role: "admin" }],
  ])("BR-01: %s", async (_label, uid, token) => {
    expect(await errorOf(setRole(uid, "bob", "admin", "act1", token))).toBe("not-allowed");
    expect(await isAdmin("bob")).toBe(false);
    expect(await actions()).toEqual([]);
  });

  it("not signed in, not verified, blocked", async () => {
    const call = (auth: unknown) =>
      errorOf(setUserRoleHandler({ db, claims }, auth as never, { userId: "ali", role: "admin", actionId: "a" }, NOW));
    expect(await call(undefined)).toBe("sign-in-required");
    expect(await call({ uid: "root", token: { role: "admin", email_verified: false } })).toBe("email-not-verified");
    await db.doc("users/root").update({ status: "banned" });
    expect(await errorOf(setRole("root", "ali", "admin"))).toBe("account-blocked");
  });

  it("BR-02: nobody takes their own role away, so one admin always remains", async () => {
    expect(await errorOf(setRole("root", "root", "user"))).toBe("not-allowed");
    expect(await isAdmin("root")).toBe(true);
  });

  it("BR-02: two admins taking each other's role at the same time: one stays", async () => {
    const results = await Promise.all([
      errorOf(setRole("root", "ada", "user", "act1")),
      errorOf(setRole("ada", "root", "user", "act2")),
    ]);
    expect(results.sort()).toEqual(["not-allowed", null].sort());
    expect([await roleOf("root"), await roleOf("ada")].sort()).toEqual(["admin", "user"]);
    expect(await actions()).toHaveLength(1);
  });

  it.each([
    ["suspended", { status: "suspended" }],
    ["banned", { status: "banned" }],
    ["without a profile", { username: null }],
  ])("BR-02: not for an account that is %s", async (_label, change) => {
    await db.doc("users/ali").update(change);
    expect(await errorOf(setRole("root", "ali", "admin"))).toBe("state-changed");
    expect([await roleOf("ali"), claimed.get("ali")]).toEqual(["user", false]);
  });

  it("BR-02: not without a verified e-mail address", async () => {
    unverified.add("ali");
    expect(await errorOf(setRole("root", "ali", "admin"))).toBe("state-changed");
    expect(await isAdmin("ali")).toBe(false);
  });

  it("somebody who does not exist (any more)", async () => {
    expect(await errorOf(setRole("root", "ghost", "admin"))).toBe("target-not-found");
    expect(await errorOf(setRole("root", "ghost", "user"))).toBe("target-not-found");
    expect(claimed.has("ghost")).toBe(false);
  });

  it("somebody who already is, or is not", async () => {
    expect(await errorOf(setRole("root", "ada", "admin"))).toBe("state-changed");
    expect(await errorOf(setRole("root", "ali", "user"))).toBe("state-changed");
  });

  it.each([["moderator"], [null], [undefined]])("the role %s does not exist", async (role) => {
    expect(await errorOf(setRole("root", "ali", role))).toBe("invalid-content");
  });

  describe("BR-03: interrupted half way", () => {
    it("granting: the claim could not be written, so nothing happened", async () => {
      failNextWrite = true;
      await expect(setRole("root", "ali", "admin")).rejects.toThrow("Auth is down");
      expect([await roleOf("ali"), claimed.get("ali")]).toEqual(["user", false]);
      await setRole("root", "ali", "admin");
      expect(await isAdmin("ali")).toBe(true);
    });

    it("taking away: the role is gone at once, repeating the call clears the claim", async () => {
      failNextWrite = true;
      await expect(setRole("root", "ada", "user")).rejects.toThrow("Auth is down");
      expect([await roleOf("ada"), claimed.get("ada")]).toEqual(["user", true]);
      expect(await errorOf(setRole("ada", "ali", "admin", "act2"))).toBe("not-allowed");
      await setRole("root", "ada", "user");
      expect(claimed.get("ada")).toBe(false);
      expect(await actions()).toHaveLength(1);
    });

    it("a late repeat does not undo what was decided since", async () => {
      await setRole("root", "ada", "user", "act1");
      await setRole("root", "ada", "admin", "act2");
      await setRole("root", "ada", "user", "act1");
      expect(await isAdmin("ada")).toBe(true);
      expect(await actions()).toHaveLength(2);
    });

    it("another admin gives it back while the claim is being cleared: role and claim agree", async () => {
      beforeWrite = () => setRole("root", "ada", "admin", "act2");
      await setRole("root", "ada", "user", "act1");
      expect(await isAdmin("ada")).toBe(true);
    });
  });

  it("the ID of another action is refused", async () => {
    await setRole("root", "ali", "admin", "act1");
    expect(await errorOf(setRole("ada", "ali", "admin", "act1"))).toBe("not-allowed");
    expect(await errorOf(setRole("root", "bob", "admin", "act1"))).toBe("state-changed");
    expect(await isAdmin("bob")).toBe(false);
  });
});

describe("grant-admin (BR-04)", () => {
  it("needs no admin and records it as the system's doing", async () => {
    await grantFirstAdmin(db, claims, "ali", NOW);
    expect(await isAdmin("ali")).toBe(true);
    expect(await actions()).toMatchObject([{ adminId: "system", subjectId: "ali", account: "grant_admin" }]);
  });

  it("completes a claim that is missing, without another record", async () => {
    claimed.set("ada", false);
    await grantFirstAdmin(db, claims, "ada", NOW);
    expect(await isAdmin("ada")).toBe(true);
    expect(await actions()).toEqual([]);
  });

  it("the same conditions as for everybody", async () => {
    await expect(grantFirstAdmin(db, claims, "ghost", NOW)).rejects.toThrow("target-not-found");
    await db.doc("users/ali").update({ status: "banned" });
    await expect(grantFirstAdmin(db, claims, "ali", NOW)).rejects.toThrow("state-changed");
    expect(await isAdmin("ali")).toBe(false);
  });
});
