/** checkInReviews: the decision log, written only by Functions (docs/06 §3.4). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where } from "firebase/firestore";
import { as, checkInDoc, checkInId, reviewDoc, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

const ID = checkInId("alice");

// A decision and the status it leads to are written together, by reviewCheckIn.
it.each([null, "mert", "alice", "bob", "olivia", "zed", "root"])("%s cannot record a decision", async (uid) => {
  await seed(`dailyCheckIns/${ID}`, checkInDoc("alice"));
  const decisions = [
    { decision: "approve", newStatus: "approved", reason: null },
    { decision: "reject", newStatus: "rejected" },
    { decision: "request_more_proof", newStatus: "needs_more_proof", reason: null },
  ];
  for (const decision of decisions) {
    const data = { ...reviewDoc({ reviewerId: uid ?? "guest", ...decision }), ...stamps() };
    await assertFails(setDoc(doc(as(uid), `checkInReviews/${ID}`), data));
    await assertFails(setDoc(doc(as(uid), "checkInReviews/r2"), data));
  }
});

describe("read", () => {
  beforeEach(() => seed("checkInReviews/r1", reviewDoc()));
  const list = (uid: string | null) =>
    query(collection(as(uid), "checkInReviews"), where("challengeId", "==", "c1"), where("checkInId", "==", ID));

  it.each(["alice", "bob", "mert", "root"])("%s reads the decision log", async (uid) => {
    await assertSucceeds(getDoc(doc(as(uid), "checkInReviews/r1")));
    await assertSucceeds(getDocs(list(uid)));
  });

  it.each([null, "zed", "lena", "bora"])("%s cannot", async (uid) => {
    await assertFails(getDoc(doc(as(uid), "checkInReviews/r1")));
    await assertFails(getDocs(list(uid)));
  });
});

it.each(["mert", "alice", "root"])("FR-RV-08: %s cannot rewrite or delete a decision", async (uid) => {
  await seed("checkInReviews/r1", reviewDoc());
  await assertFails(updateDoc(doc(as(uid), "checkInReviews/r1"), { reason: "changed my mind", ...touch() }));
  await assertFails(deleteDoc(doc(as(uid), "checkInReviews/r1")));
});
