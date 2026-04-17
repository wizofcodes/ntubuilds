# Diagram 04: Aggregate Root Boundary

> **Use in:** Series 2, Episode 4 — "Aggregate Roots: Protecting Business Rules"
> **Purpose:** Show that the Item is the gatekeeper. Nothing outside the aggregate touches its internals directly.

---

## Layer 1: SEE IT — The Sealed Container

> 🎬 REVEAL: Show the analogy first. Build the rule intuitively.

```
Imagine each Item is in a SEALED CONTAINER with a small window.

┌──── SEALED CONTAINER ────────────────────────────────┐
│                                                       │
│  🥛 Milk                                              │
│  ──────                                               │
│  quantity: 2                                          │
│  📅 expires: Apr 20                                   │
│  🏷️ category: Dairy                                   │
│  🔔 remind: 3 days before                             │
│                                                       │
│  ┌─────────────────────────────────────────────┐     │
│  │  WINDOW (public methods only)                │     │
│  │                                              │     │
│  │  ✅ "Hey milk, are you expired?"             │     │
│  │  ✅ "Hey milk, update your expiry to May 1"  │     │
│  │  ✅ "Hey milk, decrement your quantity"       │     │
│  │                                              │     │
│  │  ❌ "Let me just reach in and change the     │     │
│  │      expiry date field directly..."          │     │
│  │                                              │     │
│  │  THE ITEM DECIDES. NOT YOU.                  │     │
│  └─────────────────────────────────────────────┘     │
└───────────────────────────────────────────────────────┘
```

**Narration:**

> "Think of every Item as being inside a sealed container. You can ask it questions through the window — 'Are you expired?' 'How many days left?' — and you can request changes — 'Update your expiry date'. But you can never reach in and change its internal state directly. The Item decides whether to allow the change, and it enforces the rules."

---

## Layer 2: NAME IT — The Aggregate Boundary

> 🎬 REVEAL: Show the outer boundary first, then reveal children one by one, then show the allowed/blocked operations last.

```mermaid
classDiagram
    class Item {
        <<Aggregate Root>>
        -ItemId id
        -string name
        -int quantity
        -ExpiryDate expiryDate
        -Category category
        -ReminderPolicy reminderPolicy
        +isExpired() bool
        +isExpiringSoon(days) bool
        +daysUntilExpiry() int
        +updateExpiry(newDate) void
        +decrementQuantity() void
        +changeCategory(newCat) void
        +setReminder(policy) void
    }

    class ExpiryDate {
        <<Value Object>>
        +Date value
        +isExpired() bool
        +daysRemaining() int
    }

    class Category {
        <<Value Object>>
        +string value
        +equals(other) bool
    }

    class ReminderPolicy {
        <<Value Object>>
        +int daysBefore
        +bool enabled
        +shouldRemind(today) bool
    }

    Item *-- ExpiryDate : owns
    Item *-- Category : owns
    Item *-- ReminderPolicy : owns

    note for Item "AGGREGATE ROOT\n─────────────────\nAll access goes through Item.\nExpiryDate, Category, and\nReminderPolicy cannot be\naccessed or modified directly\nfrom outside."
```

---

## The Rules of the Aggregate

> 🎬 REVEAL: Show rules one at a time with each code example.

### Rule 1: Only the root is referenced from outside

```
OUTSIDE WORLD                    AGGREGATE BOUNDARY
─────────────                    ──────────────────

UseCase, Repository,        ──→  Item  ←── the ONLY entry point
UI, other Aggregates                │
                                    ├── ExpiryDate   ← hidden inside
                                    ├── Category     ← hidden inside
                                    └── ReminderPolicy ← hidden inside

✅  repository.findById(itemId)   → returns an Item
❌  repository.findExpiryDate()   → ExpiryDate has no independent existence
```

### Rule 2: Changes go through the root

```
ALLOWED                                  BLOCKED
───────                                  ───────

item.updateExpiry(                       item.expiryDate.value = newDate
  new ExpiryDate("2026-05-01")             ↑
)                                        This is impossible because:
  │                                      1. ExpiryDate is immutable (Object.freeze)
  ├── Item validates the new date        2. The property is private
  ├── Item replaces the old VO           3. Even if you could, the Item
  └── Business rules are enforced           wouldn't know about the change
```

### Rule 3: The root enforces all invariants

```
"An Item's quantity can never be negative"

item.decrementQuantity()
  │
  ├── if (this.quantity <= 0)
  │     throw new Error("No items remaining")  ← INVARIANT PROTECTED
  │
  └── this.quantity -= 1                        ← only happens if valid

Nobody outside can write: item.quantity = -5
The Item protects itself.
```

---

## Layer 3: CODE IT — Aggregate Root Implementation

> 🎬 REVEAL: Show the class, then demonstrate allowed operations, then show what's blocked.

```typescript
// domain/entities/Item.ts — The Aggregate Root

class Item extends Entity<ItemId> {
  // ALL children are PRIVATE — nobody outside can touch them
  private name: string;
  private quantity: number;
  private expiryDate: ExpiryDate;
  private category: Category;
  private reminderPolicy: ReminderPolicy;

  // ─── QUERIES (read-only, safe) ───────────────────────

  isExpired(): boolean {
    return this.expiryDate.isExpired();
  }

  isExpiringSoon(days: number): boolean {
    return this.expiryDate.isExpiringSoon(days);
  }

  daysUntilExpiry(): number {
    return this.expiryDate.daysRemaining();
  }

  shouldRemindToday(): boolean {
    return this.reminderPolicy.shouldRemind(new Date());
  }

  // ─── COMMANDS (state changes, with validation) ───────

  updateExpiry(newDate: ExpiryDate): void {
    // The Item decides if this is allowed
    this.expiryDate = newDate; // replace, don't mutate
  }

  decrementQuantity(): void {
    // INVARIANT: quantity can never go negative
    if (this.quantity <= 0) {
      throw new Error("Cannot decrement: no items remaining");
    }
    this.quantity -= 1;
  }

  changeCategory(newCategory: Category): void {
    this.category = newCategory; // replace the value object
  }

  setReminder(policy: ReminderPolicy): void {
    this.reminderPolicy = policy;
  }

  // ─── FACTORY (controlled creation) ───────────────────

  static create(props: {
    name: string;
    quantity: number;
    expiryDate: ExpiryDate;
    category: Category;
    reminderPolicy: ReminderPolicy;
  }): Item {
    if (props.quantity < 0) throw new Error("Quantity cannot be negative");
    if (!props.name.trim()) throw new Error("Name cannot be empty");
    // ... create and return
  }
}
```

**Narration:**

> "Every field is private. Every change goes through a method. Every method validates before changing state. The factory method ensures you can't even CREATE an Item in an invalid state. This is what 'protecting business rules' looks like in code. The aggregate root is the gatekeeper, the validator, and the single source of truth."

---

## Shelf as a Second Aggregate Root

> 🎬 REVEAL: Show this as a follow-up to demonstrate that aggregates reference each other by ID, not by object.

```mermaid
flowchart LR
    subgraph Shelf Aggregate
        S["Shelf (Root)"]
        S --> SI["ItemId[]<br/><em>references only</em>"]
    end

    subgraph Item Aggregate
        I["Item (Root)"]
        I --> ED["ExpiryDate"]
        I --> C["Category"]
        I --> RP["ReminderPolicy"]
    end

    SI -.->|"by ID only"| I

    style S fill:#3b82f6,color:#fff
    style I fill:#3b82f6,color:#fff
    style ED fill:#10b981,color:#fff
    style C fill:#10b981,color:#fff
    style RP fill:#10b981,color:#fff
    style SI fill:#93c5fd,color:#1e3a5f
```

```
KEY RULE: Aggregates reference each other BY ID, not by object.

Shelf doesn't hold Item objects.
Shelf holds ItemId references.

  shelf.items = ["item-001", "item-002", "item-003"]
                    │
                    └──→ The repository loads the actual Item when needed.

WHY? Because each aggregate is loaded, saved, and validated independently.
     If Shelf held actual Item objects, saving a Shelf would save all its
     Items too — creating coupling and transaction problems.
```

**Narration:**

> "This is the part most tutorials skip. Shelf is ALSO an aggregate root. But it doesn't hold Item objects — it holds Item IDs. References. Like a shelf label that says 'Milk is here' but doesn't contain the actual milk's expiry date. Each aggregate controls its own boundary. When you need the full Item, you ask the repository."
