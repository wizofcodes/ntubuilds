# Diagram 07: Use Case Flow — "Add Milk to My Fridge"

> **Use in:** Series 3, Episode 3 — "The Application Layer: Orchestrating Use Cases"
> **Purpose:** Trace a single user action through all 4 layers, proving the architecture works end-to-end.

---

## The Scenario

```
The user opens the app, taps "Add Item", fills in:

  Name:          Milk
  Quantity:      2
  Expiry Date:   April 20, 2026
  Category:      Dairy
  Shelf:         Fridge
  Remind me:     3 days before

Then taps "Save".

Let's follow that tap through every layer of the architecture.
```

---

## Layer 1: SEE IT — The Journey Map

> 🎬 REVEAL: Reveal one column at a time, left to right. Show the user's tap traveling through the system.

```
USER TAP                                                 DATABASE
   │                                                        │
   ▼                                                        ▼
┌────────┐    ┌───────────┐    ┌──────────┐    ┌───────────────────┐
│  UI     │───▶│  USE CASE  │───▶│  DOMAIN   │───▶│  INFRASTRUCTURE   │
│         │    │            │    │           │    │                   │
│ "Save"  │    │ "Create    │    │ "Validate │    │ "Persist to       │
│  button │    │  an Item"  │    │  & build" │    │  database"        │
│         │    │            │    │           │    │                   │
│ Form    │    │ DTO → Item │    │ Item.     │    │ MongoItemRepo     │
│ data    │    │            │    │ create()  │    │ .save(item)       │
│         │◀───│ Response   │◀───│ Valid ✅   │◀───│ Saved ✅           │
│         │    │ DTO back   │    │           │    │                   │
│ Show ✅  │    │            │    │           │    │                   │
└────────┘    └───────────┘    └──────────┘    └───────────────────┘
PRESENTATION    APPLICATION      DOMAIN         INFRASTRUCTURE

               The USE CASE is the CONDUCTOR.
               It doesn't own the rules (domain does).
               It doesn't touch the database (infrastructure does).
               It just coordinates.
```

---

## Layer 2: NAME IT — The Sequence Diagram

> 🎬 REVEAL: Show the full sequence. Narrate each step.

```mermaid
sequenceDiagram
    actor User
    participant UI as AddItemScreen<br/>(Presentation)
    participant Hook as useCreateItem<br/>(Presentation)
    participant UC as CreateItemUseCase<br/>(Application)
    participant Item as Item.create()<br/>(Domain)
    participant VO as Value Objects<br/>(Domain)
    participant Repo as MongoItemRepository<br/>(Infrastructure)
    participant DB as MongoDB<br/>(External)

    User->>UI: Fills form & taps "Save"
    UI->>Hook: createItem({ name, quantity, expiry, category, shelf, remind })
    Hook->>UC: execute(CreateItemDTO)

    Note over UC: Application layer:<br/>Orchestrate, don't decide

    UC->>VO: new ExpiryDate("2026-04-20")
    VO-->>UC: ExpiryDate ✅ (validated)
    UC->>VO: new Category("Dairy")
    VO-->>UC: Category ✅ (validated)
    UC->>VO: new ReminderPolicy(3, true)
    VO-->>UC: ReminderPolicy ✅ (validated)

    UC->>Item: Item.create({ name, quantity, expiryDate, category, reminderPolicy })

    Note over Item: Domain layer:<br/>Validate & protect business rules

    Item-->>UC: Item ✅ (valid aggregate)

    UC->>Repo: save(item)

    Note over Repo: Infrastructure layer:<br/>Talk to the real database

    Repo->>DB: Items.upsertAsync(...)
    DB-->>Repo: Stored ✅
    Repo-->>UC: void (success)

    UC-->>Hook: ItemResponseDTO
    Hook-->>UI: Update store, show success
    UI-->>User: "Milk added to Fridge" ✅
```

---

## Layer 3: CODE IT — Every File in the Chain

> 🎬 REVEAL: Show each file, one at a time, in the order the data flows through them.

### Step 1: Presentation — The Screen

```typescript
// presentation/screens/AddItemScreen.tsx

function AddItemScreen() {
  const { createItem, isLoading } = useCreateItem();

  const handleSubmit = async (formData: FormData) => {
    await createItem({
      name: formData.name,          // "Milk"
      quantity: formData.quantity,    // 2
      expiryDate: formData.expiry,   // "2026-04-20"
      category: formData.category,   // "Dairy"
      shelfId: formData.shelfId,     // "shelf-001"
      reminderDays: formData.remind, // 3
    });
    // Navigate back or show success
  };

  return (
    <form onSubmit={handleSubmit}>
      {/* form fields */}
      <button disabled={isLoading}>Save</button>
    </form>
  );
}
```

### Step 2: Presentation — The Hook (Use Case Adapter)

```typescript
// presentation/hooks/useCreateItem.ts

function useCreateItem() {
  const [isLoading, setIsLoading] = useState(false);
  const createItemUseCase = useDependency<CreateItemUseCase>("createItem");

  const createItem = async (input: CreateItemInput) => {
    setIsLoading(true);
    try {
      const result = await createItemUseCase.execute({
        name: input.name,
        quantity: input.quantity,
        expiryDate: input.expiryDate,
        category: input.category,
        shelfId: input.shelfId,
        reminderDays: input.reminderDays,
      });
      // Update local store with the result
      itemStore.getState().addItem(result);
    } finally {
      setIsLoading(false);
    }
  };

  return { createItem, isLoading };
}
```

### Step 3: Application — The Use Case

```typescript
// application/use-cases/CreateItemUseCase.ts

export class CreateItemUseCase {
  constructor(private itemRepo: IItemRepository) {} // ← interface, not implementation

  async execute(dto: CreateItemDTO): Promise<ItemResponseDTO> {
    // Build value objects (domain layer validates each one)
    const expiryDate = new ExpiryDate(new Date(dto.expiryDate));
    const category = new Category(dto.category);
    const reminderPolicy = new ReminderPolicy(dto.reminderDays, true);

    // Create the aggregate (domain layer validates the whole)
    const item = Item.create({
      name: dto.name,
      quantity: dto.quantity,
      expiryDate,
      category,
      reminderPolicy,
    });

    // Persist (infrastructure layer does the actual database work)
    await this.itemRepo.save(item);

    // Return a DTO (never expose domain entities to the outside)
    return ItemMapper.toResponse(item);
  }
}
```

### Step 4: Domain — The Aggregate Root Factory

```typescript
// domain/entities/Item.ts

class Item extends Entity<ItemId> {
  // ... private fields ...

  static create(props: {
    name: string;
    quantity: number;
    expiryDate: ExpiryDate;
    category: Category;
    reminderPolicy: ReminderPolicy;
  }): Item {
    // BUSINESS RULES enforced here
    if (!props.name.trim()) {
      throw new InvalidItemError("Name cannot be empty");
    }
    if (props.quantity < 0) {
      throw new InvalidItemError("Quantity cannot be negative");
    }
    if (props.expiryDate.isExpired()) {
      throw new InvalidItemError("Cannot add an already-expired item");
    }

    return new Item(
      ItemId.generate(),
      props.name,
      props.quantity,
      props.expiryDate,
      props.category,
      props.reminderPolicy,
    );
  }
}
```

### Step 5: Infrastructure — The Repository Implementation

```typescript
// infrastructure/repositories/MongoItemRepository.ts

class MongoItemRepository implements IItemRepository {
  async save(item: Item): Promise<void> {
    const raw = ItemMapper.toPersistence(item);
    await Items.upsertAsync(raw._id, { $set: raw });
    //
    // This is the ONLY file that knows MongoDB exists.
    // If we switch to PostgreSQL, we change this file.
    // The use case, the domain, and the UI don't move.
    //
  }
}
```

---

## Data Shape at Each Layer

> 🎬 REVEAL: Show this as a comparison table — how the same "milk" looks at each step.

```
LAYER            DATA SHAPE                              EXAMPLE
─────            ──────────                              ───────

UI Form          { name: "Milk", expiry: "2026-04-20",  Raw form strings.
                   category: "Dairy", quantity: "2" }    Unvalidated.

DTO              CreateItemDTO {                         Typed but still flat.
                   name: string,                         No business logic.
                   expiryDate: string,
                   category: string,
                   quantity: number,
                   reminderDays: number }

Domain Entity    Item {                                  Rich object.
                   id: ItemId("item-001"),               Value Objects validated.
                   name: "Milk",                         Business rules enforced.
                   quantity: 2,                           Immutable VOs.
                   expiryDate: ExpiryDate(Apr 20),
                   category: Category("Dairy"),
                   reminderPolicy: ReminderPolicy(3) }

Database Doc     { _id: "item-001",                     Flat persistence format.
                   name: "Milk",                         No classes, no methods.
                   quantity: 2,                           Just data.
                   expiryDate: "2026-04-20T00:00:00Z",
                   category: "Dairy",
                   reminderDays: 3 }
```

**Narration:**

> "The same 'Milk' appears in four different shapes. The UI has raw strings. The DTO adds types. The domain entity adds business rules and validation. The database document is flat data again. The Mapper classes handle the translation between each shape. That's why we need mappers — they're the translators at each border crossing."
