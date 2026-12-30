import { Firestore, getFirestore } from "firebase-admin/firestore";
import { onCall } from "firebase-functions/v2/https";
import { isEmulator, REGION } from "../config";
import { carryOut } from "../data/moderationStore";
import { moderationOf } from "../domain/moderation";
import { ModerationError } from "../domain/moderationError";
import { adminHandler, idIn } from "./adminCallable";
import { inputOf } from "./challengeCallable";

/** Same limit as in firestore.rules, where anything may be reported. */
const MAX_TARGET_ID = 200;

function targetIdFrom(data: unknown): string {
  const value = inputOf(data).targetId;
  if (typeof value !== "string" || value === "" || value.length > MAX_TARGET_ID) {
    throw new ModerationError("invalid-content", { field: "targetId" });
  }
  return value;
}

/** Decides about a report, an account or its content (modules/admin BR-06–BR-18). */
export const moderateHandler = adminHandler(async ({ db }: { db: Firestore }, auth, data, now) => {
  const moderation = { ...moderationOf(data), actionId: idIn(data, "actionId"), targetId: targetIdFrom(data) };
  await carryOut(db, auth, moderation, now);
  return {};
});

export const moderate = onCall({ region: REGION, enforceAppCheck: !isEmulator }, (request) =>
  moderateHandler({ db: getFirestore() }, request.auth, request.data, Date.now()),
);
