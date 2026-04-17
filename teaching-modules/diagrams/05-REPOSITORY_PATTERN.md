# Diagram 05: Repository Pattern — Domain ↔ Infrastructure Duality

> **Use in:** Series 2, Episode 5 — "Repository Pattern: Your Data Access Contract"
> **Purpose:** Show that the domain defines an interface (what it needs) and the infrastructure provides implementations (how it's done) — and the domain never knows which database is behind it.

---

## Layer 1: SEE IT — The Menu vs The Kitchen

> 🎬 REVEAL: Show the restaurant analogy. Build the separation intuitively.

```
THE RESTAURANT ANALOGY
══════════════════════

YOU (the customer)          THE MENU               THE KITCHEN
────────────────            ────────               ───────────

"I'd like the               ┌──────────────┐       The chef might:
 Milk, please"              │  MENU         │       - Get it from the fridge
                             │              │       - Get it from the delivery truck
You don't know    ──────→   │  • Milk       │ ──→   - Get it from the neighbour
HOW they get it.            │  • Cheese     │
You just know               │  • Eggs       │       You don't care.
WHAT you can order.         │  • Rice       │       You get your Milk.
                             └──────────────┘

THE MENU = Interface (IItemRepository)
THE KITCHEN = Implementation (MongoItemRepository, WatermelonItemRepository, etc.)
YOU = Domain layer / Use Cases
```

**Narration:**

> "When you order at a restaurant, you read the menu. You don't walk into the kitchen. You don't know if the chef is using a gas stove or electric. You don't know if the ingredients came from a farm or a supermarket. You just know what's available and you order it. That's exactly how the Repository Pattern works."

---

## Layer 2: NAME IT — The Interface Contract

> 🎬 REVEAL: Show the interface first (centre). Then reveal implementations one at a time on the right.

```
 DOMAIN LAYER                              INFRASTRUCTURE LAYER
 (defines the contract)                    (provides the implementation)
 ════════════════                          ════════════════════════════

 ┌─────────────────────────┐
 │  IItemRepository         │
 │  (interface)             │
 │                          │
 │  save(item: Item)        │──────┐
 │  findById(id): Item      │      │
 │  findAll(): Item[]       │      │
 │  findExpiring(days): Item│      │
 │  delete(id): void        │      │
 │                          │      │
 │  "I define WHAT I need.  │      │     ┌──────────────────────────────┐
 │   I don't know HOW."     │      ├────▶│  MongoItemRepository          │
 └─────────────────────────┘      │     │  (Meteor + MongoDB)           │
                                   │     │                               │
                                   │     │  save(item) {                │
                                   │     │    Items.insertAsync(...)    │
                                   │     │  }                           │
                                   │     └──────────────────────────────┘
                                   │
                                   │     ┌──────────────────────────────┐
                                   ├────▶│  WatermelonItemRepository     │
                                   │     │  (React Native + WatermelonDB)│
                                   │     │                               │
                                   │     │  save(item) {                │
                                   │     │    database.write(...)       │
                                   │     │  }                           │
                                   │     └──────────────────────────────┘
                                   │
                                   │     ┌──────────────────────────────┐
                                   └────▶│  PostgresItemRepository       │
                                         │  (Express + PostgreSQL)       │
                                         │                               │
                                         │  save(item) {                │
                                         │    pool.query("INSERT...")   │
                                         │  }                           │
                                         └──────────────────────────────┘

 "Same domain logic. THREE completely different databases.
  The domain layer never knew. That's the power."
```

---

## The Dependency Direction

> 🎬 REVEAL: Show this to hammer home the dependency rule.

```mermaid
flowchart TB
    subgraph "DOMAIN LAYER (inner)"
        IF["IItemRepository<br/><em>interface</em>"]
        UC["CreateItemUseCase"]
    end

    subgraph "INFRASTRUCTURE LAYER (outer)"
        MR["MongoItemRepository"]
        WR["WatermelonItemRepository"]
        PR["PostgresItemRepository"]
    end

    UC --> IF
    MR -.->|implements| IF
    WR -.->|implements| IF
    PR -.->|implements| IF

    style IF fill:#f59e0b,color:#000,stroke:#f59e0b
    style UC fill:#3b82f6,color:#fff
    style MR fill:#10b981,color:#fff
    style WR fill:#10b981,color:#fff
    style PR fill:#10b981,color:#fff
```

```
KEY INSIGHT: The arrow direction.

  UseCase ───→ IItemRepository         ← domain depends on its OWN interface
  MongoItemRepository ───→ IItemRepository  ← infra depends on domain interface

  Domain NEVER points outward.
  Infrastructure ALWAYS points inward.

  This is the Dependency Inversion Principle (the "D" in SOLID).
```

---

## Layer 3: CODE IT — Three Stacks, One Interface

> 🎬 REVEAL: Show interface first, then toggle to each implementation. Point out that the interface file has ZERO imports from any database library.

### The Contract (domain layer)

```typescript
// domain/repositories/IItemRepository.ts
//
// NOTE: This file imports NOTHING from MongoDB, WatermelonDB, or PostgreSQL.
//       It lives in the domain layer. It doesn't know databases exist.

export interface IItemRepository {
  save(item: Item): Promise<void>;
  findById(id: ItemId): Promise<Item | null>;
  findAll(): Promise<Item[]>;
  findExpiringSoon(days: number): Promise<Item[]>;
  delete(id: ItemId): Promise<void>;
}
```

### Implementation 1: MongoDB (Meteor Web App)

```typescript
// infrastructure/repositories/MongoItemRepository.ts
import { Items } from "../collections/Items";
import { IItemRepository } from "../../domain/repositories/IItemRepository";
import { ItemMapper } from "../mappers/ItemMapper";

export class MongoItemRepository implements IItemRepository {
  async save(item: Item): Promise<void> {
    const raw = ItemMapper.toPersistence(item);
    await Items.upsertAsync(raw._id, { $set: raw });
  }

  async findById(id: ItemId): Promise<Item | null> {
    const raw = await Items.findOneAsync(id.value);
    return raw ? ItemMapper.toDomain(raw) : null;
  }

  async findExpiringSoon(days: number): Promise<Item[]> {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() + days);
    const docs = await Items.find({
      expiryDate: { $lte: cutoff, $gte: new Date() },
    }).fetchAsync();
    return docs.map(ItemMapper.toDomain);
  }
  // ...
}
```

### Implementation 2: WatermelonDB (React Native Mobile App)

```typescript
// infrastructure/repositories/WatermelonItemRepository.ts
import { database } from "../database";
import { IItemRepository } from "../../domain/repositories/IItemRepository";
import { ItemMapper } from "../mappers/ItemMapper";

export class WatermelonItemRepository implements IItemRepository {
  async save(item: Item): Promise<void> {
    await database.write(async () => {
      const collection = database.get("items");
      await collection.create((record) => {
        ItemMapper.toWatermelon(item, record);
      });
    });
  }

  async findExpiringSoon(days: number): Promise<Item[]> {
    const cutoff = new Date();
    cutoff.setDate(cutoff.getDate() + days);
    const collection = database.get("items");
    const records = await collection
      .query(
        Q.where("expiry_date", Q.lte(cutoff.getTime())),
        Q.where("expiry_date", Q.gte(Date.now())),
      )
      .fetch();
    return records.map(ItemMapper.fromWatermelon);
  }
  // ...
}
```

### Implementation 3: PostgreSQL (Express Web App)

```typescript
// infrastructure/repositories/PostgresItemRepository.ts
import { pool } from "../database";
import { IItemRepository } from "../../domain/repositories/IItemRepository";
import { ItemMapper } from "../mappers/ItemMapper";

export class PostgresItemRepository implements IItemRepository {
  async save(item: Item): Promise<void> {
    const raw = ItemMapper.toPersistence(item);
    await pool.query(
      `INSERT INTO items (id, name, quantity, expiry_date, category, reminder_days)
       VALUES ($1, $2, $3, $4, $5, $6)
       ON CONFLICT (id) DO UPDATE SET
         quantity = $3, expiry_date = $4, category = $5, reminder_days = $6`,
      [
        raw.id,
        raw.name,
        raw.quantity,
        raw.expiryDate,
        raw.category,
        raw.reminderDays,
      ],
    );
  }

  async findExpiringSoon(days: number): Promise<Item[]> {
    const result = await pool.query(
      `SELECT * FROM items
       WHERE expiry_date BETWEEN NOW() AND NOW() + $1 * INTERVAL '1 day'`,
      [days],
    );
    return result.rows.map(ItemMapper.toDomain);
  }
  // ...
}
```

**Narration:**

> "Three completely different databases. Three completely different query syntaxes. But the domain layer — the use cases, the entities, the business rules — they call the same five methods. save, findById, findAll, findExpiringSoon, delete. The domain doesn't know if it's talking to MongoDB in the cloud, SQLite on a phone, or PostgreSQL on a server. And that's exactly the point. When you swap databases, you change ONE file. The rest of the application doesn't move."
