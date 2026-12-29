/** Carries out what an admin decided, in one transaction (modules/admin §6.3). */
import {
  DocumentReference,
  DocumentSnapshot,
  FieldValue,
  Firestore,
  Timestamp,
  Transaction,
} from "firebase-admin/firestore";
import { isId } from "../domain/challengeSettings";
import {
  AccountAction,
  AccountState,
  Moderation,
  requireAccountAction,
  requireContentAction,
  suspensionEnd,
  TargetType,
} from "../domain/moderation";
import { ModerationError } from "../domain/moderationError";
import {
  challengePath,
  checkInPath,
  commentPath,
  moderationActionPath,
  uidOfCheckIn,
  userPath,
  userPrivatePath,
} from "../paths";
import { AuthContext, requireAdmin } from "./accounts";
import { inTransaction } from "./challengeStore";
import { applyDecision, checkInOf, newRevision, retirePhotos } from "./checkInStore";
import { isRepeat, recordAction } from "./moderationLog";
import { loadPlayer } from "./standingStore";

/** Reports one decision closes; the rest waits for the next one (§11). */
export const MAX_REPORTS = 400;

/** Who wrote every review in which an admin removed a check-in: members read them (BR-10). */
export const ADMIN_REVIEWER = "admin";

const createdMs = (doc: DocumentSnapshot): number | null =>
  (doc.get("createdAt") as Timestamp | undefined)?.toMillis() ?? null;

/** Whoever reports writes the ID, so it may be anything; Firestore keeps `__x__` for itself. */
const canBeId = (id: string): boolean => isId(id) && !/^__.*__$/.test(id);

/** `null` if the ID cannot be one. */
const refOf = (db: Firestore, path: (id: string) => string, id: string): DocumentReference | null =>
  canBeId(id) ? db.doc(path(id)) : null;

const TARGET_PATH: Record<TargetType, (id: string) => string> = {
  user: userPath,
  checkin: checkInPath,
  comment: commentPath,
};

/** Whom it is about; a check-in that is gone still says so in its ID (BR-08). */
function subjectOf(type: TargetType, id: string, target: DocumentSnapshot | null): string | null {
  if (type === "user") return target?.exists ? id : null;
  if (target?.exists) return target.get(type === "comment" ? "authorId" : "userId") as string;
  const uid = type === "checkin" ? uidOfCheckIn(id) : null;
  return uid !== null && canBeId(uid) ? uid : null;
}

type Write = () => void;

async function removeCheckIn(
  tx: Transaction,
  db: Firestore,
  doc: DocumentSnapshot,
  seen: string | null,
  now: number,
): Promise<Write> {
  const checkIn = checkInOf(doc);
  const isEmpty = checkIn.mediaIds.length === 0 && checkIn.note === null;
  requireContentAction("remove", { type: "checkin", ...checkIn, seen, isEmpty });
  const challenge = await tx.get(db.doc(challengePath(checkIn.challengeId)));
  const appeals = await tx.get(
    db.collection("checkInReviews").where("checkInId", "==", doc.id).where("decision", "==", "appeal"),
  );
  // A finished challenge keeps its result (BR-13).
  const isRunning = ["active", "frozen"].includes(challenge.get("status") as string);
  const player = isRunning ? await loadPlayer(tx, db, checkIn.challengeId, checkIn.userId) : null;
  return () => {
    const at = Timestamp.fromMillis(now);
    tx.update(doc.ref, { note: null, appealReason: null, mediaIds: [], revision: newRevision(), updatedAt: at });
    // The files go after the commit, see onModerationActionCreate.
    retirePhotos(tx, db, checkIn.mediaIds, now);
    for (const appeal of appeals.docs) tx.update(appeal.ref, { reason: null, updatedAt: at });
    if (player) applyDecision(tx, db, player, doc.id, { decision: "remove", reviewerId: ADMIN_REVIEWER, reason: null }, now);
  };
}

async function changeComment(
  tx: Transaction,
  db: Firestore,
  doc: DocumentSnapshot,
  action: "remove" | "restore",
  adminId: string,
  now: number,
): Promise<Write> {
  const checkIn = action === "restore" ? await tx.get(db.doc(checkInPath(doc.get("checkInId") as string))) : null;
  requireContentAction(action, {
    type: "comment",
    status: doc.get("status"),
    createdMs: createdMs(doc) ?? 0,
    checkInCreatedMs: checkIn && createdMs(checkIn),
  });
  const [status, hiddenBy] = action === "remove" ? ["hidden", adminId] : ["visible", null];
  return () => {
    tx.update(doc.ref, { status, hiddenBy, updatedAt: Timestamp.fromMillis(now) });
  };
}

function cleanProfile(tx: Transaction, doc: DocumentSnapshot, now: number): Write {
  // Without a username the profile was never set up, and there is no other name to show.
  const clean = { photoUrl: null, bio: null, displayName: (doc.get("username") as string | null) ?? "" };
  const isClean = Object.entries(clean).every(([field, value]) => (doc.get(field) ?? null) === value);
  requireContentAction("remove", { type: "user", isClean });
  return () => {
    tx.update(doc.ref, { ...clean, updatedAt: Timestamp.fromMillis(now) });
  };
}

function changeAccount(
  tx: Transaction,
  db: Firestore,
  uid: string,
  action: AccountAction,
  { days, reason }: Moderation,
  now: number,
): void {
  // The warning itself is a notification, see onModerationActionCreate.
  if (action === "none" || action === "warn") return;
  const at = Timestamp.fromMillis(now);
  const until = action === "suspend" ? Timestamp.fromMillis(suspensionEnd(now, days as number)) : null;
  const status = action === "suspend" ? "suspended" : action === "ban" ? "banned" : "active";
  writeStatus(tx, db, uid, { status, until, reason }, at);
}

/** The state of an account, and for its owner alone why (BR-18). */
export function writeStatus(
  tx: Transaction,
  db: Firestore,
  uid: string,
  { status, until, reason }: { status: "active" | "suspended" | "banned"; until: Timestamp | null; reason: string | null },
  at: Timestamp,
): void {
  tx.update(db.doc(userPath(uid)), { status, suspendedUntil: until, updatedAt: at });
  const moderation = status === "active" ? FieldValue.delete() : { status, reason, until, at };
  tx.set(db.doc(userPrivatePath(uid)), { moderation, updatedAt: at }, { merge: true });
}

/** BR-07: what was on the screen, the oldest first. */
async function loadReports(
  tx: Transaction,
  db: Firestore,
  type: TargetType,
  id: string,
  until: number,
): Promise<DocumentReference[]> {
  const open = await tx.get(
    db
      .collection("reports")
      .where("targetType", "==", type)
      .where("targetId", "==", id)
      .where("status", "==", "open")
      .select("createdAt"),
  );
  return open.docs
    .map((doc) => ({ ref: doc.ref, ms: createdMs(doc) ?? 0 }))
    .filter(({ ms }) => ms <= until)
    .sort((a, b) => a.ms - b.ms)
    .slice(0, MAX_REPORTS)
    .map(({ ref }) => ref);
}

export async function carryOut(
  db: Firestore,
  auth: AuthContext | undefined,
  { actionId, targetId, ...m }: Moderation & { actionId: string; targetId: string },
  now: number,
): Promise<void> {
  const { targetType, content, account } = m;
  await inTransaction(db, async (tx) => {
    const adminId = await requireAdmin(tx, db, auth);
    if (isRepeat(await tx.get(db.doc(moderationActionPath(actionId))), adminId, { ...m, targetId })) return;

    const targetRef = refOf(db, TARGET_PATH[targetType], targetId);
    const target = targetRef && (await tx.get(targetRef));
    const subjectId = subjectOf(targetType, targetId, target);
    const subject = subjectId === null ? null : targetType === "user" ? target : await tx.get(db.doc(userPath(subjectId)));
    const doesNothing = content === "none" && account === "none";
    const reports = m.reportsUntil === null ? null : await loadReports(tx, db, targetType, targetId, m.reportsUntil);

    if (subject?.exists) requireAccountAction("none", accountOf(subject), adminId);
    if (reports?.length === 0) {
      // Another admin was faster. To close it as well is fine, to add something
      // to what they decided is not (§11).
      if (doesNothing) return;
      throw new ModerationError("state-changed");
    }
    if ((content !== "none" && !target?.exists) || (account !== "none" && !subject?.exists)) {
      throw new ModerationError("target-not-found");
    }
    if (subject?.exists) requireAccountAction(account, accountOf(subject), adminId);

    let changeContent: Write = () => {};
    if (content !== "none" && target) {
      if (targetType === "comment") changeContent = await changeComment(tx, db, target, content, adminId, now);
      else if (targetType === "checkin") changeContent = await removeCheckIn(tx, db, target, m.revision, now);
      else changeContent = cleanProfile(tx, target, now);
    }

    // Everything is read; from here on only writes.
    changeContent();
    if (subjectId !== null) changeAccount(tx, db, subjectId, account, m, now);
    const at = Timestamp.fromMillis(now);
    for (const report of reports ?? []) {
      const status = doesNothing ? "dismissed" : "resolved";
      tx.update(report, { status, resolvedBy: adminId, actionId, updatedAt: at });
    }
    const { days } = m;
    // Of an account that is being deleted it would be kept forever (BR-25).
    const reason = subjectId === null || subject?.exists ? m.reason : null;
    const reportCount = reports?.length ?? 0;
    recordAction(tx, db, actionId, { adminId, subjectId, targetType, targetId, content, account, days, reason, reportCount }, now);
  });
}

const accountOf = (user: DocumentSnapshot): AccountState => ({
  uid: user.id,
  status: user.get("status"),
  isAdmin: user.get("globalRole") === "admin",
});
