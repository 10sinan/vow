/**
 * Runs against the Firestore and Storage emulators: `npm run test:emulator`.
 * Covers completeProfile (BR-04) and the onUserCreate / onUserDelete triggers.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import functionsTest from "firebase-functions-test";
import { HttpsError } from "firebase-functions/v2/https";
import {
  completeProfile,
  completeProfileHandler,
  ERR_EMAIL_NOT_VERIFIED,
  ERR_PROFILE_COMPLETED,
} from "./callable/completeProfile";
import { createUserDocuments } from "./triggers/onUserCreate";
import { deleteFriendships, deleteUserData, deleteUserDocuments } from "./triggers/onUserDelete";

const PROJECT = "demo-vow";

if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_STORAGE_EMULATOR_HOST) {
  throw new Error("Run with `npm run test:emulator` (needs the Firestore and Storage emulators).");
}

const fft = functionsTest({ projectId: PROJECT });
initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = getStorage().bucket();

const verified = (uid: string) => ({ uid, token: { email_verified: true } as never });
const unverified = (uid: string) => ({ uid, token: { email_verified: false } as never });
const input = (username: string) => ({ username, displayName: "Ayşe", timezone: "Europe/Istanbul" });

async function clearFirestore() {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
}

async function expectHttpsError(p: Promise<unknown>, code: string, message?: string) {
  await expect(p).rejects.toBeInstanceOf(HttpsError);
  await p.catch((e: HttpsError) => {
    expect(e.code).toBe(code);
    if (message) expect(e.message).toBe(message);
  });
}

beforeEach(clearFirestore);
afterAll(async () => {
  fft.cleanup();
  await Promise.all(getApps().map((a) => deleteApp(a)));
});

describe("onUserCreate", () => {
  it("creates users/{uid} and private/data with BR-05 defaults", async () => {
    expect(await createUserDocuments(db, { uid: "u1", email: "a@b.co" })).toBe(true);
    const user = (await db.doc("users/u1").get()).data();
    expect(user).toMatchObject({ uid: "u1", username: null, status: "active", globalRole: "user" });
    expect((await db.doc("users/u1/private/data").get()).data()).toEqual({
      email: "a@b.co",
      fcmTokens: [],
    });
  });

  it("is idempotent and never overwrites an existing profile", async () => {
    await createUserDocuments(db, { uid: "u1", email: "a@b.co" });
    await db.doc("users/u1").update({ displayName: "Kept" });
    expect(await createUserDocuments(db, { uid: "u1", email: "a@b.co" })).toBe(false);
    expect((await db.doc("users/u1").get()).get("displayName")).toBe("Kept");
  });
});

describe("completeProfile", () => {
  beforeEach(async () => {
    await createUserDocuments(db, { uid: "u1", email: "a@b.co" });
    await createUserDocuments(db, { uid: "u2", email: "c@d.co" });
  });

  it("claims the username and fills in the profile", async () => {
    await expect(completeProfileHandler(db, verified("u1"), input("  Ayse_1 "))).resolves.toEqual({
      username: "ayse_1",
    });
    expect((await db.doc("users/u1").get()).data()).toMatchObject({
      username: "ayse_1",
      displayName: "Ayşe",
      timezone: "Europe/Istanbul",
    });
    expect((await db.doc("usernames/ayse_1").get()).get("uid")).toBe("u1");
  });

  it("rejects a taken username with already-exists", async () => {
    await completeProfileHandler(db, verified("u1"), input("ayse"));
    await expectHttpsError(completeProfileHandler(db, verified("u2"), input("ayse")), "already-exists");
    expect((await db.doc("users/u2").get()).get("username")).toBeNull();
  });

  it("gives exactly one of two concurrent callers the same name", async () => {
    const results = await Promise.allSettled([
      completeProfileHandler(db, verified("u1"), input("race")),
      completeProfileHandler(db, verified("u2"), input("race")),
    ]);
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
  });

  it("requires a verified e-mail", async () => {
    await expectHttpsError(
      completeProfileHandler(db, unverified("u1"), input("ayse")),
      "failed-precondition",
      ERR_EMAIL_NOT_VERIFIED,
    );
  });

  it("refuses a second call (username cannot change)", async () => {
    await completeProfileHandler(db, verified("u1"), input("first"));
    await expectHttpsError(
      completeProfileHandler(db, verified("u1"), input("second")),
      "failed-precondition",
      ERR_PROFILE_COMPLETED,
    );
    expect((await db.doc("usernames/second").get()).exists).toBe(false);
  });

  it("requires authentication", async () => {
    await expectHttpsError(completeProfileHandler(db, undefined, input("ayse")), "unauthenticated");
  });

  it.each([
    [{ ...input("ab") }, "invalid-username"],
    [{ ...input("ayse"), displayName: " " }, "invalid-display-name"],
    [{ ...input("ayse"), timezone: "Mars/Base" }, "invalid-timezone"],
    [null, "invalid-username"],
  ])("rejects invalid input %#", async (data, message) => {
    await expectHttpsError(completeProfileHandler(db, verified("u1"), data), "invalid-argument", message);
  });

  it("works end to end through the deployed callable (firebase-functions-test)", async () => {
    const wrapped = fft.wrap(completeProfile);
    await expect(
      wrapped({ data: input("wrapped"), auth: verified("u1") } as never),
    ).resolves.toEqual({ username: "wrapped" });
    await expectHttpsError(
      Promise.resolve().then(() => wrapped({ data: input("x_y_z") } as never)),
      "unauthenticated",
    );
  });

  it("refuses blocked accounts", async () => {
    await db.doc("users/u1").update({ status: "banned" });
    await expectHttpsError(completeProfileHandler(db, verified("u1"), input("ayse")), "permission-denied");
  });
});

describe("onUserDelete", () => {
  it("removes the user, private data and username", async () => {
    await createUserDocuments(db, { uid: "u1", email: "a@b.co" });
    await completeProfileHandler(db, verified("u1"), input("ayse"));
    await deleteUserDocuments(db, "u1");
    for (const path of ["users/u1", "users/u1/private/data", "usernames/ayse"]) {
      expect((await db.doc(path).get()).exists).toBe(false);
    }
  });

  it("does not release a username owned by someone else", async () => {
    await createUserDocuments(db, { uid: "u1", email: "a@b.co" });
    await db.doc("users/u1").update({ username: "taken" });
    await db.doc("usernames/taken").set({ uid: "other" });
    await deleteUserDocuments(db, "u1");
    expect((await db.doc("usernames/taken").get()).exists).toBe(true);
  });

  it("is a no-op for an unknown user", async () => {
    await expect(deleteUserData(db, bucket, "ghost")).resolves.toBeUndefined();
  });

  describe("friendships and avatar (modules/profile-friends BR-12)", () => {
    const friendship = (a: string, b: string, status = "accepted") =>
      db.doc(`friendships/${a}_${b}`).set({ userIds: [a, b], requesterId: a, addresseeId: b, status });
    const ids = async () => (await db.collection("friendships").get()).docs.map((d) => d.id).sort();
    const avatar = (uid: string) => bucket.file(`avatars/${uid}/avatar.jpg`);
    const upload = (uid: string) => avatar(uid).save(Buffer.from("jpg"), { contentType: "image/jpeg" });
    const exists = async (uid: string) => (await avatar(uid).exists())[0];

    beforeEach(async () => {
      await createUserDocuments(db, { uid: "u1", email: "a@b.co" });
      await bucket.deleteFiles();
    });

    it("removes them whatever their status, on either side of the pair", async () => {
      await friendship("u1", "u2");
      await friendship("a0", "u1", "pending");
      await friendship("u1", "u3", "blocked");
      await friendship("u2", "u3");
      await Promise.all([upload("u1"), upload("u2"), upload("u12")]);

      await deleteUserData(db, bucket, "u1");

      expect(await ids()).toEqual(["u2_u3"]);
      expect((await db.doc("users/u1").get()).exists).toBe(false);
      expect(await Promise.all(["u1", "u2", "u12"].map(exists))).toEqual([false, true, true]);
      // Running again changes nothing.
      await expect(deleteUserData(db, bucket, "u1")).resolves.toBeUndefined();
      expect(await ids()).toEqual(["u2_u3"]);
    });

    it("pages through more friendships than one batch holds", async () => {
      await Promise.all(["a", "b", "c", "d", "e"].map((other) => friendship(other, "u1")));
      expect(await deleteFriendships(db, "u1", 2)).toBe(5);
      expect(await ids()).toEqual([]);
    });

    it("a failing step does not stop the others but is reported", async () => {
      await friendship("u1", "u2");
      const broken = { deleteFiles: () => Promise.reject(new Error("storage down")) } as unknown as typeof bucket;
      await expect(deleteUserData(db, broken, "u1")).rejects.toThrow("storage down");
      expect(await ids()).toEqual([]);
      expect((await db.doc("users/u1").get()).exists).toBe(false);
    });
  });
});
