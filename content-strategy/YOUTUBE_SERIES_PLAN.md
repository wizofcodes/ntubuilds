# YouTube Series Overview

> 12 planned series covering foundations through deployment across mobile and web platforms. Each series is self-contained but builds on previous ones.

---

## Series Map & Execution Order

```
                    ┌── FOUNDATIONS (Phase 1: Apr–Jun 2026) ────────────────────┐
S1: Software Design │  S1-S3 teach principles using ShelfLife domain model     │
S2: Domain-Driven   │  S8: Docker interleaved for immediate practical value    │
S3: Clean Arch      │                                                          │
S8: Docker (intro)  └──────────────────────────────────────────────────────────┘
                    ┌── WEB: METEOR (Phase 2: Jul–Sep 2026) ───────────────────┐
                    │  First full-stack build: Meteor.js + React + Docker      │
                    │  S8:  Docker (continued)                                 │
                    │  S9:  Web App Architecture (Meteor.js)                   │
                    │  S10: React Frontend Architecture                        │
                    │  S11: Production Web Patterns                            │
                    │  S12: GCP Cloud Run Deployment                           │
                    └──────────────────────────────────────────────────────────┘
                    ┌── MOBILE (Phase 3: Oct 2026 – Jan 2027) ─────────────────┐
                    │  Same domain, React Native + Expo                        │
                    │  S4: Mobile Architecture in Practice                     │
                    │  S5: Testing Strategies                                  │
                    │  S6: AI Integration Patterns                             │
                    │  S7: Mobile Deployment & DevOps                          │
                    └──────────────────────────────────────────────────────────┘
                    ┌── WEB: EXPRESS (Phase 4: Feb–Apr 2027) ──────────────────┐
                    │  Swap Meteor for Express + PostgreSQL — same domain      │
                    │  S9b: Express + PostgreSQL (re-implementation)           │
                    │  S11b: Production Patterns (Express variant)             │
                    │  Proves architecture portability across 3 stacks         │
                    └──────────────────────────────────────────────────────────┘
```

> **S1-S3** are shared foundations using ShelfLife's domain model. S8 (Docker) is interleaved with S1-S3 in Phase 1 for immediate practical value. The web Meteor track comes first (your live deployed apps), then mobile, then Express to prove stack portability. See [WEB_YOUTUBE_SERIES_PLAN.md](WEB_YOUTUBE_SERIES_PLAN.md) for full web track episode listings.

---

## Series 1: Software Design Foundations

**Episodes:** 6 | **Duration:** 10-20 min each | **Quarter:** Q2 2026

| #   | Title                                             | Key Concepts                         | Case Study Code                   |
| --- | ------------------------------------------------- | ------------------------------------ | --------------------------------- |
| 1   | Software Design Principles Every Dev Needs        | SOLID overview, DRY, KISS, YAGNI     | —                                 |
| 2   | Single Responsibility: One Job, One Class         | SRP, cohesion, examples of violation | `Item.ts` entity                  |
| 3   | Dependency Inversion: The Most Powerful Principle | DIP, abstractions, interfaces        | `IItemRepository` interface       |
| 4   | Separation of Concerns: Draw the Lines Right      | Layering, modularity                 | ShelfLife folder structure        |
| 5   | Interface Segregation in Practice                 | ISP, small interfaces                | `interfaces.ts` service contracts |
| 6   | When Principles Conflict: Making Tradeoffs        | Pragmatism, over-engineering         | Real refactoring examples         |

**Viewer outcome:** Understands why the principles exist and can identify violations in their own code.

---

## Series 2: Domain-Driven Design

**Episodes:** 8 | **Duration:** 12-25 min each | **Quarter:** Q2 2026

| #   | Title                                            | Key Concepts                                            | Case Study Code                                     |
| --- | ------------------------------------------------ | ------------------------------------------------------- | --------------------------------------------------- |
| 1   | DDD in 20 Minutes: The Big Picture               | Ubiquitous language, bounded contexts, strategic design | —                                                   |
| 2   | Entities: Objects with Identity                  | Entity base class, identity, lifecycle                  | `Entity.ts`, `Item.ts`                              |
| 3   | Value Objects: Immutability That Makes Sense     | Value semantics, validation, immutability               | `ExpiryDate.ts`, `Category.ts`, `ReminderPolicy.ts` |
| 4   | Aggregate Roots: Protecting Business Rules       | Invariants, consistency boundaries                      | `Item` as aggregate root                            |
| 5   | Repository Pattern: Your Data Access Contract    | Abstraction over persistence, interface                 | `IItemRepository.ts`                                |
| 6   | Domain Services: Logic Between Aggregates        | When entities aren't enough                             | `IReminderService`                                  |
| 7   | Domain Errors: Failing with Meaning              | Custom error types, Result pattern                      | `DomainError.ts`                                    |
| 8   | Putting It All Together: A Complete Domain Model | Full walkthrough                                        | ShelfLife domain layer                              |

**Viewer outcome:** Can design a domain model for any application with proper entities, value objects, and repositories.

---

## Series 3: Clean Architecture

**Episodes:** 8 | **Duration:** 15-25 min each | **Quarter:** Q2-Q3 2026

| #   | Title                                            | Key Concepts                                     | Case Study Code              |
| --- | ------------------------------------------------ | ------------------------------------------------ | ---------------------------- |
| 1   | Clean Architecture in 20 Minutes                 | Layers, dependency rule, overview                | Architecture diagram         |
| 2   | The Domain Layer: Zero Dependencies              | Pure business logic, no frameworks               | `src/domain/`                |
| 3   | The Application Layer: Orchestrating Use Cases   | Use cases, DTOs, input/output                    | `src/application/use-cases/` |
| 4   | The Infrastructure Layer: Talking to the Outside | Adapters, implementations, persistence           | `src/infrastructure/`        |
| 5   | The Presentation Layer: UI as a Plugin           | Screens, stores, components                      | `src/presentation/`          |
| 6   | Dependency Injection Without a Framework         | Manual DI, composition root                      | `DependencyProvider.tsx`     |
| 7   | DTOs and Mappers: Crossing Layer Boundaries      | Data transformation, keeping layers clean        | `src/application/dtos/`      |
| 8   | Clean Architecture: Common Mistakes              | Over-abstraction, leaky abstractions, pragmatism | Real refactoring             |

**Viewer outcome:** Can structure any application using Clean Architecture layers with proper dependency direction.

---

## Series 4: Mobile Architecture in Practice

**Episodes:** 8 | **Duration:** 15-30 min each | **Quarter:** Q3 2026

| #   | Title                                         | Key Concepts                              | Case Study Code                           |
| --- | --------------------------------------------- | ----------------------------------------- | ----------------------------------------- |
| 1   | Mobile App Architecture That Scales           | Why mobile needs architecture, challenges | ShelfLife overview                        |
| 2   | State Management Done Right                   | Zustand, stores, separation from domain   | `itemStore.ts`, `shelfStore.ts`           |
| 3   | Offline-First: WatermelonDB + Clean Arch      | Local-first, SQLite, WatermelonDB adapter | `WatermelonItemRepository.ts`             |
| 4   | Sync Architecture: Local → Cloud              | Conflict resolution, queue-based sync     | `SyncService.ts`, `UploadQueueService.ts` |
| 5   | Network-Aware UI: Handling Connectivity       | NetInfo, retry logic, user feedback       | `useNetwork.ts`, `SyncStatusBar.tsx`      |
| 6   | Navigation Architecture: Type-Safe Routing    | Stack navigators, deep linking            | `RootNavigator.tsx`                       |
| 7   | Custom Hooks as Use Case Adapters             | Connecting use cases to React             | `useCreateItem.ts`, `useSetReminder.ts`   |
| 8   | Performance: Lazy Loading, Memoization, Lists | FlatList optimization, React.memo         | Real performance fixes                    |

**Viewer outcome:** Can build a production mobile app with offline support, proper state management, and clean navigation.

---

## Series 5: Testing Strategies

**Episodes:** 6 | **Duration:** 12-20 min each | **Quarter:** Q3 2026

| #   | Title                                        | Key Concepts                            | Case Study Code                              |
| --- | -------------------------------------------- | --------------------------------------- | -------------------------------------------- |
| 1   | Testing Strategy: What, When, and Why        | Testing pyramid, ROI, what not to test  | Overview of test suite                       |
| 2   | Unit Testing Domain Logic                    | Pure function testing, edge cases       | `Item.test.ts`, `ExpiryDate.test.ts`         |
| 3   | Testing Value Objects: Validation & Equality | Boundary conditions, invalid state      | `Category.test.ts`, `ReminderPolicy.test.ts` |
| 4   | Testing Use Cases with Mocks                 | Mock repositories, dependency injection | Use case test files                          |
| 5   | Testing Stores and State Management          | Zustand store testing, async actions    | `itemStore.test.ts`                          |
| 6   | Integration Tests: Putting It All Together   | Repository implementations, services    | Infrastructure test files                    |

**Viewer outcome:** Can write meaningful tests at every layer and achieve high coverage without testing implementation details.

---

## Series 6: AI Integration Patterns

**Episodes:** 5 | **Duration:** 15-25 min each | **Quarter:** Q3-Q4 2026

| #   | Title                                           | Key Concepts                                | Case Study Code          |
| --- | ----------------------------------------------- | ------------------------------------------- | ------------------------ |
| 1   | Adding AI to Your App: Architecture First       | Where AI fits in Clean Architecture         | Service interfaces       |
| 2   | OpenAI API: Sentiment Analysis in Practice      | Prompt engineering, response parsing        | `AIAnalysisService`      |
| 3   | Voice-to-Text: Audio Transcription Architecture | File handling, async processing             | `useRecordVoice.ts`      |
| 4   | Image Analysis: Vision API Integration          | Camera capture, image upload pipeline       | `useCaptureImage.ts`     |
| 5   | AI as a Domain Service: Keeping It Clean        | Abstraction, testing AI features, fallbacks | Interface + mock pattern |

**Viewer outcome:** Can integrate AI features into any app without coupling their architecture to a specific AI provider.

---

## Series 7: Deployment & DevOps

**Episodes:** 5 | **Duration:** 12-20 min each | **Quarter:** Q4 2026

| #   | Title                                      | Key Concepts                               | Case Study Code          |
| --- | ------------------------------------------ | ------------------------------------------ | ------------------------ |
| 1   | From Code to App Store: The Full Pipeline  | EAS Build, app signing, store requirements | `eas.json`, `app.json`   |
| 2   | CI/CD for Mobile: Automated Builds         | GitHub Actions, EAS Submit                 | CI config                |
| 3   | Environment Management: Dev, Staging, Prod | .env files, build profiles, feature flags  | `.env` + EAS profiles    |
| 4   | Backend Infrastructure: Supabase Setup     | Auth, database, storage, RLS               | `supabase-migration.sql` |
| 5   | Monitoring & Error Tracking in Production  | Sentry, analytics, crash reporting         | Integration code         |

**Viewer outcome:** Can deploy a mobile app through CI/CD with proper environment management and monitoring.

---

## Cross-Series Episode Ideas (Bonus Content)

| Title                                              | Format               | When      |
| -------------------------------------------------- | -------------------- | --------- |
| "My Full Dev Setup & Workflow"                     | Screen walkthrough   | After S1  |
| "Code Review: Viewer's Architecture"               | Community engagement | Monthly   |
| "Refactoring Legacy Code to Clean Architecture"    | Pre-recorded coding  | After S3  |
| "Architecture Decision Records: Document Your Why" | Process              | After S4  |
| "Building the Same App in 3 Architectures"         | Comparison           | After S5  |
| "Your Architecture Questions Answered"             | Community Q&A        | Quarterly |

---

## Production Notes

**Recording setup (faceless):**

- OBS Studio for silent screen capture (mic disabled during recording)
- VS Code with large font (18px+) and minimal distractions
- Terminal visible for running tests
- Split screen: code left, diagram right when explaining concepts
- AI voice narration added in post-production via VoxCPM

**Editing guidelines:**

- Record screen silently, generate AI voice narration from script
- Align voice .wav files to screen footage in Kdenlive
- Add text overlays for key terms and concept callouts
- Add chapter timestamps in description
- Code zoom-ins for important snippets
- Animated diagrams for architecture concepts (Excalidraw or Mermaid)
- Background music: Lo-fi at ~10% volume during coding sections

**Thumbnail playbook (faceless):**

- Bold text + code screenshot + concept icon/diagram
- 3 colors max per thumbnail
- Consistent brand treatment (logo watermark, font)
- No face — use code visuals, architecture diagrams, or branded text
- A/B test with vidIQ (when available)
