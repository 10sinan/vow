// Adds the starter categories (prompt 05 D12). Existing ones are left alone,
// so changes made by an admin survive.
//
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed:categories
//   npm run seed:categories -- --project vow-dev      # a real project
import { readFileSync } from "node:fs";
import { parseArgs } from "node:util";
import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";

const ALREADY_EXISTS = 6;
const { values } = parseArgs({ options: { project: { type: "string" } } });
const emulator = process.env.FIRESTORE_EMULATOR_HOST;
if (!emulator && !values.project) {
  console.error("Set FIRESTORE_EMULATOR_HOST, or name a real project with --project <id>.");
  process.exit(1);
}
const projectId = values.project ?? "demo-vow";
console.log(`Target: ${projectId} (${emulator ? `emulator at ${emulator}` : "REAL PROJECT"})`);

initializeApp({ projectId });
const db = getFirestore();
const categories = JSON.parse(readFileSync(new URL("./categories.json", import.meta.url), "utf8"));
for (const [order, category] of categories.entries()) {
  const now = FieldValue.serverTimestamp();
  try {
    await db.doc(`challengeCategories/${category.slug}`).create({
      ...category,
      suggestedRules: [],
      order: order + 1,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    });
    console.log(`+ ${category.slug}`);
  } catch (error) {
    if (error.code !== ALREADY_EXISTS) throw error;
    console.log(`= ${category.slug} (already there)`);
  }
}
