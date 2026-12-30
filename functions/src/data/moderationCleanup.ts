/** What is left of a deleted account in reports and the log (modules/admin BR-25). */
import { FieldValue, Firestore, Query } from "firebase-admin/firestore";
import { inTransaction } from "./challengeStore";
import { runAll } from "./runAll";

const BATCH_SIZE = 400;

/**
 * Writes `change` to everything `query` finds. The change takes a document out
 * of the result, so this ends. In transactions: an admin may be deciding about
 * the same report.
 */
async function updateAll(db: Firestore, query: Query, change: object): Promise<void> {
  for (let isDone = false; !isDone; ) {
    isDone = await inTransaction(db, async (tx) => {
      const page = await tx.get(query.limit(BATCH_SIZE));
      const updatedAt = FieldValue.serverTimestamp();
      page.docs.forEach((doc) => tx.update(doc.ref, { ...change, updatedAt }));
      return page.size < BATCH_SIZE;
    });
  }
}

export async function forgetInReports(db: Firestore, uid: string): Promise<void> {
  const reports = db.collection("reports");
  const about = reports.where("targetType", "==", "user").where("targetId", "==", uid).where("status", "==", "open");
  const actions = await db.collection("moderationActions").where("subjectId", "==", uid).select("reason").get();
  const withReason = actions.docs.filter((doc) => doc.get("reason") !== null);
  await runAll("reports", [
    // The text stays: it is about somebody else.
    () => updateAll(db, reports.where("reporterId", "==", uid), { reporterId: null }),
    // Without `resolvedBy`: nobody looked at them, so nobody is told so (BR-11).
    () => updateAll(db, about, { status: "dismissed" }),
    async () => {
      const writer = db.bulkWriter();
      const updates = withReason.map((doc) => writer.update(doc.ref, { reason: null, updatedAt: FieldValue.serverTimestamp() }));
      await Promise.all([writer.close(), ...updates]);
    },
  ]);
}
