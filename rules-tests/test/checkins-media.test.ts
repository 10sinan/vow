/**
 * dailyCheckIns and the photos of a check-in: members read, only Functions
 * write (docs/06 §3.4). Proof of a penalty is in penalties.test.ts.
 */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  QueryConstraint,
  setDoc,
  startAfter,
  Timestamp,
  updateDoc,
  where,
} from "firebase/firestore";
import {
  as,
  checkInDoc,
  checkInId,
  Data,
  dayKey,
  hoursFromNow,
  mediaDoc,
  patch,
  seed,
  stamps,
  touch,
  useWorld,
} from "./helpers/world";

useWorld();

const ID = checkInId("alice");
const PATH = `dailyCheckIns/${ID}`;
const EVERYONE = [null, "alice", "bob", "olivia", "mert", "zed", "lena", "bora", "root"];

describe("dailyCheckIns read", () => {
  beforeEach(() => seed(PATH, checkInDoc("alice")));

  it.each(["alice", "bob", "mert", "root"])("%s reads it", async (uid) => {
    await assertSucceeds(getDoc(doc(as(uid), PATH)));
  });

  it.each([null, "zed", "lena", "bora"])("%s cannot read it", async (uid) => {
    await assertFails(getDoc(doc(as(uid), PATH)));
  });

  // Every query the app makes (modules/checkins-review §5).
  const inC1 = where("challengeId", "==", "c1");
  it.each([
    ["one player's days", [inC1, where("userId", "==", "alice"), orderBy("dayKey")]],
    ["the last 14 days", [inC1, where("userId", "==", "alice"), where("dayKey", ">=", dayKey(-14)), orderBy("dayKey")]],
    ["the feed", [inC1, orderBy("dayKey", "desc"), limit(20)]],
    ["the next page of the feed", [inC1, orderBy("dayKey", "desc"), startAfter(dayKey(1)), limit(20)]],
    ["the review queue", [inC1, where("status", "in", ["pending_review", "appealed"]), orderBy("statusDeadline")]],
  ] as [string, QueryConstraint[]][])("members list %s", async (_label, constraints) => {
    const run = (uid: string | null) => getDocs(query(collection(as(uid), "dailyCheckIns"), ...constraints));
    for (const uid of ["alice", "bob", "mert", "root"]) expect((await assertSucceeds(run(uid))).size).toBe(1);
    for (const uid of [null, "zed", "lena", "bora"]) await assertFails(run(uid));
  });

  it("a query has to name the challenge", async () => {
    const all = collection(as("alice"), "dailyCheckIns");
    await assertFails(getDocs(all));
    await assertFails(getDocs(query(all, where("userId", "==", "alice"))));
  });

  it("a player may ask for their own missing check-in, not for others'", async () => {
    await assertSucceeds(getDoc(doc(as("bob"), `dailyCheckIns/${checkInId("bob")}`)));
    await assertFails(getDoc(doc(as("alice"), `dailyCheckIns/${checkInId("bob")}`)));
    await assertFails(getDoc(doc(as("bora"), `dailyCheckIns/${checkInId("bora")}`)));
  });
});

describe("dailyCheckIns write", () => {
  it.each(EVERYONE)("%s cannot check in", async (uid) => {
    const name = uid ?? "guest";
    await assertFails(
      setDoc(doc(as(uid), `dailyCheckIns/${checkInId(name)}`), { ...checkInDoc(name), ...stamps() }),
    );
  });

  it.each(EVERYONE)("%s cannot edit or delete a check-in", async (uid) => {
    await seed(PATH, checkInDoc("alice"));
    const changes: Data[] = [
      { note: "better" },
      { mediaIds: ["alicem1", "m2"] },
      { status: "approved" },
      { statusDeadline: hoursFromNow(100) },
      { revision: "rev2" },
      { pointsAwarded: 100 },
      { reactions: { [`${uid}`]: "fire" } }, // K17, badges-comments D10
      { commentCount: 3 },
    ];
    for (const change of changes) await assertFails(updateDoc(doc(as(uid), PATH), { ...change, ...touch() }));
    await assertFails(deleteDoc(doc(as(uid), PATH)));
  });

  it("extra proof and appeals go through Functions too", async () => {
    await seed(PATH, checkInDoc("alice", { status: "needs_more_proof", lastReviewId: ID, extraProofUsed: true }));
    await assertFails(updateDoc(doc(as("alice"), PATH), { mediaIds: ["alicem1", "x1"], ...touch() }));
    await patch(PATH, { status: "rejected" });
    await assertFails(
      updateDoc(doc(as("alice"), PATH), {
        status: "appealed",
        appealUsed: true,
        appealReason: "Look at photo two",
        ...touch(),
      }),
    );
  });
});

describe("proofMedia of a check-in", () => {
  it("K16: members and admins read it", async () => {
    await seed("proofMedia/m1", mediaDoc("alice", "m1"));
    const list = (uid: string | null) =>
      query(collection(as(uid), "proofMedia"), where("challengeId", "==", "c1"), where("checkInId", "==", ID));
    for (const uid of ["alice", "bob", "mert", "root"]) {
      await assertSucceeds(getDoc(doc(as(uid), "proofMedia/m1")));
      await assertSucceeds(getDocs(list(uid)));
    }
    for (const uid of [null, "zed", "lena", "bora"]) {
      await assertFails(getDoc(doc(as(uid), "proofMedia/m1")));
      await assertFails(getDocs(list(uid)));
    }
  });

  it.each(EVERYONE)("%s cannot register, change or delete one", async (uid) => {
    const name = uid ?? "guest";
    for (const purpose of ["checkin", "extra_proof"]) {
      await assertFails(setDoc(doc(as(uid), "proofMedia/n1"), { ...mediaDoc(name, "n1", { purpose }), ...stamps() }));
      await seed("proofMedia/m1", mediaDoc(name, "m1", { purpose }));
      await assertFails(updateDoc(doc(as(uid), "proofMedia/m1"), { source: "gallery", ...touch() }));
      await assertFails(updateDoc(doc(as(uid), "proofMedia/m1"), { removedAt: Timestamp.now(), ...touch() }));
      await assertFails(deleteDoc(doc(as(uid), "proofMedia/m1")));
    }
  });
});
