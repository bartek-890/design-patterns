# Iterator

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** Cursor

## Intent
Provide a uniform way to traverse elements of an aggregate or stream sequentially without exposing its underlying storage representation or pagination mechanics.

## Problem & Trigger Symptoms
- Callers directly inspect internal data structures (tree nodes, adjacency lists, chunked buffers, or remote API pagination tokens), coupling consumers to storage layout.
- You need multiple independent traversals over the same collection (e.g., breadth-first vs. depth-first, or filtered vs. full scans) without bloating the collection class with traversal state.
- Fetching all records up front exhausts memory or rate limits; consumers need lazy, incremental streaming over remote pages or disk blocks.

## Structure
```mermaid
classDiagram
  class AsyncCursor {
    <<interface>>
    +next() Promise
  }
  class AuditLogApi {
    +fetchPage(token: string) PageResult
    +createCursor() AsyncCursor
  }
  class PaginatedAuditCursor {
    -buffer: AuditEvent[]
    -nextToken: string
    +next() Promise
  }
  AsyncCursor <|.. PaginatedAuditCursor
  AuditLogApi ..> PaginatedAuditCursor : creates
  PaginatedAuditCursor --> AuditLogApi
```
1. **Iterator (`AsyncCursor`)** — Declares traversal operations (`next()`, or `hasNext()`/`next()`) and encapsulates current cursor position.
2. **ConcreteIterator (`PaginatedAuditCursor`)** — Tracks iteration state (page buffer, continuation token) so multiple cursors can scan independently.
3. **Collection / Source (`AuditLogApi`)** — Owns the underlying data or remote page fetcher and exposes a factory method (`createCursor()`) returning a fresh iterator.

## Minimal Implementation
```typescript
interface AuditEvent {
  id: string;
  action: string;
}

interface PageResult {
  items: AuditEvent[];
  nextToken: string | null;
}

interface AsyncCursor<T> {
  next(): Promise<{ value: T; done: false } | { value: undefined; done: true }>;
}

class AuditLogApi {
  private readonly pages: Record<string, PageResult> = {
    start: { items: [{ id: "e1", action: "login" }, { id: "e2", action: "deploy" }], nextToken: "p2" },
    p2: { items: [{ id: "e3", action: "rollback" }], nextToken: null },
  };

  async fetchPage(token: string): Promise<PageResult> {
    return this.pages[token] ?? { items: [], nextToken: null };
  }

  createCursor(): AsyncCursor<AuditEvent> {
    return new PaginatedAuditCursor(this);
  }
}

class PaginatedAuditCursor implements AsyncCursor<AuditEvent> {
  private buffer: AuditEvent[] = [];
  private nextToken: string | null = "start";

  constructor(private readonly api: AuditLogApi) {}

  async next(): Promise<{ value: AuditEvent; done: false } | { value: undefined; done: true }> {
    while (this.buffer.length === 0 && this.nextToken !== null) {
      const page = await this.api.fetchPage(this.nextToken);
      this.buffer.push(...page.items);
      this.nextToken = page.nextToken;
    }
    const item = this.buffer.shift();
    return item ? { value: item, done: false } : { value: undefined, done: true };
  }
}

// Consumer reads lazily without knowing about tokens or page sizes
async function scanEvents(api: AuditLogApi): Promise<string[]> {
  const cursor = api.createCursor();
  const ids: string[] = [];
  while (true) {
    const step = await cursor.next();
    if (step.done) break;
    ids.push(step.value.id);
  }
  return ids;
}
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Consumers must stream or traverse complex structures (graphs, trees, B-trees, paginated APIs, chunked files) lazily or with multiple traversal strategies without knowing internal layout.
- **Skip when:** You are iterating a plain in-memory array or `Map`, or your language supports native generators (`function*` / `async function*` + `Symbol.iterator` / `Symbol.asyncIterator`) — use built-in iterable protocols instead of hand-writing bespoke `Cursor` classes.

## How to Implement
1. Check whether the language's native iterator protocol (`Iterable<T>` / `AsyncIterable<T>`) fits; prefer it so `for..of` and helpers work automatically.
2. Isolate all traversal state (index, stack, queue, page token) inside the iterator instance, never on the collection itself.
3. Expose one or more factory methods on the collection to create fresh iterators (e.g., `breadthFirst()`, `reverse()`).
4. Define clear behavior for concurrent mutations (snapshot copy, fail-fast version check, or documented read-only assumption).
5. Ensure callers only depend on the iterator interface so the backing storage can change freely.

## Pros and Cons
### Pros
- ✅ Hides complex storage, tree traversal, or network pagination behind a uniform consumer loop.
- ✅ Supports multiple simultaneous, independent traversals over the same data source.
- ✅ Enables lazy evaluation and bounded memory usage over large or infinite streams.
### Cons
- ❌ Adds unnecessary ceremony if a simple array or generator function already solves the problem.
- ❌ Sequential traversal can be slower than direct indexed access for specialized data structures.

## Relations with Other Patterns
- Frequently paired with [Composite](../structural/composite.md) to traverse nested tree hierarchies uniformly.
- Collection classes often expose iterators via [Factory Method](../creational/factory-method.md) so subclasses can return specialized iterators.
- Can combine with [Memento](memento.md) to capture and resume a cursor's exact traversal position later.
- Often used alongside [Visitor](visitor.md) to apply an operation to every element yielded during traversal.

## Further Reading
- [Refactoring.Guru — Iterator](https://refactoring.guru/design-patterns/iterator)
