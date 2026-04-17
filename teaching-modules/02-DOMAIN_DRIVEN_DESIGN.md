# Module 02: Domain-Driven Design

> **Evergreen rating:** ★★★★★ — DDD concepts from 2003 still define how the best teams model software.

---

## Why This Module Matters

DDD teaches you to model the PROBLEM before writing code. Most developers jump to databases and APIs first. DDD says: understand the business domain, then let the code reflect it. This skill transfers to any language, any project, any decade.

---

## Core Concepts to Teach

### 1. Ubiquitous Language

- The entire team (devs, product, design) uses the same terms
- ShelfLife example: An "Item" is something the user owns that may expire (not a "product", "entry", or "record"). An "ExpiryDate" is the date it expires. A "Shelf" is a logical grouping by location. These terms appear everywhere — code, UI, docs.
- Teaching angle: Show how naming confusion causes bugs

### 2. Bounded Contexts

- Different parts of the system have different models of the same concept
- ShelfLife example: In the domain, an Item is an entity with business rules. In the presentation, it's a UI model with display properties. In MongoDB, it's a document with fields.
- Teaching angle: "A Customer in billing is NOT the same as a Customer in shipping"

### 3. Entities

- Objects defined by their identity, not their attributes
- Two entities with the same data but different IDs are different
- ShelfLife example:
  ```typescript
  // Item is an Entity — identity matters
  const item1 = Item.create({
    id: "abc",
    name: "Milk",
    category: Category.FOOD,
  });
  const item2 = Item.create({
    id: "xyz",
    name: "Milk",
    category: Category.FOOD,
  });
  // item1 !== item2 (different identity, same data)
  ```
- Lifecycle: created → modified → persisted → retrieved → deleted
- Key file: `src/domain/shared/Entity.ts`

### 4. Value Objects

- Objects defined by their attributes, not identity
- Immutable — create new ones instead of modifying
- Self-validating — impossible to create an invalid one
- ShelfLife examples:

  ```typescript
  // ExpiryDate is a Value Object — value matters, not identity
  const date1 = ExpiryDate.create(new Date("2026-06-01"));
  const date2 = ExpiryDate.create(new Date("2026-06-01"));
  // date1.equals(date2) === true (same value = same object)

  // Self-validating
  Category.fromString(""); // throws! Empty category not allowed
  ReminderPolicy.custom(-1); // throws! Days must be 0-365
  ```

- Key files: `ExpiryDate.ts`, `Category.ts`, `ReminderPolicy.ts`

### 5. Aggregate Roots

- An entity that "owns" other entities and value objects
- External code only accesses the aggregate through the root
- ShelfLife example: `Item` is the aggregate root. It contains `ExpiryDate`, `Category`, `ReminderPolicy`, etc. You never save an `ExpiryDate` directly — you save an `Item`.
- Rule: One repository per aggregate root

### 6. Repositories

- Abstraction over data access
- Interface defined in domain, implementation in infrastructure
- ShelfLife example:

  ```typescript
  // Domain defines the CONTRACT
  interface IItemRepository {
    save(item: Item): Promise<void>;
    findById(id: string): Promise<Item | null>;
    findByShelf(shelfId: string): Promise<Item[]>;
    findExpiringSoon(withinDays: number): Promise<Item[]>;
    delete(id: string): Promise<void>;
  }

  // Infrastructure provides IMPLEMENTATIONS
  class MeteorItemRepository implements IItemRepository { ... }
  class InMemoryItemRepository implements IItemRepository { ... }
  ```

### 7. Domain Services

- Business logic that doesn't belong to any single entity
- ShelfLife example: `IScanService` — extracting item details from a receipt photo involves external AI, not just Item data
- Rule: If the logic spans multiple entities or requires external systems, use a domain service

### 8. Domain Errors

- Typed errors that communicate domain rule violations
- ShelfLife example: `DomainError.ts` — custom error classes like `ShelfNotFoundError`, validation failures
- Better than throwing generic `Error('something went wrong')`

---

## Lesson Structure (Video Script Outline)

### Episode 1: "DDD in 20 Minutes" (20 min)

```
0:00 - Hook: "Your code doesn't match your business? That's the bug."
0:30 - What is DDD and why it matters
2:00 - Ubiquitous Language (example: renaming things changes understanding)
5:00 - Strategic vs Tactical DDD (we focus on tactical)
7:00 - The building blocks: Entity, VO, Aggregate, Repository, Service
12:00 - ShelfLife domain walkthrough (folder tour)
17:00 - "DDD is not about the code, it's about understanding the problem"
19:00 - CTA: "Next: Entities — the backbone of your domain"
```

### Episode 2: "Entities: Objects with Identity" (15 min)

```
0:00 - Hook: "Are two users with the same name the same user?"
1:00 - What makes an Entity (identity, lifecycle, mutability)
3:00 - Build Entity base class from scratch (live code)
7:00 - Build Stream entity (live code)
11:00 - Common mistakes: anemic entities, no behavior
13:00 - When to use Entity vs Value Object (decision tree)
```

### Episode 3: "Value Objects: Immutability That Makes Sense" (18 min)

```
0:00 - Hook: "This string caused a production bug. A Value Object would have prevented it."
1:00 - What makes a Value Object (value equality, immutability, self-validation)
3:00 - Build ValueObject base class (live code)
6:00 - Build StreamText VO (live code with validation)
9:00 - Build Deadline VO (dates, comparison)
12:00 - Build AIAnalysis VO (complex structure)
15:00 - Pattern: "Make illegal states unrepresentable"
17:00 - When to extract a Value Object from a primitive
```

---

## Key Diagrams to Create

1. **DDD Building Blocks** — Entity, VO, Aggregate, Repository, Service (visual hierarchy)
2. **Aggregate Boundary** — Stream as root containing VOs (circle diagram)
3. **Repository Pattern** — Interface in domain, implementations in infrastructure (dependency arrows)
4. **Entity vs Value Object** — Decision flowchart

---

## Live Coding Exercises

1. Model a `BookOrder` aggregate with `OrderLine` entities and `Money` value objects
2. Create a `Password` value object with validation rules
3. Refactor a "primitive obsession" codebase to use value objects
4. Design a repository interface for the `BookOrder` aggregate

---

## Discussion Questions

- "What's in YOUR ubiquitous language?"
- "Show me a Value Object hiding in your codebase (a string that should be a VO)"
- "How deep should aggregate boundaries go?"

---

## Recommended Reading

- _Domain-Driven Design_ by Eric Evans (the original "blue book")
- _Implementing Domain-Driven Design_ by Vaughn Vernon (the "red book")
- _Domain Modeling Made Functional_ by Scott Wlaschin (for a different perspective)
