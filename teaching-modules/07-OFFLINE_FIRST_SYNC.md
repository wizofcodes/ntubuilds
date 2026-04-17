# Module 07: Offline-First & Sync Architecture

> **Evergreen rating:** ★★★★★ — Mobile devices go offline. This reality hasn't changed in 15 years and won't change in the next 15.

---

## Why This Module Matters

"Works offline" separates professional mobile apps from hobby projects. Users don't care about your sync strategy — they care that the app works on the subway, on a plane, and with spotty WiFi. The patterns for offline-first are well-established and framework-independent.

---

## Core Concepts to Teach

### 1. Local-First Principle

**Rule:** Write to local storage FIRST. Sync to the cloud SECOND.

```
Traditional (Cloud-First):
  User Action → API Call → Wait... → Success → Update UI
                              ↓
                         Network Error → ❌ Failed

Offline-First (Local-First):
  User Action → Write Local DB → Update UI ✅ (instant)
                     ↓ (background, non-blocking)
                Sync to Cloud → Success ✅ / Retry Later ⏳
```

**Why local-first wins:**

- Instant UI response (no loading spinners for writes)
- Works without network
- Naturally handles poor connectivity
- User never loses data

### 2. Data Architecture

**ShelfLife storage layers:**

```
┌─────────────────────────────────────┐
│  Presentation (Zustand Stores)      │  ← UI state (reactive)
├─────────────────────────────────────┤
│  Application (Use Cases)            │  ← orchestration
├─────────────────────────────────────┤
│  Domain (Entities, Repositories)    │  ← business rules
├─────────────────────────────────────┤
│  Infrastructure                     │
│  ┌──────────────┐ ┌──────────────┐  │
│  │ WatermelonDB │ │   Supabase   │  │  ← local + remote
│  │  (SQLite)    │ │   (Postgres) │  │
│  └──────────────┘ └──────────────┘  │
└─────────────────────────────────────┘
```

**Key:** The domain and application layers don't know (or care) which storage is being used. The repository interface abstracts it.

### 3. Sync Strategies

| Strategy                  | How It Works                         | When to Use                    |
| ------------------------- | ------------------------------------ | ------------------------------ |
| **Last-Write-Wins**       | Timestamp-based, latest change wins  | Simple apps, non-critical data |
| **Merge**                 | Combine changes from both sides      | Collaborative editing          |
| **Manual Resolution**     | Ask the user                         | Critical data, rare conflicts  |
| **Operational Transform** | Transform operations for consistency | Real-time collaboration        |

**ShelfLife uses Last-Write-Wins** — for a personal inventory app, the latest edit is always correct.

### 4. Sync Service Architecture

```typescript
class SyncService {
  constructor(
    private localRepo: IStreamRepository, // WatermelonDB
    private remoteClient: SupabaseClient, // Supabase
    private networkService: INetworkService,
  ) {}

  async sync(): Promise<SyncResult> {
    if (!(await this.networkService.isConnected())) {
      return { status: "offline", synced: 0 };
    }

    // 1. Push local changes to remote
    const localChanges = await this.localRepo.getUnsyncedChanges();
    await this.pushChanges(localChanges);

    // 2. Pull remote changes to local
    const remoteChanges = await this.pullChanges();
    await this.applyChanges(remoteChanges);

    return {
      status: "success",
      synced: localChanges.length + remoteChanges.length,
    };
  }
}
```

### 5. Upload Queue Pattern

**Problem:** Large files (audio, images) need special handling — can't sync like text data.

```
File Created → Add to Upload Queue (persisted)
                     │
                     ├── Check Network → Online → Upload → Mark Complete
                     │                    │
                     │                    └── Failed → Retry (exponential backoff)
                     │
                     └── Offline → Wait for connectivity → Process queue
```

**ShelfLife implementation:**

```typescript
class UploadQueueService {
  private queue: QueueItem[] = [];

  async enqueue(item: {
    type: "audio" | "image";
    localUri: string;
    streamId: string;
  }) {
    this.queue.push({ ...item, status: "pending", retries: 0 });
    await this.processQueue();
  }

  async processQueue() {
    if (!(await this.networkService.isConnected())) return;

    for (const item of this.queue.filter((i) => i.status === "pending")) {
      try {
        await this.upload(item);
        item.status = "completed";
      } catch (error) {
        item.retries++;
        if (item.retries >= MAX_RETRIES) item.status = "failed";
      }
    }
  }
}
```

### 6. Network-Aware UI

**Pattern:** Show sync status without being annoying.

```
┌─────────────────────────────────────┐
│ ⚪ Synced    — normal state (hidden) │
│ 🔄 Syncing   — brief indicator      │
│ 📴 Offline   — subtle banner        │  ← SyncStatusBar component
│ ⚠️ Sync Error — actionable message   │
│ ⏳ Queued    — items waiting         │
└─────────────────────────────────────┘
```

**Rules:**

- Don't interrupt the user for sync status
- Show offline state clearly but non-intrusively
- Let users trigger manual sync
- Never show "connection error" as a blocking modal

### 7. Conflict Resolution

**Simple approach for personal data (ShelfLife):**

```
Local timestamp > Remote timestamp → Keep local
Remote timestamp > Local timestamp → Keep remote
```

**Complex approach for shared data:**

```
1. Detect conflict (same record modified on both sides)
2. Merge non-conflicting fields automatically
3. For conflicting fields: ask user OR keep both versions
```

### 8. Data Integrity

- **Idempotent operations:** Running sync twice produces the same result
- **Atomic writes:** Either the whole record syncs or none of it
- **Soft deletes:** Mark as deleted, don't actually remove until synced
- **Sync tokens:** Track last sync point to avoid re-syncing everything

---

## Lesson Structure (Video Script Outline)

### Episode 1: "Offline-First Architecture" (25 min)

```
0:00 - Hook: "Turn on airplane mode. Does your app still work?"
1:00 - Local-first vs cloud-first (diagram comparison)
3:00 - Why offline-first wins (UX, reliability, performance)
6:00 - Data architecture layers
9:00 - WatermelonDB setup (live code)
14:00 - Build a repo that saves locally
18:00 - Test: airplane mode still works
20:00 - The sync problem (preview next episode)
24:00 - CTA
```

### Episode 2: "Sync Architecture: Local to Cloud" (22 min)

```
Build SyncService from scratch.
Push local changes, pull remote changes.
Handle conflicts with last-write-wins.
Show Supabase as the remote (but could be any backend).
Demo: make changes offline, go online, watch sync happen.
```

### Episode 3: "Upload Queues & Network Awareness" (18 min)

```
Build UploadQueueService.
Queue audio and image files.
Process queue when online, retry on failure.
Build SyncStatusBar component.
UseNetwork hook for connectivity detection.
```

---

## Key Diagrams to Create

1. **Local-first flow** — Write local → sync background (sequence diagram)
2. **Sync service** — Push/pull with conflict detection (flow chart)
3. **Upload queue** — States: pending → uploading → completed/failed
4. **Network-aware UI** — State machine for sync status display
5. **Architecture layers** — Where local and remote storage live in Clean Arch

---

## Recommended Reading

- _Designing Data-Intensive Applications_ by Martin Kleppmann (Ch. 5: Replication)
- _Local-First Software_ — Ink & Switch research paper
- WatermelonDB documentation (sync patterns)
- Supabase Realtime documentation
