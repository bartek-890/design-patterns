# Criticism of Design Patterns & Gate 0 Simplicity Checks

Design patterns are sharp architectural tools, not universal mandates. Misapplying them degrades readability, bloats call stacks, and locks teams into speculative abstractions that cost more to maintain than the duplication they tried to eliminate.

## Major Engineering Critiques

### 1. Over-Engineering and "Patternitis"

Introducing interfaces, factories, and hierarchies *before* a second concrete implementation exists creates **speculative generality**. Instead of reading 15 lines of direct logic, engineers must trace through four files, two abstract base classes, and a registry just to find what actually executes.

### 2. Workarounds for Missing Language Features

As Peter Norvig observed in 1996, a substantial share of classic GoF patterns compensated for features absent in 1990s C++ and Java. In modern multi-paradigm languages, direct language primitives often achieve the exact same decoupling with zero extra classes:

| Classic Pattern | Modern Native Replacement (Check First) | When the Full Pattern Still Earns Its Keep |
| --- | --- | --- |
| **Strategy** | Higher-order function / closure / callback parameter | Algorithm carries internal state, multiple cohesive methods, or lifecycle hooks |
| **Command** | Closure / serializable action payload object | Need persistent audit logs, undo/redo stacks, retries, or deferred scheduling |
| **Iterator** | Language generators (`yield`), `Symbol.iterator`, `Iterator` trait | Custom multi-cursor traversal or stateful tree/graph iteration APIs |
| **Visitor** | Discriminated unions / sealed enums with exhaustive `match` | Single-dispatch OOP class hierarchy where operations grow faster than node types |
| **Singleton** | Module export or explicit dependency injection container scope | Strictly enforced single hardware/runtime handle where DI is unavailable |
| **Decorator** | Function composition / middleware wrappers | Stateful runtime stacking with typed interface conformance across many layers |
| **Template Method** | Plain function accepting step callbacks (composition) | Framework base class where subclasses must share protected state and hooks |

### 3. Misused Patterns Become Anti-Patterns

- **Singleton abuse** introduces hidden global mutable state, couples callers invisibly to concrete instances, and breaks parallel unit tests.
- **Deep inheritance** in Factory Method or Template Method can trigger the Fragile Base Class problem when base workflows change unexpectedly.
- **Premature Adapter/Facade layers** that merely mirror a single stable library 1:1 add boilerplate without isolating real volatility.

## Gate 0: Simplicity Checklist (Apply Before Recommending a Pattern)

Before introducing any GoF pattern, evaluate these four gates in order:

1. **Real axis of variation**: Are there at least *two* concrete variants today (or an imminent, committed requirement)? If not, keep direct code until variation actually arrives.
2. **Native feature check**: Does a plain function, closure, discriminated union, module export, or simple struct/object solve the problem cleanly? If yes, recommend that first.
3. **Boundary payoff**: Will callers genuinely remain insulated from concrete types, or will every new variant still require editing the same callers?
4. **Reversibility**: If the abstraction proves wrong, how many files must be unwound? Prefer narrow, local seams over codebase-wide frameworks.

### Gate 0 in Practice (Strategy vs Function)

```ts
// Over-engineered when retry delay is a single pure calculation:
// interface BackoffStrategy { delayMs(attempt: number): number; }
// class ExponentialBackoffStrategy implements BackoffStrategy { ... }

// Gate 0 idiomatic default: pass a plain function; promote to an interface
// only if strategies need stateful jitter, metrics, or lifecycle cleanup.
type BackoffFn = (attempt: number) => number;
const exponentialBackoff: BackoffFn = (attempt) => 100 * 2 ** attempt;
```

When Gate 0 favors a simpler solution, present the direct idiomatic approach as the primary recommendation and note the GoF pattern as a clear upgrade trigger if complexity grows.

## Further Reading

- [Refactoring.Guru — Criticism of Patterns](https://refactoring.guru/design-patterns/criticism)
- Peter Norvig, *Design Patterns in Dynamic Programming* (1996)
