# Rapid MVP Framework

**Version:** 3.0 | **Stack:** Meteor 3.x + React 18 + MongoDB + Docker + GCP Cloud Run  
**Principle:** Architecture-first, AI-assisted. You design the system. AI implements under your guidance. Swap adapters, ship. Every project inherits this framework. Nothing changes in the core.

---

## Table of Contents

1. [How to Start Any New Project](#1-how-to-start-any-new-project)
2. [Architecture Principles](#2-architecture-principles)
3. [Directory Structure](#3-directory-structure)
4. [Docker Setup](#4-docker-setup)
5. [UI System](#5-ui-system)
6. [PWA (Default On)](#6-pwa-default-on)
7. [AI-Assisted Build Process](#7-ai-assisted-build-process)
8. [Environment & Secrets](#8-environment-and-secrets)

---

## 1. How to Start Any New Project

### The 4-Step Flow (everything else is automated)

```bash
# 1. Bootstrap — checks prerequisites, scaffolds repo, wires Docker
./scripts/bootstrap.sh my-project-name

# 2. Edit the project SAD/TRD (this is the AI's contract)
#    docs/PROJECT_SAD_TRD.md  ← copy from /framework/templates/PROJECT_SAD_TRD_TEMPLATE.md
#    .env                     ← already created by bootstrap, fill in your API keys

# 3. Develop (phases 0–7 in §7 below, AI-assisted)
cd my-project-name/app && meteor run

# 4. Deploy
./scripts/deploy.sh
```

> **Without the bootstrap script (manual):** the config files are listed in §4 and §5 — copy them verbatim. Follow §3 directory structure, §4 Docker setup, copy `tailwind.config.cjs` and `postcss.config.cjs` from a previous project, run `meteor npm install`.

### Checklist: New Project Bootstrapping

- [ ] `bootstrap.sh` ran successfully — repo created, skeleton in place
- [ ] `docs/PROJECT_SAD_TRD.md` completed with domain model, use cases, and requirements
- [ ] `.env` filled in (`MONGO_URL`, `ROOT_URL`, any external API keys)
- [ ] `meteor run` works (embedded Mongo, `unset MONGO_URL` first)
- [ ] `docker compose up --build` works, app at `http://localhost:3000`
- [ ] `/api/health` returns `200 {"status":"ok"}`
- [ ] GCP project, secrets, Artifact Registry configured (`./scripts/gcp-setup.sh`)
- [ ] First deploy succeeds, smoke test passes

---

## 2. Architecture Principles

### 2.1 Clean Architecture (non-negotiable)

```
Presentation  →  Application  →  Domain  ←  Infrastructure
(React UI)       (Use Cases)     (Entities)  (DB, APIs, LLMs)
```

**Rules enforced forever:**

- Domain layer has **zero** infrastructure imports — ever.
- Use cases only call injected repository interfaces, never MongoDB directly.
- Infrastructure adapters implement domain interfaces — swap without touching domain.
- One vertical slice built end-to-end before moving to the next feature.

### 2.2 Import Conventions (Meteor + Node compatible)

```javascript
// ✅ Always: relative path + explicit .js extension
import { Item } from "../entities/Item.js";
import { IItemRepository } from "../repositories/IItemRepository.js";

// ✅ Barrel files for clean imports
import { Item, ExpiryDate } from "../entities/index.js";

// ❌ Never: bare module names for internal code, no .jsx for logic files
```

### 2.3 Domain-First Build Order

| Phase | What you build                         | Gate before moving on                    |
| ----- | -------------------------------------- | ---------------------------------------- |
| 0     | Shell, Docker, health check            | Container starts, `/api/health` 200      |
| 1     | Domain entities, VOs, interfaces       | All unit tests green, zero infra imports |
| 2     | Infrastructure (repos, adapter stubs)  | Mapper round-trips pass                  |
| 3     | Application (use cases, DTOs)          | Use-case tests pass with mock repos      |
| 4     | API wiring (Methods, Publications)     | Smoke-test via browser console           |
| 5     | UI (pages, layouts, PWA)               | Renders on mobile, installable           |
| 6     | Real external services (replace stubs) | Integration tests with sandbox keys      |
| 7     | QA, deploy, launch                     | Smoke test on Cloud Run URL              |

### 2.4 Adapter Pattern (swap in 30 minutes)

Every external service lives behind a domain interface. MVP ships with stubs. Real implementations drop in without touching domain or application layers.

```
domain/interfaces/IExternalDataSource.js       ← contract
infrastructure/adapters/RealApiAdapter.js      ← real (external API)
infrastructure/adapters/MockApiAdapter.js      ← stub for dev/test
```

DI wired in `ApplicationContext`:

```javascript
// imports/application/context/ApplicationContext.js
const dataSource =
  process.env.USE_MOCK_DATA === "true"
    ? new MockApiAdapter()
    : new RealApiAdapter(process.env.EXTERNAL_API_KEY);
```

---

## 3. Directory Structure

### 3.1 Project Root

```
my-project/
├── app/                      # Meteor app root (created by meteor create --bare)
├── docs/
│   └── PROJECT_SAD_TRD.md    # Single combined SAD+TRD for this project
├── scripts/
│   ├── gcp-setup.sh          # One-time GCP project setup
│   ├── deploy.sh             # Full build → push → deploy
│   └── rollback.sh           # Traffic switch to previous revision
├── docker-compose.yml        # Base (app + mongo)
├── docker-compose.override.yml # Dev overrides (ports, env)
├── docker-compose.prod.yml   # Prod overrides
├── Dockerfile                # Multi-stage Meteor build
├── .env                      # Local secrets (git-ignored)
├── .env.example              # Template (committed)
└── .gitignore
```

### 3.2 App Source (`app/imports/`)

```
app/imports/
├── domain/
│   ├── entities/             # Aggregate roots, entities
│   ├── value-objects/        # Immutable VOs (Money, Location, etc.)
│   ├── interfaces/           # Abstract base classes / contracts
│   ├── repositories/         # Repository interfaces (no DB code)
│   ├── services/             # Domain services (multi-entity logic)
│   ├── events/               # Domain events
│   └── shared/               # Guard, Entity base, DomainError
│
├── application/
│   ├── use-cases/            # One file per use case
│   ├── services/             # Application façades
│   ├── context/              # ApplicationContext (DI wiring)
│   └── dtos/                 # Request/response contracts + validation
│
├── infrastructure/
│   ├── persistence/          # Mongo*Repository implementations
│   ├── adapters/             # External service adapters (API, LLM, etc.)
│   └── services/             # Infrastructure-level services
│
└── ui/
    ├── App.jsx               # Root component + route tree
    ├── layouts/              # AppLayout, AuthLayout, PublicLayout
    ├── pages/                # Route-level components
    ├── components/           # Reusable UI widgets
    ├── hooks/                # Custom React hooks
    ├── services/             # Client-side API call wrappers
    └── utils/                # Formatters, constants, helpers
```

### 3.3 Server (`app/server/`)

```
app/server/
├── main.js                   # Startup, imports ApplicationContext
├── methods/                  # Meteor.methods grouped by domain
└── publications/             # Meteor.publish grouped by domain
```

---

## 4. Docker Setup

### 4.1 Base `docker-compose.yml`

```yaml
version: "3.9"
services:
  app:
    build:
      context: ./app
      dockerfile: ../Dockerfile
    image: ${PROJECT_NAME:-my-app}:dev
    environment:
      - MONGO_URL=mongodb://mongo:27017/${DB_NAME:-myapp}
      - ROOT_URL=${ROOT_URL:-http://localhost:3000}
      - PORT=3000
    depends_on: [mongo]
    ports: ["3000:3000"]
    networks: [app_net]

  mongo:
    image: mongo:7
    restart: unless-stopped
    volumes: [mongo_data:/data/db]
    networks: [app_net]

networks:
  app_net:
volumes:
  mongo_data:
```

### 4.2 `docker-compose.override.yml` (dev, auto-loaded)

```yaml
services:
  app:
    environment:
      - NODE_ENV=development
    env_file: [.env]
  mongo:
    ports: ["27017:27017"] # expose for local tools (Compass etc.)
```

### 4.3 `Dockerfile` (multi-stage Meteor build)

```dockerfile
# Stage 1: Build Meteor bundle
FROM geoffreybooth/meteor-base:3.3 AS builder
WORKDIR /app
COPY package*.json ./
RUN meteor npm install
COPY . .
RUN meteor build --directory /build --server-only

# Stage 2: Lean runtime
FROM node:20-alpine AS runner
WORKDIR /app
COPY --from=builder /build/bundle ./bundle
WORKDIR /app/bundle/programs/server
RUN npm install --production
WORKDIR /app/bundle
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD wget -q --spider http://localhost:3000/api/health || exit 1
CMD ["node", "main.js"]
```

### 4.4 Local Development Flows

**Fast iteration (meteor run, recommended for UI/logic work):**

```bash
cd my-project
set -a && source .env && set +a
unset MONGO_URL          # let Meteor use its own embedded Mongo
cd app && meteor run
```

**Containerised (test Docker + env parity):**

```bash
docker compose up --build
```

**Health check:**

```bash
curl -s http://localhost:3000/api/health | jq
# {"status":"ok","version":"0.1.0","uptime":12.3}
```

---

## 5. UI System

### 5.1 Dependencies

```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router": "^6.22.0",
    "react-router-dom": "^6.22.0",
    "react-toastify": "^10.0.6",
    "leaflet": "^1.9.4"
  },
  "devDependencies": {
    "tailwindcss": "^3.4.14",
    "daisyui": "^4.12.14",
    "postcss": "^8.4.47",
    "autoprefixer": "^10.4.20"
  }
}
```

Add Tailwind build scripts:

```json
{
  "scripts": {
    "tailwind:build": "tailwindcss -c tailwind.config.cjs -i ./styles/tailwind.css -o ./client/generated/00_tailwind.css --minify",
    "tailwind:watch": "tailwindcss -c tailwind.config.cjs -i ./styles/tailwind.css -o ./client/generated/00_tailwind.css --watch"
  }
}
```

### 5.2 `tailwind.config.cjs`

```js
module.exports = {
  content: ["./client/**/*.{html,js,jsx}", "./imports/**/*.{html,js,jsx}"],
  theme: { extend: {} },
  plugins: [require("daisyui")],
  daisyui: {
    themes: ["light", "dark", "cupcake", "emerald"],
  },
};
```

### 5.3 `styles/tailwind.css` (entry file)

```css
@import url("https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap");
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  html,
  body {
    font-family: "Inter", ui-sans-serif, system-ui, sans-serif;
  }
}

/* Modal animation */
@keyframes modal-pop {
  from {
    transform: scale(0.9);
    opacity: 0;
  }
  to {
    transform: scale(1);
    opacity: 1;
  }
}
.modal-open .modal-box {
  animation: modal-pop 0.3s ease-out;
}

/* Card shimmer on hover */
.card-modern::before {
  content: "";
  position: absolute;
  top: 0;
  left: -100%;
  width: 100%;
  height: 100%;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(255, 255, 255, 0.08),
    transparent
  );
  transition: left 0.5s;
}
.card-modern:hover::before {
  left: 100%;
}

*:focus-visible {
  outline: 2px solid oklch(var(--p));
  outline-offset: 2px;
}
```

### 5.4 `client/main.html`

```html
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title><!-- PROJECT_NAME --></title>
  <!-- PWA -->
  <link rel="manifest" href="/manifest.json" />
  <meta name="theme-color" content="#22c55e" />
  <!-- iOS -->
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <meta
    name="apple-mobile-web-app-status-bar-style"
    content="black-translucent"
  />
</head>
<body>
  <div id="react-target"></div>
</body>
```

### 5.5 `client/main.jsx`

```jsx
import React from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import "./generated/00_tailwind.css";
import App from "/imports/ui/App.jsx";

// PWA service worker
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/sw.js").catch(console.error);
  });
}

createRoot(document.getElementById("react-target")).render(
  <BrowserRouter>
    <App />
    <ToastContainer position="top-right" autoClose={4000} theme="colored" />
  </BrowserRouter>,
);
```

### 5.6 Design Tokens & Component Patterns

**Color palette (stats cards):**

| Variant | Background                      | Border                | Text             |
| ------- | ------------------------------- | --------------------- | ---------------- |
| blue    | `from-blue-50 to-blue-100/50`   | `border-blue-200/50`  | `text-blue-700`  |
| green   | `from-green-50 to-green-100/50` | `border-green-200/50` | `text-green-700` |
| amber   | `from-amber-50 to-amber-100/50` | `border-amber-200/50` | `text-amber-700` |
| rose    | `from-rose-50 to-rose-100/50`   | `border-rose-200/50`  | `text-rose-700`  |

**Page hero:**

```jsx
<div
  className="relative overflow-hidden rounded-3xl bg-gradient-to-r
  from-primary/10 via-secondary/5 to-accent/10
  border border-base-200/50 shadow-xl"
>
  <div className="absolute inset-0 bg-gradient-to-br from-white/20 to-transparent" />
  <div className="relative p-8 md:p-12">{/* content */}</div>
</div>
```

**Stats card:**

```jsx
<div
  className="card bg-gradient-to-br from-green-50 to-green-100/50
  border border-green-200/50 shadow-lg hover:shadow-xl
  transition-all duration-300 group"
>
  <div className="card-body p-6">
    <div className="text-3xl mb-2">📊</div>
    <div className="text-2xl font-bold text-green-700">{value}</div>
    <div className="text-sm text-green-600/70 font-medium">{label}</div>
  </div>
</div>
```

**Empty state:**

```jsx
<div
  className="card bg-gradient-to-br from-base-100 to-base-50
  border border-base-200/50 shadow-xl"
>
  <div className="card-body items-center text-center py-20">
    <div
      className="w-24 h-24 rounded-full bg-gradient-to-br
      from-primary/10 to-secondary/10 flex items-center justify-center mb-6"
    >
      <Icon className="w-12 h-12 text-primary/60" />
    </div>
    <h2 className="card-title text-3xl mb-4">{title}</h2>
    <p className="text-base-content/70 max-w-lg text-lg mb-8">{description}</p>
    <button className="btn btn-primary btn-lg shadow-lg">{action}</button>
  </div>
</div>
```

**Modal:**

```jsx
<dialog className="modal modal-open">
  <div className="modal-box max-w-2xl bg-gradient-to-br from-base-100 to-base-50">
    <div className="flex items-center justify-between mb-6">
      <h3 className="text-2xl font-bold">{title}</h3>
      <button className="btn btn-sm btn-ghost btn-circle" onClick={onClose}>
        ✕
      </button>
    </div>
    {children}
    <div className="modal-action">
      <button className="btn btn-ghost" onClick={onClose}>
        Cancel
      </button>
      <button className="btn btn-primary">Confirm</button>
    </div>
  </div>
  <form method="dialog" className="modal-backdrop">
    <button onClick={onClose} />
  </form>
</dialog>
```

**Typography utilities:**

```
page-title   → text-4xl font-bold bg-gradient-to-r from-base-content to-base-content/70 bg-clip-text text-transparent
section-title → text-2xl font-bold text-base-content
description   → text-lg text-base-content/80 leading-relaxed
meta-text     → text-sm text-base-content/60
```

**Layout rules:**

- Pages → `imports/ui/pages/`
- Layouts → `imports/ui/layouts/`
- Reusable widgets → `imports/ui/components/`
- Grid: stats `grid-cols-1 md:grid-cols-2 lg:grid-cols-4`, cards `grid-cols-1 md:grid-cols-3`

---

## 6. PWA (Default On)

Every project ships as an installable PWA. Copy these four files verbatim and update the two project-specific values.

### 6.1 `public/manifest.json`

```json
{
  "name": "PROJECT_FULL_NAME",
  "short_name": "PROJECT_SHORT",
  "start_url": "/",
  "display": "standalone",
  "background_color": "#000000",
  "theme_color": "#22c55e",
  "icons": [
    { "src": "/icons/icon-192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "/icons/icon-512.png", "sizes": "512x512", "type": "image/png" }
  ]
}
```

### 6.2 `public/sw.js` (cache-first for static, network-first for navigation)

```javascript
const CACHE = "v1";
const STATIC = ["/offline.html", "/manifest.json"];

self.addEventListener("install", (e) =>
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(STATIC))),
);

self.addEventListener("fetch", (e) => {
  const { request } = e;
  // Network-first for navigation
  if (request.mode === "navigate") {
    return e.respondWith(
      fetch(request).catch(() => caches.match("/offline.html")),
    );
  }
  // Cache-first for static + API data
  e.respondWith(
    caches.match(request).then(
      (cached) =>
        cached ||
        fetch(request).then((res) => {
          const clone = res.clone();
          caches.open(CACHE).then((c) => c.put(request, clone));
          return res;
        }),
    ),
  );
});
```

### 6.3 `public/offline.html`

```html
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Offline – PROJECT_NAME</title>
    <style>
      body {
        font-family: system-ui, sans-serif;
        display: flex;
        align-items: center;
        justify-content: center;
        min-height: 100vh;
        margin: 0;
        background: #0f172a;
        color: #94a3b8;
        text-align: center;
      }
      h1 {
        color: #22c55e;
        font-size: 2rem;
      }
    </style>
  </head>
  <body>
    <div>
      <h1>You're offline</h1>
      <p>
        Cached data is shown above.<br />New data will load when your connection
        returns.
      </p>
    </div>
  </body>
</html>
```

---

## 7. AI-Assisted Build Process

> **Core principle:** The human designs the system (SAD/TRD). The AI implements under the human's direction. The SAD/TRD is the AI's contract — it never invents features, skips layers, or makes architectural decisions outside what's documented.

### 7.1 Roles & Boundaries

| Actor    | Does                                                                                          | Does NOT                                                                    |
| -------- | --------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| 👤 Human | Writes SAD/TRD, makes architectural decisions, reviews code, runs QA, manages credentials     | Write boilerplate, scaffold files, write repetitive tests                   |
| 🤖 AI    | Scaffolds code, implements entities/repos/use-cases/UI, writes tests, follows framework rules | Invent features, skip phases, modify domain without SAD/TRD backing, deploy |

### 7.2 Session Start Protocol (Every Session)

Before any code is written, the AI must load context. This is non-negotiable.

```
STEP 1: Read docs/PROJECT_SAD_TRD.md (full document)
STEP 2: Read docs/FRAMEWORK.md §2 (Architecture), §3 (Directory Structure)
STEP 3: Check the phase counter at the top of PROJECT_SAD_TRD.md
STEP 4: Confirm with human: "We are in Phase N. The next task is [X]. Proceed?"
```

> If the AI does not confirm the phase before writing code, stop it. Context drift is the #1 cause of wasted sessions.

### 7.3 Build Phases & Gate Criteria

Each phase has an **entry condition**, a **prompt template**, and a **gate** that must pass before advancing.

#### Phase 0 — Project Shell & Docker

**Entry:** SAD/TRD §1 (Product Summary) is complete.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md §1 and docs/FRAMEWORK.md §3-§4.
Scaffold the project skeleton per the directory structure.
Create Dockerfile, docker-compose.yml, docker-compose.override.yml.
Create /api/health endpoint. Create .env.example.
Do NOT create any domain code yet.
```

**Gate — all must pass:**

- [ ] `meteor run` starts without errors
- [ ] `docker compose up --build` starts, app at `http://localhost:3000`
- [ ] `curl -s http://localhost:3000/api/health` returns `200 {"status":"ok"}`
- [ ] Directory structure matches §3 exactly (empty folders are fine)

#### Phase 1 — Domain Layer

**Entry:** Phase 0 gate passed. SAD/TRD §2 (Domain Model) is complete.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md §2 (Domain Model).
Using FRAMEWORK.md §2 (Architecture Principles):
- Create all entities listed in §2 with their business rules
- Create all value objects
- Create repository interfaces (abstract — no DB code)
- Create domain services if specified
- Create shared base classes: Guard, Entity, AggregateRoot, DomainError
- Create barrel files (index.js) for each subdirectory
- Write unit tests for every business rule (BR-XXX)
CONSTRAINTS: Zero infrastructure imports. Relative .js paths. No MongoDB, no Meteor, no React.
```

**Gate — all must pass:**

- [ ] `npm test` — all domain tests green
- [ ] `grep -r "mongo\|Mongo\|meteor\|Meteor" imports/domain/` returns zero results
- [ ] Every BR-XXX from SAD/TRD has a corresponding test
- [ ] Barrel files exist: `entities/index.js`, `value-objects/index.js`, `repositories/index.js`

#### Phase 2 — Infrastructure Layer

**Entry:** Phase 1 gate passed. SAD/TRD §4 (Infrastructure) is complete.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md §4 (Infrastructure).
Implement:
- Mongo[Entity]Repository for each repository interface (imports/infrastructure/persistence/)
- Mapper files: toDomain() and toPersistence() for each entity
- Stub adapters for all external services behind their domain interfaces
- Collection definitions and indexes per SAD/TRD §4
- Round-trip tests: create entity → toPersistence → toDomain → assert equality
CONSTRAINTS: Repositories implement domain interfaces. Mappers are pure functions.
```

**Gate — all must pass:**

- [ ] All mapper round-trip tests pass
- [ ] Stub adapters return valid data matching interface contracts
- [ ] Each repository implements exactly the methods defined in the domain interface
- [ ] No domain code was modified during this phase

#### Phase 3 — Application Layer (Use Cases + DI)

**Entry:** Phase 2 gate passed. SAD/TRD §3 (Application Architecture) is complete.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md §3 (Application Architecture).
Create:
- One use-case file per use case listed in §3
- DTOs for request/response contracts
- ApplicationContext.js — DI wiring (real repos + stub adapters for dev)
- Use-case tests with mock repositories (injected, not imported)
CONSTRAINTS: Use cases call only injected interfaces. No direct DB/API access.
```

**Gate — all must pass:**

- [ ] All use-case tests pass with mock repos
- [ ] ApplicationContext creates all dependencies
- [ ] `grep -r "Mongo\|fetch\|axios" imports/application/` returns zero results
- [ ] Every use case from SAD/TRD §3 has a file and test

#### Phase 4 — API Wiring (Meteor Methods + Publications)

**Entry:** Phase 3 gate passed.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md (any API/method requirements).
Create:
- Meteor.methods in server/methods/ grouped by domain area
- Meteor.publish in server/publications/ for reactive data
- Input validation using check() or a schema library
- Auth guards (this.userId checks) on protected methods
- Rate limiting on sensitive methods (ddp-rate-limiter)
Wire ApplicationContext in server/main.js.
```

**Gate — all must pass:**

- [ ] Each method callable from browser console: `Meteor.call('methodName', args, console.log)`
- [ ] Unauthorized calls throw 403
- [ ] Invalid input throws validation error (not a server crash)
- [ ] Publications return correct cursors

#### Phase 5 — UI + PWA

**Entry:** Phase 4 gate passed. SAD/TRD §10 (UI/UX) is complete.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md §10 (UI & UX) and FRAMEWORK.md §5-§6.
Create:
- All pages listed in SAD/TRD using the design system (Tailwind + DaisyUI)
- Layouts (AppLayout, AuthLayout, PublicLayout)
- Route tree in App.jsx
- useSubscribe/useTracker hooks for reactive data
- PWA: manifest.json, sw.js, offline.html (from FRAMEWORK.md §6)
CONSTRAINTS: Mobile-first. Every page must render on 360px width. PWA installable.
```

**Gate — all must pass:**

- [ ] All pages render without errors
- [ ] Mobile layout correct at 360px (Chrome DevTools)
- [ ] PWA installable (Lighthouse > 90 PWA score)
- [ ] Data flows correctly: publication → subscription → UI render

#### Phase 6 — Real Service Integration

**Entry:** Phase 5 gate passed.  
**Prompt:**

```
Read docs/PROJECT_SAD_TRD.md §4 and §9 (Data Sources).
Replace stub adapters with real implementations:
- [ExternalService1] adapter using real API keys
- [ExternalService2] adapter (e.g., AI/LLM provider)
- Integration tests with sandbox/free-tier keys
Keep stubs — switch via USE_MOCK_DATA env flag.
```

**Gate — all must pass:**

- [ ] Real adapters callable with sandbox keys
- [ ] `USE_MOCK_DATA=true` still works (stubs not broken)
- [ ] Fallback behavior works when external service is down
- [ ] No API keys hardcoded (all from env/secrets)

#### Phase 7 — QA, Deploy, Launch

**Entry:** Phase 6 gate passed.  
**Prompt:**

```
Read docs/DEPLOY.md.
Run through full deployment:
- docker compose up --build → smoke test locally
- ./scripts/gcp-setup.sh (if first deploy)
- ./scripts/deploy.sh
- Smoke test on Cloud Run URL
- Verify all features work in production
```

**Gate — all must pass:**

- [ ] Local Docker build + health check pass
- [ ] Cloud Run deploy succeeds
- [ ] `curl -si $SERVICE_URL/api/health` returns 200
- [ ] All core user flows work on mobile browser against production URL

### 7.4 Session Workflow (Per Coding Session)

```
┌─────────────────────────────────────────────────────┐
│  1. AI reads PROJECT_SAD_TRD.md + FRAMEWORK.md      │
│  2. AI confirms current phase + next task            │
│  3. Human approves or redirects                      │
│  4. AI implements (one vertical slice at a time)     │
│  5. Human reviews code                               │
│  6. Run tests / manual check                         │
│  7. Fix issues (if any)                              │
│  8. Commit: "feat(phase-N): [description]"           │
│  9. Repeat 4-8 until phase gate criteria met         │
│ 10. Advance phase counter in PROJECT_SAD_TRD.md      │
│ 11. Commit: "chore: advance to phase N+1"            │
└─────────────────────────────────────────────────────┘
```

**Rules:**

- One vertical slice at a time (one entity end-to-end, one use case end-to-end)
- Never batch multiple entities/use-cases in a single AI prompt — review overhead explodes
- If the AI output is wrong, fix the prompt, don't fix the code manually
- If a phase is taking more than 2 sessions, the SAD/TRD is underspecified — fix the doc first

### 7.5 Commit Convention

```
feat(phase-0): project shell & Docker
feat(phase-1): domain layer — [Entity] entity + tests
feat(phase-2): infrastructure — [Entity] mongo repository + mapper
feat(phase-3): application — [UseCaseName] use case + tests
feat(phase-4): API — [domain-area] methods + publications
feat(phase-5): UI — [PageName] page + layout
feat(phase-6): integration — real [ServiceName] adapter
feat(phase-7): deploy to Cloud Run
fix: [description]
chore: [description]
```

### 7.6 Error Recovery

| Problem                                         | Action                                                                      |
| ----------------------------------------------- | --------------------------------------------------------------------------- |
| AI generates code that doesn't match SAD/TRD    | Stop. Re-read the SAD/TRD section. Re-prompt with the exact section quoted. |
| Tests fail after AI output                      | Don't manually fix. Tell AI: "Test X fails with error Y. Fix it."           |
| AI hallucinates a feature not in SAD/TRD        | Reject. Tell AI: "That feature is not in the SAD/TRD. Remove it."           |
| AI skips a layer (e.g., puts DB code in domain) | Reject. Tell AI: "Read FRAMEWORK.md §2.1. Domain has zero infra imports."   |
| Session context drifts (AI forgets the project) | Restart session. Re-run the Session Start Protocol (§7.2).                  |
| Phase gate fails                                | Do not advance. Fix the failing gate criteria first.                        |

---

## 8. Environment and Secrets

### 8.1 `.env.example` (commit this, never `.env`)

```bash
# ── App ──────────────────────────────────────────
PROJECT_NAME=my-app
DB_NAME=myapp
ROOT_URL=http://localhost:3000
NODE_ENV=development

# ── GCP (filled by gcp-setup.sh) ─────────────────
GCP_PROJECT_ID=
GCP_REGION=us-east1
GCP_SERVICE_NAME=

# ── External APIs (project-specific — add as needed) ──
# EXTERNAL_API_KEY=
# LLM_API_KEY=
# CLOUDINARY_CLOUD_NAME=
# CLOUDINARY_API_KEY=
# CLOUDINARY_API_SECRET=
# SENDGRID_API_KEY=
# FROM_EMAIL=noreply@yourdomain.com

# ── Feature flags ─────────────────────────────────
USE_MOCK_DATA=false
SEED_DATA=false       # NEVER true in production
```

### 8.2 Secret Manager (GCP production)

```bash
# Pattern: {project-slug}-{secret-name}
# Examples:
# shelflife-mongo-url
# shelflife-session-secret
# shelflife-llm-api-key
```

Never set `PORT` in Cloud Run (platform-managed). Never set `SEED_DATA=true` in production.

### 8.3 Switching Projects (Application Default Credentials)

```bash
gcloud config set project NEW_PROJECT_ID
gcloud auth application-default login
gcloud auth application-default set-quota-project NEW_PROJECT_ID
```

---

_This document is the single source of truth for architecture, UI, and process. Project-specific details live in `docs/PROJECT_SAD_TRD.md` only. Update this file when a pattern is proven across two or more projects._
