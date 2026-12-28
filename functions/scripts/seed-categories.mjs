// Adds the starter categories (prompt 05 D12), see seed.mjs.
//
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories
//   npm run seed:categories -- --project vow-dev      # a real project
import { seed } from "./seed.mjs";

await seed("challengeCategories", "./categories.json", (index) => ({
  suggestedRules: [],
  order: index + 1,
  isActive: true,
}));
