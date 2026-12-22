/** dailyCheckIns, proofMedia (docs/02 §4, docs/06 §3.4). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from "firebase/firestore";
import {
  as,
  checkInDoc,
  checkInId,
  Data,
  dayKey,
  hoursFromNow,
  mediaDoc,
  omit,
  participantDoc,
  patch,
  reviewDoc,
  seed,
  snapshotOf,
  stamps,
  touch,
  useWorld,
} from "./helpers/world";

useWorld();

const ID = checkInId("alice");
const PATH = `dailyCheckIns/${ID}`;
const seedMedia = (id: string, overrides: Data = {}) => seed(`proofMedia/${id}`, mediaDoc("alice", id, overrides));

describe("dailyCheckIns read", () => {
  beforeEach(() => seed(PATH, checkInDoc("alice")));

  it.each(["alice", "bob", "mert", "root"])("%s reads it", async (uid) => {
    await assertSucceeds(getDoc(doc(as(uid), PATH)));
  });

  it.each([null, "zed", "lena", "bora"])("%s cannot read it", async (uid) => {
    await assertFails(getDoc(doc(as(uid), PATH)));
  });

  it("review queue and feed queries: members only", async () => {
    const all = (uid: string | null) => collection(as(uid), "dailyCheckIns");
    const queue = (uid: string | null) =>
      query(all(uid), where("challengeId", "==", "c1"), where("status", "==", "pending_review"), orderBy("submittedAt"));
    const feed = (uid: string | null) =>
      query(all(uid), where("challengeId", "==", "c1"), orderBy("dayKey", "desc"));
    expect((await assertSucceeds(getDocs(queue("mert")))).size).toBe(1);
    expect((await assertSucceeds(getDocs(feed("bob")))).size).toBe(1);
    for (const uid of [null, "zed", "lena", "bora"]) {
      await assertFails(getDocs(queue(uid)));
      await assertFails(getDocs(feed(uid)));
    }
    await assertFails(getDocs(all("alice")));
  });

  it("a player may ask for their own missing check-in, not for others'", async () => {
    await assertSucceeds(getDoc(doc(as("bob"), `dailyCheckIns/${checkInId("bob")}`)));
    await assertFails(getDoc(doc(as("alice"), `dailyCheckIns/${checkInId("bob")}`)));
    await assertFails(getDoc(doc(as("bora"), `dailyCheckIns/${checkInId("bora")}`)));
  });
});

describe("dailyCheckIns create", () => {
  const input = (overrides: Data = {}): Data => ({
    challengeId: "c1",
    userId: "alice",
    dayKey: dayKey(),
    note: "done",
    mediaIds: ["m1"],
    status: "submitted",
    submittedAt: serverTimestamp(),
    userSnapshot: snapshotOf("alice"),
    ...stamps(),
    ...overrides,
  });
  const create = (uid: string | null, data: Data, id = ID) => setDoc(doc(as(uid), `dailyCheckIns/${id}`), data);

  beforeEach(async () => {
    for (const id of ["m1", "m2", "m3", "m4"]) await seedMedia(id);
  });

  it("a player checks in with 1 to 3 photos", async () => {
    await assertSucceeds(create("alice", input()));
  });
  it("the maximum of 3 photos stays within the rules limits", async () => {
    await assertSucceeds(create("alice", input({ mediaIds: ["m1", "m2", "m3"] })));
  });
  it("the note is optional", async () => {
    await assertSucceeds(create("alice", omit(input(), "note")));
  });

  it("FR-CI-01: no second check-in on the same day", async () => {
    await assertSucceeds(create("alice", input()));
    await assertFails(create("alice", input({ note: "again" })));
    await assertFails(create("alice", input(), `${ID}_2`));
  });

  it("nobody checks in for another player", async () => {
    await assertFails(create("bob", input()));
    await assertFails(create("bob", input({ userId: "bob", userSnapshot: snapshotOf("bob") })));
  });

  it.each([null, "mert", "zed", "lena", "bora", "root"])("%s cannot check in", async (uid) => {
    const name = uid ?? "guest";
    const id = checkInId(name);
    await seed("proofMedia/own", mediaDoc(name, "own"));
    await assertFails(
      create(uid, input({ userId: name, mediaIds: ["own"], userSnapshot: snapshotOf(name) }), id),
    );
  });

  it("K6: a player-moderator can check in", async () => {
    await patch("challengeParticipants/c1_mert", { role: "player" });
    await seed("proofMedia/own", mediaDoc("mert", "own"));
    await assertSucceeds(
      create("mert", input({ userId: "mert", mediaIds: ["own"], userSnapshot: snapshotOf("mert") }), checkInId("mert")),
    );
  });

  it.each(["draft", "pending", "completed", "cancelled", "frozen"])("not while the challenge is %s", async (status) => {
    await patch("challenges/c1", { status });
    await assertFails(create("alice", input()));
  });

  it.each([
    ["status approved", { status: "approved" }],
    ["pointsAwarded", { pointsAwarded: 100 }],
    ["commentCount", { commentCount: 5 }],
    ["K17: reactions", { reactions: { "🔥": 3 } }],
    ["reviewDeadline", { reviewDeadline: hoursFromNow(1) }],
    ["lastReviewId", { lastReviewId: "r1" }],
    ["client submittedAt", { submittedAt: new Date(0) }],
    ["no photos", { mediaIds: [] }],
    ["four photos", { mediaIds: ["m1", "m2", "m3", "m4"] }],
    ["the same photo twice", { mediaIds: ["m1", "m1"] }],
    ["an unknown photo", { mediaIds: ["ghost"] }],
    ["an unknown photo at position 1", { mediaIds: ["ghost", "m1", "m2"] }],
    ["an unknown photo at position 2", { mediaIds: ["m1", "ghost", "m2"] }],
    ["an unknown photo at position 3", { mediaIds: ["m1", "m2", "ghost"] }],
    ["another player's userId under one's own ID", { userId: "bob" }],
    ["client createdAt", { createdAt: new Date(0) }],
    ["a long note", { note: "x".repeat(501) }],
    ["K14: a forged snapshot", { userSnapshot: snapshotOf("bob") }],
    ["K14: a forged photo only", { userSnapshot: { ...snapshotOf("alice"), photoUrl: "https://evil" } }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("alice", input(change)));
  });

  it.each([
    ["another player's photo", { ownerId: "bob" }],
    ["a photo of another challenge's check-in", { checkInId: checkInId("alice", "cx") }],
    ["a photo of another day", { checkInId: checkInId("alice", "c1", dayKey(-1)) }],
    ["a photo with another purpose", { purpose: "extra_proof" }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await patch("proofMedia/m1", change);
    await assertFails(create("alice", input()));
  });

  it("K14: a snapshot with the real profile photo is fine", async () => {
    await patch("users/alice", { photoUrl: "https://me" });
    await assertFails(create("alice", input()));
    await assertSucceeds(create("alice", input({ userSnapshot: { ...snapshotOf("alice"), photoUrl: "https://me" } })));
  });

  it("one photo does not count twice as a string and a number", async () => {
    await seedMedia("1");
    await assertFails(create("alice", input({ mediaIds: ["1", 1] })));
    await assertSucceeds(create("alice", input({ mediaIds: ["1"] })));
  });

  it("honours the challenge's proof requirements", async () => {
    await patch("challenges/c1", {
      proofRequirements: { minPhotos: 2, maxPhotos: 2, noteRequired: true, cameraOnly: false },
    });
    await assertFails(create("alice", input()));
    await assertFails(create("alice", input({ mediaIds: ["m1", "m2", "m3"] })));
    await assertFails(create("alice", omit(input({ mediaIds: ["m1", "m2"] }), "note")));
    await assertFails(create("alice", input({ mediaIds: ["m1", "m2"], note: "  " })));
    await assertSucceeds(create("alice", input({ mediaIds: ["m1", "m2"] })));
  });

  it.each([
    ["two days ago", dayKey(-2)],
    ["in two days", dayKey(2)],
    ["month 13", "20261301"],
    ["February 30", "20260230"],
    ["garbage", "today"],
    ["extra digits", `${dayKey()}0`],
  ])("K1: rejects a day that cannot be today: %s", async (_label, day) => {
    const id = checkInId("alice", "c1", day);
    await seed("proofMedia/m1", mediaDoc("alice", "m1", { checkInId: id }));
    await assertFails(create("alice", input({ dayKey: day }), id));
  });
});

describe("dailyCheckIns edit and delete", () => {
  const update = (uid: string | null, data: Data) => updateDoc(doc(as(uid), PATH), { ...data, ...touch() });
  const remove = (uid: string | null) => deleteDoc(doc(as(uid), PATH));

  beforeEach(async () => {
    await seedMedia("alicem1");
    await seedMedia("m2");
    await seed(PATH, checkInDoc("alice"));
  });

  it.each(["submitted", "pending_review"])("K3: the player edits and deletes while %s", async (status) => {
    await patch(PATH, { status });
    await assertSucceeds(update("alice", { note: "better", mediaIds: ["alicem1", "m2"] }));
    await assertSucceeds(remove("alice"));
  });

  it("K3: not after a decision was recorded", async () => {
    await patch(PATH, { lastReviewId: "r1" });
    await assertFails(update("alice", { note: "better" }));
    await assertFails(remove("alice"));
  });

  it("S1: not once the moderator has decided, even before the Function ran", async () => {
    await assertSucceeds(
      setDoc(doc(as("mert"), `checkInReviews/${ID}`), {
        ...omit(reviewDoc({ processed: false }), "createdAt", "updatedAt"),
        ...stamps(),
      }),
    );
    await assertFails(update("alice", { mediaIds: ["m2"] }));
    await assertFails(remove("alice"));
    await assertFails(deleteDoc(doc(as("alice"), "proofMedia/m2")));
    await assertFails(setDoc(doc(as("alice"), "proofMedia/m9"), { ...mediaDoc("alice", "m9"), ...stamps() }));
  });

  it("S2: not after its day is over", async () => {
    const day = dayKey(-2);
    const old = `dailyCheckIns/${checkInId("alice", "c1", day)}`;
    await seedMedia("old", { checkInId: checkInId("alice", "c1", day) });
    await seed(old, checkInDoc("alice", { dayKey: day, mediaIds: ["old"] }));
    await assertFails(updateDoc(doc(as("alice"), old), { note: "better", ...touch() }));
    await assertFails(deleteDoc(doc(as("alice"), old)));
  });

  it.each(["approved", "auto_approved", "rejected", "appealed", "needs_more_proof", "missed"])(
    "K3: not while %s",
    async (status) => {
      await patch(PATH, { status });
      await assertFails(update("alice", { note: "better" }));
      await assertFails(remove("alice"));
    },
  );

  it.each([null, "bob", "mert", "zed", "root"])("%s cannot edit or delete it", async (uid) => {
    await assertFails(update(uid, { note: "hacked" }));
    await assertFails(remove(uid));
  });

  it("not when banned, after leaving, or in a frozen challenge", async () => {
    const refused = async () => {
      await assertFails(update("alice", { note: "better" }));
      await assertFails(remove("alice"));
    };
    await patch("users/alice", { status: "suspended" });
    await refused();
    await patch("users/alice", { status: "active" });
    await patch("challengeParticipants/c1_alice", { status: "left" });
    await refused();
    await patch("challengeParticipants/c1_alice", { status: "active" });
    await patch("challenges/c1", { status: "frozen" });
    await refused();
  });

  it.each([
    ["status", { status: "approved" }],
    ["pointsAwarded", { pointsAwarded: 100 }],
    ["commentCount", { commentCount: 5 }],
    ["reactions (K17)", { reactions: { "🔥": 3 } }],
    ["reviewDeadline", { reviewDeadline: hoursFromNow(1) }],
    ["lastReviewId", { lastReviewId: "r1" }],
    ["dayKey", { dayKey: dayKey(-1) }],
    ["submittedAt", { submittedAt: new Date(0) }],
    ["an unknown photo", { mediaIds: ["ghost"] }],
    ["no photos", { mediaIds: [] }],
  ] as [string, Data][])("cannot write %s", async (_label, change) => {
    await assertFails(update("alice", change));
  });

  it.each(["pointsAwarded", "commentCount", "reactions"])("admins cannot write %s either", async (field) => {
    await assertFails(update("root", { [field]: 1 }));
  });

  it("K15: updatedAt is required", async () => {
    await assertFails(updateDoc(doc(as("alice"), PATH), { note: "better" }));
  });
});

describe("dailyCheckIns extra proof (K5, FR-CI-07)", () => {
  const add = (uid: string, mediaIds: string[], more: Data = {}) =>
    updateDoc(doc(as(uid), PATH), { mediaIds, ...more, ...touch() });
  const base = ["a", "b", "c"];

  beforeEach(async () => {
    for (const id of base) await seedMedia(id);
    for (const id of ["x1", "x2", "x3", "x4", "x5"]) await seedMedia(id, { purpose: "extra_proof" });
    await seed("checkInReviews/r1", reviewDoc({ decision: "request_more_proof", newStatus: "needs_more_proof" }));
    await seed(PATH, checkInDoc("alice", { mediaIds: base, status: "needs_more_proof", lastReviewId: "r1" }));
  });

  it("adds up to 6 photos in total", async () => {
    await assertSucceeds(add("alice", [...base, "x1"]));
    await assertSucceeds(add("alice", [...base, "x1", "x2", "x3"]));
  });

  it("five new photos at once stay within the rules limits", async () => {
    await patch(PATH, { mediaIds: ["a"] });
    await assertSucceeds(add("alice", ["a", "x1", "x2", "x3", "x4", "x5"]));
  });

  it.each([
    ["seven photos", [...base, "x1", "x2", "x3", "x4"]],
    ["a dropped photo", ["a", "b", "x1", "x2"]],
    ["a reordered list", ["b", "a", "c", "x1"]],
    ["nothing new", base],
    ["a duplicate", [...base, "a"]],
    ["a duplicate new photo", [...base, "x1", "x1"]],
    ["an unknown photo", [...base, "ghost"]],
    ["an unknown photo in the middle", [...base, "x1", "ghost", "x2"]],
  ])("rejects %s", async (_label, ids) => {
    await assertFails(add("alice", ids));
  });

  it.each([1, 2, 3, 4, 5])("checks the photo at index %i", async (index) => {
    await patch(PATH, { mediaIds: ["a"] });
    const ids = ["a", "x1", "x2", "x3", "x4", "x5"];
    ids[index] = "ghost";
    await assertFails(add("alice", ids));
  });

  it("rejects other people, other fields and other purposes", async () => {
    await assertFails(add("bob", [...base, "x1"]));
    await assertFails(add("mert", [...base, "x1"]));
    await assertFails(add("alice", [...base, "x1"], { note: "changed" }));
    await assertFails(add("alice", [...base, "x1"], { status: "pending_review" }));
    await patch("proofMedia/x1", { purpose: "checkin" });
    await assertFails(add("alice", [...base, "x1"]));
  });

  it("closes 12 hours after the request", async () => {
    await patch("checkInReviews/r1", { createdAt: hoursFromNow(-11.9) });
    await assertSucceeds(add("alice", [...base, "x1"]));
    await patch("checkInReviews/r1", { createdAt: hoursFromNow(-12.1) });
    await assertFails(add("alice", [...base, "x1", "x2"]));
  });
});

describe("extra proof and appeals for an earlier day (S2)", () => {
  it("stay open: only editing and deleting end with the day", async () => {
    const day = dayKey(-2);
    const id = checkInId("alice", "c1", day);
    await seedMedia("a", { checkInId: id });
    await seedMedia("x1", { checkInId: id, purpose: "extra_proof" });
    await seed("checkInReviews/r1", reviewDoc({ checkInId: id }));
    await seed(`dailyCheckIns/${id}`, checkInDoc("alice", { dayKey: day, mediaIds: ["a"], status: "needs_more_proof", lastReviewId: "r1" }));
    const ref = doc(as("alice"), `dailyCheckIns/${id}`);
    await assertSucceeds(updateDoc(ref, { mediaIds: ["a", "x1"], ...touch() }));
    await patch(`dailyCheckIns/${id}`, { status: "rejected" });
    await assertSucceeds(
      updateDoc(ref, { status: "appealed", appealUsed: true, appealReason: "Look at photo two", ...touch() }),
    );
  });
});

describe("dailyCheckIns appeal (K4, FR-RV-05)", () => {
  const appeal = (uid: string | null, overrides: Data = {}) =>
    updateDoc(doc(as(uid), PATH), {
      status: "appealed",
      appealUsed: true,
      appealReason: "The distance is on the second photo",
      ...overrides,
      ...touch(),
    });

  beforeEach(async () => {
    await seed("checkInReviews/r1", reviewDoc());
    await seed(PATH, checkInDoc("alice", { status: "rejected", lastReviewId: "r1" }));
  });

  it("the player appeals once, with a reason", async () => {
    await assertSucceeds(appeal("alice"));
    await patch(PATH, { status: "rejected" });
    await assertFails(appeal("alice"));
  });

  it("works when appealUsed was initialised to false", async () => {
    await patch(PATH, { appealUsed: false });
    await assertSucceeds(appeal("alice"));
  });

  it.each([null, "bob", "mert", "root"])("%s cannot appeal for the player", async (uid) => {
    await assertFails(appeal(uid));
  });

  it.each([
    ["a 9-character reason", { appealReason: "x".repeat(9) }],
    ["a blank reason", { appealReason: " ".repeat(20) }],
    ["a long reason", { appealReason: "x".repeat(501) }],
    ["appealUsed left open", { appealUsed: false }],
    ["self-approval", { status: "approved" }],
    ["other fields", { pointsAwarded: 10 }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(appeal("alice", change));
  });

  it("needs a reason field and a rejected check-in", async () => {
    await assertFails(updateDoc(doc(as("alice"), PATH), { status: "appealed", appealUsed: true, ...touch() }));
    await patch(PATH, { status: "approved" });
    await assertFails(appeal("alice"));
  });

  it("closes 24 hours after the rejection", async () => {
    await patch("checkInReviews/r1", { createdAt: hoursFromNow(-24.1) });
    await assertFails(appeal("alice"));
    await patch("checkInReviews/r1", { createdAt: hoursFromNow(-23.9) });
    await assertSucceeds(appeal("alice"));
  });
});

describe("proofMedia", () => {
  const input = (overrides: Data = {}, id = "n1"): Data => ({ ...mediaDoc("alice", id), ...stamps(), ...overrides });
  const create = (uid: string | null, data: Data, id = "n1") => setDoc(doc(as(uid), `proofMedia/${id}`), data);

  it("K16: members and admins read it", async () => {
    await seedMedia("m1");
    for (const uid of ["alice", "bob", "mert", "root"]) await assertSucceeds(getDoc(doc(as(uid), "proofMedia/m1")));
    for (const uid of [null, "zed", "lena", "bora"]) await assertFails(getDoc(doc(as(uid), "proofMedia/m1")));
    const list = (uid: string) =>
      query(collection(as(uid), "proofMedia"), where("challengeId", "==", "c1"), where("checkInId", "==", ID));
    await assertSucceeds(getDocs(list("mert")));
    await assertFails(getDocs(list("zed")));
  });

  it("a player registers a photo before the check-in exists (docs/04 §5)", async () => {
    await assertSucceeds(create("alice", input()));
    await assertSucceeds(create("alice", { ...input({}, "n2"), capturedAt: hoursFromNow(-1) }, "n2"));
  });

  it.each([null, "bob", "mert", "zed", "lena", "bora"])("%s cannot register a photo", async (uid) => {
    await assertFails(create(uid, input()));
    if (uid && uid !== "bob") await assertFails(create(uid, { ...mediaDoc(uid, "n1"), ...stamps() }));
  });

  it.each([
    ["a foreign storage path", { storagePath: `proofs/c1/bob/${checkInId("bob")}/n1.jpg` }],
    ["another file name", { storagePath: `proofs/c1/alice/${ID}/other.jpg` }],
    ["another player's check-in", { checkInId: checkInId("bob") }],
    ["too many bytes", { sizeBytes: 5 * 1024 * 1024 + 1 }],
    ["zero bytes", { sizeBytes: 0 }],
    ["zero width", { width: 0 }],
    ["zero height", { height: 0 }],
    ["client createdAt", { createdAt: new Date(0) }],
    [
      "another player's check-in with a matching path",
      { checkInId: checkInId("bob"), storagePath: `proofs/c1/alice/${checkInId("bob")}/n1.jpg` },
    ],
    ["video", { type: "video" }],
    ["an unknown source", { source: "web" }],
    ["an unknown purpose", { purpose: "avatar" }],
    ["thumbnailPath", { thumbnailPath: "x.jpg" }],
    ["a bad capturedAt", { capturedAt: "yesterday" }],
    ["both targets", { penaltyId: "p1" }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("alice", input(change)));
  });

  it("not in an inactive challenge", async () => {
    await patch("challenges/c1", { status: "completed" });
    await assertFails(create("alice", input()));
  });

  it("FR-CI-03: gallery photos are refused in camera-only challenges", async () => {
    await assertSucceeds(create("alice", input({ source: "gallery" })));
    await patch("challenges/c1", {
      proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: true },
    });
    await assertFails(create("alice", input({ source: "gallery" }, "n2"), "n2"));
    await assertSucceeds(create("alice", input({}, "n2"), "n2"));
  });

  it("K10: a decided check-in takes no more photos", async () => {
    await seed(PATH, checkInDoc("alice", { status: "approved", lastReviewId: "r1" }));
    await assertFails(create("alice", input()));
    await assertFails(create("alice", input({ purpose: "extra_proof" })));
    await patch(PATH, { status: "pending_review", lastReviewId: null });
    await assertFails(create("alice", input({ purpose: "extra_proof" })));
    await patch(PATH, { status: "needs_more_proof" });
    await assertFails(create("alice", input()));
    await assertSucceeds(create("alice", input({ purpose: "extra_proof" })));
  });

  it("metadata is immutable", async () => {
    await seedMedia("m1");
    for (const uid of ["alice", "mert", "root"]) {
      await assertFails(updateDoc(doc(as(uid), "proofMedia/m1"), { source: "gallery", ...touch() }));
    }
  });

  describe("K5, K10: evidence in use", () => {
    const batch = () => {
      const db = as("alice");
      return { db, b: writeBatch(db) };
    };
    const checkIn = (): Data => ({
      challengeId: "c1",
      userId: "alice",
      dayKey: dayKey(),
      mediaIds: ["m1"],
      status: "submitted",
      submittedAt: serverTimestamp(),
      userSnapshot: snapshotOf("alice"),
      ...stamps(),
    });
    beforeEach(async () => {
      await seedMedia("m1");
      await seedMedia("m2");
    });

    it("cannot be deleted until the check-in drops it", async () => {
      await seed(PATH, checkInDoc("alice", { mediaIds: ["m1"] }));
      await assertFails(deleteDoc(doc(as("alice"), "proofMedia/m1")));
      await assertSucceeds(updateDoc(doc(as("alice"), PATH), { mediaIds: ["m2"], ...touch() }));
      await assertSucceeds(deleteDoc(doc(as("alice"), "proofMedia/m1")));
    });

    it("cannot be submitted and deleted in one batch", async () => {
      const { db, b } = batch();
      await assertFails(b.set(doc(db, PATH), checkIn()).delete(doc(db, "proofMedia/m1")).commit());
      await assertSucceeds(setDoc(doc(db, PATH), checkIn()));
    });

    it("dropping it, or the whole check-in, together with the photo works in one batch", async () => {
      await seed(PATH, checkInDoc("alice", { mediaIds: ["m1"] }));
      const first = batch();
      await assertSucceeds(
        first.b
          .update(doc(first.db, PATH), { mediaIds: ["m2"], ...touch() })
          .delete(doc(first.db, "proofMedia/m1"))
          .commit(),
      );
      for (const id of ["m1", "m3"]) await seedMedia(id);
      await patch(PATH, { mediaIds: ["m1", "m2", "m3"] });
      const second = batch();
      second.b.delete(doc(second.db, PATH));
      for (const id of ["m1", "m2", "m3"]) second.b.delete(doc(second.db, `proofMedia/${id}`));
      await assertSucceeds(second.b.commit());
    });
  });

  it("K10: the owner deletes it while the check-in is missing or undecided", async () => {
    await seedMedia("m1");
    for (const uid of [null, "bob", "mert", "root"]) await assertFails(deleteDoc(doc(as(uid), "proofMedia/m1")));
    await seed(PATH, checkInDoc("alice", { status: "approved" }));
    await assertFails(deleteDoc(doc(as("alice"), "proofMedia/m1")));
    await patch(PATH, { status: "pending_review" });
    await assertSucceeds(deleteDoc(doc(as("alice"), "proofMedia/m1")));
    await seed("proofMedia/m2", mediaDoc("bob", "m2"));
    await assertSucceeds(deleteDoc(doc(as("bob"), "proofMedia/m2")));
  });

  it("a member of two challenges cannot mix them up", async () => {
    await seed("challengeParticipants/cx_alice", participantDoc("cx", "alice"));
    await assertFails(create("alice", input({ challengeId: "cx" })));
  });
});
