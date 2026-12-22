# Setup on a new PC (clone → run everything)

This repo is a monorepo (backend + frontend + Flutter mobile) with optional Vercel deployment.

## Prereqs

- **Node.js**: use the version in `.nvmrc` (recommended via `nvm use`).
- **npm**: comes with Node.
- **MongoDB**: use the same `DATABASE_URL` you have, or run Mongo locally and update `backend/.env`.
- **Flutter** (only for mobile): stable Flutter SDK installed (`flutter doctor` clean enough to run web/apk).
- **Git**

## One-time setup (after `git clone`)

```bash
git clone <your-repo-url>
cd "asquare-campus"

# Install JS dependencies (root + workspaces)
npm install
```

### Backend env

- Copy/ensure `backend/.env` exists. A committed example is `backend/.env.example` and `vercel.env.example` at repo root.
- Minimum required for local dev: `DATABASE_URL`, `JWT_SECRET`, `JWT_REFRESH_SECRET`, `PORT` (optional; defaults in code).
- Local API default port is commonly **5001** in this project’s scripts; see `package.json` / VS Code tasks.

### Frontend (React)

- `frontend/.env.local` or Vite env can override `VITE_API_URL_PROXY_TARGET` (see `frontend/vite.config.ts`). For local backend on port 5001:
  - `VITE_API_URL_PROXY_TARGET=http://localhost:5001`

## Run locally (recommended)

From repo root:

```bash
# Terminal 1: backend
cd backend
PORT=5001 npm run dev

# Terminal 2: React frontend (Vite)
cd frontend
VITE_API_URL_PROXY_TARGET=http://localhost:5001 npm run dev
```

Or use VS Code **Tasks**: “Backend: dev (port 5001)”, “Frontend (React): dev (port 5173)”.

- React app: http://localhost:5173  
- API: http://localhost:5001/api (or the port you set)

## Flutter (mobile)

```bash
cd mobile
flutter pub get
# Web (talks to local API)
flutter run -d chrome --web-port=8081 --dart-define=ASQUARE_CAMPUS_API_URL=http://localhost:5001/api
# Android APK (talks to hosted API by default in release unless overridden)
flutter build apk --release
```

For release builds that should hit your **hosted** API, the default in `mobile/lib/core/api_client.dart` is production; override with `--dart-define=ASQUARE_CAMPUS_API_URL=...` when needed.

## Vercel (deploy)

- Project is configured via `vercel.json`.
- Env vars must be set in Vercel dashboard (see `VERCEL_DEPLOYMENT.md` and `vercel.env.example`).
- After clone, link if needed:
  ```bash
  npx vercel link
  npx vercel env pull .env.local   # optional, be careful not to commit secrets
  ```

## Common commands

| Area | Command |
|------|---------|
| Root dev (if configured) | `npm run dev` |
| Backend typecheck | `npm run typecheck -w backend` |
| Frontend build | `npm run build -w frontend` |
| Prisma generate | `npm run db:generate -w backend` |

## Notes

- Do **not** commit real secrets. Use `.env*` locally and Vercel env for production.
- If ports differ, align backend `PORT` and `VITE_API_URL_PROXY_TARGET` / Flutter `ASQUARE_CAMPUS_API_URL`.
