# PROJECT_NAME — Project SAD & TRD

**Version:** 1.0 | **Date:** 11 April 2026 | **Author:** AI and Mukudzei Mangena (@ntubuilds)  
**Framework:** Rapid MVP Framework v3.0 | **Phase:** ☐0 ☐1 ☐2 ☐3 ☐4 ☐5 ☐6 ☐7

> Tick the box above as each phase completes. This is your live build tracker.
> The AI reads this document before every coding session. It is the AI's contract.

---

## Table of Contents

1. [Product Summary](#1-product-summary)
2. [Domain Model](#2-domain-model)
3. [Application Architecture](#3-application-architecture)
4. [Infrastructure Architecture](#4-infrastructure-architecture)
5. [Requirements by Feature](#5-requirements-by-feature)
6. [Data Sources](#6-data-sources)
7. [UI & UX Requirements](#7-ui--ux-requirements)
8. [Security Requirements](#8-security-requirements)
9. [Performance Requirements](#9-performance-requirements)
10. [Deployment Architecture](#10-deployment-architecture)
11. [Risks](#11-risks)
12. [Implementation Plan](#12-implementation-plan)

---

## 1. Product Summary

### What It Is

> One paragraph. What is this product? Who is it for? What problem does it solve?

### MVP Scope (ship in N days, budget constraints)

> Bullet list of what's IN scope for the MVP. Be specific.  
> Separate bullet list of what's OUT of scope (future versions).

### Revenue Path (if applicable)

> How does this eventually make money? Even if it's free now.

### Tech Stack

Exact Rapid MVP Framework stack — Meteor 3.x + React 18 + MongoDB, Clean Architecture, Docker + GCP Cloud Run. External services: [list free-tier APIs/services you'll use].

---

## 2. Domain Model

> This section is the AI's primary contract for Phase 1. Every entity, value object, business rule, and repository interface must be defined here. If it's not here, the AI should not create it.

### 2.1 Ubiquitous Language

> | Term      | Definition                    |
> | --------- | ----------------------------- |
> | **TermA** | What this means in the domain |
> | **TermB** | What this means in the domain |

### 2.2 Entities & Value Objects

> For each entity, define:
>
> - Class name and whether it's an aggregate root
> - All properties with types
> - Business methods and what they do
> - Domain events raised
>
> For each value object:
>
> - Immutability constraint
> - Validation rules
> - Factory method

```javascript
// Example — replace with your actual entities
class EntityName extends AggregateRoot {
  id:           string;
  name:         string;
  status:       'active' | 'archived';
  createdAt:    Date;

  static create(props): EntityName   // validates, raises EntityCreated event
  archive(): void                    // raises EntityArchived event
}
```

### 2.3 Business Rules

> Number every business rule. These become test cases.

```
BR-001: [Rule description]
BR-002: [Rule description]
BR-003: [Rule description]
```

### 2.4 Domain Events

```
EntityCreated     → triggers [what]
EntityUpdated     → triggers [what]
```

### 2.5 Repository Interfaces

> Define the contract. No implementation details. No MongoDB.

```javascript
export class IEntityNameRepository {
  findById(id): Promise<EntityName>
  findAll(): Promise<EntityName[]>
  save(entity): Promise<void>
  delete(id): Promise<void>
}
```

---

## 3. Application Architecture

### 3.1 Use Cases

> One row per use case. This drives Phase 3.

| Use Case                | Trigger                | Description                            |
| ----------------------- | ---------------------- | -------------------------------------- |
| `CreateEntityUseCase`   | Meteor method          | Validates input, creates entity, saves |
| `GetAllEntitiesUseCase` | Publication (reactive) | Returns all entities for current user  |

### 3.2 Application Services (Facades)

> Optional. Group related use cases behind a facade if it simplifies the API layer.

### 3.3 DTOs

> Request/response contracts. What the API layer sends and receives.

### 3.4 ApplicationContext (DI)

```javascript
export const createContext = () => ({
  entityRepo: new MongoEntityNameRepository(),
  externalService:
    process.env.USE_MOCK_DATA === "true"
      ? new MockServiceAdapter()
      : new RealServiceAdapter(process.env.API_KEY),
});
```

---

## 4. Infrastructure Architecture

### 4.1 MongoDB Collections & Indexes

```javascript
// collection_name
db.collection_name.createIndex({ field: 1 });
```

### 4.2 External Adapters

> For each external service: what it does, rate limits, fallback strategy.

### 4.3 Stub Adapters

> For each external service: what the mock returns for dev/test.

---

## 5. Requirements by Feature

> Group requirements by feature area. Each requirement needs:
>
> - Clear description of what happens
> - Acceptance criteria (checkboxes — these become your QA checklist)
> - Which business rules apply (BR-XXX)

### FEAT-001: [Feature Name]

**Requirements:**

- Bullet list of what this feature does

**Acceptance Criteria:**

- [ ] Criterion 1
- [ ] Criterion 2

**Business Rules:** BR-XXX, BR-YYY

---

## 6. Data Sources

> For each external data source:
>
> - What API/service
> - Free tier limits
> - Endpoints used
> - Caching strategy
> - Fallback when down

---

## 7. UI & UX Requirements

### 7.1 Layout & Navigation

> Describe the app's page structure, navigation, and layout patterns.

### 7.2 Pages

> For each page: what it shows, what data it subscribes to, what actions it allows.

### 7.3 Component Patterns

> Any project-specific UI components (reusable widgets, card layouts, etc.)

---

## 8. Security Requirements

> Authentication method, authorization rules, rate limiting, data protection.

---

## 9. Performance Requirements

| Action    | Target | Method |
| --------- | ------ | ------ |
| Page load | < Xms  | [How]  |
| [Action]  | < Xs   | [How]  |

---

## 10. Deployment Architecture

> Project-specific values for deploy.sh and gcp-setup.sh.

```bash
GCP_PROJECT_ID=project-name-XXXX
GCP_REGION=us-east1
GCP_SERVICE_NAME=project-app
DB_NAME=projectname
```

**Required secrets in Secret Manager:**

| Secret Name              | Value                           |
| ------------------------ | ------------------------------- |
| `project-mongo-url`      | MongoDB Atlas connection string |
| `project-session-secret` | `openssl rand -hex 32`          |

---

## 11. Risks

| Risk     | Impact       | Probability  | Mitigation       |
| -------- | ------------ | ------------ | ---------------- |
| [Risk 1] | High/Med/Low | High/Med/Low | [What you'll do] |

---

## 12. Implementation Plan

### N-Day Launch Plan

| Day   | What you build                        | Done when                        |
| ----- | ------------------------------------- | -------------------------------- |
| **1** | Phase 0 + Phase 1 (shell + domain)    | `meteor run`, domain tests green |
| **2** | Phase 2 + Phase 3 (infra + use cases) | Mapper + use-case tests green    |
| **3** | Phase 4 + Phase 5 (API + UI)          | Pages render, data flows         |
| **4** | Phase 6 (real services)               | Real APIs connected              |
| **5** | Phase 7 (deploy + launch)             | Live on Cloud Run                |

### Phase 1 Starter Prompt

> Copy-paste this to AI to start Phase 1:

```
Read docs/PROJECT_SAD_TRD.md §2 (Domain Model).
Using FRAMEWORK.md §2 (Architecture Principles) and §3 (Directory Structure),
scaffold the domain layer:
- All entities listed in §2 with business rules and domain events
- All value objects with validation
- Repository interfaces for each aggregate root
- Shared Guard, Entity base, AggregateRoot base, DomainError
- Barrel files for clean imports
- Unit tests for all business rules (BR-001 through BR-XXX)
Zero infrastructure imports. Relative .js paths throughout.
```

---

_Phase counter at top of this document is your live tracker. Tick each box as phases complete and commit._
