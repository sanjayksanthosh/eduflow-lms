import { rm } from 'node:fs/promises';

// Vercel's @vercel/express/@vercel/node builder runs a bare `tsc` over every
// TypeScript file in the workspace, using default options (no JSX, no path
// aliases). Our own workspace builds already type-check with the right
// tsconfig files, so on Vercel we remove the TS sources after the build to
// stop that second, misconfigured pass. This only runs inside Vercel's build
// container (cwd starts with /vercel), never locally.
const isVercelBuild = process.cwd().startsWith('/vercel/');

if (!isVercelBuild) {
  console.log('[clean-vercel-sources] not a Vercel build container, skipping');
  process.exit(0);
}

const targets = [
  'frontend/src',
  'backend/src',
  'backend/prisma',
  'src',
];

for (const target of targets) {
  await rm(target, { recursive: true, force: true });
  console.log(`[clean-vercel-sources] removed ${target}`);
}
