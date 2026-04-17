# Diagram 08: Layer Mapping Master — "See It, Name It, Code It"

> **Use in:** Series 3 recap, Series 2 recap, or as a reference diagram in video descriptions
> **Purpose:** The master reference that maps 3 real-world scenarios from kitchen → domain → code across all 4 layers. This is the "one diagram to rule them all."

---

## The Master Map

> 🎬 REVEAL: Show one scenario (row) at a time. For each row, move left to right.

```
SCENARIO              REAL WORLD              DOMAIN LAYER                APPLICATION LAYER            INFRASTRUCTURE
────────              ──────────              ────────────                ─────────────────            ──────────────

                      🧑‍🍳 "I just bought      Item.create(                CreateItemUseCase            MongoItemRepository
ADD AN ITEM           milk, put it in        name: "Milk",               .execute({                     .save(item)
                      the fridge"            quantity: 2,                   name: "Milk",
                                              expiryDate: Apr 20,          expiry: "2026-04-20",      → MongoDB document
                                              category: "Dairy",           category: "Dairy",         → WatermelonDB row
                                              shelf: "Fridge"              shelfId: "shelf-001",      → PostgreSQL row
                                             )                             remind: 3
                                                                         })

                      🔔 "Is anything        item.expiryDate              GetExpiringItemsUseCase      MongoItemRepository
CHECK EXPIRING        expiring this           .isExpiringSoon(3)          .execute({                     .findExpiringSoon(3)
                      week? Let me            reminderPolicy               daysBefore: 3
                      check the fridge"       .shouldRemind(today)       })                           → { expiryDate: { $lte: cutoff } }
                                                                                                      → Q.where('expiry_date', Q.lte(...))
                                                                                                      → WHERE expiry_date <= ...

                      🗑️ "The milk is         item                         DeleteItemUseCase            MongoItemRepository
REMOVE EXPIRED        expired, throw          .isExpired() → true         .execute({                     .delete(itemId)
                      it out"                shelf                           itemId: "item-001"
                                              .removeItem(itemId)        })                           → Items.removeAsync(...)
                                                                                                      → database.write(...)
                                                                                                      → DELETE FROM items WHERE ...
```

---

## The Full Chain — Mermaid View

> 🎬 REVEAL: Show this as the architectural big picture. Reference it whenever introducing a new concept.

```mermaid
flowchart LR
    subgraph REAL["🏠 REAL WORLD"]
        K["Kitchen<br/>Shelves, Items<br/>Expiry dates"]
    end

    subgraph DOM["🟡 DOMAIN"]
        E["Entities<br/><em>Item, Shelf</em>"]
        V["Value Objects<br/><em>ExpiryDate, Category<br/>ReminderPolicy</em>"]
        I["Interfaces<br/><em>IItemRepository<br/>IShelfRepository</em>"]
    end

    subgraph APP["🔵 APPLICATION"]
        UC1["CreateItemUseCase"]
        UC2["GetExpiringItemsUseCase"]
        UC3["UpdateExpiryUseCase"]
        UC4["DeleteItemUseCase"]
    end

    subgraph PRES["🟢 PRESENTATION"]
        S1["AddItemScreen"]
        S2["ShelfScreen"]
        S3["ExpiryBadge"]
        H1["useCreateItem"]
        H2["useExpiringItems"]
    end

    subgraph INFRA["🔴 INFRASTRUCTURE"]
        M["MongoItemRepository<br/><em>Meteor Web</em>"]
        W["WatermelonItemRepository<br/><em>React Native</em>"]
        P["PostgresItemRepository<br/><em>Express Web</em>"]
    end

    K -.->|"modelled as"| E
    K -.->|"modelled as"| V
    PRES -->|"calls"| APP
    APP -->|"uses"| DOM
    INFRA -.->|"implements"| I

    style REAL fill:#fef9c3,stroke:#ca8a04,color:#000
    style DOM fill:#fef3c7,stroke:#f59e0b,color:#000
    style APP fill:#dbeafe,stroke:#3b82f6,color:#000
    style PRES fill:#d1fae5,stroke:#10b981,color:#000
    style INFRA fill:#fee2e2,stroke:#ef4444,color:#000
```

---

## The "Toggle" Teaching Script

> This is the actual script for the signature teaching move: toggling between diagram and code.

### Toggle 1: Kitchen → Class Diagram

```
SHOW: Kitchen visual (Diagram 01)
SAY:  "A shelf holds items. Each item has an expiry date and a category."

TOGGLE TO: Mermaid class diagram (Diagram 01)
SAY:  "Shelf contains Items. Item has ExpiryDate and Category.
       Same sentence. Same structure. The diagram IS the kitchen."
```

### Toggle 2: Class Diagram → Code

```
SHOW: Mermaid class diagram
SAY:  "Item has an ExpiryDate value object with isExpired() and daysRemaining()."

TOGGLE TO: Item.ts code
SAY:  "Here it is. expiryDate: ExpiryDate. The class IS the diagram.
       The method names are the same words. Zero translation."
```

### Toggle 3: Sequence Diagram → Use Case Code

```
SHOW: Sequence diagram (Diagram 07)
SAY:  "The use case creates value objects, calls Item.create(), then calls save()."

TOGGLE TO: CreateItemUseCase.ts code
SAY:  "Three lines. new ExpiryDate(). Item.create(). this.itemRepo.save().
       The code reads exactly like the diagram. That's the whole point of
       Clean Architecture — the code tells you what it does."
```

---

## Three Stacks, One Domain — The Portability Proof

> **Use in:** Series 3 finale, or when introducing the Express phase (Phase 4)
> 🎬 REVEAL: Show the centre column (domain) first. Then reveal each stack column one at a time.

```
                    METEOR WEB         DOMAIN (shared)       REACT NATIVE        EXPRESS WEB
                    ──────────         ───────────────       ────────────        ───────────

UI Framework:       React 18           —                     React Native        React 18
State:              Meteor reactive    —                     Zustand             Zustand or Redux
Routing:            React Router       —                     React Navigation    React Router

DOMAIN LAYER:       ════════════       Item.ts               ════════════        ════════════
(identical across   ════════════       Shelf.ts              ════════════        ════════════
 all 3 stacks)      ════════════       ExpiryDate.ts         ════════════        ════════════
                    ════════════       Category.ts           ════════════        ════════════
                    ════════════       ReminderPolicy.ts     ════════════        ════════════
                    ════════════       IItemRepository.ts    ════════════        ════════════

APPLICATION:        ════════════       CreateItemUseCase     ════════════        ════════════
(identical across   ════════════       GetExpiringItems      ════════════        ════════════
 all 3 stacks)      ════════════       UpdateExpiry          ════════════        ════════════

INFRASTRUCTURE:     MongoItemRepo      IItemRepository       WatermelonRepo      PostgresRepo
(different per      Meteor Methods     (interface)           Supabase sync       Express routes
 stack)             MongoDB            ─────────────         WatermelonDB        PostgreSQL

PRESENTATION:       React 18 web       —                     React Native        React 18 web
(different per      Meteor pub/sub     —                     Expo                Express API
 stack)

WHAT CHANGES:       Only outer         NOTHING               Only outer          Only outer
                    two layers                               two layers          two layers
```

**Narration:**

> "This is the payoff of everything we've built. The domain layer — Item, Shelf, ExpiryDate, all the use cases — is literally the same TypeScript code in all three projects. Copy-paste identical. What changes? The infrastructure layer swaps MongoDB for WatermelonDB for PostgreSQL. The presentation layer swaps React web for React Native for Express API. The core? Untouched. That's what 'architecture portability' means. And that's what we'll prove across Phase 2, 3, and 4 of this channel."

---

## Quick Reference: Diagram Index for Video Production

| When teaching...            | Show diagram...                             | Toggle to code...                           |
| --------------------------- | ------------------------------------------- | ------------------------------------------- |
| "What is DDD?"              | 01-DOMAIN_OVERVIEW Kitchen                  | 01 Class diagram then Item.ts               |
| "Ubiquitous language"       | 02-UBIQUITOUS_LANGUAGE Map                  | Any domain file — show names match          |
| "Entity vs Value Object"    | 03-ENTITY_VS_VALUE_OBJECT Swap test         | Entity.ts vs ValueObject.ts                 |
| "Aggregate roots"           | 04-AGGREGATE_ROOT_BOUNDARY Sealed container | Item.ts private fields + public methods     |
| "Repository pattern"        | 05-REPOSITORY_PATTERN Three stacks          | IItemRepository.ts → MongoItemRepository.ts |
| "Clean Architecture layers" | 06-CLEAN_ARCHITECTURE_LAYERS Onion          | src/ folder structure                       |
| "Use cases"                 | 07-USE_CASE_FLOW Sequence diagram           | CreateItemUseCase.ts                        |
| "Why this architecture?"    | 08-LAYER_MAPPING_MASTER Three stacks        | Side-by-side repo implementations           |
