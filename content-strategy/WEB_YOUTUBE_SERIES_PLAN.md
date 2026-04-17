# Web Track — YouTube Series Plan

> Separate seasons covering full-stack web development, Docker, and Google Cloud Run deployment. Uses ShelfLife built with your real production web apps (Meteor.js + React) as teaching vehicle — "real code, not toy examples." The Express variant comes after the mobile track to prove architecture portability across 3 stacks.

---

## Web Track Map

```
Phase 2 (Meteor-first):                         Phase 4 (Express swap):
S8: Docker & Containerization ────────┐
                                      ├──→ S11: Production Web Patterns    S11b: Express Production Patterns
S9: Web App Architecture (Meteor.js) ─┤                                    S9b: Express + PostgreSQL
                                      ├──→ S12: GCP Cloud Run Deployment
S10: React Frontend Architecture ─────┘
```

**Relationship to Other Tracks:**  
S1-S3 (Principles, DDD, Clean Architecture) are shared foundations. The Meteor web track (Phase 2) comes first, applying principles to a live deployed app. The mobile track (Phase 3) then reuses the same domain layer in React Native + Expo. Finally, the Express track (Phase 4) swaps Meteor for Express + PostgreSQL — proving the domain layer survives three platform changes.

---

## Series 8: Docker & Containerization

**Episodes:** 7 | **Duration:** 10-20 min each | **Quarter:** Q1 2027

| #   | Title                                     | Key Concepts                                  | Practical Code                                       |
| --- | ----------------------------------------- | --------------------------------------------- | ---------------------------------------------------- |
| 1   | Why Your Docker Setup Is Probably Wrong   | Common mistakes, image bloat, security        | Bad vs good Dockerfile comparison                    |
| 2   | Multi-Stage Builds: From 800MB to 150MB   | Build stages, layer caching, alpine images    | Production Dockerfile for Meteor app                 |
| 3   | Docker Compose for Real Projects          | Override pattern, dev vs prod configs         | `docker-compose.yml` + `docker-compose.override.yml` |
| 4   | Health Checks That Actually Work          | Container health, restart policies, debugging | Health endpoints + compose healthcheck config        |
| 5   | Docker Networking & Multi-Service Apps    | Service discovery, networks, volumes          | App + MongoDB + Redis compose stack                  |
| 6   | Secrets & Environment Variables in Docker | Secret management, build args vs env vars     | `.env` patterns, Docker secrets                      |
| 7   | Docker in CI/CD: Automated Builds         | GitHub Actions + Docker, image registry       | Complete CI pipeline building and pushing images     |

**Viewer outcome:** Can containerize any web application with production-grade Dockerfiles, compose configurations, and CI integration.

---

## Series 9: Web App Architecture (Meteor.js + Express)

**Episodes:** 8 | **Duration:** 15-25 min each | **Quarter:** Q1-Q2 2027

| #   | Title                                              | Key Concepts                                   | Practical Code                            |
| --- | -------------------------------------------------- | ---------------------------------------------- | ----------------------------------------- |
| 1   | Two Stacks, One Architecture: Meteor vs Express    | Stack comparison, trade-offs, when to use each | Side-by-side project structure            |
| 2   | Meteor.js: Full-Stack in One Framework             | DDP, reactivity, publications/subscriptions    | Meteor app with Clean Architecture layers |
| 3   | Clean Architecture on the Server                   | Domain layer, use cases, repository pattern    | Shared architecture across both stacks    |
| 4   | MongoDB with Meteor: Collections Done Right        | Schema validation, indexes, aggregation        | Meteor collections with domain boundaries |
| 5   | Express + PostgreSQL: The Traditional Stack        | Routing, middleware, connection pooling        | Express app with same domain layer        |
| 6   | API Design: Methods, REST, and GraphQL             | Meteor Methods vs REST endpoints, trade-offs   | Same feature built three ways             |
| 7   | Authentication & Authorization Architecture        | Session management, JWT, role-based access     | Auth implementation in both stacks        |
| 8   | Migrating Between Stacks: What Changes, What Stays | Refactoring strategy, domain portability       | Moving features from Meteor to Express    |

**Viewer outcome:** Can architect a web application in either Meteor.js or Express with proper separation of concerns, and understands the trade-offs between rapid prototyping (Meteor) and traditional stacks (Express).

---

## Series 10: React Frontend Architecture

**Episodes:** 6 | **Duration:** 12-20 min each | **Quarter:** Q2 2027

| #   | Title                                                      | Key Concepts                                        | Practical Code                         |
| --- | ---------------------------------------------------------- | --------------------------------------------------- | -------------------------------------- |
| 1   | React Architecture That Scales                             | Folder structure, layer separation, feature modules | Production React app structure         |
| 2   | State Management on the Web: Zustand in React              | Global vs local state, store design                 | Zustand stores with Clean Architecture |
| 3   | Progressive Web Apps: Offline-First on the Web             | Service workers, caching strategies, manifest       | PWA setup with Workbox                 |
| 4   | Server-Side Rendering vs Client-Side: When It Matters      | SSR, CSR, hydration, performance trade-offs         | Same app rendered both ways            |
| 5   | React + Meteor: Real-Time UI Without WebSocket Boilerplate | DDP integration, reactive data, subscriptions       | Meteor-React real-time features        |
| 6   | Component Architecture: Presentational vs Connected        | Smart/dumb components, hooks as adapters            | Component patterns from production app |

**Viewer outcome:** Can build a production React frontend with proper state management, offline support (PWA), and clean component architecture.

---

## Series 11: Production Web Patterns

**Episodes:** 6 | **Duration:** 15-25 min each | **Quarter:** Q2 2027

| #   | Title                                             | Key Concepts                                     | Practical Code                                 |
| --- | ------------------------------------------------- | ------------------------------------------------ | ---------------------------------------------- |
| 1   | Testing Full-Stack Web Apps                       | Unit, integration, E2E strategy for web          | Test suites for both Meteor and Express stacks |
| 2   | Database Design Decisions That Haunt You          | Schema design, indexes, migrations               | MongoDB vs PostgreSQL schema for same domain   |
| 3   | Real-Time Features: WebSockets, SSE, and Polling  | When to use what, scaling considerations         | Real-time implementation in Meteor vs Express  |
| 4   | Monitoring & Logging in Production                | Structured logging, error tracking, alerting     | Cloud Logging + error reporting setup          |
| 5   | Cost Optimization: Running Web Apps on $0-7/Month | Free tiers, scaling to zero, resource management | GCP billing analysis, Cloud Run min instances  |
| 6   | Security Hardening: OWASP Top 10 in Practice      | XSS, CSRF, injection, headers, rate limiting     | Security middleware and audit checklist        |

**Viewer outcome:** Understands production-grade patterns for testing, monitoring, security, and cost management in web applications.

---

## Series 12: Google Cloud Run — Deploy & Scale

**Episodes:** 7 | **Duration:** 12-25 min each | **Quarter:** Q3 2027

| #   | Title                                               | Key Concepts                                       | Practical Code                             |
| --- | --------------------------------------------------- | -------------------------------------------------- | ------------------------------------------ |
| 1   | Cloud Run in 20 Minutes: Containers in Production   | Serverless containers, auto-scaling, request model | First deployment from local to Cloud Run   |
| 2   | From Docker Compose to Cloud Run                    | Translating local setup to cloud, services         | Deploying multi-service app to Cloud Run   |
| 3   | CI/CD with Cloud Build + Cloud Run                  | Automated deployments, build triggers, rollbacks   | Complete pipeline: push → build → deploy   |
| 4   | Custom Domains, SSL, and Load Balancing             | Domain mapping, managed certificates               | Production URL setup + CDN                 |
| 5   | Cloud Run + Cloud SQL: Database in the Cloud        | Connection pooling, private networking, IAM        | PostgreSQL on Cloud SQL with Cloud Run     |
| 6   | Secrets, Config, and Environment Management         | Secret Manager, env vars, revision management      | Multi-environment setup (dev/staging/prod) |
| 7   | Scaling to Zero and Back: Cost-Effective Production | Min/max instances, concurrency, cold starts        | Tuning for cost vs performance             |

**Viewer outcome:** Can deploy any containerized web application to Google Cloud Run with CI/CD, proper secret management, database connectivity, and cost-effective scaling.

---

## Cross-Track Episode Ideas

| Title                                                    | Format               | When                |
| -------------------------------------------------------- | -------------------- | ------------------- |
| "Same App, Two Platforms: Mobile vs Web Architecture"    | Comparison           | After S10           |
| "Clean Architecture Showdown: React Native vs React Web" | Deep dive            | After S10           |
| "My Full GCP Setup: What 12 Apps Taught Me"              | Behind-the-scenes    | After S12           |
| "From Meteor to Express: A Real Migration Story"         | Case study           | After S9            |
| "PWA vs Native: When to Build Which"                     | Decision framework   | After S10           |
| "Code Review: Viewer's Docker Setup"                     | Community engagement | Monthly (web track) |

---

## Production Notes

**Screen recording considerations for web content:**

- Browser DevTools visible for network/performance demos
- Terminal split with Docker logs during container demos
- GCP Console walkthroughs at 1080p with zoom on relevant panels
- VS Code with large font (18px+) showing project structure
- Side-by-side editor: Meteor code on left, Express code on right (S9)

**Code repositories:**

- Each series gets its own public GitHub repo
- Branches per episode for easy follow-along
- `main` branch = final state after all episodes
- README with episode links and timestamps
