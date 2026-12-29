import { DocumentData, Timestamp } from "firebase-admin/firestore";

/** Timestamps are objects and never equal; a missing field is the same as `null`. */
const comparable = (value: unknown): unknown => (value instanceof Timestamp ? value.toMillis() : (value ?? null));

/** Whether a write changed one of `fields`. Creating or deleting counts if there was something in them. */
export const differs = (before: DocumentData | undefined, after: DocumentData | undefined, ...fields: string[]): boolean =>
  fields.some((field) => comparable(before?.[field]) !== comparable(after?.[field]));
