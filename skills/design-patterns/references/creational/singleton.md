# Singleton

> **Category:** Creational · **Scope:** Object

## Intent
Ensure a class has at most one instance within a runtime scope and provide a single global access point to it.

## Problem & Trigger Symptoms
- Multiple modules independently open connections to a shared local resource (e.g., an in-process telemetry buffer, hardware device handle, or connection pool), causing duplicate flushes, lock contention, or exhausted file descriptors.
- Global mutable variables (`let globalMetrics = ...`) allow any caller to accidentally overwrite or reassign the shared reference.
- You need lazy initialization of a heavy shared service only if and when a code path actually requests it.

## Structure
```mermaid
classDiagram
  class TelemetryRegistry {
    -TelemetryRegistry instance$
    -Map counters
    -TelemetryRegistry()
    +getInstance()$ TelemetryRegistry
    +increment(metric, delta) void
    +snapshot() Map
  }
  TelemetryRegistry --> TelemetryRegistry : holds single instance
```
1. **Singleton (`TelemetryRegistry`)** — hides its constructor (`private`), caches the sole instance in a static field, and exposes a static accessor (`getInstance()`) that creates the instance lazily on first call and returns it thereafter.

## Minimal Implementation
```ts
class TelemetryRegistry {
  private static instance: TelemetryRegistry | null = null;
  private readonly counters = new Map<string, number>();

  private constructor() {}

  static getInstance(): TelemetryRegistry {
    if (TelemetryRegistry.instance === null) {
      TelemetryRegistry.instance = new TelemetryRegistry();
    }
    return TelemetryRegistry.instance;
  }

  increment(metric: string, delta = 1): void {
    const current = this.counters.get(metric) ?? 0;
    this.counters.set(metric, current + delta);
  }

  snapshot(): ReadonlyMap<string, number> {
    return new Map(this.counters);
  }

  // Test-only escape hatch to prevent state bleed across test suites
  static resetForTests(): void {
    TelemetryRegistry.instance = null;
  }
}

const a = TelemetryRegistry.getInstance();
const b = TelemetryRegistry.getInstance();
a.increment("http.requests");
console.log(a === b, b.snapshot().get("http.requests")); // true, 1
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** A genuinely unique process-wide coordinator (e.g., an in-process metrics collector, hardware driver bridge, or read-only runtime configuration cache) must enforce single instantiation and cannot practically be threaded through every call site.
- **Skip when:** Almost everywhere else—prefer **constructor dependency injection** with a single instance created at the composition root, or an **ES module export** (`export const telemetry = new TelemetryRegistry()`) in JS/TS, which gives module-cached uniqueness without locking callers into a hidden static dependency.

## How to Implement
1. Add a private static field to hold the single instance.
2. Mark the class constructor `private` so external code cannot call `new`.
3. Implement a public static `getInstance()` method that lazily constructs and caches the instance on first access.
4. In multi-threaded runtimes (Java, C#, Go, C++), synchronize initialization (e.g., `sync.Once`, eager static initializer, or double-checked locking with volatile/atomic semantics).
5. Consider whether Dependency Injection at the composition root can replace `getInstance()` calls inside business logic so components remain unit-testable.

## Pros and Cons
### Pros
- ✅ Guarantees a single shared instance and prevents accidental duplicate resource initialization.
- ✅ Supports lazy initialization so unused subsystems pay zero startup cost.
- ✅ Prevents external code from reassigning the global reference.

### Cons
- ❌ Violates the Single Responsibility Principle (manages both its own lifecycle and domain behavior).
- ❌ Creates hidden global state that couples callers tightly and makes parallel unit testing and mocking difficult.
- ❌ Requires explicit synchronization in multi-threaded environments and breaks down across worker processes or horizontal scaling.

## Relations with Other Patterns
- A [Facade](../structural/facade.md) can often be turned into a Singleton (or singleton-scoped DI service) since one facade object typically serves an entire subsystem.
- [Abstract Factory](abstract-factory.md), [Builder](builder.md), and [Prototype](prototype.md) registries are frequently wired as Singletons at application startup.
- [Flyweight](../structural/flyweight.md) resembles Singleton superficially, but Flyweight allows many immutable shared instances keyed by intrinsic state, whereas Singleton permits exactly one mutable or stateful instance.

## Further Reading
- [Refactoring.Guru — Singleton](https://refactoring.guru/design-patterns/singleton)
