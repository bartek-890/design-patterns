# State

> **Category:** Behavioral · **Scope:** Object

## Intent
Allow an object to alter its behavior when its internal lifecycle state changes by delegating state-specific operations and transitions to dedicated state objects.

## Problem & Trigger Symptoms
- Multiple methods on a domain entity (`start()`, `cancel()`, `retry()`, `complete()`) each contain parallel `switch (this.status)` or `if/else` ladders checking the exact same lifecycle enum.
- Adding a new lifecycle phase (e.g., `Paused` or `AwaitingApproval`) requires editing every conditional across the class, risking missed branches and illegal state transitions.
- State-specific invariants and transition guards leak across unrelated code paths, causing subtle bugs like retrying a running job or cancelling an already finalized record.

## Structure
```mermaid
classDiagram
  class JobState {
    <<interface>>
    +name: string
    +start(job: BuildJob) void
    +finish(job: BuildJob, passed: boolean) void
    +cancel(job: BuildJob) void
  }
  class BuildJob {
    -state: JobState
    +transitionTo(next: JobState) void
    +start() void
    +finish(passed: boolean) void
    +cancel() void
  }
  class QueuedState
  class RunningState
  class TerminalState
  BuildJob o--> JobState
  JobState <|.. QueuedState
  JobState <|.. RunningState
  JobState <|.. TerminalState
  QueuedState ..> RunningState : transitions to
  RunningState ..> TerminalState : transitions to
```
1. **Context (`BuildJob`)** — Holds the current `JobState` reference, exposes the public API, and delegates every behavior call to the active state object.
2. **State (`JobState`)** — Declares the complete set of lifecycle operations shared across all states.
3. **ConcreteStates (`QueuedState`, `RunningState`, `TerminalState`)** — Implement behavior valid in one specific phase, reject invalid operations explicitly, and trigger transitions via `context.transitionTo(...)`.

## Minimal Implementation
```typescript
interface JobState {
  readonly name: "queued" | "running" | "passed" | "failed" | "cancelled";
  start(job: BuildJob): void;
  finish(job: BuildJob, passed: boolean): void;
  cancel(job: BuildJob): void;
}

class BuildJob {
  private state: JobState = new QueuedState();
  readonly log: string[] = [];

  get status(): JobState["name"] {
    return this.state.name;
  }

  transitionTo(next: JobState): void {
    this.log.push(`${this.state.name}->${next.name}`);
    this.state = next;
  }

  start(): void { this.state.start(this); }
  finish(passed: boolean): void { this.state.finish(this, passed); }
  cancel(): void { this.state.cancel(this); }
}

class QueuedState implements JobState {
  readonly name = "queued";
  start(job: BuildJob): void { job.transitionTo(new RunningState()); }
  finish(): void { throw new Error("Cannot finish a queued job"); }
  cancel(job: BuildJob): void { job.transitionTo(new TerminalState("cancelled")); }
}

class RunningState implements JobState {
  readonly name = "running";
  start(): void { throw new Error("Job is already running"); }
  finish(job: BuildJob, passed: boolean): void {
    job.transitionTo(new TerminalState(passed ? "passed" : "failed"));
  }
  cancel(job: BuildJob): void { job.transitionTo(new TerminalState("cancelled")); }
}

class TerminalState implements JobState {
  constructor(readonly name: "passed" | "failed" | "cancelled") {}
  start(): void { throw new Error(`Job already ${this.name}`); }
  finish(): void { throw new Error(`Job already ${this.name}`); }
  cancel(): void { throw new Error(`Job already ${this.name}`); }
}

const job = new BuildJob();
job.start();         // queued -> running
job.finish(true);    // running -> passed
// job.cancel();     // throws: Job already passed
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** An object has 4+ distinct lifecycle states whose behavior differs substantially across multiple methods and transitions evolve over time.
- **Skip when:** There are only 2-3 states with tiny behavioral differences — a TypeScript discriminated union (`type Job = { status: "queued" } | { status: "running"; startedAt: Date }`) plus an exhaustive `switch` or transition table is smaller, data-serializable, and statically checked.

## How to Implement
1. Map all states and legal transitions in a state-transition table before writing classes.
2. Define a `State` interface containing every state-dependent method, accepting the `Context` when transitions or shared fields are needed.
3. Extract each phase's logic into a concrete state class, throwing explicit domain errors (or returning typed failures) for illegal transitions.
4. Add a controlled `transitionTo(nextState)` method on `Context` (and consider stateless singleton state instances if states hold no per-context fields).
5. Delegate every state-dependent method on `Context` directly to `this.state`.

## Pros and Cons
### Pros
- ✅ Eliminates duplicated state-checking conditionals across the context class.
- ✅ Localizes each phase's behavior and transition guards in one cohesive class (Single Responsibility).
- ✅ Adding a new state adds a class instead of rewriting every existing method.
### Cons
- ❌ Overkill for simple lifecycles with few states or rare transitions.
- ❌ Concrete states often know about sibling state classes to perform transitions, creating controlled coupling between states.

## Relations with Other Patterns
- Structurally almost identical to [Strategy](strategy.md), but intent differs sharply: Strategies are independent algorithms chosen by the caller and unaware of each other, whereas States represent lifecycle phases that often transition between one another internally.
- Stateless concrete state objects can be shared across many context instances using [Flyweight](../structural/flyweight.md) or [Singleton](../creational/singleton.md).
- Can pair with [Memento](memento.md) to persist or restore both context data and active state.

## Further Reading
- [Refactoring.Guru — State](https://refactoring.guru/design-patterns/state)
