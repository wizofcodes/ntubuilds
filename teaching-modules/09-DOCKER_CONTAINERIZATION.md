# Module 09: Docker & Containerization

> **Evergreen rating:** ★★★★★ — Containerization principles are infrastructure-agnostic. Docker syntax evolves slowly; the mental model transfers to Podman, containerd, and whatever comes next.

---

## Why This Module Matters

Docker is the bridge between "it works on my machine" and "it works in production." Every modern deployment pipeline assumes containers. Developers who understand containerization deeply — not just copy-pasting Dockerfiles — ship faster, debug infrastructure issues independently, and build systems that run identically everywhere.

---

## Core Concepts to Teach

### 1. Multi-Stage Builds

**The problem most developers have:**

```dockerfile
# ❌ The "works but wrong" Dockerfile
FROM node:20
WORKDIR /app
COPY . .
RUN npm install
CMD ["npm", "start"]
```

Issues: 800MB+ images, dev dependencies in production, running as root, no layer caching strategy.

**The production pattern:**

```dockerfile
# Stage 1: Build
FROM node:20-alpine AS builder
WORKDIR /opt/app
COPY package*.json ./
RUN npm ci --only=production
COPY src/ ./

# Stage 2: Run
FROM node:20-alpine AS runner
RUN addgroup -g 1001 -S appuser && \
    adduser -S appuser -u 1001
WORKDIR /opt/app
COPY --from=builder --chown=appuser:appuser /opt/app ./
USER appuser
EXPOSE 3000
CMD ["node", "server/index.js"]
```

**Teaching points:**

- Why alpine (smaller base, fewer CVEs)
- Why `npm ci` over `npm install` (deterministic builds)
- Why `--only=production` (no devDependencies in the image)
- Why non-root user (security — container escape mitigation)
- Why separate COPY for package files (layer caching — code changes don't re-install deps)
- Image size reduction: typically 800MB → 150MB

**Practical example:** Show the same Meteor.js app with both approaches, compare `docker images` output.

---

### 2. Docker Compose Override Pattern

**Core idea:** Base config is environment-agnostic. Overrides add environment-specific settings.

```yaml
# docker-compose.yml — BASE (checked into git)
services:
  api:
    build: ./api
    image: myapp-api:latest
    networks:
      - app_net
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
```

```yaml
# docker-compose.override.yml — DEVELOPMENT (auto-loaded, in .gitignore)
services:
  api:
    ports:
      - "3000:3000"
    volumes:
      - ./api/src:/opt/app/src:ro
    environment:
      - NODE_ENV=development
      - LOG_LEVEL=debug
```

```yaml
# docker-compose.prod.yml — PRODUCTION (explicit: docker compose -f ... -f ...)
services:
  api:
    restart: always
    environment:
      - NODE_ENV=production
    deploy:
      resources:
        limits:
          memory: 512M
```

**Teaching points:**

- `docker compose up` automatically merges base + override
- Production uses explicit `-f docker-compose.yml -f docker-compose.prod.yml`
- Override is in `.gitignore` — devs customize locally without conflicts
- Base contains only what's common to ALL environments

**Practical example:** Show the same stack starting in dev mode (with volumes, debug ports) vs production mode (locked down, resource limits).

---

### 3. Health Checks

**Why they matter:** Docker reports a container as "running" even if the app inside has crashed. Health checks let Docker (and orchestrators) detect and recover from application failures.

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD wget -q --spider http://localhost:3000/health || exit 1
```

```javascript
// server/health.js — the /health endpoint
app.get('/health', (req, res) => {
  const checks = {
    uptime: process.uptime(),
    status: 'ok',
    timestamp: Date.now()
  };

  // Check database connection
  try {
    await db.ping();
    checks.database = 'connected';
  } catch (err) {
    checks.database = 'disconnected';
    checks.status = 'degraded';
    return res.status(503).json(checks);
  }

  res.json(checks);
});
```

**Teaching points:**

- Health checks run INSIDE the container (not from host)
- Use `wget` or `curl` — don't shell out to node
- Check downstream dependencies (DB, cache) in health endpoint
- `docker ps` shows health status column
- Compose `depends_on` can wait for health: `condition: service_healthy`

---

### 4. Docker Networking

**Single-host networking for multi-service apps:**

```yaml
services:
  api:
    networks:
      - frontend
      - backend

  web:
    networks:
      - frontend

  db:
    networks:
      - backend

networks:
  frontend:
  backend:
```

**Teaching points:**

- Services on different networks can't communicate (isolation)
- Service names are DNS hostnames within a network (`http://api:3000`)
- Never expose database ports to the host in production
- The API sits on both networks — it's the gateway

---

### 5. Secrets & Environment Variables

**Three levels of sensitivity:**

| Level            | Method                                | Example                  |
| ---------------- | ------------------------------------- | ------------------------ |
| Non-sensitive    | `environment:` in compose             | `NODE_ENV`, `LOG_LEVEL`  |
| Sensitive (dev)  | `.env` file (gitignored)              | `DATABASE_URL`, API keys |
| Sensitive (prod) | Docker secrets / cloud secret manager | Production credentials   |

**Teaching points:**

- Never bake secrets into images (`ENV` in Dockerfile = visible in `docker inspect`)
- `.env` files for local dev, Secret Manager for production
- Build args (`ARG`) are for build-time values, not runtime secrets
- Show `docker inspect` to prove environment variables are visible

---

### 6. CI/CD with Docker

```yaml
# .github/workflows/deploy.yml
name: Build and Deploy
on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Build Docker image
        run: |
          docker build -t gcr.io/$PROJECT_ID/myapp:${{ github.sha }} .
          docker build -t gcr.io/$PROJECT_ID/myapp:latest .

      - name: Push to registry
        run: |
          docker push gcr.io/$PROJECT_ID/myapp:${{ github.sha }}
          docker push gcr.io/$PROJECT_ID/myapp:latest
```

**Teaching points:**

- Tag images with git SHA for traceability
- Also tag `latest` for convenience
- Build once, deploy the same image to staging then production
- Cache Docker layers in CI for faster builds

---

## Exercises for Viewers

1. **Dockerfile Audit:** Take your existing Dockerfile, run `docker images` to check size, then apply multi-stage build and compare
2. **Override Pattern:** Split your `docker-compose.yml` into base + override, verify `docker compose config` shows merged result
3. **Health Check:** Add a `/health` endpoint and Dockerfile HEALTHCHECK, observe `docker ps` health column
4. **Security Scan:** Run `docker scout cve` on your image, fix critical vulnerabilities

---

## Common Mistakes & How to Avoid Them

| Mistake                   | Why It Happens      | Fix                                                 |
| ------------------------- | ------------------- | --------------------------------------------------- |
| `COPY . .` at the top     | Convenience         | Copy package files first, install, then copy source |
| Running as root           | Default behavior    | `adduser` + `USER` directive                        |
| Exposing DB ports in prod | Forgot to remove    | Override pattern separates dev/prod                 |
| Using `latest` tag only   | Seems simpler       | Always tag with version/SHA, use latest as alias    |
| Ignoring `.dockerignore`  | Don't know about it | Add one — exclude `node_modules`, `.git`, `.env`    |
