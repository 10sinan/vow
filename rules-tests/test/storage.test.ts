/** Storage rules (docs/06 §4), including lookups into Firestore. */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { deleteObject, getBytes, listAll, ref, updateMetadata, uploadBytes } from "firebase/storage";
import { checkInDoc, checkInId, ctx, env, participantDoc, patch, penaltyDoc, seed, useWorld } from "./helpers/world";

useWorld({ storage: true });

const MB = 1024 * 1024;
const at = (uid: string | null, path: string) => ref(ctx(uid).storage(), path);
const upload = (uid: string | null, path: string, bytes = 10, contentType = "image/jpeg") =>
  uploadBytes(at(uid, path), new Uint8Array(bytes), { contentType });
const place = (path: string) =>
  env.withSecurityRulesDisabled(async (c) => {
    await uploadBytes(ref(c.storage(), path), new Uint8Array(10), { contentType: "image/jpeg" });
  });

const ID = checkInId("alice");
const DIR = `proofs/c1/alice/${ID}`;

describe("avatars", () => {
  const PATH = "avatars/alice/avatar.jpg";

  it("the owner uploads, replaces and deletes it", async () => {
    await assertSucceeds(upload("alice", PATH));
    await assertSucceeds(upload("alice", PATH, 20));
    await assertSucceeds(deleteObject(at("alice", PATH)));
  });

  it("active users read it", async () => {
    await place(PATH);
    await assertSucceeds(getBytes(at("zed", PATH)));
    await assertFails(getBytes(at(null, PATH)));
    await assertFails(getBytes(at("bora", PATH)));
  });

  it("nobody else writes it", async () => {
    for (const uid of [null, "bob", "root"]) await assertFails(upload(uid, PATH));
    await place(PATH);
    await assertFails(upload("bob", PATH));
    await assertFails(deleteObject(at("bob", PATH)));
    await assertFails(upload("bora", "avatars/bora/avatar.jpg"));
    await place("avatars/bora/avatar.jpg");
    await assertFails(deleteObject(at("bora", "avatars/bora/avatar.jpg")));
  });

  it("limits size, type and name", async () => {
    await assertFails(upload("alice", PATH, 2 * MB));
    await assertFails(upload("alice", PATH, 10, "application/pdf"));
    await assertFails(upload("alice", PATH, 10, "image/jpeg, text/html"));
    for (const type of ["image/svg+xml", "image/png"]) await assertFails(upload("alice", PATH, 10, type)); // S5
    await assertFails(upload("alice", "avatars/alice/other.jpg"));
  });
});

describe("proofs", () => {
  const PATH = `${DIR}/m1.jpg`;

  it("a player uploads into their own folder before the check-in exists", async () => {
    await assertSucceeds(upload("alice", PATH));
  });

  it.each([null, "bob", "mert", "zed", "root"])("%s cannot upload there", async (uid) => {
    await assertFails(upload(uid, PATH));
  });

  it.each(["mert", "zed", "lena", "bora"])("%s cannot upload into their own folder", async (uid) => {
    await assertFails(upload(uid, `proofs/c1/${uid}/${checkInId(uid)}/m1.jpg`));
  });

  it("limits size, type, file name and check-in folder", async () => {
    await assertFails(upload("alice", PATH, 5 * MB));
    for (const type of ["video/mp4", "image/svg+xml", "image/png"]) await assertFails(upload("alice", PATH, 10, type)); // S5
    await assertFails(upload("alice", `${DIR}/m1.exe`));
    await assertFails(upload("alice", `proofs/c1/alice/${checkInId("bob")}/m1.jpg`));
    await assertSucceeds(upload("alice", PATH, 4 * MB));
  });

  it("members and admins read it", async () => {
    await place(PATH);
    for (const uid of ["alice", "bob", "mert", "root"]) await assertSucceeds(getBytes(at(uid, PATH)));
    for (const uid of [null, "zed", "lena", "bora", "bannedroot"]) await assertFails(getBytes(at(uid, PATH)));
    await assertFails(listAll(at("zed", DIR)));
  });

  it("K10: a photo is never overwritten, nor its metadata", async () => {
    await assertSucceeds(upload("alice", PATH));
    await assertFails(upload("alice", PATH, 20));
    await assertFails(updateMetadata(at("alice", PATH), { contentType: "image/png" }));
    await seed(`dailyCheckIns/${ID}`, checkInDoc("alice", { status: "approved" }));
    await assertFails(upload("alice", PATH, 20));
  });

  it("K10: deletable while the check-in is missing or undecided", async () => {
    await place(PATH);
    for (const uid of [null, "bob", "mert", "root"]) await assertFails(deleteObject(at(uid, PATH)));
    await seed(`dailyCheckIns/${ID}`, checkInDoc("alice", { status: "approved" }));
    await assertFails(deleteObject(at("alice", PATH)));
    await patch(`dailyCheckIns/${ID}`, { status: "pending_review", lastReviewId: "r1" });
    await assertFails(deleteObject(at("alice", PATH)));
    await patch(`dailyCheckIns/${ID}`, { lastReviewId: null });
    await assertSucceeds(deleteObject(at("alice", PATH)));
    await place(PATH);
    await env.clearFirestore();
    await assertFails(deleteObject(at("alice", PATH)));
  });

  it("K10: a photo in use cannot be deleted, so its path is never reused", async () => {
    await place(PATH);
    await seed(`dailyCheckIns/${ID}`, checkInDoc("alice", { mediaIds: ["m1"] }));
    await assertFails(deleteObject(at("alice", PATH)));
    await assertFails(upload("alice", PATH, 20));
    await patch(`dailyCheckIns/${ID}`, { mediaIds: ["m2"] });
    await assertSucceeds(deleteObject(at("alice", PATH)));
  });

  it("an abandoned upload without a check-in can be deleted", async () => {
    await place(PATH);
    await assertSucceeds(deleteObject(at("alice", PATH)));
  });

  it("membership counts per challenge", async () => {
    await seed("challengeParticipants/cx_zed", participantDoc("cx", "zed"));
    await place(PATH);
    await assertFails(getBytes(at("zed", PATH)));
  });
});

describe("penalties", () => {
  const PATH = "penalties/c1/alice/p1/m1.jpg";
  beforeEach(() => seed("penalties/p1", penaltyDoc("alice")));

  it("the penalised player uploads once and may delete while pending", async () => {
    await assertSucceeds(upload("alice", PATH));
    await assertFails(upload("alice", PATH, 20));
    await assertSucceeds(deleteObject(at("alice", PATH)));
  });

  it("not once it is submitted or settled", async () => {
    await place(PATH);
    for (const status of ["proof_submitted", "completed", "waived"]) {
      await patch("penalties/p1", { status });
      await assertFails(upload("alice", "penalties/c1/alice/p1/m2.jpg"));
      await assertFails(deleteObject(at("alice", PATH)));
    }
  });

  it("rejects others, wrong folders, wrong types and large files", async () => {
    await assertFails(upload("bob", PATH));
    await assertFails(upload("bob", "penalties/c1/bob/p1/m1.jpg"));
    await assertFails(upload("alice", "penalties/cx/alice/p1/m1.jpg"));
    await assertFails(upload("alice", "penalties/c1/alice/ghost/m1.jpg"));
    for (const type of ["video/mp4", "image/svg+xml", "image/png"]) await assertFails(upload("alice", PATH, 10, type)); // S5
    await assertFails(upload("alice", PATH, 5 * MB));
    await assertFails(upload("alice", "penalties/c1/alice/p1/m1.exe"));
    await patch("penalties/p1", { type: "points" });
    await assertFails(upload("alice", PATH));
    await patch("penalties/p1", { type: "both" });
    await place(PATH);
    await patch("users/alice", { status: "banned" });
    await assertFails(deleteObject(at("alice", PATH)));
    await assertFails(upload("alice", "penalties/c1/alice/p1/m2.jpg"));
  });

  it("members and admins read it", async () => {
    await place(PATH);
    for (const uid of ["bob", "mert", "root"]) await assertSucceeds(getBytes(at(uid, PATH)));
    for (const uid of [null, "zed", "lena", "bora"]) await assertFails(getBytes(at(uid, PATH)));
  });
});

describe("badges", () => {
  const PATH = "badges/streak-7.png";

  it("active users read, admins write", async () => {
    await assertSucceeds(upload("root", PATH, 10, "image/png"));
    await assertSucceeds(upload("root", PATH, 20, "image/png"));
    await assertSucceeds(getBytes(at("zed", PATH)));
    for (const uid of [null, "bora"]) await assertFails(getBytes(at(uid, PATH)));
    for (const uid of [null, "alice", "bannedroot"]) {
      await assertFails(upload(uid, PATH, 10, "image/png"));
      await assertFails(deleteObject(at(uid, PATH)));
    }
    await assertFails(upload("root", PATH, 10, "text/html"));
    await assertFails(upload("root", PATH, 10, "image/svg+xml")); // S5
    for (const type of ["image/webp", "image/jpeg"]) await assertSucceeds(upload("root", PATH, 10, type));
    await assertFails(upload("root", PATH, 2 * MB, "image/png"));
    await assertSucceeds(deleteObject(at("root", PATH)));
  });
});

it("undefined paths are closed to everyone, admins included", async () => {
  await place("other/x.jpg");
  for (const uid of [null, "alice", "root"]) {
    await assertFails(getBytes(at(uid, "other/x.jpg")));
    await assertFails(upload(uid, "other/y.jpg"));
    await assertFails(deleteObject(at(uid, "other/x.jpg")));
  }
});
