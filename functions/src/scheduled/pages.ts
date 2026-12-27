import { Query, QueryDocumentSnapshot } from "firebase-admin/firestore";
import { logger } from "firebase-functions/v2";
import { codeOf } from "../data/proofFiles";

export const PAGE_SIZE = 100;

/**
 * Visits every document of an ordered query, page by page. One that fails is
 * tried again next time; the others go on, and the errors are reported at the
 * end. Continues after the last one seen: those that stay in the result would
 * come back forever.
 */
export async function forEachDocument(
  query: Query,
  pageSize: number,
  what: { name: string; idField: string },
  visit: (doc: QueryDocumentSnapshot) => Promise<void>,
): Promise<void> {
  const errors: unknown[] = [];
  const paged = query.limit(pageSize);
  let last: QueryDocumentSnapshot | undefined;
  for (;;) {
    const page = await (last ? paged.startAfter(last) : paged).get();
    for (const doc of page.docs) {
      try {
        await visit(doc);
      } catch (error) {
        logger.error(`${what.name} failed`, { [what.idField]: doc.id, code: codeOf(error) });
        errors.push(error);
      }
    }
    if (page.size < pageSize) break;
    last = page.docs[page.size - 1];
  }
  if (errors.length > 0) {
    throw new AggregateError(errors, `${errors.length} ${what.name}(s) failed: ${errors.map(String).join("; ")}`);
  }
}
