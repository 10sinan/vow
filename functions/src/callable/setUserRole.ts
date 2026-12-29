import { Firestore, getFirestore } from "firebase-admin/firestore";
import { onCall } from "firebase-functions/v2/https";
import { isEmulator, REGION } from "../config";
import { AdminClaims, authClaims, changeAdminRole } from "../data/adminRole";
import { adminHandler, idIn, oneOf } from "./adminCallable";

/** Gives somebody the admin role or takes it away (modules/admin BR-01–BR-03). */
export const setUserRoleHandler = adminHandler(
  async ({ db, claims }: { db: Firestore; claims: AdminClaims }, auth, data, now) => {
    const change = {
      userId: idIn(data, "userId"),
      isAdmin: oneOf(data, "role", ["admin", "user"]) === "admin",
      actionId: idIn(data, "actionId"),
    };
    await changeAdminRole(db, claims, auth, change, now);
    return {};
  },
);

export const setUserRole = onCall({ region: REGION, enforceAppCheck: !isEmulator }, (request) =>
  setUserRoleHandler({ db: getFirestore(), claims: authClaims }, request.auth, request.data, Date.now()),
);
