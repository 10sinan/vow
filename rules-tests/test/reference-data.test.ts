/** roles, challengeCategories, badges (docs/06 §3.3). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, doc, getDoc, getDocs, setDoc, updateDoc } from "firebase/firestore";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { as, category, Data, hoursFromNow, omit, seed as seedRaw, stamps, touch, useWorld } from "./helpers/world";

useWorld();

// Complete documents: without timestamps every update would be denied for the
// wrong reason.
const seed = (path: string, data: Data) =>
  seedRaw(path, { ...data, createdAt: hoursFromNow(-1), updatedAt: hoursFromNow(-1) });

const text = { tr: "Ad", en: "Name" };
const cases: [string, string, Data, [string, Data][]][] = [
  [
    "roles",
    "helper",
    { id: "helper", scope: "challenge", name: text, description: text, permissions: ["checkin.review"], isSystem: false },
    [
      ["id mismatch", { id: "other" }],
      ["unknown scope", { scope: "team" }],
      ["missing translation", { name: { tr: "Ad" } }],
      ["permissions not a list", { permissions: "all" }],
    ],
  ],
  [
    "challengeCategories",
    "reading",
    { ...category, slug: "reading" },
    [
      ["slug mismatch", { slug: "other" }],
      ["invalid color", { color: "red" }],
      ["non-integer order", { order: "1" }],
      ["non-boolean isActive", { isActive: "yes" }],
    ],
  ],
  [
    "badges",
    "streak-7",
    {
      slug: "streak-7",
      name: text,
      description: text,
      icon: "local_fire_department",
      criteria: { type: "streak", threshold: 7 },
      tier: "bronze",
      isActive: true,
    },
    [
      ["slug mismatch", { slug: "other" }],
      ["unknown criteria type", { criteria: { type: "luck", threshold: 7 } }],
      ["zero threshold", { criteria: { type: "streak", threshold: 0 } }],
      ["unknown tier", { tier: "platinum" }],
      ["an icon that is no name", { icon: "x".repeat(65) }],
      ["D14: the field from before", { iconUrl: "badges/streak-7.png" }],
    ],
  ],
];

describe.each(cases)("%s", (name, id, data, invalid) => {
  const path = `${name}/${id}`;

  it("active users read one and list all", async () => {
    await seed(path, data);
    await assertSucceeds(getDoc(doc(as("zed"), path)));
    await assertSucceeds(getDocs(collection(as("zed"), name)));
  });

  it("guests and banned users cannot read (K2)", async () => {
    await seed(path, data);
    await assertFails(getDoc(doc(as(null), path)));
    await assertFails(getDoc(doc(as("bora"), path)));
    await assertFails(getDocs(collection(as("bora"), name)));
  });

  it("admins update a seeded document (control for the denials below)", async () => {
    await seed(path, data);
    await assertSucceeds(updateDoc(doc(as("root"), path), { name: { tr: "Yeni", en: "New" }, ...touch() }));
  });

  it("admins create, update and delete", async () => {
    await assertSucceeds(setDoc(doc(as("root"), path), { ...data, ...stamps() }));
    await assertSucceeds(updateDoc(doc(as("root"), path), { name: { tr: "Yeni", en: "New" }, ...touch() }));
    await assertSucceeds(deleteDoc(doc(as("root"), path)));
  });

  it.each([[null], ["zed"], ["mert"], ["bannedroot"]])("%s cannot write", async (uid) => {
    await assertFails(setDoc(doc(as(uid), path), { ...data, ...stamps() }));
    await seed(path, data);
    await assertFails(updateDoc(doc(as(uid), path), { name: { tr: "Yeni", en: "New" }, ...touch() }));
    await assertFails(deleteDoc(doc(as(uid), path)));
  });

  it.each([...invalid, ["unknown field", { extra: 1 }]] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(setDoc(doc(as("root"), path), { ...data, ...change, ...stamps() }));
    await seed(path, data);
    await assertFails(updateDoc(doc(as("root"), path), { ...change, ...touch() }));
  });

  it("requires server timestamps (K15)", async () => {
    await assertFails(setDoc(doc(as("root"), path), { ...data, ...omit(stamps(), "updatedAt") }));
    await assertFails(setDoc(doc(as("root"), path), { ...data, ...stamps(), createdAt: new Date(0) }));
    await seed(path, data);
    await assertFails(updateDoc(doc(as("root"), path), { name: { tr: "Yeni", en: "New" } }));
    await assertFails(updateDoc(doc(as("root"), path), { createdAt: new Date(0), ...touch() }));
  });
});

describe("system roles", () => {
  const role = { ...cases[0][2], id: "admin", isSystem: true };

  it("cannot be deleted, nor made deletable", async () => {
    await seed("roles/admin", role);
    await assertFails(deleteDoc(doc(as("root"), "roles/admin")));
    await assertFails(updateDoc(doc(as("root"), "roles/admin"), { isSystem: false, ...touch() }));
  });
});

it("the starter categories (functions/scripts/categories.json) are valid documents", async () => {
  const file = resolve(__dirname, "../../functions/scripts/categories.json");
  const categories = JSON.parse(readFileSync(file, "utf8")) as Data[];
  expect(categories).toHaveLength(9);
  for (const [order, starter] of categories.entries()) {
    const data = { ...starter, suggestedRules: [], order: order + 1, isActive: true, ...stamps() };
    const ref = doc(as("root"), `challengeCategories/${starter.slug as string}`);
    // The test world already has one of them, which would make this an update.
    await deleteDoc(ref);
    await assertSucceeds(setDoc(ref, data));
  }
});
