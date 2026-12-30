import { Firestore, Timestamp } from "firebase-admin/firestore";
import { inTransaction } from "../data/challengeStore";
import { writeStatus } from "../data/moderationStore";
import { forEachDocument, PAGE_SIZE } from "./pages";

/** modules/admin BR-17. The key is only there if a suspension ended. */
export async function endSuspensions(
  db: Firestore,
  now: number,
  pageSize = PAGE_SIZE,
): Promise<{ reinstated?: string[] }> {
  const reinstated: string[] = [];
  const at = Timestamp.fromMillis(now);
  const due = db
    .collection("users")
    .where("status", "==", "suspended")
    .where("suspendedUntil", "<=", at)
    .orderBy("suspendedUntil");
  await forEachDocument(due, pageSize, { name: "suspension", idField: "userId" }, async ({ id, ref }) => {
    const isOver = await inTransaction(db, async (tx) => {
      const user = await tx.get(ref);
      // An admin may have banned them, or started over, in the meantime.
      const until = user.get("suspendedUntil") as Timestamp | null | undefined;
      if (user.get("status") !== "suspended" || !until || until.toMillis() > now) return false;
      writeStatus(tx, db, id, { status: "active", until: null, reason: null }, at);
      return true;
    });
    if (isOver) reinstated.push(id);
  });
  return reinstated.length > 0 ? { reinstated } : {};
}
