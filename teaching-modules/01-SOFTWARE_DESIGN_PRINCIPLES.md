# Module 01: Software Design Principles

> **Evergreen rating:** ★★★★★ — These principles haven't changed in 25+ years and won't change in the next 25.

---

## Why This Module Matters

Every architecture decision traces back to a handful of design principles. Developers who internalize these write better code in ANY language, ANY framework, ANY paradigm. This is the foundation everything else builds on.

---

## Core Concepts to Teach

### 1. SOLID Principles

**S — Single Responsibility Principle**

- A class should have one and only one reason to change
- ShelfLife example: `Item` entity handles item business rules. `ItemStore` handles UI state. `MeteorItemRepository` handles persistence. Three classes, three responsibilities.
- Common violation: "God classes" that do validation + persistence + formatting
- Teaching angle: Show a 500-line class, then refactor it into 5 focused classes

**O — Open/Closed Principle**

- Open for extension, closed for modification
- ShelfLife example: Adding a new repository implementation (InMemoryItemRepository) required ZERO changes to use cases — they depend on the interface
- Teaching angle: Add a new feature without changing existing code

**L — Liskov Substitution Principle**

- Subtypes must be substitutable for their base types
- ShelfLife example: `InMemoryItemRepository` and `MeteorItemRepository` are interchangeable — the composition root swaps them based on environment
- Teaching angle: If replacing a class breaks things, you violated LSP

**I — Interface Segregation Principle**

- Clients should not be forced to depend on interfaces they don't use
- ShelfLife example: `IScanService` has separate methods for receipt scanning and barcode lookup — consumers use only what they need
- Teaching angle: Show a "fat interface" then split it

**D — Dependency Inversion Principle**

- High-level modules should not depend on low-level modules; both should depend on abstractions
- ShelfLife example: Use cases depend on `IItemRepository` (abstraction), not `MeteorItemRepository` (implementation)
- Teaching angle: This is THE most important principle for architecture. Draw the dependency arrows.

### 2. DRY (Don't Repeat Yourself)

- But know WHEN to violate it (duplication is better than wrong abstraction)
- ShelfLife example: Value object validation patterns are similar but not extracted into a shared validator — each VO owns its rules

### 3. KISS (Keep It Simple, Stupid)

- The simplest solution that works is usually the best
- ShelfLife example: Manual dependency injection instead of a DI framework

### 4. YAGNI (You Ain't Gonna Need It)

- Don't build features or abstractions until you need them
- ShelfLife example: No generic base repository — each repository implements only what it needs

### 5. Composition Over Inheritance

- Prefer composing objects over deep inheritance hierarchies
- ShelfLife example: Entities use composition (Item HAS-A ExpiryDate, HAS-A Category, HAS-A ReminderPolicy) rather than inheriting from rich base classes

### 6. Law of Demeter (Principle of Least Knowledge)

- Don't reach through objects: `a.b.c.doThing()` is a code smell
- Only talk to immediate friends

---

## Lesson Structure (Video Script Outline)

### Episode 1: "Software Design Principles Every Dev Needs" (18 min)

```
0:00 - Hook: "This code looks fine... until you need to change it"
0:30 - Why principles matter (real-world analogy: building codes)
2:00 - SOLID overview (2 min each, with code examples)
12:00 - DRY / KISS / YAGNI quick hits
15:00 - "Which principle is most important?" (DIP — sets up Series 2 & 3)
17:00 - CTA: "Next video: we go deep on Dependency Inversion"
```

### Episode 2-5: Deep dives on each

Each episode: 1 principle, 3 code examples (bad → good), 1 ShelfLife real example

### Episode 6: "When Principles Conflict"

- SRP vs DRY (sometimes duplication is clearer)
- YAGNI vs OCP (when DO you build for extension?)
- Real refactoring walkthrough

---

## Key Diagrams to Create

1. The "Principles Pyramid" — SOLID at the base, architecture on top
2. Dependency arrows: before DIP (pointing down) vs after DIP (pointing to abstractions)
3. Class responsibility map for ShelfLife

---

## Discussion Questions (for community engagement)

- "Which SOLID principle do you violate most often?"
- "Show me your worst God class (no judgment)"
- "When is duplication actually better than abstraction?"

---

## Recommended Reading

- _Clean Code_ by Robert C. Martin (chapters 1-6)
- _Head First Design Patterns_ by Eric Freeman (principles chapters)
- _A Philosophy of Software Design_ by John Ousterhout
