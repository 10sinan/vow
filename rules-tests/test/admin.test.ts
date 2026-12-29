/** Who counts as an admin, and the moderation log (modules/admin BR-01, BR-21, §7). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  doc,
  getCountFromServer,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  setDoc,
  updateDoc,
  where,
} from "firebase/firestore";
import { getBytes, ref, uploadBytes } from "firebase/storage";
import { as, category, checkInDoc, checkInId, ctx, env, hoursFromNow, patch, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld({ storage: true });

const CHECK_IN = checkInId("alice");
const PHOTO = `proofs/c1/alice/${CHECK_IN}/alicem1.jpg`;
const action = {
  adminId: "root",
  subjectId: "alice",
  targetType: "comment",
  targetId: "k1",
  content: "remove",
  account: "warn",
  days: null,
  reason: "Insulting another member",
  reportCount: 1,
  createdAt: hoursFromNow(-1),
  updatedAt: hoursFromNow(-1),
};

beforeEach(async () => {
  await seed(`dailyCheckIns/${CHECK_IN}`, checkInDoc("alice"));
  await seed("comments/k1", { challengeId: "c1", checkInId: CHECK_IN, authorId: "bob", text: "x", status: "hidden" });
  await seed("reports/r1", { reporterId: "bob", targetType: "user", targetId: "alice", reason: "x", status: "open" });
  await seed("users/alice/private/data", { email: "a@x.co", fcmTokens: [] });
  await seed("moderationActions/a1", action);
  await env.withSecurityRulesDisabled((c) =>
    uploadBytes(ref(c.storage(), PHOTO), new Uint8Array(10), { contentType: "image/jpeg" }).then(() => undefined),
  );
});

/** Every read only an admin has. */
const adminReads = (uid: string): [string, () => Promise<unknown>][] => [
  ["a report", () => getDoc(doc(as(uid), "reports/r1"))],
  ["the moderation log", () => getDoc(doc(as(uid), "moderationActions/a1"))],
  ["a hidden comment", () => getDoc(doc(as(uid), "comments/k1"))],
  ["a check-in", () => getDoc(doc(as(uid), `dailyCheckIns/${CHECK_IN}`))],
  ["a challenge", () => getDoc(doc(as(uid), "challenges/c1"))],
  ["private data", () => getDoc(doc(as(uid), "users/alice/private/data"))],
  ["a proof photo", () => getBytes(ref(ctx(uid).storage(), PHOTO))],
];
const addCategory = (uid: string) =>
  setDoc(doc(as(uid), "challengeCategories/reading"), { ...category, slug: "reading", ...stamps() });

describe("BR-01: an admin has the claim and the globalRole", () => {
  it("with both, everything is open", async () => {
    for (const [, read] of adminReads("root")) await assertSucceeds(read());
    await assertSucceeds(addCategory("root"));
  });

  it("the claim alone is nothing: it outlives the role by up to an hour", async () => {
    await patch("users/root", { globalRole: "user" });
    for (const [, read] of adminReads("root")) await assertFails(read());
    await assertFails(addCategory("root"));
    await assertFails(updateDoc(doc(as("root"), "challenges/c1"), { status: "frozen", ...touch() }));
    await assertFails(
      uploadBytes(ref(ctx("root").storage(), "badges/x.png"), new Uint8Array(10), { contentType: "image/png" }),
    );
  });

  it("the globalRole alone is nothing either", async () => {
    await patch("users/zed", { globalRole: "admin" });
    for (const [, read] of adminReads("zed")) await assertFails(read());
    await assertFails(addCategory("zed"));
  });

  it.each(["banned", "suspended"])("a %s admin reads nothing, e-mails included", async (status) => {
    await patch("users/root", { status });
    for (const [, read] of adminReads("root")) await assertFails(read());
    await assertFails(addCategory("root"));
  });

  it("BR-18: a blocked user still reads why", async () => {
    await patch("users/alice", { status: "suspended" });
    await assertSucceeds(getDoc(doc(as("alice"), "users/alice/private/data")));
  });
});

describe("moderationActions (BR-21)", () => {
  const history = (uid: string) =>
    getDocs(
      query(
        collection(as(uid), "moderationActions"),
        where("subjectId", "==", "alice"),
        orderBy("createdAt", "desc"),
      ),
    );

  it("admins list the history of an account, nobody else does, the account included", async () => {
    expect((await assertSucceeds(history("root"))).size).toBe(1);
    for (const uid of ["alice", "mert", "zed", "bannedroot"]) {
      await assertFails(history(uid));
      await assertFails(getDoc(doc(as(uid), "moderationActions/a1")));
    }
  });

  it("nobody writes them from the client", async () => {
    for (const uid of ["alice", "root"]) {
      await assertFails(setDoc(doc(as(uid), "moderationActions/a2"), { ...action, ...stamps() }));
      await assertFails(updateDoc(doc(as(uid), "moderationActions/a1"), { reason: null, ...touch() }));
      await assertFails(deleteDoc(doc(as(uid), "moderationActions/a1")));
    }
  });
});

describe("what the panel asks for (§5)", () => {
  const all = (uid: string, path: string, ...conditions: [string, string][]) =>
    query(collection(as(uid), path), ...conditions.map(([field, value]) => where(field, "==", value)));

  it.each([
    ["reports", "open"],
    ["users", "suspended"],
    ["users", "banned"],
    ["challenges", "active"],
  ])("counts %s that are %s", async (path, status) => {
    await assertSucceeds(getCountFromServer(all("root", path, ["status", status])));
  });

  it("lists the queue, the reports of one target and hidden comments; nobody else does", async () => {
    const queries = (uid: string) => [
      query(all(uid, "reports", ["status", "open"]), orderBy("createdAt"), limit(21)),
      all(uid, "reports", ["targetType", "user"], ["targetId", "alice"], ["status", "open"]),
      all(uid, "comments", ["authorId", "bob"], ["status", "hidden"]),
      all(uid, "proofMedia", ["challengeId", "c1"], ["checkInId", CHECK_IN]),
      all(uid, "challengeCategories"),
      all(uid, "badges"),
    ];
    for (const q of queries("root")) await assertSucceeds(getDocs(q));
    for (const q of queries("zed").slice(0, 4)) await assertFails(getDocs(q));
  });

  it("a slug that is free can be looked up", async () => {
    await assertSucceeds(getDoc(doc(as("root"), "challengeCategories/free")));
    await assertSucceeds(getDoc(doc(as("root"), "badges/free")));
  });
});

it("nobody changes the state of an account from the client", async () => {
  for (const uid of ["alice", "root"]) {
    await assertFails(updateDoc(doc(as(uid), "users/alice"), { status: "active", suspendedUntil: null }));
    await assertFails(updateDoc(doc(as(uid), "users/alice"), { globalRole: "admin" }));
    await assertFails(updateDoc(doc(as(uid), "users/alice/private/data"), { moderation: null }));
  }
});
