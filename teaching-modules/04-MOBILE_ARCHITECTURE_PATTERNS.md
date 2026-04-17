# Module 04: Mobile Architecture Patterns

> **Evergreen rating:** ★★★★☆ — Patterns are timeless; specific frameworks change. Teach the pattern, show the framework.

---

## Why This Module Matters

Mobile apps have unique constraints: offline usage, limited resources, complex navigation, platform differences. The architectural patterns for handling these are the same whether you use React Native, Flutter, Swift, or Kotlin. Teach the patterns; the frameworks are implementation details.

---

## Core Concepts to Teach

### 1. State Management Patterns

**The Problem:** UI state, server state, and domain state are different things. Mixing them causes bugs.

**Pattern: Separation of State Concerns**
| State Type | What It Is | ShelfLife Implementation |
|-----------|------------|---------------------------|
| Domain state | Business entities, value objects | `Item`, `Shelf` entities |
| Server state | Remote data, sync status | React Query cache |
| UI state | Loading, errors, selections | Zustand stores |
| Navigation state | Current screen, params | React Navigation |

**ShelfLife example:**

```typescript
// Zustand store — UI orchestration only
const useItemStore = create((set) => ({
  items: [],
  isLoading: false,
  addItem: async (input) => {
    set({ isLoading: true });
    await addItemUseCase.execute(input); // delegates to use case
    set({ isLoading: false });
  },
}));
```

**Key insight:** The store calls use cases. It does NOT contain business logic.

### 2. Offline-First Architecture

**The Problem:** Mobile apps must work without internet. Period.

**Pattern: Local-First with Background Sync**

```
User Action → Write to Local DB → Update UI Immediately
                    ↓ (background)
              Sync Queue → Network Check → Push to Cloud
                    ↓ (on conflict)
              Conflict Resolution → Merge or Last-Write-Wins
```

**ShelfLife implementation:**

- WatermelonDB for local SQLite storage
- SyncService for cloud sync with Supabase
- UploadQueueService for media file uploads
- useNetwork hook for connectivity awareness
- SyncStatusBar for user feedback

**Key files to reference:**

- `WatermelonItemRepository.ts` — local persistence
- `SyncService.ts` — sync orchestration
- `UploadQueueService.ts` — queue-based media uploads
- `syncStore.ts` — sync state management

### 3. Repository Pattern for Mobile

**Two implementations, one interface:**

```
IStreamRepository (domain interface)
    ├── WatermelonStreamRepository (offline SQLite — production)
    └── InMemoryStreamRepository (Map-based — fallback/testing)
```

**Why this matters on mobile:**

- Test without database setup
- Run in Expo Go (no native modules) with in-memory fallback
- Swap to a different local DB without touching business logic

### 4. Navigation Architecture

**Pattern: Type-Safe Stack Navigation**

```
RootNavigator
    ├── AuthStack (Login, Signup)
    ├── MainTabs
    │   ├── StreamStack (List, Detail, Create)
    │   ├── InsightStack (List, Detail)
    │   └── SettingsStack
    └── Modals
```

**Key decisions:**

- Each tab has its own stack navigator
- Deep linking support from day one
- Type-safe route params (TypeScript generics)
- Navigation state separate from app state

### 5. Custom Hooks as Adapters

**Pattern: Hook = Bridge between Use Case and UI**

```typescript
// Hook wraps the use case + handles loading/error/UI state
function useCreateStream() {
  const { createStreamUseCase } = useDependencies();
  const [isLoading, setIsLoading] = useState(false);

  const create = async (text: string) => {
    setIsLoading(true);
    try {
      return await createStreamUseCase.execute({ text });
    } finally {
      setIsLoading(false);
    }
  };

  return { create, isLoading };
}
```

**Why:** Screens stay dumb. Hooks handle the orchestration. Use cases handle the business logic.

### 6. Performance Patterns

**FlatList optimization:**

- `keyExtractor` with stable IDs
- `getItemLayout` for fixed-height items
- `windowSize` tuning
- `React.memo` on list items
- Avoid inline functions in renderItem

**Image/media handling:**

- Lazy loading with placeholders
- Image caching (expo-image or react-native-fast-image)
- Compress before upload
- Progressive loading for large images

---

## Lesson Structure (Video Script Outline)

### Episode 1: "Mobile App Architecture That Scales" (20 min)

```
0:00 - Hook: "Most mobile apps are a mess by version 2. Here's how to prevent that."
1:00 - Mobile-specific challenges (offline, performance, navigation, state)
4:00 - Clean Architecture applied to mobile (layer tour)
8:00 - State management: domain vs UI vs server state
12:00 - The composition root (DependencyProvider walkthrough)
16:00 - "Your mobile app is just a UI plugged into your domain"
18:00 - CTA
```

### Episode 2: "State Management Done Right" (18 min)

```
Build a Zustand store that delegates to use cases.
Show: store has NO business logic — just orchestration.
Compare: "fat store" (anti-pattern) vs "thin store" (correct).
```

### Episode 3: "Offline-First Architecture" (25 min)

```
This is a longer episode — core concept for mobile.
Build local-first CRUD with WatermelonDB.
Add sync to Supabase.
Show the app working fully offline.
```

---

## Key Diagrams to Create

1. **State ownership** — Which layer owns which state (table)
2. **Offline sync flow** — Local write → queue → sync → resolve
3. **Navigation tree** — Visual hierarchy of stacks and screens
4. **Hook adapter pattern** — Use case → Hook → Screen (flow diagram)

---

## Recommended Reading

- _Building Mobile Apps at Scale_ by Gergely Orosz
- _React Native documentation_ — Architecture section
- _Offline First_ by Ola Gasidlo (web manifesto, applies to mobile)
