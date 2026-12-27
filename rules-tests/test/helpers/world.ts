/**
 * Shared fixtures: one small world used by every rules test.
 *
 * Challenge `c1` is active: olivia owns it and plays, mert moderates, alice and
 * bob play, lena has left, bora is a player whose account is banned. zed is not
 * a member of anything; root is an admin. `c2` is olivia's draft, `c3` is
 * pending, `cx` is an active challenge moderated by alice in which mert plays.
 */
import {
  initializeTestEnvironment,
  RulesTestContext,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  doc,
  DocumentData,
  getDoc,
  serverTimestamp,
  setDoc,
  setLogLevel,
  Timestamp,
  updateDoc,
} from "firebase/firestore";
import { deleteObject, listAll, ref, StorageReference } from "firebase/storage";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

setLogLevel("silent");

export type Data = Record<string, unknown>;

const rules = (file: string) => readFileSync(resolve(__dirname, "../../..", file), "utf8");
const HOUR = 3_600_000;

export let env: RulesTestEnvironment;

/** Registers the environment lifecycle for a test file. */
export function useWorld(options: { storage?: boolean } = {}): void {
  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: "demo-vow",
      firestore: { rules: rules("firestore.rules") },
      ...(options.storage ? { storage: { rules: rules("storage.rules") } } : {}),
    });
  });
  afterAll(() => env.cleanup());
  beforeEach(async () => {
    await env.clearFirestore();
    if (options.storage) await clearStorage();
    await seedWorld();
  });
}

/** `env.clearStorage()` only deletes files in the bucket root, not in folders. */
async function clearStorage(): Promise<void> {
  const clear = async (folder: StorageReference): Promise<void> => {
    const { items, prefixes } = await listAll(folder);
    await Promise.all([...items.map((item) => deleteObject(item)), ...prefixes.map(clear)]);
  };
  await env.withSecurityRulesDisabled((c) => clear(ref(c.storage())));
}

export const ctx = (uid: string | null): RulesTestContext =>
  uid === null
    ? env.unauthenticatedContext()
    : env.authenticatedContext(uid, uid === "root" || uid === "bannedroot" ? { role: "admin" } : {});

/** Firestore as the given user; `null` is a guest. */
export const as = (uid: string | null) => ctx(uid).firestore();

/** Writes as a Cloud Function would: rules are bypassed. */
export const seed = (path: string, data: Data) =>
  env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), path), data as DocumentData));
export const patch = (path: string, data: Data) =>
  env.withSecurityRulesDisabled((c) => updateDoc(doc(c.firestore(), path), data as DocumentData));
export async function peek(path: string): Promise<DocumentData | undefined> {
  let data: DocumentData | undefined;
  await env.withSecurityRulesDisabled(async (c) => {
    data = (await getDoc(doc(c.firestore(), path))).data();
  });
  return data;
}

export const hoursFromNow = (hours: number) => Timestamp.fromMillis(Date.now() + hours * HOUR);
export const daysFromNow = (days: number) => hoursFromNow(days * 24);
export const dayKey = (offsetDays = 0) =>
  new Date(Date.now() + offsetDays * 24 * HOUR).toISOString().slice(0, 10).replace(/-/g, "");

/** createdAt + updatedAt as a client must send them. */
export const stamps = () => ({ createdAt: serverTimestamp(), updatedAt: serverTimestamp() });
export const touch = () => ({ updatedAt: serverTimestamp() });
const seeded = () => ({ createdAt: hoursFromNow(-1), updatedAt: hoursFromNow(-1) });

export function omit(data: Data, ...keys: string[]): Data {
  return Object.fromEntries(Object.entries(data).filter(([key]) => !keys.includes(key)));
}

export const snapshotOf = (uid: string) => ({ username: uid, displayName: `Name ${uid}`, photoUrl: null });

export const user = (uid: string, overrides: Data = {}): Data => ({
  uid,
  ...snapshotOf(uid),
  bio: null,
  globalRole: "user",
  status: "active",
  timezone: "Europe/Istanbul",
  locale: "tr",
  notificationPrefs: { reminders: true, reviews: true, social: true, penalties: true },
  stats: { challengesJoined: 0, challengesWon: 0, totalApproved: 0, totalScore: 0 },
  ...overrides,
});

export const category: Data = {
  slug: "fitness",
  name: { tr: "Spor", en: "Fitness" },
  icon: "fitness_center",
  color: "#FF8800",
  suggestedRules: ["Take a photo at the gym"],
  order: 1,
  isActive: true,
};

/** Everything the owner sends when creating a challenge, minus timestamps. */
export const challengeInput = (overrides: Data = {}): Data => ({
  title: "Morning run",
  description: "Run every day",
  categoryId: "fitness",
  categorySnapshot: { name: category.name, icon: category.icon },
  rules: "Show the running app",
  ownerId: "olivia",
  moderatorId: "mert",
  moderatorAccepted: false,
  allowModeratorAsPlayer: false,
  status: "draft",
  startDate: daysFromNow(1),
  endDate: daysFromNow(31),
  timezone: "Europe/Istanbul",
  frequency: { type: "daily" },
  checkInWindow: { startMinute: 300, endMinute: 1439 },
  proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
  penaltyRule: { type: "both", points: 5, socialText: "Buy coffee", escalation: false },
  scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
  maxParticipants: 10,
  visibility: "private",
  ...overrides,
});

export const participantDoc = (challengeId: string, userId: string, overrides: Data = {}): Data => ({
  challengeId,
  userId,
  role: "player",
  status: "active",
  joinedAt: hoursFromNow(-48),
  score: 0,
  currentStreak: 0,
  longestStreak: 0,
  approvedCount: 0,
  rejectedCount: 0,
  missedCount: 0,
  penaltyCount: 0,
  rank: null,
  perfectBonus: 0,
  closedThrough: null,
  userSnapshot: snapshotOf(userId),
  ...seeded(),
  ...overrides,
});

export const checkInId = (userId: string, challengeId = "c1", day = dayKey()) =>
  `${challengeId}_${userId}_${day}`;

/** A check-in as submitCheckIn writes it. */
export const checkInDoc = (userId: string, overrides: Data = {}): Data => ({
  challengeId: "c1",
  userId,
  dayKey: dayKey(),
  note: "done",
  mediaIds: [`${userId}m1`],
  status: "pending_review",
  submittedAt: hoursFromNow(-1),
  statusDeadline: hoursFromNow(47),
  revision: "rev1",
  lastReviewId: null,
  extraProofUsed: false,
  appealUsed: false,
  appealReason: null,
  ...seeded(),
  ...overrides,
});

export const mediaDoc = (userId: string, mediaId: string, overrides: Data = {}): Data => ({
  challengeId: "c1",
  ownerId: userId,
  type: "image",
  checkInId: checkInId(userId),
  storagePath: `proofs/c1/${userId}/${checkInId(userId)}/${mediaId}.jpg`,
  width: 1080,
  height: 1920,
  sizeBytes: 400_000,
  source: "camera",
  purpose: "checkin",
  ...seeded(),
  ...overrides,
});

export const penaltyDoc = (userId: string, overrides: Data = {}): Data => ({
  challengeId: "c1",
  userId,
  checkInId: checkInId(userId),
  reason: "missed",
  type: "both",
  points: 5,
  socialText: "Buy coffee",
  status: "pending",
  proofMediaIds: [],
  resolvedBy: null,
  resolvedAt: null,
  waiveReason: null,
  ...seeded(),
  ...overrides,
});

export const reviewDoc = (overrides: Data = {}): Data => ({
  checkInId: checkInId("alice"),
  challengeId: "c1",
  playerId: "alice",
  reviewerId: "mert",
  decision: "reject",
  reason: "The photo is not readable",
  previousStatus: "pending_review",
  newStatus: "rejected",
  ...seeded(),
  ...overrides,
});

async function seedWorld(): Promise<void> {
  await env.withSecurityRulesDisabled(async (c) => {
    const db = c.firestore();
    const put = (path: string, data: Data) => setDoc(doc(db, path), data as DocumentData);
    const active = {
      status: "active",
      moderatorAccepted: true,
      inviteCode: "123456",
      participantCount: 5,
      startDate: daysFromNow(-5),
      endDate: daysFromNow(25),
      ...seeded(),
    };
    await Promise.all([
      ...["olivia", "mert", "alice", "bob", "lena", "zed"].map((uid) => put(`users/${uid}`, user(uid))),
      put("users/root", user("root", { globalRole: "admin" })),
      put("users/bannedroot", user("bannedroot", { globalRole: "admin", status: "banned" })),
      put("users/bora", user("bora", { status: "banned" })),
      put("challengeCategories/fitness", { ...category, ...seeded() }),
      put("challenges/c1", challengeInput(active)),
      put("challenges/c2", challengeInput(seeded())),
      put("challenges/c3", challengeInput({ status: "pending", participantCount: 3, ...seeded() })),
      put("challenges/cx", challengeInput({ ...active, moderatorId: "alice" })),
      ...["olivia", "alice", "bob", "bora"].map((uid) =>
        put(`challengeParticipants/c1_${uid}`, participantDoc("c1", uid)),
      ),
      put("challengeParticipants/c1_mert", participantDoc("c1", "mert", { role: "moderator" })),
      put("challengeParticipants/c1_lena", participantDoc("c1", "lena", { status: "left" })),
      put("challengeParticipants/c3_alice", participantDoc("c3", "alice")),
      put("challengeParticipants/cx_mert", participantDoc("cx", "mert")),
      put("challengeParticipants/cx_alice", participantDoc("cx", "alice", { role: "moderator" })),
    ]);
  });
}
