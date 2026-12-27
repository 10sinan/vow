import { DocumentSnapshot, Firestore, Timestamp } from "firebase-admin/firestore";
import { logger } from "firebase-functions/v2";
import { inTransaction } from "../data/challengeStore";
import { codeOf } from "../data/proofFiles";
import { closingChallengeOf, loadPlayer, settle } from "../data/standingStore";
import { lastClosedDay, missedDays } from "../domain/closing";
import { challengePath, checkInIdOf } from "../paths";
import { forEachDocument, PAGE_SIZE } from "./pages";

/**
 * BR-08…11 for one player: the days that became `missed`, or `null` if the
 * challenge is not active any more. Everything is decided from what the
 * transaction reads, so a submission or a player leaving cannot slip in.
 */
export async function closePlayer(
  db: Firestore,
  challengeId: string,
  uid: string,
  now: number,
): Promise<string[] | null> {
  return inTransaction(db, async (tx) => {
    const player = await loadPlayer(tx, db, challengeId, uid);
    if (player.challengeStatus !== "active") return null;
    if (!player.isActivePlayer) return [];
    const through = lastClosedDay(player.schedule, now);
    if (through === null || (player.closedThrough !== null && player.closedThrough >= through)) return [];
    // While an account is being deleted its open check-ins may already be gone.
    const days = player.hasAccount
      ? missedDays(player.schedule, player.closedThrough, through, [...player.checkIns.values()])
      : [];
    // Also without a missed day: a week that is over may end a streak (BR-05).
    settle(tx, db, player, { missedDays: days, closedThrough: through }, now);
    return days.map((day) => checkInIdOf(challengeId, uid, day));
  });
}

/** Closes what is over in one challenge, and notes it there once every player is done. */
async function closeChallenge(db: Firestore, challenge: DocumentSnapshot, now: number): Promise<string[]> {
  const through = lastClosedDay(closingChallengeOf(challenge), now);
  if (through === null || (challenge.get("closedThrough") ?? "") >= through) return [];

  const players = await db.collection("challengeParticipants").where("challengeId", "==", challenge.id).get();
  const missed: string[] = [];
  const errors: unknown[] = [];
  let isSkipped = false;
  for (const record of players.docs) {
    if (record.get("role") !== "player" || record.get("status") !== "active") continue;
    try {
      const ids = await closePlayer(db, challenge.id, record.get("userId"), now);
      if (ids) missed.push(...ids);
      else isSkipped = true;
    } catch (error) {
      logger.error("player's days could not be closed", { participantId: record.id, code: codeOf(error) });
      errors.push(error);
    }
  }
  if (errors.length > 0) throw new AggregateError(errors, errors.map(String).join("; "));
  if (!isSkipped) {
    // Only spares the next runs some reading; the players' records decide.
    await inTransaction(db, async (tx) => {
      const ref = db.doc(challengePath(challenge.id));
      if ((await tx.get(ref)).get("status") !== "active") return;
      tx.update(ref, { closedThrough: through, updatedAt: Timestamp.fromMillis(now) });
    });
  }
  return missed;
}

/** Writes the `missed` check-ins of every day that is over. */
export async function closeDays(db: Firestore, now: number, pageSize = PAGE_SIZE): Promise<{ missed: string[] }> {
  const missed: string[] = [];
  const started = db
    .collection("challenges")
    .where("status", "==", "active")
    .where("startDate", "<=", Timestamp.fromMillis(now))
    .orderBy("startDate");
  await forEachDocument(started, pageSize, { name: "challenge", idField: "challengeId" }, async (doc) => {
    missed.push(...(await closeChallenge(db, doc, now)));
  });
  return { missed };
}
