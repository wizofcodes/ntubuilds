# Module 05: Testing Strategies

> **Evergreen rating:** ★★★★★ — Testing philosophy outlives every framework. HOW you think about testing matters more than which library you use.

---

## Why This Module Matters

Most developers either don't test or test the wrong things. The testing strategy isn't "write tests for everything" — it's knowing WHERE to test, WHAT to test, and what to SKIP. Clean Architecture makes this trivial because each layer has a clear testing strategy.

---

## Core Concepts to Teach

### 1. The Testing Pyramid (Adapted for Clean Architecture)

```
          ╱  E2E Tests  ╲         Few, slow, expensive
         ╱  (Screens +   ╲
        ╱   full stack)    ╲
       ╱                    ╲
      ╱  Integration Tests   ╲    Some, medium speed
     ╱  (Repos, Services,    ╲
    ╱   Use Cases + Repos)    ╲
   ╱                           ╲
  ╱      Unit Tests             ╲  Many, fast, cheap
 ╱  (Entities, VOs, Use Cases)   ╲
╱─────────────────────────────────╲
```

**ShelfLife target coverage:**
| Layer | Tests | What's Tested |
|-------|-------|---------------|
| Domain | 43 | Entities, Value Objects, validation rules |
| Infrastructure | 14 | Repository implementations |
| Application | 25 | Use cases with mocked repos |
| Presentation | 49 | Stores, hooks, integration |

### 2. Testing by Layer

**Domain Layer — Pure Unit Tests (No mocks needed)**

```typescript
// Testing a Value Object — pure logic, no dependencies
describe("StreamText", () => {
  it("should create with valid text", () => {
    const text = StreamText.create("hello world");
    expect(text.value).toBe("hello world");
  });

  it("should reject empty text", () => {
    expect(() => StreamText.create("")).toThrow();
  });

  it("should enforce max 33 characters", () => {
    expect(() => StreamText.create("x".repeat(34))).toThrow();
  });
});
```

**Why it's easy:** No database, no API, no framework. Just logic.

**Application Layer — Unit Tests with Mocks**

```typescript
// Testing a Use Case — mock the repository
describe("CreateStreamUseCase", () => {
  it("should create and save a stream", async () => {
    const mockRepo = { save: jest.fn(), findAll: jest.fn() };
    const useCase = new CreateStreamUseCase(mockRepo);

    await useCase.execute({ text: "hello" });

    expect(mockRepo.save).toHaveBeenCalledWith(
      expect.objectContaining({ text: expect.any(StreamText) }),
    );
  });
});
```

**Why it's easy:** Use cases depend on interfaces — inject mocks.

**Infrastructure Layer — Integration Tests**

```typescript
// Testing a real repository implementation
describe("InMemoryStreamRepository", () => {
  it("should save and retrieve a stream", async () => {
    const repo = new InMemoryStreamRepository();
    const stream = Stream.create({ text: StreamText.create("test") });

    await repo.save(stream);
    const found = await repo.findById(stream.id);

    expect(found).toBeDefined();
    expect(found.text.value).toBe("test");
  });
});
```

**Presentation Layer — Store Tests**

```typescript
// Testing Zustand store behavior
describe("streamStore", () => {
  it("should load streams", async () => {
    const { result } = renderHook(() => useStreamStore());
    await act(() => result.current.loadStreams());
    expect(result.current.streams.length).toBeGreaterThan(0);
  });
});
```

### 3. What NOT to Test

- **Private methods** — test through public API
- **Framework code** — React renders, navigation transitions
- **Trivial getters/setters** — no logic = no test
- **Third-party libraries** — trust them or don't use them
- **Configuration files** — babel, metro, etc.

### 4. Test Naming Conventions

Pattern: `should [expected behavior] when [condition]`

```
✅ should create stream with valid text
✅ should throw when text exceeds 33 characters
✅ should return null when stream not found
❌ test1
❌ createStream works
❌ test text validation
```

### 5. The AAA Pattern

```typescript
it("should update deadline", () => {
  // Arrange — set up the test
  const stream = Stream.create({ text: StreamText.create("test") });
  const newDeadline = Deadline.create(new Date("2025-12-31"));

  // Act — perform the action
  stream.setDeadline(newDeadline);

  // Assert — check the result
  expect(stream.deadline).toEqual(newDeadline);
});
```

### 6. Test Doubles Terminology

| Type     | What It Does                     | When to Use                          |
| -------- | -------------------------------- | ------------------------------------ |
| **Stub** | Returns fixed data               | Repository that returns test streams |
| **Mock** | Verifies interactions            | Check that `save()` was called       |
| **Fake** | Working implementation           | InMemoryStreamRepository             |
| **Spy**  | Wraps real object, records calls | `jest.spyOn(repo, 'save')`           |

### 7. Coverage: The Right Way

- **96% coverage doesn't mean 96% confidence** — coverage measures lines hit, not edge cases tested
- Focus on: branch coverage, boundary conditions, error paths
- Don't chase 100% — test what matters
- ShelfLife coverage breakdown shows domain layer at near-100% because that's WHERE THE BUGS LIVE

---

## Lesson Structure (Video Script Outline)

### Episode 1: "Testing Strategy: What, When, and Why" (15 min)

```
0:00 - Hook: "I spent 3 years writing the wrong tests. Here's what I should have done."
1:00 - The testing pyramid (what goes where)
4:00 - ROI of each test type
6:00 - Clean Architecture makes testing trivial (show folder structure)
9:00 - What NOT to test (save time, reduce maintenance)
12:00 - Live: run 131 tests, show coverage report
14:00 - CTA
```

### Episode 2: "Unit Testing Domain Logic" (18 min)

```
Live-code 10 tests for Value Objects.
Show: zero setup, zero mocks, instant feedback.
Demonstrate TDD: write test first, then implementation.
Key insight: "If your domain is hard to test, your domain is wrong."
```

### Episode 3: "Testing Use Cases with Mocks" (15 min)

```
Create mock repository.
Test CreateStreamUseCase — happy path and error paths.
Show: changing the database implementation requires ZERO test changes.
```

---

## Key Diagrams to Create

1. **Testing pyramid** with Clean Architecture layers mapped
2. **Test coverage heatmap** — where bugs live (domain) vs where devs test (controller)
3. **Mock injection** — how mocks flow through constructor DI

---

## Recommended Reading

- _Unit Testing Principles, Practices, and Patterns_ by Vladimir Khorikov
- _Test-Driven Development by Example_ by Kent Beck
- _Growing Object-Oriented Software, Guided by Tests_ by Freeman & Pryce
