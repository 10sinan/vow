import { FieldValue, Firestore, getFirestore } from "firebase-admin/firestore";
import * as functionsV1 from "firebase-functions/v1";
import { REGION } from "../config";
import { buildNewUserDocuments } from "../domain/profile";
import { userPath, userPrivatePath } from "../paths";

interface NewAuthUser {
  uid: string;
  email?: string | null;
  displayName?: string | null;
}

/**
 * Creates `users/{uid}` and `users/{uid}/private/data` (BR-05). Idempotent: a
 * retried event never overwrites an existing profile.
 */
export async function createUserDocuments(db: Firestore, user: NewAuthUser): Promise<boolean> {
  const userRef = db.doc(userPath(user.uid));
  const privateRef = db.doc(userPrivatePath(user.uid));
  return db.runTransaction(async (tx) => {
    const existing = await tx.get(userRef);
    if (existing.exists) return false;
    const docs = buildNewUserDocuments(
      user.uid,
      user.email,
      user.displayName,
      FieldValue.serverTimestamp(),
    );
    tx.create(userRef, docs.user);
    tx.set(privateRef, docs.privateData, { merge: true });
    return true;
  });
}

// Auth triggers only exist in the v1 API without Identity Platform.
export const onUserCreate = functionsV1
  .region(REGION)
  .auth.user()
  .onCreate(async (user) => {
    await createUserDocuments(getFirestore(), user);
  });
