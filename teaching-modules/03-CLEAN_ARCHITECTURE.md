# Module 03: Clean Architecture

> **Evergreen rating:** ★★★★★ — The dependency rule and layer separation apply to every system, every language, forever.

---

## Why This Module Matters

Clean Architecture makes your codebase resistant to change. Frameworks die, databases get replaced, UI trends shift — but business logic stays. If your architecture lets you swap any outer layer without touching the core, you've won.

---

## Core Concepts to Teach

### 1. The Dependency Rule

- Source code dependencies must point INWARD only
- Inner layers know NOTHING about outer layers
- The domain doesn't know about React, WatermelonDB, Supabase, or Zustand
- This is the ONE rule. Everything else follows from it.

```
┌──────────────────────────────────────────────┐
│  Presentation (UI, Screens, Components)      │
│  ┌──────────────────────────────────────┐    │
│  │  Infrastructure (DB, API, Services)  │    │
│  │  ┌──────────────────────────────┐    │    │
│  │  │  Application (Use Cases)     │    │    │
│  │  │  ┌──────────────────────┐    │    │    │
│  │  │  │  Domain (Entities)   │    │    │    │
│  │  │  │  (INNERMOST LAYER)   │    │    │    │
│  │  │  └──────────────────────┘    │    │    │
│  │  └──────────────────────────────┘    │    │
│  └──────────────────────────────────────┘    │
└──────────────────────────────────────────────┘
        Dependencies point INWARD →
```

### 2. The Four Layers

**Domain Layer** (`src/domain/`)

- Entities, Value Objects, Repository interfaces, Domain services
- Zero external dependencies — pure TypeScript
- ShelfLife: `Item`, `Shelf`, `ExpiryDate`, `Category`, `ReminderPolicy`, `IItemRepository`
- Test: Unit tests, no mocks needed

**Application Layer** (`src/application/`)

- Use cases (one class per business operation)
- DTOs for input/output
- Depends on domain only
- ShelfLife: `AddItemUseCase`, `GetExpiringItemsUseCase`, `ScanReceiptUseCase`
- Test: Mock the repositories, test the orchestration

**Infrastructure Layer** (`src/infrastructure/`)

- Database implementations, API clients, external services
- Implements domain interfaces
- ShelfLife: `MeteorItemRepository`, `InMemoryItemRepository`, `OpenAIScanService`
- Test: Integration tests with real (or in-memory) databases

**Presentation Layer** (`src/presentation/`)

- UI components, screens, navigation, stores
- Knows about application layer (use cases) but not infrastructure
- ShelfLife: `DashboardPage`, `itemStore`, `ShelfDetailPage`
- Test: Component tests, store tests

### 3. Use Cases

- One class per business operation
- Takes input DTO, returns output DTO
- Orchestrates domain objects and repository calls
- ShelfLife example:

  ```typescript
  class AddItemUseCase {
    constructor(private itemRepo: IItemRepository) {} // depends on interface

    async execute(input: AddItemInput): Promise<ItemDTO> {
      const expiry = input.expiryDate ? ExpiryDate.create(input.expiryDate) : null; // domain validation
      const item = Item.create({ name: input.name, expiry, ... });                  // domain creation
      await this.itemRepo.save(item);                                               // persistence via interface
      return ItemMapper.toDTO(item);
    }
  }
  ```

### 4. DTOs (Data Transfer Objects)

- Plain objects for passing data across layer boundaries
- No behavior, no validation (that's the domain's job)
- ShelfLife: `AddItemInput`, `ItemDTO`, `DashboardDTO`
- Why: Prevents leaking domain internals to the presentation

### 5. Dependency Injection (Manual)

- Wire dependencies at the composition root
- No framework needed for most apps
- ShelfLife example: `DependencyProvider.tsx` creates all repositories, use cases, and stores, then provides them via React Context
  ```typescript
  // Composition Root
  const itemRepo = isMeteor
    ? new MeteorItemRepository(collection)
    : new InMemoryItemRepository();
  const addItem = new AddItemUseCase(itemRepo);
  ```

### 6. The Screaming Architecture

- Your folder structure should SCREAM the business domain
- `src/domain/entities/Item.ts` tells you this app is about Items
- NOT `src/models/`, `src/utils/`, `src/helpers/`

---

## Lesson Structure (Video Script Outline)

### Episode 1: "Clean Architecture in 20 Minutes" (20 min)

```
0:00 - Hook: "What if you could replace your database in 30 minutes?"
0:30 - The problem: framework-dependent code
2:00 - The dependency rule (ONE rule to rule them all)
4:00 - The four layers (concentric circles diagram)
7:00 - Tour of ShelfLife folder structure
10:00 - Trace a feature through all 4 layers
14:00 - "How is this different from MVC / MVVM?"
17:00 - Benefits: testability, flexibility, team scalability
19:00 - CTA: "Next: Building the domain layer from scratch"
```

### Episode 2: "The Domain Layer: Zero Dependencies" (20 min)

```
Show the entire src/domain/ folder.
Live-code an Entity, Value Object, and Repository interface.
Run tests — no mocking needed because no dependencies.
Key insight: "If you can test it without setup, your domain is clean."
```

### Episode 3: "The Application Layer: Use Cases" (18 min)

```
Live-code AddItemUseCase.
Show how it depends only on IItemRepository (interface).
Create input/output DTOs.
Mock the repo in tests — show how easy it is.
Key insight: "Use cases are the story of your application."
```

### Episode 4: "The Infrastructure Layer: Implementations" (20 min)

```
Live-code MeteorItemRepository implementing IItemRepository.
Then live-code InMemoryItemRepository — same interface, different storage.
Swap one for the other — nothing else changes.
Key insight: "The domain told infrastructure what it needs, not the other way around."
```

### Episode 5: "The Presentation Layer: UI as a Plugin" (18 min)

```
Build a Zustand store that calls use cases.
Build a screen that uses the store.
Show: the screen knows NOTHING about the database.
Key insight: "Your UI is a delivery mechanism, not the application."
```

---

## Key Diagrams to Create

1. **Concentric circles** — 4 layers with dependency arrows pointing inward
2. **Feature trace** — "Create Stream" flowing through all 4 layers
3. **Dependency graph** — What depends on what (arrows diagram)
4. **Before/After** — Spaghetti code vs Clean Architecture (same feature)
5. **Folder structure** — Side-by-side: typical React project vs Clean Architecture project

---

## Common Objections (Address These)

| Objection                             | Response                                                          |
| ------------------------------------- | ----------------------------------------------------------------- |
| "Too many files"                      | Each file has ONE job. Easy to find, easy to test.                |
| "Over-engineering for small projects" | Start with 2 layers (domain + everything else). Grow as needed.   |
| "My use cases are just pass-through"  | That's fine — they'll grow. The boundary still protects you.      |
| "DTOs are just copies of entities"    | Yes, intentionally. Entities can change without breaking the API. |

---

## Recommended Reading

- _Clean Architecture_ by Robert C. Martin
- _Hexagonal Architecture_ by Alistair Cockburn (original article)
- _Get Your Hands Dirty on Clean Architecture_ by Tom Hombergs (practical)
