# ShelfLife — System Architecture & Technical Requirements Document

## Personal Inventory & Expiry Tracker

**Version:** 1.0
**Date:** April 2026
**Purpose:** Teaching vehicle for NtuBuilds content (S1–S12)
**Stacks:** React Native (mobile) | React + Meteor.js / Express (web) | Docker | GCP Cloud Run

---

## Table of Contents

### Architecture (SAD)

1. [Executive Summary](#1-executive-summary)
2. [Domain Model](#2-domain-model)
3. [Application Services](#3-application-services)
4. [System Architecture](#4-system-architecture)
5. [Infrastructure](#5-infrastructure)
6. [Data & Sync Strategy](#6-data--sync-strategy)

### Technical Requirements (TRD)

7. [User Stories & Features](#7-user-stories--features)
8. [AI Features](#8-ai-features)
9. [API Contracts](#9-api-contracts)
10. [Performance Requirements](#10-performance-requirements)
11. [Testing Strategy](#11-testing-strategy)
12. [Teaching Coverage Map](#12-teaching-coverage-map)

---

## 1. Executive Summary

### 1.1 Problem

People waste money and time because they:

- Throw away expired food they forgot about
- Miss warranty claim windows
- Forget to cancel subscriptions before renewal
- Run out of medicine without noticing
- Overbuy items they already have but can't find

### 1.2 Solution

**ShelfLife** tracks items you own — food, medicine, subscriptions, warranties, household goods — and reminds you before things expire. Scan a receipt or barcode, and AI extracts the details. Check your dashboard to see what's expiring this week.

### 1.3 Why This Project Exists

ShelfLife is the primary teaching project for the NtuBuilds YouTube channel. It is intentionally designed to:

- Be **simple enough** to build in a tutorial series (not a SaaS with 50 features)
- Be **complex enough** to demonstrate real architecture (DDD, Clean Arch, testing, AI, offline-first)
- Work on **both mobile and web** — proving architecture portability
- Deploy with **Docker + Cloud Run** — demonstrating production deployment
- Be **genuinely useful** — viewers will actually want to use what they build

### 1.4 Technology Stacks

ShelfLife is built **three times** across the teaching series to demonstrate stack portability:

| Variant           | Frontend            | Backend           | Database                | Deployment             |
| ----------------- | ------------------- | ----------------- | ----------------------- | ---------------------- |
| **Mobile**        | React Native + Expo | — (local-first)   | WatermelonDB + Supabase | EAS Build → Play Store |
| **Web (Meteor)**  | React               | Meteor.js (DDP)   | MongoDB                 | Docker → Cloud Run     |
| **Web (Express)** | React               | Express.js (REST) | PostgreSQL              | Docker → Cloud Run     |

The **domain layer and application layer are identical** across all three. Only the infrastructure layer changes. This is Clean Architecture's payoff, demonstrated live.

### 1.5 Key Constraint

This is a teaching project. Every design decision is made to maximize learning value, not to build the most feature-rich product. When there's a choice between simplicity and completeness, simplicity wins.

---

## 2. Domain Model

### 2.1 Ubiquitous Language

| Term         | Definition                                                                                                |
| ------------ | --------------------------------------------------------------------------------------------------------- |
| **Item**     | Something the user owns that may expire (food, medicine, subscription, warranty, etc.)                    |
| **Shelf**    | A logical grouping of items by location or category (e.g., "Fridge", "Medicine Cabinet", "Subscriptions") |
| **Expiry**   | The date an item expires, loses warranty, or renews                                                       |
| **Reminder** | A notification scheduled relative to an item's expiry date                                                |
| **Scan**     | AI-powered extraction of item details from a receipt photo or barcode                                     |

### 2.2 Entities

#### Item (Aggregate Root)

```typescript
class Item extends Entity<ItemProps> {
  get name(): string;
  get quantity(): number;
  get expiry(): ExpiryDate;
  get category(): Category;
  get shelfId(): string;
  get reminderPolicy(): ReminderPolicy;
  get notes(): string | null;
  get barcode(): string | null;
  get imageUrl(): string | null;

  isExpired(): boolean;
  isExpiringSoon(withinDays: number): boolean;
  consume(amount: number): Item;
  updateExpiry(newDate: ExpiryDate): Item;

  static create(props: CreateItemProps): Item;
}
```

**Business rules:**

- An item must have a name (1-100 characters)
- Quantity must be >= 0
- An item belongs to exactly one shelf
- When quantity reaches 0, item is marked as "consumed" (not deleted)
- Expiry date is optional (some items don't expire)

#### Shelf (Aggregate Root)

```typescript
class Shelf extends Entity<ShelfProps> {
  get name(): string;
  get icon(): ShelfIcon;
  get itemCount(): number;
  get expiringCount(): number;

  static create(props: CreateShelfProps): Shelf;
}
```

**Business rules:**

- A shelf must have a unique name per user (1-50 characters)
- Default shelves are created on first launch: "Fridge", "Pantry", "Medicine", "Subscriptions"
- A shelf cannot be deleted if it contains items (move items first)

### 2.3 Value Objects

#### ExpiryDate

```typescript
class ExpiryDate {
  readonly value: Date;

  isExpired(): boolean;
  daysUntilExpiry(): number;
  isWithinDays(days: number): boolean;

  static create(date: Date): ExpiryDate;
  // Validation: must be a valid date, can be in the past (already expired)
}
```

#### Category

```typescript
class Category {
  readonly value: CategoryType;
  readonly label: string;
  readonly icon: string;

  static readonly FOOD = new Category("food", "Food", "🍎");
  static readonly MEDICINE = new Category("medicine", "Medicine", "💊");
  static readonly SUBSCRIPTION = new Category(
    "subscription",
    "Subscription",
    "🔄",
  );
  static readonly WARRANTY = new Category("warranty", "Warranty", "🛡️");
  static readonly HOUSEHOLD = new Category("household", "Household", "🏠");
  static readonly OTHER = new Category("other", "Other", "📦");

  static fromString(value: string): Category;
}
```

#### ReminderPolicy

```typescript
class ReminderPolicy {
  readonly daysBefore: number;
  readonly enabled: boolean;

  shouldRemindOn(today: Date, expiryDate: ExpiryDate): boolean;

  static default(): ReminderPolicy; // 3 days before
  static custom(days: number): ReminderPolicy;
  static none(): ReminderPolicy;

  // Validation: daysBefore must be 0-365
}
```

### 2.4 Repository Interfaces

```typescript
interface IItemRepository {
  findById(id: string): Promise<Item | null>;
  findByShelf(shelfId: string): Promise<Item[]>;
  findExpiringSoon(withinDays: number): Promise<Item[]>;
  findExpired(): Promise<Item[]>;
  search(query: string): Promise<Item[]>;
  save(item: Item): Promise<void>;
  delete(id: string): Promise<void>;
}

interface IShelfRepository {
  findById(id: string): Promise<Shelf | null>;
  findAll(): Promise<Shelf[]>;
  save(shelf: Shelf): Promise<void>;
  delete(id: string): Promise<void>;
}
```

### 2.5 Domain Services

```typescript
interface IScanService {
  extractFromReceipt(imageUri: string): Promise<ScannedItem[]>;
  extractFromBarcode(barcode: string): Promise<ScannedItem | null>;
}

interface IReminderService {
  scheduleReminder(item: Item): Promise<void>;
  cancelReminder(itemId: string): Promise<void>;
  getUpcomingReminders(): Promise<Reminder[]>;
}
```

### 2.6 Domain Model Diagram

```
┌─────────────────────────────────────────────────┐
│                    Domain Layer                  │
│                                                  │
│  ┌──────────┐         ┌──────────┐              │
│  │  Shelf   │ 1    * │   Item   │  (Aggregate  │
│  │ (Agg Root)├────────┤ (Agg Root)│   Roots)    │
│  └──────────┘         └─────┬────┘              │
│                             │                    │
│                    ┌────────┼────────┐           │
│                    │        │        │           │
│              ┌─────┴──┐ ┌──┴───┐ ┌──┴────────┐  │
│              │Expiry   │ │Categ-│ │Reminder   │  │
│              │Date     │ │ory   │ │Policy     │  │
│              │  (VO)   │ │ (VO) │ │  (VO)     │  │
│              └─────────┘ └──────┘ └───────────┘  │
│                                                  │
│  ┌──────────────┐  ┌─────────────────┐          │
│  │IScanService  │  │IReminderService │          │
│  │ (interface)  │  │  (interface)    │          │
│  └──────────────┘  └─────────────────┘          │
│                                                  │
│  ┌──────────────┐  ┌─────────────────┐          │
│  │IItemRepo     │  │IShelfRepo       │          │
│  │ (interface)  │  │  (interface)    │          │
│  └──────────────┘  └─────────────────┘          │
└─────────────────────────────────────────────────┘
```

---

## 3. Application Services

### 3.1 Use Cases

| Use Case             | Input                                     | Output           | Description                                   |
| -------------------- | ----------------------------------------- | ---------------- | --------------------------------------------- |
| **AddItem**          | name, expiry, category, shelfId, quantity | ItemDTO          | Create a new tracked item                     |
| **ConsumeItem**      | itemId, amount                            | ItemDTO          | Reduce quantity (mark as consumed at 0)       |
| **GetExpiringItems** | withinDays                                | ItemDTO[]        | List items expiring within N days             |
| **GetShelfItems**    | shelfId                                   | ItemDTO[]        | List all items on a shelf                     |
| **ScanReceipt**      | imageUri                                  | ScannedItemDTO[] | AI extracts items from receipt photo          |
| **LookupBarcode**    | barcode                                   | ScannedItemDTO   | AI looks up product from barcode              |
| **CreateShelf**      | name, icon                                | ShelfDTO         | Create a new shelf/location                   |
| **MoveItem**         | itemId, targetShelfId                     | ItemDTO          | Move item between shelves                     |
| **SearchItems**      | query                                     | ItemDTO[]        | Full-text search across all items             |
| **GetDashboard**     | —                                         | DashboardDTO     | Summary: expiring soon, expired, total counts |

### 3.2 Use Case Example

```typescript
class AddItemUseCase {
  constructor(
    private itemRepo: IItemRepository,
    private shelfRepo: IShelfRepository,
    private reminderService: IReminderService,
  ) {}

  async execute(input: AddItemInput): Promise<ItemDTO> {
    // Validate shelf exists
    const shelf = await this.shelfRepo.findById(input.shelfId);
    if (!shelf) throw new ShelfNotFoundError(input.shelfId);

    // Create domain entity (validates business rules)
    const item = Item.create({
      name: input.name,
      quantity: input.quantity,
      expiry: input.expiryDate ? ExpiryDate.create(input.expiryDate) : null,
      category: Category.fromString(input.category),
      shelfId: input.shelfId,
      reminderPolicy: input.reminderDays
        ? ReminderPolicy.custom(input.reminderDays)
        : ReminderPolicy.default(),
    });

    // Persist
    await this.itemRepo.save(item);

    // Schedule reminder if item has expiry
    if (item.expiry) {
      await this.reminderService.scheduleReminder(item);
    }

    return ItemMapper.toDTO(item);
  }
}
```

### 3.3 DTOs

```typescript
interface ItemDTO {
  id: string;
  name: string;
  quantity: number;
  expiryDate: string | null;
  daysUntilExpiry: number | null;
  isExpired: boolean;
  isExpiringSoon: boolean;
  category: string;
  categoryIcon: string;
  shelfId: string;
  shelfName: string;
  reminderDaysBefore: number;
  notes: string | null;
  barcode: string | null;
  imageUrl: string | null;
  createdAt: string;
  updatedAt: string;
}

interface DashboardDTO {
  totalItems: number;
  expiringSoon: number; // within 7 days
  expired: number;
  shelves: ShelfSummaryDTO[];
  urgentItems: ItemDTO[]; // top 5 soonest expiring
}

interface ScannedItemDTO {
  name: string;
  expiryDate: string | null;
  category: string;
  quantity: number;
  confidence: number; // 0-1, AI confidence score
}
```

---

## 4. System Architecture

### 4.1 Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                     │
│  React Native (mobile) | React (web)                     │
│  Screens, Components, Hooks, Stores (Zustand)            │
├─────────────────────────────────────────────────────────┤
│                    Application Layer                      │
│  Use Cases, DTOs, Mappers                                │
│  AddItem, ConsumeItem, ScanReceipt, GetDashboard...      │
├─────────────────────────────────────────────────────────┤
│                      Domain Layer                        │
│  Item, Shelf, ExpiryDate, Category, ReminderPolicy       │
│  IItemRepository, IShelfRepository, IScanService          │
├─────────────────────────────────────────────────────────┤
│                  Infrastructure Layer                     │
│                                                          │
│  MOBILE:   WatermelonDB repo | Supabase sync | Expo      │
│  WEB (M):  Meteor Mongo repo | Meteor Methods | DDP      │
│  WEB (E):  PostgreSQL repo   | Express routes | REST     │
│  SHARED:   OpenAI scan service | Push notifications      │
└─────────────────────────────────────────────────────────┘
```

**Dependency rule:** Every layer depends only on layers below it. Domain depends on nothing.

### 4.2 Folder Structure (Shared Across All Stacks)

```
src/
├── domain/
│   ├── entities/
│   │   ├── Item.ts
│   │   └── Shelf.ts
│   ├── value-objects/
│   │   ├── ExpiryDate.ts
│   │   ├── Category.ts
│   │   └── ReminderPolicy.ts
│   ├── repositories/
│   │   ├── IItemRepository.ts
│   │   └── IShelfRepository.ts
│   ├── services/
│   │   ├── IScanService.ts
│   │   └── IReminderService.ts
│   └── errors/
│       └── DomainError.ts
├── application/
│   ├── use-cases/
│   │   ├── AddItemUseCase.ts
│   │   ├── ConsumeItemUseCase.ts
│   │   ├── GetExpiringItemsUseCase.ts
│   │   ├── GetDashboardUseCase.ts
│   │   ├── ScanReceiptUseCase.ts
│   │   ├── LookupBarcodeUseCase.ts
│   │   ├── CreateShelfUseCase.ts
│   │   ├── MoveItemUseCase.ts
│   │   └── SearchItemsUseCase.ts
│   ├── dtos/
│   │   ├── ItemDTO.ts
│   │   ├── ShelfDTO.ts
│   │   ├── DashboardDTO.ts
│   │   └── ScannedItemDTO.ts
│   └── mappers/
│       ├── ItemMapper.ts
│       └── ShelfMapper.ts
├── infrastructure/        # ← THIS LAYER CHANGES PER STACK
│   ├── persistence/
│   ├── services/
│   └── adapters/
└── presentation/          # ← React Native OR React
    ├── screens/           # (mobile) or pages/ (web)
    ├── components/
    ├── hooks/
    └── stores/
```

### 4.3 Stack-Specific Infrastructure

#### Mobile (React Native + Expo)

```
infrastructure/
├── persistence/
│   └── WatermelonItemRepository.ts    # implements IItemRepository
│   └── WatermelonShelfRepository.ts   # implements IShelfRepository
├── services/
│   ├── OpenAIScanService.ts           # implements IScanService
│   ├── ExpoNotificationService.ts     # implements IReminderService
│   └── SupabaseSyncService.ts         # cloud sync
└── adapters/
    ├── BarcodeScannerAdapter.ts       # Expo Camera
    └── ImagePickerAdapter.ts          # Expo ImagePicker
```

#### Web — Meteor.js

```
infrastructure/
├── persistence/
│   └── MeteorItemRepository.ts        # Mongo.Collection → IItemRepository
│   └── MeteorShelfRepository.ts       # Mongo.Collection → IShelfRepository
├── services/
│   ├── OpenAIScanService.ts           # same interface, server-side call
│   └── MeteorReminderService.ts       # Meteor scheduler
└── meteor/
    ├── publications.ts                # Meteor.publish
    └── methods.ts                     # Meteor.methods (thin → use cases)
```

#### Web — Express

```
infrastructure/
├── persistence/
│   └── PostgresItemRepository.ts      # pg Pool → IItemRepository
│   └── PostgresShelfRepository.ts     # pg Pool → IShelfRepository
├── services/
│   ├── OpenAIScanService.ts           # same interface, server-side call
│   └── NodeCronReminderService.ts     # cron-based reminders
└── express/
    ├── routes/
    │   ├── itemRoutes.ts              # REST endpoints (thin → use cases)
    │   └── shelfRoutes.ts
    └── middleware/
        ├── auth.ts
        └── errorHandler.ts
```

---

## 5. Infrastructure

### 5.1 Docker Setup (Web Variants)

```dockerfile
# Dockerfile — Multi-stage production build
FROM node:20-alpine AS builder
WORKDIR /opt/app
COPY package*.json ./
RUN npm ci --only=production
COPY src/ ./src/

FROM node:20-alpine AS runner
RUN addgroup -g 1001 -S appuser && adduser -S appuser -u 1001
WORKDIR /opt/app
COPY --from=builder --chown=appuser:appuser /opt/app ./
USER appuser
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD wget -q --spider http://localhost:3000/health || exit 1
CMD ["node", "src/server.js"]
```

```yaml
# docker-compose.yml — Base (environment-agnostic)
services:
  app:
    build: .
    image: shelflife:latest
    networks:
      - app_net
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:3000/health"]
      interval: 30s

  db:
    image: postgres:16-alpine # or mongo:7 for Meteor variant
    networks:
      - app_net
    volumes:
      - db_data:/var/lib/postgresql/data

networks:
  app_net:

volumes:
  db_data:
```

```yaml
# docker-compose.override.yml — Development (auto-loaded)
services:
  app:
    ports:
      - "3000:3000"
    volumes:
      - ./src:/opt/app/src:ro
    environment:
      - NODE_ENV=development
      - LOG_LEVEL=debug

  db:
    ports:
      - "5432:5432"
    environment:
      - POSTGRES_DB=shelflife_dev
      - POSTGRES_USER=dev
      - POSTGRES_PASSWORD=dev
```

### 5.2 GCP Cloud Run Deployment

```bash
# Build and deploy
docker build -t gcr.io/PROJECT_ID/shelflife:latest .
docker push gcr.io/PROJECT_ID/shelflife:latest
gcloud run deploy shelflife \
  --image gcr.io/PROJECT_ID/shelflife:latest \
  --platform managed \
  --region us-central1 \
  --min-instances 0 \
  --max-instances 5 \
  --set-secrets DB_PASSWORD=shelflife-db-password:latest
```

### 5.3 CI/CD Pipeline

```yaml
# cloudbuild.yaml
steps:
  - name: "node:20-alpine"
    entrypoint: npm
    args: ["ci"]
  - name: "node:20-alpine"
    entrypoint: npm
    args: ["test"]
  - name: "gcr.io/cloud-builders/docker"
    args: ["build", "-t", "gcr.io/$PROJECT_ID/shelflife:$COMMIT_SHA", "."]
  - name: "gcr.io/cloud-builders/docker"
    args: ["push", "gcr.io/$PROJECT_ID/shelflife:$COMMIT_SHA"]
  - name: "gcr.io/google.com/cloudsdktool/cloud-sdk"
    args:
      [
        "run",
        "deploy",
        "shelflife",
        "--image=gcr.io/$PROJECT_ID/shelflife:$COMMIT_SHA",
        "--region=us-central1",
        "--platform=managed",
      ]
```

---

## 6. Data & Sync Strategy

### 6.1 Database Schemas

#### PostgreSQL (Express variant)

```sql
CREATE TABLE shelves (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id),
  name VARCHAR(50) NOT NULL,
  icon VARCHAR(20) NOT NULL DEFAULT '📦',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, name)
);

CREATE TABLE items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shelf_id UUID NOT NULL REFERENCES shelves(id),
  user_id UUID NOT NULL REFERENCES users(id),
  name VARCHAR(100) NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity >= 0),
  expiry_date DATE,
  category VARCHAR(20) NOT NULL DEFAULT 'other',
  reminder_days_before INTEGER DEFAULT 3 CHECK (reminder_days_before BETWEEN 0 AND 365),
  reminder_enabled BOOLEAN DEFAULT TRUE,
  notes TEXT,
  barcode VARCHAR(50),
  image_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_items_expiry ON items(expiry_date) WHERE expiry_date IS NOT NULL;
CREATE INDEX idx_items_shelf ON items(shelf_id);
CREATE INDEX idx_items_user ON items(user_id);
```

#### MongoDB (Meteor variant)

```javascript
// Collection: items
{
  _id: String,
  userId: String,
  shelfId: String,
  name: String,          // max 100 chars
  quantity: Number,       // >= 0
  expiryDate: Date,       // optional
  category: String,       // enum: food, medicine, subscription, warranty, household, other
  reminderPolicy: {
    daysBefore: Number,
    enabled: Boolean
  },
  notes: String,
  barcode: String,
  imageUrl: String,
  createdAt: Date,
  updatedAt: Date
}

// Collection: shelves
{
  _id: String,
  userId: String,
  name: String,           // max 50 chars, unique per user
  icon: String,
  createdAt: Date,
  updatedAt: Date
}
```

### 6.2 Offline-First Strategy (Mobile)

Same pattern proven in production apps:

1. **WatermelonDB** stores all data locally in SQLite
2. Items created/edited offline are queued in a sync table
3. When connection resumes, sync pushes changes to Supabase
4. Conflict resolution: last-write-wins with timestamp comparison
5. Server is the source of truth; local is the working copy

---

## 7. User Stories & Features

### 7.1 MVP Scope

| #   | User Story                                                                                  | Priority |
| --- | ------------------------------------------------------------------------------------------- | -------- |
| 1   | As a user, I want to add an item with name, expiry date, and category so I can track it     | P0       |
| 2   | As a user, I want to see a dashboard of items expiring soon so I can take action            | P0       |
| 3   | As a user, I want to organize items into shelves (locations) so I can find them             | P0       |
| 4   | As a user, I want to reduce an item's quantity when I use it so my inventory stays accurate | P0       |
| 5   | As a user, I want to search my items by name so I can quickly check if I have something     | P0       |
| 6   | As a user, I want to get reminded before items expire so I don't waste them                 | P1       |
| 7   | As a user, I want to scan a receipt and auto-add items so I save time                       | P1       |
| 8   | As a user, I want to scan a barcode to look up product details so I enter less data         | P1       |
| 9   | As a user, I want my data available offline so I can check my pantry without internet       | P1       |
| 10  | As a user, I want to see expired items separately so I can discard them                     | P2       |

### 7.2 Feature Details

#### Feature 1: Add Item

**Screen:** Add Item Form
**Fields:**

- Name (required, 1-100 chars)
- Category (picker: Food, Medicine, Subscription, Warranty, Household, Other)
- Shelf (picker from existing shelves, required)
- Expiry Date (date picker, optional)
- Quantity (number input, default 1)
- Remind me (toggle + days before picker, default 3 days)
- Notes (optional text)
- Photo (optional, camera or gallery)

**Acceptance criteria:**

- [ ] Form validates name length and required fields
- [ ] Saving creates Item entity via AddItemUseCase
- [ ] Item appears on dashboard and shelf view immediately
- [ ] If expiry date is set and reminders enabled, notification is scheduled

#### Feature 2: Dashboard

**Screen:** Home / Dashboard
**Sections:**

- **Expiring Soon** (next 7 days) — sorted by soonest first
- **Expired** (count badge, tap to expand)
- **Shelves** — grid of shelf cards with item counts
- **Quick Add** — floating action button

**Acceptance criteria:**

- [ ] Dashboard loads in under 500ms (cached/local data)
- [ ] Expiring items show days remaining (e.g., "Expires in 2 days")
- [ ] Expired items show "Expired 3 days ago" in red
- [ ] Tapping a shelf navigates to shelf detail with its items

#### Feature 7: Scan Receipt (AI)

**Flow:**

1. User taps "Scan Receipt"
2. Camera opens → user takes photo
3. Photo sent to OpenAI Vision API with prompt
4. API returns list of items with names, quantities, estimated expiry
5. User reviews extracted items, edits as needed, confirms
6. Items are batch-created via AddItemUseCase

**AI Prompt:**

```
Analyze this receipt photo. Extract each purchased item with:
- name (product name, brief)
- quantity (number purchased)
- category (food, medicine, household, other)
- estimatedExpiryDays (typical shelf life in days, null if unknown)

Return as JSON array. Be conservative with expiry estimates.
```

**Acceptance criteria:**

- [ ] Camera captures clear image
- [ ] AI extracts items with >80% name accuracy on clear receipts
- [ ] User can edit/delete extracted items before saving
- [ ] Graceful fallback if AI fails (manual entry)

---

## 8. AI Features

### 8.1 Receipt Scanning (OpenAI Vision)

```typescript
class OpenAIScanService implements IScanService {
  async extractFromReceipt(imageUri: string): Promise<ScannedItem[]> {
    const base64 = await readAsBase64(imageUri);
    const response = await openai.chat.completions.create({
      model: "gpt-4o",
      messages: [
        {
          role: "user",
          content: [
            { type: "text", text: RECEIPT_SCAN_PROMPT },
            {
              type: "image_url",
              image_url: { url: `data:image/jpeg;base64,${base64}` },
            },
          ],
        },
      ],
      response_format: { type: "json_object" },
    });
    return parseScannedItems(response);
  }
}
```

### 8.2 Barcode Lookup

```typescript
async extractFromBarcode(barcode: string): Promise<ScannedItem | null> {
  // First: try Open Food Facts API (free, no AI cost)
  const product = await openFoodFacts.getProduct(barcode);
  if (product) return mapToScannedItem(product);

  // Fallback: ask AI
  const response = await openai.chat.completions.create({
    model: 'gpt-4o-mini',
    messages: [{
      role: 'user',
      content: `Product barcode: ${barcode}. What product is this? Return JSON: { name, category, typicalShelfLifeDays }`
    }]
  });
  return parseScannedItem(response);
}
```

### 8.3 AI Architecture Decision

AI services are behind the `IScanService` interface. The domain and application layers never import OpenAI directly. This means:

- Tests mock `IScanService` — no API calls in tests
- Switching from OpenAI to another provider requires changing one file
- Offline mode works because scan is optional (manual entry always available)

---

## 9. API Contracts

### 9.1 REST API (Express Variant)

| Method   | Path                         | Body             | Response         | Description      |
| -------- | ---------------------------- | ---------------- | ---------------- | ---------------- |
| `GET`    | `/api/dashboard`             | —                | DashboardDTO     | Home screen data |
| `GET`    | `/api/items?shelf=:id`       | —                | ItemDTO[]        | Items by shelf   |
| `GET`    | `/api/items/expiring?days=7` | —                | ItemDTO[]        | Expiring items   |
| `GET`    | `/api/items/search?q=:query` | —                | ItemDTO[]        | Search items     |
| `POST`   | `/api/items`                 | AddItemInput     | ItemDTO          | Add item         |
| `PATCH`  | `/api/items/:id/consume`     | { amount }       | ItemDTO          | Consume quantity |
| `PATCH`  | `/api/items/:id/move`        | { shelfId }      | ItemDTO          | Move item        |
| `DELETE` | `/api/items/:id`             | —                | —                | Delete item      |
| `GET`    | `/api/shelves`               | —                | ShelfDTO[]       | All shelves      |
| `POST`   | `/api/shelves`               | CreateShelfInput | ShelfDTO         | Create shelf     |
| `POST`   | `/api/scan/receipt`          | { imageBase64 }  | ScannedItemDTO[] | AI scan receipt  |
| `POST`   | `/api/scan/barcode`          | { barcode }      | ScannedItemDTO   | Barcode lookup   |

### 9.2 Meteor Methods (Meteor Variant)

```typescript
// Write operations (Methods)
'items.add'(input: AddItemInput): ItemDTO
'items.consume'(itemId: string, amount: number): ItemDTO
'items.move'(itemId: string, shelfId: string): ItemDTO
'items.delete'(itemId: string): void
'shelves.create'(input: CreateShelfInput): ShelfDTO
'scan.receipt'(imageBase64: string): ScannedItemDTO[]
'scan.barcode'(barcode: string): ScannedItemDTO

// Read operations (Publications)
'items.byShelf'(shelfId: string)
'items.expiring'(withinDays: number)
'shelves.all'()
'dashboard'()
```

---

## 10. Performance Requirements

| Metric                | Target              | How to Achieve                                |
| --------------------- | ------------------- | --------------------------------------------- |
| Dashboard load        | < 500ms             | Local-first (WatermelonDB), indexed queries   |
| Add item              | < 200ms (perceived) | Optimistic UI, background sync                |
| Receipt scan          | < 5s                | OpenAI Vision API, show loading state         |
| Barcode lookup        | < 2s                | Open Food Facts first (fast), AI fallback     |
| Search                | < 300ms             | SQLite FTS / MongoDB text index / PG tsvector |
| App startup           | < 2s                | Lazy load shelves, preload dashboard          |
| Offline → online sync | < 10s for 100 items | Batch sync, conflict resolution               |

---

## 11. Testing Strategy

### 11.1 Test Distribution

| Layer              | What to Test                                      | Tools            | Target Coverage |
| ------------------ | ------------------------------------------------- | ---------------- | --------------- |
| **Domain**         | Item, Shelf, ExpiryDate, Category, ReminderPolicy | Jest             | 100%            |
| **Application**    | Use cases with mock repositories                  | Jest             | 95%+            |
| **Infrastructure** | Repository implementations, API routes            | Jest + Supertest | 80%+            |
| **Presentation**   | Store logic, critical hooks                       | Jest + RNTL      | 70%+            |

### 11.2 Example Tests

```typescript
// domain/ExpiryDate.test.ts
describe("ExpiryDate", () => {
  it("should report expired when date is in the past", () => {
    const expiry = ExpiryDate.create(new Date("2026-01-01"));
    expect(expiry.isExpired()).toBe(true);
  });

  it("should calculate days until expiry", () => {
    const futureDate = new Date();
    futureDate.setDate(futureDate.getDate() + 5);
    const expiry = ExpiryDate.create(futureDate);
    expect(expiry.daysUntilExpiry()).toBe(5);
  });

  it("should report expiring soon within threshold", () => {
    const futureDate = new Date();
    futureDate.setDate(futureDate.getDate() + 3);
    const expiry = ExpiryDate.create(futureDate);
    expect(expiry.isWithinDays(7)).toBe(true);
    expect(expiry.isWithinDays(2)).toBe(false);
  });
});

// application/AddItemUseCase.test.ts
describe("AddItemUseCase", () => {
  it("should create item and schedule reminder", async () => {
    const mockItemRepo = { save: jest.fn() };
    const mockShelfRepo = { findById: jest.fn().mockResolvedValue(mockShelf) };
    const mockReminder = { scheduleReminder: jest.fn() };

    const useCase = new AddItemUseCase(
      mockItemRepo,
      mockShelfRepo,
      mockReminder,
    );
    const result = await useCase.execute({
      name: "Milk",
      quantity: 1,
      expiryDate: "2026-04-20",
      category: "food",
      shelfId: "shelf-1",
    });

    expect(result.name).toBe("Milk");
    expect(mockItemRepo.save).toHaveBeenCalledTimes(1);
    expect(mockReminder.scheduleReminder).toHaveBeenCalledTimes(1);
  });

  it("should throw when shelf does not exist", async () => {
    const mockShelfRepo = { findById: jest.fn().mockResolvedValue(null) };
    const useCase = new AddItemUseCase(
      mockItemRepo,
      mockShelfRepo,
      mockReminder,
    );

    await expect(
      useCase.execute({ ...input, shelfId: "nonexistent" }),
    ).rejects.toThrow(ShelfNotFoundError);
  });
});
```

---

## 12. Teaching Coverage Map

This shows which ShelfLife feature maps to which teaching series and module:

| ShelfLife Feature                        | Series   | Teaching Module | Concept Demonstrated                         |
| ---------------------------------------- | -------- | --------------- | -------------------------------------------- |
| Item entity, Shelf entity                | S1, S2   | 01, 02          | SOLID, DDD entities                          |
| ExpiryDate, Category, ReminderPolicy VOs | S2       | 02              | Value Objects, immutability                  |
| IItemRepository, IShelfRepository        | S2, S3   | 02, 03          | Repository pattern, dependency inversion     |
| AddItemUseCase, GetDashboard             | S3       | 03              | Clean Architecture use cases, DTOs           |
| WatermelonDB repository                  | S4       | 04              | Mobile offline persistence                   |
| Zustand stores + hooks                   | S4       | 04              | State management                             |
| Domain + use case tests                  | S5       | 05              | Testing pyramid, mocks                       |
| OpenAI receipt scanning                  | S6       | 06              | AI as domain service                         |
| Supabase sync                            | S4, S7   | 04, 07          | Offline-first, sync architecture             |
| Dockerfile, docker-compose               | S8       | 09              | Multi-stage builds, compose override         |
| Meteor + Express repos                   | S9       | 10              | Same domain, different infrastructure        |
| React frontend                           | S10      | 10              | Component architecture, PWA                  |
| PostgreSQL + MongoDB schemas             | S11      | 10              | Database design decisions                    |
| Cloud Run deployment                     | S12      | 11              | Serverless containers, CI/CD                 |
| Health checks, monitoring                | S11, S12 | 09, 11          | Production patterns                          |
| Barcode scan + Open Food Facts           | S6       | 06              | External API integration                     |
| Reminders / notifications                | S4, S9   | 04, 10          | Platform-specific services behind interfaces |

**Every concept in the teaching series is demonstrated with ShelfLife code.** ShelfLife is the sole teaching project — the project viewers build alongside the videos across web and mobile tracks.
