# Module 10: Web App Architecture (Meteor.js, Express, React)

> **Evergreen rating:** ★★★★☆ — Clean Architecture principles applied to web are timeless. Meteor.js and Express specifics shift with major versions, but the architectural patterns transfer to any server framework.

---

## Why This Module Matters

Most web tutorials teach developers to use a framework. This module teaches how to architect a web application so the framework becomes a replaceable implementation detail. The same Clean Architecture and DDD principles from the foundations (S1–S3) apply here — proving the patterns are platform-agnostic.

---

## Core Concepts to Teach

### 1. Two Stacks, One Architecture

**Stack A — Meteor.js + MongoDB:**

- Full-stack in one framework (client + server + build)
- Real-time by default (DDP protocol)
- Rapid prototyping, fast time-to-market
- Best for: MVPs, real-time apps, small teams

**Stack B — Express + PostgreSQL:**

- Traditional request/response model
- Maximum control, large ecosystem
- SQL with proper relational modeling
- Best for: APIs, microservices, complex queries

**Architecture is identical:**

```
src/
├── domain/           # Entities, Value Objects, Repository interfaces
│   ├── entities/
│   ├── value-objects/
│   └── repositories/  (interfaces only)
├── application/      # Use Cases, DTOs
│   ├── use-cases/
│   └── dtos/
├── infrastructure/   # Framework-specific implementations
│   ├── meteor/       # Meteor publications, methods, Mongo repos
│   ├── express/      # Routes, middleware, Postgres repos
│   └── persistence/
└── presentation/     # React components (shared between both)
    ├── components/
    ├── hooks/
    └── pages/
```

**Teaching point:** The domain and application layers are copy-paste identical between stacks. Only infrastructure changes. This is Clean Architecture's payoff.

---

### 2. Clean Architecture on the Server

**Domain Layer (identical for both stacks):**

```typescript
// domain/entities/Project.ts
export class Project extends Entity<ProjectProps> {
  get name(): string {
    return this.props.name;
  }
  get ownerId(): string {
    return this.props.ownerId;
  }

  static create(props: CreateProjectProps): Project {
    if (!props.name || props.name.trim().length === 0) {
      throw new DomainError("Project name is required");
    }
    return new Project({ ...props, createdAt: new Date() });
  }
}

// domain/repositories/IProjectRepository.ts
export interface IProjectRepository {
  findById(id: string): Promise<Project | null>;
  findByOwner(ownerId: string): Promise<Project[]>;
  save(project: Project): Promise<void>;
  delete(id: string): Promise<void>;
}
```

**Application Layer (identical for both stacks):**

```typescript
// application/use-cases/CreateProjectUseCase.ts
export class CreateProjectUseCase {
  constructor(private projectRepo: IProjectRepository) {}

  async execute(input: CreateProjectDTO): Promise<ProjectDTO> {
    const project = Project.create({
      name: input.name,
      ownerId: input.userId,
    });
    await this.projectRepo.save(project);
    return ProjectMapper.toDTO(project);
  }
}
```

**Infrastructure — Meteor implementation:**

```typescript
// infrastructure/meteor/MeteorProjectRepository.ts
export class MeteorProjectRepository implements IProjectRepository {
  private collection = new Mongo.Collection<ProjectDocument>("projects");

  async findById(id: string): Promise<Project | null> {
    const doc = this.collection.findOne({ _id: id });
    return doc ? ProjectMapper.toDomain(doc) : null;
  }

  async save(project: Project): Promise<void> {
    this.collection.upsert(
      { _id: project.id },
      { $set: ProjectMapper.toPersistence(project) },
    );
  }
}
```

**Infrastructure — Express implementation:**

```typescript
// infrastructure/express/PostgresProjectRepository.ts
export class PostgresProjectRepository implements IProjectRepository {
  constructor(private pool: Pool) {}

  async findById(id: string): Promise<Project | null> {
    const result = await this.pool.query(
      "SELECT * FROM projects WHERE id = $1",
      [id],
    );
    return result.rows[0] ? ProjectMapper.toDomain(result.rows[0]) : null;
  }

  async save(project: Project): Promise<void> {
    await this.pool.query(
      `INSERT INTO projects (id, name, owner_id, created_at)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (id) DO UPDATE SET name = $2`,
      [project.id, project.name, project.ownerId, project.createdAt],
    );
  }
}
```

---

### 3. Meteor.js Specifics

**Publications & Subscriptions (real-time data):**

```typescript
// server/publications.ts
Meteor.publish("projects.byOwner", function () {
  if (!this.userId) return this.ready();
  return ProjectsCollection.find({ ownerId: this.userId });
});

// client/hooks/useProjects.ts
export function useProjects() {
  const subscription = useSubscribe("projects.byOwner");
  const projects = useFind(() => ProjectsCollection.find());
  return { loading: !subscription(), projects };
}
```

**Meteor Methods (RPC-style API):**

```typescript
// server/methods.ts
Meteor.methods({
  "projects.create"(input: CreateProjectDTO) {
    if (!this.userId) throw new Meteor.Error("not-authorized");
    const useCase = container.resolve(CreateProjectUseCase);
    return useCase.execute({ ...input, userId: this.userId });
  },
});
```

**Teaching points:**

- Meteor Methods are the "controller" layer — thin, delegate to use cases
- Publications are read-side, Methods are write-side (natural CQRS)
- DDP handles real-time sync — no WebSocket boilerplate
- Trade-off: Meteor's magic is great until you need to break out of it

---

### 4. Express Specifics

**Routes as controllers:**

```typescript
// infrastructure/express/routes/projectRoutes.ts
const router = express.Router();

router.post("/", authenticate, async (req, res, next) => {
  try {
    const useCase = container.resolve(CreateProjectUseCase);
    const result = await useCase.execute({
      name: req.body.name,
      userId: req.user.id,
    });
    res.status(201).json(result);
  } catch (err) {
    next(err);
  }
});
```

**Teaching points:**

- Routes are thin — validate input, call use case, return result
- Middleware handles cross-cutting concerns (auth, logging, errors)
- Error handling middleware converts domain errors to HTTP status codes
- Express gives maximum control but requires more boilerplate

---

### 5. React Frontend Architecture

**Feature-based folder structure:**

```
presentation/
├── components/         # Shared UI components
│   ├── Button.tsx
│   └── Modal.tsx
├── features/
│   ├── projects/
│   │   ├── ProjectList.tsx
│   │   ├── ProjectCard.tsx
│   │   ├── CreateProjectForm.tsx
│   │   └── useProjectActions.ts
│   └── auth/
│       ├── LoginForm.tsx
│       └── useAuth.ts
├── hooks/              # Shared hooks
│   └── useToast.ts
└── layouts/
    └── DashboardLayout.tsx
```

**Custom hooks as use case adapters:**

```typescript
// presentation/features/projects/useProjectActions.ts
export function useProjectActions() {
  const createProject = async (name: string) => {
    // Meteor version:
    await Meteor.callAsync("projects.create", { name });
    // Express version:
    // await fetch('/api/projects', { method: 'POST', body: JSON.stringify({ name }) });
  };

  return { createProject };
}
```

**Teaching point:** UI components don't know which backend they're talking to. The hook abstracts it.

---

### 6. PWA Patterns

**Service Worker strategy:**

```javascript
// sw.js — cache-first for static, network-first for API
self.addEventListener("fetch", (event) => {
  if (event.request.url.includes("/api/")) {
    event.respondWith(networkFirst(event.request));
  } else {
    event.respondWith(cacheFirst(event.request));
  }
});
```

**Teaching points:**

- PWAs bridge the gap between web and native
- Service workers enable offline access
- Web App Manifest enables "Add to Home Screen"
- Cache strategies: cache-first (speed), network-first (freshness), stale-while-revalidate (balance)
- Compare PWA offline vs ShelfLife mobile's WatermelonDB offline — same principle, different implementation

---

## Exercises for Viewers

1. **Domain Portability:** Take the domain layer from the Meteor app, drop it into the Express app with zero changes. Verify tests pass.
2. **Stack Migration:** Move a single feature from Meteor Methods to Express REST endpoints. Measure what changed (only infrastructure).
3. **PWA Conversion:** Add a service worker and manifest to an existing React app. Test offline behavior.

---

## Common Mistakes & How to Avoid Them

| Mistake                              | Why It Happens          | Fix                                       |
| ------------------------------------ | ----------------------- | ----------------------------------------- |
| Business logic in Meteor Methods     | Meteor encourages it    | Thin Methods → delegate to use cases      |
| Business logic in Express routes     | Express tutorials do it | Routes are controllers, not service layer |
| Mixing Meteor APIs in domain layer   | Convenient              | Domain imports nothing from `meteor/`     |
| No input validation on API endpoints | Trust the client        | Validate at the boundary, before use case |
| Monolithic React components          | Fast to build initially | Feature folders + custom hooks            |
