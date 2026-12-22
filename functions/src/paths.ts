export const userPath = (uid: string) => `users/${uid}`;
export const userPrivatePath = (uid: string) => `users/${uid}/private/data`;
/** Trailing slash: must not match another uid that starts with this one. */
export const avatarPrefix = (uid: string) => `avatars/${uid}/`;
export const usernamePath = (username: string) => `usernames/${username}`;
