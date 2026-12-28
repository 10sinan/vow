// What seed-categories.mjs and seed-badges.mjs have in common: adds documents
// by slug and leaves existing ones alone, so changes made by an admin survive.
import { readFileSync } from "node:fs";
import { parseArgs } from "node:util";
import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";

const ALREADY_EXISTS = 6;

/** `extra(index)` gives the fields that are not in the file. */
export async function seed(collection, file, extra) {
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
  const items = JSON.parse(readFileSync(new URL(file, import.meta.url), "utf8"));
  for (const [index, item] of items.entries()) {
    const now = FieldValue.serverTimestamp();
    try {
      await db.doc(`${collection}/${item.slug}`).create({ ...item, ...extra(index), createdAt: now, updatedAt: now });
      console.log(`+ ${item.slug}`);
    } catch (error) {
      if (error.code !== ALREADY_EXISTS) throw error;
      console.log(`= ${item.slug} (already there)`);
    }
  }
}
