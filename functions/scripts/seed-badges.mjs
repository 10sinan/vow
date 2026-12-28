// Adds the starter badges (modules/badges-comments BR-13), see seed.mjs.
//
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:badges
//   npm run seed:badges -- --project vow-dev      # a real project
import { seed } from "./seed.mjs";

await seed("badges", "./badges.json", () => ({ isActive: true }));
