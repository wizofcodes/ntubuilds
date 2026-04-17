# Diagram 03: Entity vs Value Object

> **Use in:** Series 2, Episodes 2-3 — "Entities: Objects with Identity" & "Value Objects: Immutability That Makes Sense"
> **Purpose:** The most fundamental DDD distinction. If the viewer nails this, everything else follows.

---

## Layer 1: SEE IT — The Kitchen Test

> 🎬 REVEAL: Show the two questions one at a time. Let the viewer answer mentally before revealing.

### Question 1: Can you swap them?

```
🥛 This carton of milk    vs.    🥛 That carton of milk
   from the corner shop              from the supermarket

   Same brand. Same size. Same expiry date.

   Are they the same milk?

   NO — they're different purchases.
   One might be open, the other sealed.
   One is half-empty, the other full.
   They have different IDENTITIES.
```

```
📅 "April 20, 2026"       vs.    📅 "April 20, 2026"

   Are they the same date?

   YES — it doesn't matter where you wrote it.
   There is only one April 20, 2026 in the universe.
   You can swap one for the other and nothing changes.
   They have no identity — only VALUE.
```

**Narration:**

> "Here's the simplest test in DDD: Can you swap one for the other without anyone noticing? If no — it's an Entity. If yes — it's a Value Object. That's the whole distinction."

---

## Layer 2: NAME IT — The Rules

> 🎬 REVEAL: Show Entity column first, then Value Object column, then the comparison row at the bottom.

```
┌─────────────────────────────────┐    ┌─────────────────────────────────┐
│           ENTITY                │    │        VALUE OBJECT             │
│                                 │    │                                 │
│  ✦ Has IDENTITY (a unique ID)   │    │  ✦ Has NO identity              │
│  ✦ Two with same data ≠ equal   │    │  ✦ Two with same data = equal   │
│  ✦ Can CHANGE over time         │    │  ✦ IMMUTABLE — never changes    │
│  ✦ Tracked across its lifecycle │    │  ✦ Replace, don't modify        │
│  ✦ "Which one is it?"           │    │  ✦ "What is the value?"         │
│                                 │    │                                 │
│  ┌───────────────────────────┐  │    │  ┌───────────────────────────┐  │
│  │  Item                     │  │    │  │  ExpiryDate               │  │
│  │  ────                     │  │    │  │  ──────────               │  │
│  │  id: "item-001"           │  │    │  │  value: 2026-04-20        │  │
│  │  name: "Milk"             │  │    │  │                           │  │
│  │  quantity: 2 → 1 → 0      │  │    │  │  .isExpired()             │  │
│  │  (changes over time!)     │  │    │  │  .daysRemaining()         │  │
│  └───────────────────────────┘  │    │  │  .isExpiringSoon(3)       │  │
│                                 │    │  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │    │                                 │
│  │  Shelf                    │  │    │  ┌───────────────────────────┐  │
│  │  ────                     │  │    │  │  Category                 │  │
│  │  id: "shelf-001"          │  │    │  │  ────────                 │  │
│  │  name: "Fridge"           │  │    │  │  value: "Dairy"           │  │
│  │  items: [item-001, ...]   │  │    │  │                           │  │
│  │  (items come and go!)     │  │    │  │  "Dairy" === "Dairy"      │  │
│  └───────────────────────────┘  │    │  │  always. everywhere.      │  │
│                                 │    │  └───────────────────────────┘  │
│                                 │    │                                 │
│                                 │    │  ┌───────────────────────────┐  │
│                                 │    │  │  ReminderPolicy           │  │
│                                 │    │  │  ──────────────           │  │
│                                 │    │  │  daysBefore: 3            │  │
│                                 │    │  │  enabled: true            │  │
│                                 │    │  │                           │  │
│                                 │    │  │  "3 days, enabled" ===    │  │
│                                 │    │  │  "3 days, enabled"        │  │
│                                 │    │  └───────────────────────────┘  │
└─────────────────────────────────┘    └─────────────────────────────────┘

 IDENTITY EQUALITY:                     STRUCTURAL EQUALITY:
 item1.id === item2.id?                 expiry1.value === expiry2.value?
 "Are they the SAME item?"              "Do they represent the SAME value?"
```

---

## The Swap Test (Mermaid)

> 🎬 REVEAL: Use this as a flowchart during explanation.

```mermaid
flowchart TD
    A["You have two objects<br/>with identical data"] --> B{"Can you swap one<br/>for the other<br/>without consequences?"}
    B -->|"YES — they're<br/>interchangeable"| C["VALUE OBJECT"]
    B -->|"NO — they're<br/>different things"| D["ENTITY"]

    C --> C1["ExpiryDate<br/>Category<br/>ReminderPolicy"]
    D --> D1["Item<br/>Shelf"]

    C --> C2["Compared by VALUE<br/>Immutable<br/>No ID"]
    D --> D2["Compared by ID<br/>Mutable<br/>Has lifecycle"]

    style C fill:#10b981,color:#fff
    style D fill:#3b82f6,color:#fff
    style C1 fill:#10b981,color:#fff
    style D1 fill:#3b82f6,color:#fff
    style C2 fill:#d1fae5,color:#064e3b
    style D2 fill:#dbeafe,color:#1e3a5f
```

---

## Layer 3: CODE IT — The Implementation Difference

> 🎬 REVEAL: Show Entity base class first, then Value Object base class, then the concrete classes.

### Entity: Equality by ID

```typescript
// domain/Entity.ts — The base class
abstract class Entity<T> {
  constructor(public readonly id: T) {}

  equals(other: Entity<T>): boolean {
    // Two entities are equal ONLY if they have the same ID
    return this.id === other.id;
  }
}

// domain/entities/Item.ts
class Item extends Entity<ItemId> {
  private name: string;
  private quantity: number; // ← CAN change
  private expiryDate: ExpiryDate; // ← CAN be replaced
  private category: Category;
  private reminderPolicy: ReminderPolicy;

  // Entities CHANGE over time
  decrementQuantity(): void {
    if (this.quantity <= 0) throw new Error("No items remaining");
    this.quantity -= 1;
  }

  // Replace the value object — don't mutate it
  updateExpiry(newDate: ExpiryDate): void {
    this.expiryDate = newDate; // ← swap in a NEW value object
  }
}
```

### Value Object: Equality by Value

```typescript
// domain/ValueObject.ts — The base class
abstract class ValueObject {
  abstract equals(other: ValueObject): boolean;
  // No ID! Value Objects have no identity.
}

// domain/value-objects/ExpiryDate.ts
class ExpiryDate extends ValueObject {
  constructor(public readonly value: Date) {
    // ← readonly = IMMUTABLE
    if (!value || isNaN(value.getTime())) {
      throw new Error("Invalid expiry date");
    }
    Object.freeze(this); // ← enforce immutability
  }

  isExpired(): boolean {
    return this.value < new Date();
  }

  daysRemaining(): number {
    const diff = this.value.getTime() - Date.now();
    return Math.ceil(diff / (1000 * 60 * 60 * 24));
  }

  isExpiringSoon(days: number): boolean {
    return !this.isExpired() && this.daysRemaining() <= days;
  }

  // Two ExpiryDates are equal if they hold the same date
  equals(other: ExpiryDate): boolean {
    return this.value.getTime() === other.value.getTime();
  }
}

// domain/value-objects/Category.ts
class Category extends ValueObject {
  constructor(public readonly value: string) {
    if (!value || value.trim().length === 0) {
      throw new Error("Category cannot be empty");
    }
    Object.freeze(this);
  }

  equals(other: Category): boolean {
    return this.value === other.value;
  }
}
```

**Narration:**

> "Look at the equals methods. Entity compares IDs. Value Object compares values. Look at mutation. Entity has methods that change state — decrementQuantity. Value Object is frozen — you don't change an ExpiryDate, you create a new one. These two base classes shape every object in your domain."

---

## Quick Reference Card

> 🎬 REVEAL: Show this as an end-of-episode summary overlay.

|                  | Entity                  | Value Object                               |
| ---------------- | ----------------------- | ------------------------------------------ |
| **Identity**     | Has unique ID           | No ID                                      |
| **Equality**     | By ID                   | By value                                   |
| **Mutability**   | Changes over time       | Immutable                                  |
| **Example**      | `Item`, `Shelf`         | `ExpiryDate`, `Category`, `ReminderPolicy` |
| **Kitchen test** | "Which carton of milk?" | "What date is it?"                         |
| **Base class**   | `Entity<T>`             | `ValueObject`                              |
| **Swap test**    | Can't swap              | Can swap freely                            |
