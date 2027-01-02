// Opens this computer's backend to the internet through ngrok (prompt 12):
//
//   npm run online
//
// Starts the emulators with the saved data, adds the starter categories and
// badges, runs the scheduler every 15 minutes. Ctrl+C saves the data and stops
// everything. Needs Java 25+ and `ngrok config add-authtoken <token>` once.
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { homedir, tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { startGateway } from "./gateway.mjs";

const GATEWAY_PORT = 8787;
const TICK_MS = 15 * 60 * 1000;
const root = fileURLToPath(new URL("../..", import.meta.url));
const functionsDir = join(root, "functions");
const data = join(root, "vow.firebase-emulator-data");
const env = { ...process.env, FIRESTORE_EMULATOR_HOST: "127.0.0.1:8080" };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const run = (script, ...args) =>
  new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [join("scripts", script), ...args], { cwd: functionsDir, env, stdio: "inherit" });
    child.on("error", reject);
    child.on("exit", (code) => (code === 0 ? resolve() : reject(new Error(`${script}: exit ${code}`))));
  });

let stopping = false;
let ngrok;
let ticker;
const configDir = mkdtempSync(join(tmpdir(), "vow-ngrok-"));

// Own process group: Ctrl+C reaches only this script, which then stops the
// tunnel first and gives the emulators time to save.
const emulators = spawn(
  "npx",
  ["--yes", "firebase-tools@16", "emulators:start", "--project", "demo-vow",
    ...(existsSync(data) ? ["--import", data] : []), "--export-on-exit", data],
  { cwd: root, stdio: ["ignore", "inherit", "inherit"], detached: true },
);

async function stop(code) {
  if (stopping) return;
  stopping = true;
  clearInterval(ticker);
  ngrok?.kill();
  rmSync(configDir, { recursive: true, force: true });
  if (emulators.exitCode === null && emulators.pid) {
    console.log("Veriler kaydediliyor, bekle...");
    const ended = new Promise((r) => emulators.once("exit", r));
    process.kill(-emulators.pid, "SIGINT");
    await ended;
  }
  process.exit(code);
}
process.on("SIGINT", () => void stop(0));
process.on("SIGTERM", () => void stop(0));
emulators.on("error", () => void stop(1));
emulators.on("exit", () => void stop(1));

async function ready(url) {
  for (let i = 0; i < 120; i++) {
    try { await fetch(url); return; } catch { /* not up yet */ }
    await sleep(1000);
  }
  throw new Error("Emulator'lar 2 dakikada açılmadı.");
}

async function publicUrl() {
  for (let i = 0; i < 30; i++) {
    try {
      const { tunnels } = await (await fetch("http://127.0.0.1:4040/api/tunnels")).json();
      if (tunnels[0]) return tunnels[0].public_url;
    } catch { /* not up yet */ }
    await sleep(1000);
  }
  throw new Error("ngrok bağlanamadı. `ngrok config add-authtoken <anahtar>` yapıldı mı?");
}

try {
  // Any answer means it listens; these two have no page of their own at /.
  await ready("http://127.0.0.1:8080/");
  await ready("http://127.0.0.1:5001/");
  await run("seed-categories.mjs");
  await run("seed-badges.mjs");
  await startGateway(GATEWAY_PORT);

  const config = join(configDir, "tunnel.yml");
  writeFileSync(config, `version: "3"\nendpoints:\n  - name: vow\n    upstream:\n      url: http://127.0.0.1:${GATEWAY_PORT}\n      protocol: http2\n`);
  const own = process.env.NGROK_CONFIG ?? join(homedir(), ".config", "ngrok", "ngrok.yml");
  ngrok = spawn("ngrok", ["start", "--all", "--config", own, "--config", config, "--log", "stderr", "--log-level", "error"], { stdio: ["ignore", "ignore", "inherit"], detached: true });
  ngrok.on("error", (e) => { console.error("ngrok çalıştırılamadı:", e.message); void stop(1); });
  ngrok.on("exit", () => void stop(1));
  const host = new URL(await publicUrl()).host;

  const tick = () => run("run-tick.mjs", "--at", new Date().toISOString()).catch((e) => console.error(e.message));
  ticker = setInterval(tick, TICK_MS);
  await tick();
  console.log(`\nBackend internette: ${host}\nUygulama: flutter run --flavor dev -t lib/main_dev.dart --dart-define=ONLINE_HOST=${host}\nKapatmak için Ctrl+C (veriler kaydedilir).\n`);
} catch (e) {
  console.error(e.message);
  await stop(1);
}
