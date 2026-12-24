import { FieldValue, Firestore, Transaction } from "firebase-admin/firestore";
import { requireAuth, requireCaller, usableFriends } from "../data/accounts";
import {
  CategorySnapshot,
  inTransaction,
  loadOwned,
  rawSettingsOf,
  requireOpen,
  saveMembership,
  settingsFields,
} from "../data/challengeStore";
import { ChallengeError } from "../domain/challengeError";
import { changedFields, changesTerms, parseSettings } from "../domain/challengeSettings";
import { generateInviteCode } from "../domain/inviteCode";
import { changeModerator, playersOf, publish } from "../domain/membership";
import { categoryPath, inviteCodePath } from "../paths";
import { challengeCallable, challengeHandler, idFrom, inputOf, inviteeIdsFrom } from "./challengeCallable";

const CODE_ATTEMPTS = 5;

/** `null`: the code is taken, try another one. */
type Published = { inviteCode: string } | null;

async function activeCategory(tx: Transaction, db: Firestore, slug: string): Promise<CategorySnapshot> {
  const category = await tx.get(db.doc(categoryPath(slug)));
  if (category.get("isActive") !== true) throw new ChallengeError("category-inactive");
  return { name: category.get("name"), icon: category.get("icon") };
}

/** BR-07: draft → pending, all at once. Takes the code source for tests. */
export const publishHandler = (newCode: () => string = generateInviteCode) =>
  challengeHandler(async (db, auth, data, now) => {
    const uid = requireAuth(auth);
    const challengeId = idFrom(data, "challengeId");
    const inviteeIds = inviteeIdsFrom(data);

    const attempt = (inviteCode: string) =>
      inTransaction(db, async (tx): Promise<Published> => {
        await requireCaller(tx, db, uid);
        const challenge = await loadOwned(tx, db, challengeId, uid);
        // The first answer was lost: same result, nothing written.
        if (challenge.status === "pending" && challenge.inviteCode) return { inviteCode: challenge.inviteCode };
        if (challenge.status !== "draft") throw new ChallengeError("challenge-not-open");

        const settings = parseSettings(rawSettingsOf(challenge), now);
        const category = await activeCategory(tx, db, settings.categoryId);
        const friends = await usableFriends(tx, db, uid, [...new Set([settings.moderatorId, ...inviteeIds])]);
        if (settings.moderatorId !== uid && !friends.has(settings.moderatorId)) {
          throw new ChallengeError("moderator-unavailable", { userId: settings.moderatorId });
        }
        const membership = publish({ ownerId: uid, ...settings }, inviteeIds);
        const stranger = inviteeIds.find((id) => !friends.has(id));
        if (stranger) throw new ChallengeError("not-friends", { userId: stranger });

        const codeRef = db.doc(inviteCodePath(inviteCode));
        if ((await tx.get(codeRef)).exists) return null;
        await saveMembership(tx, db, challenge, membership, {
          ...settingsFields(settings, category),
          status: "pending",
          inviteCode,
        });
        tx.create(codeRef, { challengeId, createdAt: FieldValue.serverTimestamp() });
        return { inviteCode };
      });

    for (let i = 0; i < CODE_ATTEMPTS; i++) {
      const published = await attempt(newCode());
      if (published) return published;
    }
    throw new Error(`no free invite code after ${CODE_ATTEMPTS} attempts`);
  });

/** BR-15, §6.3: edits a published challenge until it starts. */
export const updateChallengeHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadOwned(tx, db, challengeId, uid);
    // First: once the challenge has started its own dates are invalid too.
    requireOpen(challenge, now);
    const settings = parseSettings(inputOf(data).settings, now);
    const before = challenge.membership;
    const fields = changedFields(parseSettings(rawSettingsOf(challenge), now), settings);
    if (fields.length === 0) return { termsVersion: before.termsVersion };

    // A category that was retired later may stay, but cannot be picked.
    const category: CategorySnapshot = fields.includes("categoryId")
      ? await activeCategory(tx, db, settings.categoryId)
      : challenge.data.get("categorySnapshot");
    if (fields.includes("moderatorId") && settings.moderatorId !== uid) {
      const friends = await usableFriends(tx, db, uid, [settings.moderatorId]);
      if (!friends.has(settings.moderatorId)) {
        throw new ChallengeError("moderator-unavailable", { userId: settings.moderatorId });
      }
    }
    if (settings.maxParticipants < playersOf(before).length) {
      throw new ChallengeError("invalid-settings", { field: "maxParticipants" });
    }

    const termsVersion = before.termsVersion + (changesTerms(fields) ? 1 : 0);
    let after = changeModerator({ ...before, maxParticipants: settings.maxParticipants }, settings);
    const owner = after.participants.get(uid);
    after = {
      ...after,
      termsVersion,
      participants: owner
        ? new Map(after.participants).set(uid, { ...owner, acceptedTermsVersion: termsVersion })
        : after.participants,
    };
    await saveMembership(tx, db, challenge, after, settingsFields(settings, category));
    return { termsVersion };
  });
});

export const publishChallenge = challengeCallable(publishHandler());
export const updateChallenge = challengeCallable(updateChallengeHandler);
