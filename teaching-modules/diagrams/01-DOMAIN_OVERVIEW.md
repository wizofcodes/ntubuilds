# Diagram 01: ShelfLife Domain Overview

> **Use in:** Series 2, Episode 1 — "DDD in 20 Minutes: The Big Picture"
> **Purpose:** Show the entire ShelfLife domain before writing a single line of code. Establish that the viewer already understands this problem.

---

## Layer 1: SEE IT — The Kitchen

> 🎬 REVEAL: Show this first. Let the viewer recognise their own kitchen.

```
┌──────────────────────────────────────────────────────────────────┐
│                         🏠 YOUR KITCHEN                          │
│                                                                  │
│  ┌──────────────┐   ┌──────────────┐   ┌──────────────┐        │
│  │   FRIDGE      │   │   PANTRY      │   │   FREEZER     │        │
│  │              │   │              │   │              │        │
│  │  🥛 Milk      │   │  🍚 Rice      │   │  🍗 Chicken   │        │
│  │  exp: Apr 20  │   │  exp: Dec 25  │   │  exp: Aug 15  │        │
│  │              │   │              │   │              │        │
│  │  🧀 Cheese    │   │  🥫 Beans     │   │  🍦 Ice Cream │        │
│  │  exp: Apr 18  │   │  exp: Feb 27  │   │  exp: Jul 01  │        │
│  │              │   │              │   │              │        │
│  │  🥚 Eggs      │   │  🫒 Olive Oil │   │  🥦 Peas      │        │
│  │  exp: May 02  │   │  exp: Jan 28  │   │  exp: Nov 10  │        │
│  └──────────────┘   └──────────────┘   └──────────────┘        │
│                                                                  │
│  💬 "The milk expires tomorrow!"            ← that's a REMINDER  │
│  💬 "Eggs are Dairy, Rice is Grains"        ← those are CATEGORIES│
│  💬 "Check the fridge every 3 days"         ← that's a POLICY    │
└──────────────────────────────────────────────────────────────────┘
```

**Narration:**

> "This is the entire ShelfLife domain. Every person with a kitchen already understands it. You have shelves. Each shelf holds items. Each item has an expiry date. You mentally categorise them. And you have rules about when to check — even if you don't realise it. Now let's give all of this precise names."

---

## Layer 2: NAME IT — The Domain Model

> 🎬 REVEAL: Show this after the kitchen visual. Highlight how each kitchen concept maps to a domain object.

```mermaid
classDiagram
    class Shelf {
        +ShelfId id
        +string name
        +string location
        +Item[] items
        +addItem(item)
        +removeItem(itemId)
        +getExpiringSoon(days) Item[]
    }

    class Item {
        +ItemId id
        +string name
        +int quantity
        +ExpiryDate expiryDate
        +Category category
        +ReminderPolicy reminderPolicy
        +updateExpiry(newDate)
        +decrementQuantity()
        +isExpired() bool
        +isExpiringSoon(days) bool
    }

    class ExpiryDate {
        <<Value Object>>
        +Date value
        +isExpired() bool
        +daysRemaining() int
        +isExpiringSoon(days) bool
    }

    class Category {
        <<Value Object>>
        +string value
        +equals(other) bool
    }

    class ReminderPolicy {
        <<Value Object>>
        +int daysBefore
        +boolean enabled
        +shouldRemind(today) bool
    }

    Shelf "1" --> "*" Item : contains
    Item "1" --> "1" ExpiryDate : has
    Item "1" --> "1" Category : classified by
    Item "1" --> "1" ReminderPolicy : governed by
```

**Narration:**

> "Five objects. That's the whole domain. A Shelf contains Items. Each Item has an ExpiryDate, a Category, and a ReminderPolicy. Notice the labels: 'contains', 'classified by', 'governed by' — these aren't random. They're the words you'd use to describe your kitchen. That's ubiquitous language."

---

## Layer 3: CODE IT — TypeScript Skeleton

> 🎬 REVEAL: Show this last. Toggle back to the diagram to show the 1:1 mapping.

```typescript
// domain/entities/Shelf.ts
class Shelf extends Entity<ShelfId> {
  private items: Item[] = [];

  addItem(item: Item): void {
    /* ... */
  }
  removeItem(itemId: ItemId): void {
    /* ... */
  }
  getExpiringSoon(days: number): Item[] {
    /* ... */
  }
}

// domain/entities/Item.ts
class Item extends Entity<ItemId> {
  private name: string;
  private quantity: number;
  private expiryDate: ExpiryDate; // Value Object
  private category: Category; // Value Object
  private reminderPolicy: ReminderPolicy; // Value Object

  isExpired(): boolean {
    return this.expiryDate.isExpired();
  }
  isExpiringSoon(days: number): boolean {
    /* ... */
  }
}

// domain/value-objects/ExpiryDate.ts
class ExpiryDate extends ValueObject {
  readonly value: Date;
  isExpired(): boolean {
    return this.value < new Date();
  }
  daysRemaining(): number {
    /* ... */
  }
}

// domain/value-objects/Category.ts
class Category extends ValueObject {
  readonly value: string; // "Dairy", "Produce", "Canned Goods"
}

// domain/value-objects/ReminderPolicy.ts
class ReminderPolicy extends ValueObject {
  readonly daysBefore: number;
  readonly enabled: boolean;
  shouldRemind(today: Date): boolean {
    /* ... */
  }
}
```

**Narration:**

> "Look at the code. Now look at the diagram. Every box is a class. Every arrow is a property. Every label is a method name. The code IS the diagram. That's what DDD gives you — code that reads like the business domain."
