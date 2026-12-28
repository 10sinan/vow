/**
 * Awards badges (modules/badges-comments BR-14…17). Everything is counted from
 * the records each time, so it can run late, twice, or next to itself.
 */
import { DocumentSnapshot, Firestore, Timestamp } from "firebase-admin/firestore";
import { BadgeDefinition, BadgeProgress, earnedBadges, isRepeatable, userBadgeIdOf } from "../domain/badge";
import { challengePath, globalStreakPath, userBadgePath, userPath } from "../paths";
import { inTransaction } from "./challengeStore";
import { runAll } from "./runAll";

type StoredBadge = BadgeDefinition & { snapshot: { name: unknown; icon: unknown; tier: unknown } };

async function activeBadges(db: Firestore): Promise<StoredBadge[]> {
  const badges = await db.collection("badges").where("isActive", "==", true).get();
  return badges.docs.map((d) => ({
    id: d.id,
    criteria: d.get("criteria"),
    snapshot: { name: d.get("name"), icon: d.get("icon"), tier: d.get("tier") },
  }));
}

async function award(db: Firestore, uid: string, badge: StoredBadge, challengeId: string | null): Promise<void> {
  const ref = db.doc(userBadgePath(userBadgeIdOf(uid, badge, challengeId)));
  await inTransaction(db, async (tx) => {
    const [user, existing] = await tx.getAll(db.doc(userPath(uid)), ref);
    // onUserDelete removes the user first, so nothing is left behind (BR-19).
    if (!user.exists || existing.exists) return;
    const at = Timestamp.now();
    tx.create(ref, {
      userId: uid,
      badgeId: badge.id,
      challengeId: isRepeatable(badge) ? challengeId : null,
      awardedAt: at,
      badgeSnapshot: badge.snapshot,
      createdAt: at,
      updatedAt: at,
    });
  });
}

const awardAll = (db: Firestore, uid: string, badges: readonly StoredBadge[], progress: BadgeProgress, id: string | null) =>
  runAll("badges", earnedBadges(badges, progress).map((badge) => () => award(db, uid, badge, id)));

async function playerProgress(db: Firestore, record: DocumentSnapshot, winnerIds: readonly string[]): Promise<BadgeProgress> {
  const uid = record.get("userId") as string;
  const [records, wins] = await Promise.all([
    db.collection("challengeParticipants").where("userId", "==", uid).get(),
    db.collection("challenges").where("winnerIds", "array-contains", uid).count().get(),
  ]);
  // Only the end of a challenge gives a rank, and only to those who stayed.
  const finished = records.docs.filter((d) => d.get("rank") != null);
  return {
    counts: {
      challenges_completed: finished.filter((d) => d.get("approvedCount") > 0).length,
      perfect_challenge: finished.filter((d) => d.get("perfectBonus") > 0).length,
      wins: wins.data().count,
    },
    here: [
      ...(winnerIds.includes(uid) ? (["wins"] as const) : []),
      ...(record.get("perfectBonus") > 0 ? (["perfect_challenge"] as const) : []),
    ],
  };
}

async function moderatorProgress(db: Firestore, uid: string): Promise<BadgeProgress> {
  const moderated = await db
    .collection("challenges")
    .where("moderatorId", "==", uid)
    .where("status", "==", "completed")
    .select("moderatorAccepted")
    .get();
  return { counts: { moderated: moderated.docs.filter((d) => d.get("moderatorAccepted") === true).length }, here: [] };
}

/** For everybody who played to the end, and for the moderator. */
export async function awardChallengeBadges(db: Firestore, challengeId: string): Promise<void> {
  const [challenge, badges] = await Promise.all([db.doc(challengePath(challengeId)).get(), activeBadges(db)]);
  if (challenge.get("status") !== "completed" || badges.length === 0) return;
  const records = await db.collection("challengeParticipants").where("challengeId", "==", challengeId).get();
  const players = records.docs.filter((d) => d.get("rank") != null);
  const winnerIds: string[] = challenge.get("winnerIds") ?? [];
  const moderatorId = challenge.get("moderatorId") as string;
  await runAll("awards", [
    ...players.map((record) => async () =>
      awardAll(db, record.get("userId"), badges, await playerProgress(db, record, winnerIds), challengeId),
    ),
    async () => awardAll(db, moderatorId, badges, await moderatorProgress(db, moderatorId), challengeId),
  ]);
}

/** BR-14: by the longest global streak, which a late approval can raise by more than a day. */
export async function awardStreakBadges(db: Firestore, uid: string): Promise<void> {
  const [streak, badges] = await Promise.all([db.doc(globalStreakPath(uid)).get(), activeBadges(db)]);
  await awardAll(db, uid, badges, { counts: { streak: streak.get("longest") ?? 0 }, here: [] }, null);
}
