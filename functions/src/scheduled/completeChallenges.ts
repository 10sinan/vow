import { FieldValue, Firestore, Query, Timestamp } from "firebase-admin/firestore";
import { inTransaction } from "../data/challengeStore";
import { dayKeyOf } from "../domain/calendar";
import { OPEN_STATUSES } from "../domain/checkIn";
import { resultOf } from "../domain/result";
import { challengePath, userPath } from "../paths";
import { forEachDocument, PAGE_SIZE } from "./pages";

/**
 * BR-12 and BR-17 for one challenge: checks every condition and writes the
 * whole result in one transaction. `false` if it is not time yet, so running
 * it twice is safe.
 */
export async function completeChallenge(db: Firestore, id: string, now: number): Promise<boolean> {
  return inTransaction(db, async (tx) => {
    const challenge = await tx.get(db.doc(challengePath(id)));
    const endDate = challenge.get("endDate") as Timestamp | undefined;
    if (challenge.get("status") !== "active" || !endDate || endDate.toMillis() > now) return false;

    const records = await tx.get(db.collection("challengeParticipants").where("challengeId", "==", id));
    const players = records.docs.filter((d) => d.get("role") === "player" && d.get("status") === "active");
    const lastDay = dayKeyOf(endDate.toMillis() - 1, challenge.get("timezone"));
    if (players.some((d) => (d.get("closedThrough") ?? "") < lastDay)) return false;

    // Whatever can still change, also of somebody who left: a finished challenge takes no decisions.
    const checkIns: Query = db.collection("dailyCheckIns").where("challengeId", "==", id);
    const open = await tx.get(checkIns.where("status", "in", OPEN_STATUSES).orderBy("statusDeadline").limit(1));
    const appealable = await tx.get(
      checkIns
        .where("status", "==", "rejected")
        // A final rejection has no deadline; the range matches timestamps only.
        .where("statusDeadline", ">", Timestamp.fromMillis(0))
        .orderBy("statusDeadline")
        .limit(1),
    );
    if (!open.empty || !appealable.empty) return false;

    const joined = (d: (typeof players)[number]) => (d.get("joinedAt") as Timestamp | undefined)?.toMillis() ?? 0;
    // Who joined first is listed first among equals (BR-15).
    const inOrder = [...players].sort((a, b) => joined(a) - joined(b));
    const results = resultOf(
      inOrder.map((d) => ({
        uid: d.get("userId") as string,
        score: d.get("score") ?? 0,
        longestStreak: d.get("longestStreak") ?? 0,
        approvedCount: d.get("approvedCount") ?? 0,
        missedCount: d.get("missedCount") ?? 0,
        rejectedCount: d.get("rejectedCount") ?? 0,
      })),
      challenge.get("scoring").perfectBonus,
    );
    // Deleted accounts have no document to count on; `getAll` needs at least one.
    const users = results.length === 0 ? [] : await tx.getAll(...results.map((r) => db.doc(userPath(r.uid))));
    const accounts = new Map(users.filter((u) => u.exists).map((u) => [u.id, u.ref]));

    const updatedAt = Timestamp.fromMillis(now);
    const recordOf = new Map(players.map((d) => [d.get("userId") as string, d]));
    for (const { uid, score, perfectBonus, rank, isWinner } of results) {
      const record = recordOf.get(uid)!;
      tx.update(record.ref, { score, perfectBonus, rank, updatedAt });
      const account = accounts.get(uid);
      if (!account) continue;
      tx.update(account, {
        "stats.totalScore": FieldValue.increment(score),
        "stats.totalApproved": FieldValue.increment(record.get("approvedCount") ?? 0),
        ...(isWinner ? { "stats.challengesWon": FieldValue.increment(1) } : {}),
        updatedAt,
      });
    }
    const winnerIds = results.filter((r) => r.isWinner).map((r) => r.uid);
    tx.update(challenge.ref, { status: "completed", winnerIds, updatedAt });
    return true;
  });
}

/** Ends every challenge whose last day is over and whose results are all final. */
export async function completeChallenges(
  db: Firestore,
  now: number,
  pageSize = PAGE_SIZE,
): Promise<{ completed: string[] }> {
  const completed: string[] = [];
  const over = db
    .collection("challenges")
    .where("status", "==", "active")
    .where("endDate", "<=", Timestamp.fromMillis(now))
    .orderBy("endDate");
  await forEachDocument(over, pageSize, { name: "challenge", idField: "challengeId" }, async ({ id }) => {
    if (await completeChallenge(db, id, now)) completed.push(id);
  });
  return { completed };
}
