/** Region every function is deployed to (docs/03). Keep in sync with the app. */
export const REGION = "europe-west1";

/** True when running inside the Firebase emulator suite. */
export const isEmulator = process.env.FUNCTIONS_EMULATOR === "true";
