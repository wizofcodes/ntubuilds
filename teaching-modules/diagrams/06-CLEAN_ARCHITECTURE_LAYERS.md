# Diagram 06: Clean Architecture Layers

> **Use in:** Series 3, Episodes 1-5 — "Clean Architecture" series
> **Purpose:** Show the 4-layer architecture with dependency direction. Every layer explained with ShelfLife examples.

---

## Layer 1: SEE IT — The Onion Analogy

> 🎬 REVEAL: Show the onion from inside out. Each ring revealed one at a time.

```
THE ONION RULE: Dependencies point INWARD. Never outward.

            ┌──────────────────────────────────────────────────┐
            │           INFRASTRUCTURE (outermost)              │
            │   MongoDB, WatermelonDB, PostgreSQL, APIs         │
            │                                                   │
            │      ┌──────────────────────────────────────┐    │
            │      │         PRESENTATION                  │    │
            │      │   React components, screens, stores   │    │
            │      │                                       │    │
            │      │    ┌──────────────────────────────┐   │    │
            │      │    │       APPLICATION             │   │    │
            │      │    │   Use cases, DTOs, mappers    │   │    │
            │      │    │                               │   │    │
            │      │    │   ┌──────────────────────┐   │   │    │
            │      │    │   │       DOMAIN          │   │   │    │
            │      │    │   │   Entities, VOs,      │   │   │    │
            │      │    │   │   interfaces,         │   │   │    │
            │      │    │   │   domain services     │   │   │    │
            │      │    │   │                       │   │   │    │
            │      │    │   │   ZERO dependencies   │   │   │    │
            │      │    │   └──────────────────────┘   │   │    │
            │      │    └──────────────────────────────┘   │    │
            │      └──────────────────────────────────────┘    │
            └──────────────────────────────────────────────────┘

         OUTER layers know about INNER layers. ✅
         INNER layers know NOTHING about OUTER layers. ✅
         DOMAIN is the core. It has ZERO imports from anything else.
```

**Narration:**

> "Picture an onion. The centre is the domain — your business rules. Each layer wraps around it. The critical rule: dependencies only point inward. The domain doesn't know React exists. The domain doesn't know MongoDB exists. The domain only knows about itself. Everything else is a plugin."

---

## Layer 2: NAME IT — Each Layer's Job

> 🎬 REVEAL: Show the Mermaid diagram. Walk through each layer from inside out.

```mermaid
flowchart TB
    subgraph DOMAIN["🟡 DOMAIN LAYER"]
        direction TB
        E["Entities<br/><em>Item, Shelf</em>"]
        VO["Value Objects<br/><em>ExpiryDate, Category,<br/>ReminderPolicy</em>"]
        RI["Repository Interfaces<br/><em>IItemRepository<br/>IShelfRepository</em>"]
        DS["Domain Services<br/><em>IReminderService</em>"]
        DE["Domain Errors<br/><em>ItemNotFound,<br/>InvalidExpiryDate</em>"]
    end

    subgraph APPLICATION["🔵 APPLICATION LAYER"]
        direction TB
        UC["Use Cases<br/><em>CreateItemUseCase<br/>GetExpiringItemsUseCase<br/>UpdateExpiryUseCase</em>"]
        DTO["DTOs<br/><em>CreateItemDTO<br/>ItemResponseDTO</em>"]
        MP["Mappers<br/><em>ItemMapper</em>"]
    end

    subgraph PRESENTATION["🟢 PRESENTATION LAYER"]
        direction TB
        SC["Screens / Pages<br/><em>ShelfScreen<br/>AddItemScreen</em>"]
        ST["Stores<br/><em>itemStore<br/>shelfStore</em>"]
        CO["Components<br/><em>ItemCard, ShelfList<br/>ExpiryBadge</em>"]
        HK["Custom Hooks<br/><em>useCreateItem<br/>useExpiringItems</em>"]
    end

    subgraph INFRASTRUCTURE["🔴 INFRASTRUCTURE LAYER"]
        direction TB
        IM["Repository Implementations<br/><em>MongoItemRepository<br/>WatermelonItemRepository<br/>PostgresItemRepository</em>"]
        API["API / Network<br/><em>HTTP clients,<br/>Supabase SDK</em>"]
        DB["Database Config<br/><em>MongoDB connection,<br/>WatermelonDB schema,<br/>PostgreSQL pool</em>"]
    end

    PRESENTATION --> APPLICATION
    APPLICATION --> DOMAIN
    INFRASTRUCTURE -.->|implements| DOMAIN

    style DOMAIN fill:#fef3c7,stroke:#f59e0b,color:#000
    style APPLICATION fill:#dbeafe,stroke:#3b82f6,color:#000
    style PRESENTATION fill:#d1fae5,stroke:#10b981,color:#000
    style INFRASTRUCTURE fill:#fee2e2,stroke:#ef4444,color:#000
```

---

## Each Layer Explained

> 🎬 REVEAL: Show one section at a time, toggling to the code examples.

### 🟡 Domain Layer — "The Business Rules"

```
WHAT:    Pure business logic. No frameworks. No databases. No UI.
DEPENDS: Nothing. Zero imports from outside this layer.
FILES:   src/domain/

Contains:
  entities/        → Item.ts, Shelf.ts (objects with identity)
  value-objects/   → ExpiryDate.ts, Category.ts, ReminderPolicy.ts
  repositories/    → IItemRepository.ts, IShelfRepository.ts (INTERFACES only)
  services/        → IReminderService.ts (interface for domain logic between aggregates)
  errors/          → ItemNotFoundError.ts, InvalidExpiryDateError.ts
```

**The test:** If you deleted React, MongoDB, and Express from your project, would the domain layer still compile? If yes — you did it right.

### 🔵 Application Layer — "The Orchestrator"

```
WHAT:    Coordinates domain objects to perform a user's task.
DEPENDS: Domain only. Calls interfaces, not implementations.
FILES:   src/application/

Contains:
  use-cases/       → CreateItemUseCase.ts, GetExpiringItemsUseCase.ts
  dtos/            → CreateItemDTO.ts, ItemResponseDTO.ts
  mappers/         → ItemMapper.ts (domain ↔ DTO conversion)

One use case = one user action:
  "Add milk to my fridge"       → CreateItemUseCase
  "What's expiring this week?"  → GetExpiringItemsUseCase
  "Update the expiry date"      → UpdateExpiryUseCase
```

### 🟢 Presentation Layer — "The UI Plugin"

```
WHAT:    React components, screens, state management. Talks to use cases.
DEPENDS: Application layer (use cases, DTOs).
FILES:   src/presentation/

Contains:
  screens/         → ShelfScreen.tsx, AddItemScreen.tsx
  components/      → ItemCard.tsx, ShelfList.tsx, ExpiryBadge.tsx
  stores/          → itemStore.ts, shelfStore.ts (Zustand)
  hooks/           → useCreateItem.ts, useExpiringItems.ts

The UI is a PLUGIN. You could swap React for Vue, or a CLI,
or a REST API, and the domain + application layers wouldn't change.
```

### 🔴 Infrastructure Layer — "The Real World"

```
WHAT:    Actual database queries, API calls, file I/O. Implements domain interfaces.
DEPENDS: Domain (implements its interfaces). Also uses external libraries.
FILES:   src/infrastructure/

Contains:
  repositories/    → MongoItemRepository.ts, WatermelonItemRepository.ts, PostgresItemRepository.ts
  database/        → connection configs, schemas, migrations
  services/        → ReminderServiceImpl.ts (actual push notification logic)
  api/             → HTTP clients, Supabase SDK wrappers

SWAPPABLE. Changing from MongoDB to PostgreSQL means changing files
in this layer ONLY. Nothing else moves.
```

---

## The Import Rule — Visual Proof

> 🎬 REVEAL: Show this as the "aha moment" — concrete file imports that prove the dependency direction.

```
FILE                                    IMPORTS FROM
────                                    ────────────

domain/entities/Item.ts                 domain/Entity.ts
                                        domain/value-objects/ExpiryDate.ts
                                        domain/value-objects/Category.ts
                                        ✅ Only domain imports!

application/use-cases/CreateItem.ts     domain/entities/Item.ts
                                        domain/repositories/IItemRepository.ts
                                        application/dtos/CreateItemDTO.ts
                                        ✅ Domain + own layer only!

presentation/hooks/useCreateItem.ts     application/use-cases/CreateItem.ts
                                        application/dtos/CreateItemDTO.ts
                                        ✅ Application + own layer only!

infrastructure/MongoItemRepository.ts   domain/repositories/IItemRepository.ts
                                        domain/entities/Item.ts
                                        meteor/mongo  (external library)
                                        ✅ Domain + external libs only!

❌ NEVER: domain/ importing from infrastructure/
❌ NEVER: domain/ importing from presentation/
❌ NEVER: application/ importing from infrastructure/
```

---

## Layer 3: CODE IT — Directory Structure

> 🎬 REVEAL: Show this as the final "here's what it looks like on disk" view.

```
src/
├── domain/                          🟡 ZERO external dependencies
│   ├── entities/
│   │   ├── Entity.ts                   base class
│   │   ├── Item.ts                     aggregate root
│   │   └── Shelf.ts                    aggregate root
│   ├── value-objects/
│   │   ├── ValueObject.ts              base class
│   │   ├── ExpiryDate.ts
│   │   ├── Category.ts
│   │   └── ReminderPolicy.ts
│   ├── repositories/
│   │   ├── IItemRepository.ts          interface
│   │   └── IShelfRepository.ts         interface
│   ├── services/
│   │   └── IReminderService.ts         interface
│   └── errors/
│       ├── ItemNotFoundError.ts
│       └── InvalidExpiryDateError.ts
│
├── application/                     🔵 depends on domain only
│   ├── use-cases/
│   │   ├── CreateItemUseCase.ts
│   │   ├── GetExpiringItemsUseCase.ts
│   │   ├── UpdateExpiryUseCase.ts
│   │   └── DeleteItemUseCase.ts
│   ├── dtos/
│   │   ├── CreateItemDTO.ts
│   │   └── ItemResponseDTO.ts
│   └── mappers/
│       └── ItemMapper.ts
│
├── presentation/                    🟢 depends on application
│   ├── screens/
│   │   ├── ShelfScreen.tsx
│   │   └── AddItemScreen.tsx
│   ├── components/
│   │   ├── ItemCard.tsx
│   │   ├── ShelfList.tsx
│   │   └── ExpiryBadge.tsx
│   ├── stores/
│   │   ├── itemStore.ts
│   │   └── shelfStore.ts
│   └── hooks/
│       ├── useCreateItem.ts
│       └── useExpiringItems.ts
│
└── infrastructure/                  🔴 implements domain interfaces
    ├── repositories/
    │   ├── MongoItemRepository.ts
    │   ├── WatermelonItemRepository.ts
    │   └── PostgresItemRepository.ts
    ├── database/
    │   ├── mongo-connection.ts
    │   ├── watermelon-schema.ts
    │   └── postgres-pool.ts
    └── services/
        └── ReminderServiceImpl.ts
```

**Narration:**

> "Four folders. Four layers. Every file knows exactly where it belongs. The domain folder has zero imports from React, MongoDB, Express, or WatermelonDB. The application folder imports from domain only. The presentation imports from application. And infrastructure implements what the domain defines. If you follow this structure, your project can grow to 500 files and the architecture still holds."
