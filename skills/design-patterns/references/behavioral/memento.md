# Memento

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** Snapshot

## Intent
Capture and externalize an object's internal state as an opaque snapshot so the object can be restored to that state later without violating encapsulation.

## Problem & Trigger Symptoms
- Implementing checkpoints, rollback, or undo forces you to expose private fields or add public setters to a domain object so an external history manager can copy and restore its state.
- Whenever the domain object refactors its internal representation (renaming fields or changing data structures), every external snapshot/restore routine breaks.
- History managers need to store, label, and timestamp checkpoints without being able to mutate or inspect sensitive internal fields.

## Structure
```mermaid
classDiagram
  class Checkpoint {
    <<interface>>
    +label: string
    +createdAt: Date
  }
  class ReleaseCheckpoint {
    -snapshot: ReleaseState
    +label: string
    +createdAt: Date
  }
  class ReleaseConfig {
    -state: ReleaseState
    +save(label: string) Checkpoint
    +restore(checkpoint: Checkpoint) void
  }
  class CheckpointHistory {
    -stack: Checkpoint[]
    +record(cp: Checkpoint) void
    +rollback() Checkpoint
  }
  Checkpoint <|.. ReleaseCheckpoint
  ReleaseConfig ..> ReleaseCheckpoint : creates and restores
  CheckpointHistory o--> Checkpoint
```
1. **Originator (`ReleaseConfig`)** — Owns the live state, produces snapshots of itself, and knows how to restore itself from a snapshot.
2. **Memento Interface (`Checkpoint`)** — Narrow public metadata surface exposed to caretakers (label, timestamp) hiding actual state fields.
3. **ConcreteMemento (`ReleaseCheckpoint`)** — Immutable value object holding a deep copy of the originator's state, readable only by the originator.
4. **Caretaker (`CheckpointHistory`)** — Decides *when* to capture and restore snapshots and stores them safely without inspecting or mutating their contents.

## Minimal Implementation
```typescript
interface Checkpoint {
  readonly label: string;
  readonly createdAt: Date;
}

interface ReleaseState {
  version: string;
  replicas: number;
  featureFlags: string[];
}

// Symbol keeps state extraction private to this module (originator-only)
const READ_STATE = Symbol("readState");

class ReleaseCheckpoint implements Checkpoint {
  readonly createdAt = new Date();
  private readonly snapshot: ReleaseState;

  constructor(readonly label: string, state: ReleaseState) {
    this.snapshot = { ...state, featureFlags: [...state.featureFlags] };
  }

  [READ_STATE](): ReleaseState {
    return { ...this.snapshot, featureFlags: [...this.snapshot.featureFlags] };
  }
}

class ReleaseConfig {
  private state: ReleaseState;
  constructor(initial: ReleaseState) {
    this.state = { ...initial, featureFlags: [...initial.featureFlags] };
  }

  update(patch: Partial<ReleaseState>): void {
    this.state = {
      ...this.state,
      ...patch,
      featureFlags: patch.featureFlags ? [...patch.featureFlags] : [...this.state.featureFlags],
    };
  }

  summary(): string {
    return `${this.state.version} x${this.state.replicas} [${this.state.featureFlags.join(",")}]`;
  }

  save(label: string): Checkpoint {
    return new ReleaseCheckpoint(label, this.state);
  }

  restore(checkpoint: Checkpoint): void {
    if (!(checkpoint instanceof ReleaseCheckpoint)) {
      throw new Error("Incompatible checkpoint type");
    }
    this.state = checkpoint[READ_STATE]();
  }
}

class CheckpointHistory {
  private readonly stack: Checkpoint[] = [];
  record(cp: Checkpoint): void { this.stack.push(cp); }
  rollback(): Checkpoint | undefined { return this.stack.pop(); }
}

const config = new ReleaseConfig({ version: "1.4.0", replicas: 3, featureFlags: ["canary"] });
const history = new CheckpointHistory();
history.record(config.save("pre-upgrade"));
config.update({ version: "1.5.0", replicas: 6, featureFlags: ["canary", "v2-cache"] });
const prev = history.rollback();
if (prev) config.restore(prev); // Restores 1.4.0 x3 [canary]
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You need checkpoints, rollback, or undo for an object with non-trivial invariants whose internals must stay encapsulated from the history store.
- **Skip when:** State is already modeled as immutable plain data/DTOs (e.g., Redux/Zustand state trees) — pushing immutable value references onto an array already gives snapshot history without extra wrapper classes.

## How to Implement
1. Identify the originator's complete internal state that must be restored atomically.
2. Create an immutable memento class that deep-copies mutable fields (arrays, maps, nested objects) at capture time.
3. Restrict state access on the memento to the originator (via module-private symbols, nested classes, or narrow public interfaces).
4. Add `save()` and `restore(memento)` methods to the originator.
5. Implement a caretaker that stores mementos by the narrow public interface and manages retention limits (ring buffer or TTL) to bound memory.

## Pros and Cons
### Pros
- ✅ Preserves originator encapsulation: internal schema changes stay localized to originator + memento.
- ✅ Keeps history storage and retention policies cleanly separated in the caretaker.
### Cons
- ❌ Frequent full snapshots of large state graphs can consume substantial memory.
- ❌ Caretakers must manage lifecycle and eviction so stale mementos do not leak memory.

## Relations with Other Patterns
- Frequently combined with [Command](command.md): commands trigger state changes and save a Memento beforehand when algebraic undo is impractical.
- Can pair with [Iterator](iterator.md) to save and later resume an iterator's traversal cursor.
- Compare with [Prototype](../creational/prototype.md): Prototype clones an entire live object for general reuse, whereas Memento captures an opaque, immutable state snapshot intended solely for restoration by its originator.

## Further Reading
- [Refactoring.Guru — Memento](https://refactoring.guru/design-patterns/memento)
