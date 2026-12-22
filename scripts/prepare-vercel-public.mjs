import { access, cp, mkdir, rm } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const publicDir = path.join(root, "public");
const reactDist = path.join(root, "frontend", "dist");
const flutterDist = path.join(root, "mobile", "build", "web-prod");

async function assertExists(dir, label) {
  try {
    await access(dir);
  } catch {
    throw new Error(`${label} not found at ${dir}. Build the React app first.`);
  }
}

async function exists(dir) {
  try { await access(dir); return true; } catch { return false; }
}

await assertExists(reactDist, "React build output");

await rm(publicDir, { recursive: true, force: true });
await mkdir(publicDir, { recursive: true });
await cp(reactDist, publicDir, { recursive: true });

// Mobile is hosted separately now; include only if a built bundle is present.
if (await exists(flutterDist)) {
  await mkdir(path.join(publicDir, "mobile"), { recursive: true });
  await cp(flutterDist, path.join(publicDir, "mobile"), { recursive: true });
  console.log("Prepared Vercel public directory: React at /, Flutter web at /mobile/");
} else {
  console.log("Prepared Vercel public directory: React at / (mobile bundle not present, skipped)");
}
