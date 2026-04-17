# Master Content Roadmap — 2026-2027

> **Brand:** NtuBuilds (@ntubuilds everywhere)
> **Brand positioning:** Teach developers to build production-grade apps using timeless software engineering principles — demonstrated through real projects, not toy examples.
> **Format:** Faceless channel — screen recordings + AI-cloned voice (VoxCPM) + text overlays + music. No webcam.
>
> **Tagline:** "Architecture that scales. Code that lasts."
>
> **Handles:** YouTube @ntubuilds | X @ntubuilds | GitHub ntubuilds | TikTok @ntubuilds | Instagram @ntubuilds
> **Domain:** ntubuilds.com (or ntubuilds.dev)
> **LinkedIn:** Mukudzei — "Software Developer | NtuBuilds" in headline
>
> **Production model:** Script → AI voice generation (VoxCPM) → screen recording (OBS) → assembly (Kdenlive). See `OBS_RECORDING_GUIDE.md` for detailed workflow.

---

## Phase 1: Foundations + Docker — Channel Launch (Apr–Jun 2026)

### Goals

- Launch YouTube channel with 15+ videos
- Build email list to 500 subscribers
- Establish authority on Clean Architecture + DDD + Docker
- Hook viewers with immediate practical value (Docker) alongside timeless theory

> **Note:** S1-S3 use ShelfLife code as case study examples — the same project that continues through the web and mobile tracks.

### April 2026 — Design Principles + Docker Hook

| Week | YouTube Video                                                              | Social Content                                                 |
| ---- | -------------------------------------------------------------------------- | -------------------------------------------------------------- |
| W1   | **Channel trailer** — "Why 99% of codebases rot (and how to prevent it)"   | Announce channel on Twitter/LinkedIn. Pin post.                |
| W2   | **S1E1** — "Software Design Principles Every Dev Needs" (SOLID, DRY, KISS) | Carousel: "5 Principles Senior Devs Wish They Learned Earlier" |
| W3   | **S8E1** — "Why Your Docker Setup Is Probably Wrong"                       | Thread: "3 Docker mistakes that waste hours of debugging"      |
| W4   | **S1E2** — "Dependency Inversion: The Most Powerful Principle"             | Short: "Your code depends on WHAT?" (30-sec DI explainer)      |

> **Why alternate S1 and S8:** Theory + practical creates better retention. Viewers get principles AND something they can apply the same day. Docker content is immediately demo-able with your live web apps.

### May 2026 — DDD + More Docker

| Week | YouTube Video                                              | Social Content                                                  |
| ---- | ---------------------------------------------------------- | --------------------------------------------------------------- |
| W1   | **S1E3** — "Separation of Concerns: Draw the Lines Right"  | Thread: "I refactored a 5000-line file. Here's what I learned." |
| W2   | **S8E2** — "Multi-Stage Builds: From 800MB to 150MB"       | Short: Docker image size comparison (before/after)              |
| W3   | **S2E1** — "Domain-Driven Design in 20 Minutes" (overview) | Carousel: "DDD cheat sheet — entities, VOs, aggregates"         |
| W4   | **S8E3** — "Docker Compose for Real Projects"              | Carousel: "Dev vs Prod Docker configs"                          |

### June 2026 — Clean Architecture + Docker Finish

| Week | YouTube Video                                             | Social Content                                                     |
| ---- | --------------------------------------------------------- | ------------------------------------------------------------------ |
| W1   | **S2E2-E4** — Entities, Value Objects, Repository Pattern | LinkedIn article: "DDD isn't academic — here's how I use it daily" |
| W2   | **S3E1** — "Clean Architecture in 20 Minutes" (overview)  | Carousel: "The 4 layers of Clean Architecture"                     |
| W3   | **S8E4-E5** — Health Checks + Docker Networking           | LinkedIn: "Your container is running but your app isn't"           |
| W4   | **S3E2-E3** — Domain Layer + Use Cases                    | Thread: "Stop putting business logic in controllers"               |

### Phase 1 Deliverables

- [ ] VoxCPM voice model trained and tested (your cloned voice)
- [ ] 15+ YouTube videos published (S1, S2 partial, S3 partial, S8 partial)
- [ ] Channel art, thumbnail templates (faceless — code + text, no face)
- [ ] Branded intro/outro slate (animated logo, no talking head)
- [ ] Lead magnet #1: "Clean Architecture Cheat Sheet" (PDF)
- [ ] Lead magnet #2: "Docker Production Template" (GitHub repo)
- [ ] First blog posts on personal site (repurpose video scripts)
- [ ] Production pipeline proven: script → voice → screen record → Kdenlive → upload

---

## Phase 2: Web Track — Practical Series (Jul–Sep 2026)

### Goals

- Demonstrate architecture with live, deployed web apps (your real production apps)
- Complete Docker series + launch web architecture series
- Grow to 2,000 YouTube subscribers
- Email list to 1,500
- Launch first paid product (Docker mini-course)

> **Why web first:** You have everything you need — running Meteor.js and React apps deployed on GCP Cloud Run. No gatekeepers, no $25 fee. Show deployed, production apps from day one.

### July 2026 — Finish Docker + Begin Web Architecture (S8 finish, S9 start)

| Week | YouTube Video                                                  | Social Content                                           |
| ---- | -------------------------------------------------------------- | -------------------------------------------------------- |
| W1   | **S8E6-E7** — Secrets & Environment Variables, Docker in CI/CD | Thread: "Docker secrets most devs get wrong"             |
| W2   | **S3E4** — "Dependency Injection Without a Framework"          | LinkedIn: "You don't need a DI framework. Here's proof." |
| W3   | **S9E1** — "Two Stacks, One Architecture: Meteor vs Express"   | Carousel: "Meteor vs Express decision tree"              |
| W4   | **S9E2** — "Meteor.js: Full-Stack in One Framework"            | Short: "Real-time data in 30 seconds"                    |

### August 2026 — Web App Architecture (S9 continue, S10 start)

| Week | YouTube Video                                            | Social Content                                              |
| ---- | -------------------------------------------------------- | ----------------------------------------------------------- |
| W1   | **S9E3** — "Clean Architecture on the Server"            | LinkedIn: "Same domain layer, two frameworks, zero changes" |
| W2   | **S9E4-E5** — MongoDB with Meteor + Express + PostgreSQL | Thread: "MongoDB vs PostgreSQL — when to use each"          |
| W3   | **S9E6-E7** — API Design + Authentication Architecture   | Carousel: "REST vs GraphQL vs Meteor Methods"               |
| W4   | **S10E1** — "React Architecture That Scales"             | Short: "Feature folders > file-type folders"                |

### September 2026 — React + Cloud Run + First Product Launch

| Week | YouTube Video                                                       | Social Content                                               |
| ---- | ------------------------------------------------------------------- | ------------------------------------------------------------ |
| W1   | **S10E2-E3** — Zustand on Web + PWA Setup                           | LinkedIn: "Your web app should work offline too"             |
| W2   | **S12E1** — "Cloud Run in 20 Minutes: Containers in Production"     | Thread: "I deploy to production for $0-7/month. Here's how." |
| W3   | **Product launch week** — "Docker for Production" mini-course ($49) | Email sequence: 3-email launch                               |
| W4   | **Q&A / AMA** — "Ask Me Anything About Software Architecture"       | Post-launch testimonials, first revenue!                     |

### Phase 2 Deliverables

- [ ] 12+ more YouTube videos (27+ total)
- [ ] **Paid product launched**: "Docker for Production" mini-course ($49, Gumroad)
- [ ] Community started (Discord or GitHub Discussions)
- [ ] S8 complete, S9 mostly complete, S10 partial, S12 started
- [ ] First revenue from content

---

## Phase 3: Mobile Track (Oct 2026 – Jan 2027)

### Goals

- Launch mobile track using ShelfLife as teaching vehicle (React Native + Expo)
- Demonstrate same domain layer on a completely different platform
- Publish ShelfLife to Google Play (developer account funded by content revenue)
- Cross-pollinate web audience into mobile content
- Grow to 5,000+ YouTube subscribers
- $1,000+/month from content
- Launch second paid product

> **Why mobile now:** By this point, the ShelfLife domain layer and web app are complete. Viewers have seen the architecture in a web context. Now they see the EXACT same domain layer running on mobile — the ultimate proof that Clean Architecture works across platforms.

### October 2026 — Mobile Architecture (S4)

| Week | YouTube Video                                                                           | Social Content                                                 |
| ---- | --------------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| W1   | **S4E1** — "Mobile App Architecture That Scales"                                        | Carousel: "React Native architecture mistakes"                 |
| W2   | **S4E2** — "Building a Real App with Clean Architecture" (ShelfLife mobile walkthrough) | Short: App demo — "Track what you own, never waste again"      |
| W3   | **S4E3** — "State Management Done Right: Zustand + Clean Arch"                          | Thread: "Redux vs Zustand vs MobX — when to use each"          |
| W4   | **S4E4** — "Offline-First Architecture: WatermelonDB + Supabase"                        | LinkedIn: "Your app should work without internet. Here's why." |

### November 2026 — Testing + AI Integration (S5, S6)

| Week | YouTube Video                                              | Social Content                                           |
| ---- | ---------------------------------------------------------- | -------------------------------------------------------- |
| W1   | **S5E1** — "Testing Strategy: What to Test and Why"        | Carousel: "The testing pyramid — explained simply"       |
| W2   | **S5E2** — "Unit Testing Domain Logic — 100% Coverage"     | Short: "Watch me write 10 tests in 5 minutes"            |
| W3   | **S6E1** — "Integrating AI Into Your App Architecture"     | Thread: "I added AI to my app. Here's the architecture." |
| W4   | **S6E2** — "OpenAI API: Receipt Scanning + Barcode Lookup" | LinkedIn: "AI features don't belong in your UI layer"    |

### December 2026 — Mobile Deployment + Year Review (S7)

| Week | YouTube Video                                                  | Social Content                                         |
| ---- | -------------------------------------------------------------- | ------------------------------------------------------ |
| W1   | **S7E1** — "From Code to App Store in 60 Minutes" (deployment) | Carousel: "Play Store checklist — don't miss these"    |
| W2   | **S7E2-E3** — CI/CD for Mobile + Environment Management        | Thread: "Mobile CI/CD vs Web CI/CD — what's different" |
| W3   | "What I Learned Building in Public for 8 Months"               | Thread: Year in review — numbers, lessons, mistakes    |
| W4   | Year review + 2027 roadmap video                               | Post-launch testimonials, early reviews                |

### January 2027 — Cross-Track + Product Launch

| Week | YouTube Video                                                     | Social Content                                               |
| ---- | ----------------------------------------------------------------- | ------------------------------------------------------------ |
| W1   | **Bonus** — "Same App, Two Platforms: Mobile vs Web Architecture" | LinkedIn: "I built the same architecture for mobile and web" |
| W2   | **Bonus** — "PWA vs Native: When to Build Which"                  | Carousel: "Decision tree: PWA vs React Native vs Native"     |
| W3   | **Product launch**: "Full-Stack Architecture" course ($149-249)   | Email sequence: 3-email launch                               |
| W4   | **Q&A / AMA** — "Ask Me Anything About Software Architecture"     | Post-launch testimonials, first revenue!                     |

### Phase 3 Deliverables

- [ ] 36+ YouTube videos total
- [ ] Mobile track complete: S4 ✓, S5 ✓, S6 ✓, S7 ✓
- [ ] ShelfLife published on Google Play
- [ ] Two paid products live (Docker mini-course + Architecture course)
- [ ] Consulting page live (architecture reviews)
- [ ] 5,000+ YouTube subscribers
- [ ] Community of 200+ members

---

## Phase 4: Express Re-implementation (Feb–Apr 2027)

### Goals

- Replace Meteor.js with Express + PostgreSQL — same domain layer, zero changes
- Prove architecture portability across THREE stacks (Meteor, React Native, Express)
- This is the ultimate payoff: viewers see the same business logic survive 3 platform swaps
- $2,000+/month from combined content
- Launch third paid product

### February 2027 — Express + PostgreSQL (S9b)

| Week | YouTube Video                                                | Social Content                                                          |
| ---- | ------------------------------------------------------------ | ----------------------------------------------------------------------- |
| W1   | **S9bE1** — "From Meteor to Express: Same Domain, New Stack" | Thread: "I swapped my entire backend. Zero domain changes."             |
| W2   | **S9bE2** — "Express + PostgreSQL: The Traditional Stack"    | Carousel: "MongoDB vs PostgreSQL decision tree"                         |
| W3   | **S9bE3** — "REST API Design with Clean Architecture"        | LinkedIn: "Your REST routes should be 5 lines. The use case does work." |
| W4   | **S9bE4** — "PostgreSQL Schema for the Same Domain Model"    | Thread: "SQL schema design that matches your domain"                    |

### March 2027 — Express Production + Advanced Topics

| Week | YouTube Video                                             | Social Content                                                    |
| ---- | --------------------------------------------------------- | ----------------------------------------------------------------- |
| W1   | **S9bE5** — "Authentication & Authorization in Express"   | Carousel: "JWT vs Sessions — when to use each"                    |
| W2   | **S11bE1** — "Testing Express APIs + Production Patterns" | Short: "Same tests, different framework"                          |
| W3   | **S11bE2** — "Deploying Express to Cloud Run"             | Thread: "Automated deployments: push to main → live in 3 minutes" |
| W4   | "Top 10 Architecture Mistakes I See in Code Reviews"      | Carousel: "Don't make these mistakes"                             |

### April 2027 — Capstone + Product Launch

| Week | YouTube Video                                                                | Social Content                                            |
| ---- | ---------------------------------------------------------------------------- | --------------------------------------------------------- |
| W1   | **Bonus** — "3 Stacks, 1 Architecture: The Complete Comparison"              | LinkedIn: "Same app on Meteor, React Native, and Express" |
| W2   | **Bonus** — "My Full GCP Setup: What Running Real Apps Taught Me"            | Thread: "Production lessons from shipping real apps"      |
| W3   | **Product launch**: "Clean Architecture with React Native" ebook ($29)       | Email sequence: 3-email launch                            |
| W4   | Cohort-based course announcement: "Build & Ship a Production App" ($299-499) | LinkedIn: "Learn by building alongside me"                |

### Phase 4 Deliverables

- [ ] Express re-implementation complete: S9b ✓, S11b ✓
- [ ] Architecture portability proven across 3 stacks
- [ ] Three paid products live
- [ ] 45+ YouTube videos total
- [ ] Third paid product: "Clean Architecture with React Native" ebook ($29)

---

## Phase 5: Scale & Authority (May–Sep 2027)

### Goals

- $3,000+/month passive income
- 10,000+ YouTube subscribers
- All tracks complete — foundations, web (Meteor + Express), mobile — all series published
- Launch cohort-based course
- Speaking engagements / podcast guest spots

### April–May 2027 — Advanced Patterns + Remaining Content

| Week | Topic                                                                  |
| ---- | ---------------------------------------------------------------------- |
| W1   | "CQRS: Separate Reads from Writes"                                     |
| W2   | "Microservices vs Monolith — The Real Answer"                          |
| W3   | "Design Patterns That Actually Matter" (Strategy, Observer, Factory)   |
| W4   | "System Design: How to Think About Scale"                              |
| W5   | S5E3-E6 + S6E3-E5 (remaining testing + AI episodes)                    |
| W6   | S7E4-E5 + S9E8 (remaining mobile deployment + stack migration)         |
| W7   | "My Full Development Workflow" (tools, AI copilot, process)            |
| W8   | Cohort-based course launch: "Build & Ship a Production App" ($299-499) |

### June–September 2027 — Scale & Automate

- Hire editor for YouTube
- Repurpose content into blog + newsletter automatically
- Launch premium community tier ($29/month)
- Weekly pre-recorded coding sessions (faceless, AI-narrated)
- Begin advanced topics: Event-Driven Architecture, System Design interview prep

---

## Evergreen Content Pillars

These topics never go out of date. Every piece of content maps to one:

| #   | Pillar                          | Why Evergreen                                           |
| --- | ------------------------------- | ------------------------------------------------------- |
| 1   | **SOLID Principles**            | Unchanged since 2000, applies to every language         |
| 2   | **Domain-Driven Design**        | Business modeling is timeless                           |
| 3   | **Clean Architecture**          | Layer separation never goes out of style                |
| 4   | **Design Patterns**             | GoF patterns still relevant 30 years later              |
| 5   | **Testing Strategy**            | Testing philosophy outlives any framework               |
| 6   | **System Design**               | Scale thinking is framework-agnostic                    |
| 7   | **AI-Augmented Development**    | Growing field, architectural patterns emerging now      |
| 8   | **Offline-First / Sync**        | Mobile reality that never changes                       |
| 9   | **Docker & Containers**         | Infrastructure standard for the foreseeable future      |
| 10  | **Cloud Deployment**            | Serverless containers are the direction of the industry |
| 11  | **Full-Stack Web Architecture** | Server-side Clean Architecture is framework-agnostic    |

---

## Content Repurposing Pipeline

```
YouTube Video (15-25 min)
    ├── YouTube Short (30-60 sec key insight)
    ├── Twitter/X Thread (5-7 tweets)
    ├── LinkedIn Article (800-1200 words)
    ├── Blog Post (SEO-optimized)
    ├── Instagram Carousel (5-8 slides)
    └── Newsletter Issue (weekly digest)
```

Every video produces 5-6 pieces of content across platforms.
