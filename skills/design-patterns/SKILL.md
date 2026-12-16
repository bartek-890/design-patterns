---
name: design-patterns
description: >-
  Original MIT-licensed GoF design patterns reference (all 22 Creational,
  Structural, and Behavioral patterns with Mermaid UML diagrams, TypeScript
  implementations, and simplicity gates). Use when diagnosing code smells (giant
  switch/if-else, telescoping constructors, subclass explosion, tight coupling,
  incompatible interfaces), selecting or implementing a design pattern,
  refactoring architecture, comparing confused pairs (Strategy vs State, Adapter
  vs Decorator vs Proxy vs Facade, Factory Method vs Abstract Factory), or
  reviewing pattern implementations.
license: MIT
metadata:
  version: "3.0.0"
  language: en
---

# Design Patterns (GoF)

Original, MIT-licensed catalog of all 22 classic Gang of Four design patterns organized for **progressive disclosure**. Each file in `references/` provides intent, trigger symptoms, a Mermaid `classDiagram`, a minimal TypeScript implementation, a *When to Use & When to Skip* simplicity gate, an implementation checklist, pros/cons, and cross-pattern relations.

**Context rule:** read strictly the 1–2 files in `references/` matching the active branch; leave the rest unread.

---

## Workflows

Select the branch matching the user's request and drive it to its **completion criterion**.

### A. Problem Diagnosis & Pattern Selection

1. **Inspect the real codebase context** (language, existing interfaces, and the actual axis of variation — what genuinely changes today).
2. **Simplicity Gate (Gate 0):** evaluate whether a native language feature (first-class function/closure, discriminated union, module, plain composition) solves the problem more cleanly than a full pattern. When it does, recommend the simpler solution first and present the pattern as an opt-in upgrade path; when unsure, read `references/introduction/criticism.md`.
3. **Map symptom → candidates** using the *Code Smell → Pattern* and *Confused Pairs* tables below.
4. **Read the top 1–2 candidate files** from `references/` (*Problem & Trigger Symptoms*, *When to Use & When to Skip*, *Pros and Cons*, *Relations with Other Patterns*).
5. **Deliver a concrete recommendation**: map every role from *Structure* onto actual types/files in the user's codebase and name at least one concrete trade-off from *Cons* in this project's context.

*Completion criterion:* Gate 0 is explicitly assessed; recommendation is grounded in the read reference files, maps every *Structure* role to real codebase symbols, and states concrete trade-offs.

### B. Implementation & Refactoring to a Pattern

1. **Read the full pattern file** in `references/` before editing or writing code.
2. **Inspect the target codebase** for language idioms, conventions, type system, and existing tests.
3. **Adapt idiomatically to the target language** rather than mechanically translating class boilerplate (e.g., first-class functions for *Strategy*/*Command*, generators for *Iterator*, module exports instead of class-based *Singleton*), while preserving the pattern's intent and dependency direction toward abstractions.
4. **Account for every step in *How to Implement*** — explicitly note any step simplified or provided natively by the language.
5. **Verify the change**: run the project's test suite, linter, and type checker.

*Completion criterion:* every *Structure* role and every *How to Implement* step is accounted for, code is idiomatic for the target language, and project verification passes.

### C. Explanation, Comparison & Code Review

1. **Read the relevant pattern files** from `references/`. For factory terminology or comparisons, also read `references/introduction/factory-comparison.md`; for double dispatch or *Visitor*, also read `references/introduction/visitor-double-dispatch.md`.
2. **When comparing patterns**, contrast *Intent*, *Structure* & mechanism, dependency direction, and *Relations with Other Patterns*.
3. **When reviewing an implementation**, audit against 4 explicit criteria:
   - **Problem fit:** does the pattern solve an actual point of variation rather than speculative complexity?
   - **Role purity:** does each class/module keep a single role from *Structure* (e.g., creation logic separated from business logic)?
   - **Dependency direction:** does client code depend exclusively on abstractions/interfaces rather than concrete implementations?
   - **Trade-off balance:** do the benefits outweigh the concrete downsides listed under *Pros and Cons*?

*Completion criterion:* explanations and comparisons cite concrete roles and relations from the loaded reference files; code reviews score all 4 criteria explicitly.

---

## Quick Diagnosis: Code Smell → Pattern

| Code Smell / Symptom | Check First |
| --- | --- |
| Growing `switch`/`if-else` choosing which class to instantiate | `factory-method`, `abstract-factory` (+ `factory-comparison.md`) |
| Constructor with 5+ optional parameters or telescoping overloads | `builder` |
| Growing `switch`/`if-else` branching on mode or algorithm | `strategy`, `state` |
| Subclass explosion across two orthogonal dimensions (e.g., alert × channel) | `bridge`, `decorator` |
| Complex third-party API or multi-class subsystem needed for a simple flow | `facade`, `adapter` |
| Need operation queuing, scheduling, audit log, or `undo/redo` | `command`, `memento` |
| Dense many-to-many coupling between UI or domain components | `mediator`, `observer` |
| Validation pipelines, middleware chains, or sequential request handlers | `chain-of-responsibility` |
| Uniform operations over nested tree hierarchies (containers & leaves) | `composite`, `visitor` |
| High RAM usage from thousands of objects sharing immutable state | `flyweight` |
| Lazy initialization, caching, access control, or logging around a service | `proxy`, `decorator` |

## Disambiguating Confused Pairs

| Confused Patterns | Core Distinction |
| --- | --- |
| **Strategy vs State** | *Strategy*: client injects an interchangeable, independent algorithm. *State*: states know about each other and trigger context transitions internally. |
| **Adapter vs Facade** | *Adapter* makes an existing object match an expected interface. *Facade* defines a new, simpler interface over an entire subsystem. |
| **Decorator vs Proxy** | *Decorator* stacks composable responsibilities chosen by the client. *Proxy* keeps the same interface to manage service lifecycle or access. |
| **Composite vs Decorator** | *Composite* aggregates many children (`1:N`) into a tree. *Decorator* wraps exactly one object (`1:1`) to add behavior. |
| **Factory Method vs Abstract Factory** | *Factory Method* delegates creating one product via inheritance. *Abstract Factory* creates entire matching families via composition. |
| **Template Method vs Strategy** | *Template Method* fixes an algorithm skeleton via inheritance (class-level). *Strategy* swaps behavior at runtime via composition (object-level). |
| **Observer vs Mediator vs CoR** | *Observer*: dynamic `1:N` event broadcast. *Mediator*: central `N:N` coordinator. *Chain of Responsibility*: sequential pass-along until handled. |

---

## Reference Routing (`references/`)

### Introduction & Extras

| Topic | Reference File |
| --- | --- |
| Complete catalog index | `references/README.md` |
| What's a design pattern? | `references/introduction/what-is-pattern.md` |
| Why should I learn patterns? | `references/introduction/why-learn-patterns.md` |
| Classification of patterns (intent & scope) | `references/introduction/classification.md` |
| History of patterns | `references/introduction/history.md` |
| Criticism of patterns & over-engineering | `references/introduction/criticism.md` |
| Factory comparison (Simple vs Factory Method vs Abstract Factory) | `references/introduction/factory-comparison.md` |
| Visitor and Double Dispatch | `references/introduction/visitor-double-dispatch.md` |

### Creational Patterns (`references/creational/README.md`)

| Pattern | Short Intent | Reference File |
| --- | --- | --- |
| Factory Method | Subclasses decide which concrete product class to instantiate | `references/creational/factory-method.md` |
| Abstract Factory | Create families of related objects without concrete classes | `references/creational/abstract-factory.md` |
| Builder | Construct complex objects step by step | `references/creational/builder.md` |
| Prototype | Clone existing objects without coupling to their classes | `references/creational/prototype.md` |
| Singleton | Ensure a single instance with a global access point | `references/creational/singleton.md` |

### Structural Patterns (`references/structural/README.md`)

| Pattern | Short Intent | Reference File |
| --- | --- | --- |
| Adapter | Allow objects with incompatible interfaces to collaborate | `references/structural/adapter.md` |
| Bridge | Split abstraction and implementation into independent hierarchies | `references/structural/bridge.md` |
| Composite | Compose objects into tree structures treated uniformly | `references/structural/composite.md` |
| Decorator | Attach new behaviors dynamically via wrapper objects | `references/structural/decorator.md` |
| Facade | Provide a simplified interface to a complex subsystem | `references/structural/facade.md` |
| Flyweight | Share common immutable state across many objects to save RAM | `references/structural/flyweight.md` |
| Proxy | Substitute/placeholder controlling access, caching, or lazy init | `references/structural/proxy.md` |

### Behavioral Patterns (`references/behavioral/README.md`)

| Pattern | Short Intent | Reference File |
| --- | --- | --- |
| Chain of Responsibility | Pass requests along a chain of handlers | `references/behavioral/chain-of-responsibility.md` |
| Command | Encapsulate a request as an object (queues, undo/redo, logs) | `references/behavioral/command.md` |
| Iterator | Traverse collection elements sequentially without exposing internals | `references/behavioral/iterator.md` |
| Mediator | Reduce chaotic `N:N` dependencies via a central coordinator | `references/behavioral/mediator.md` |
| Memento | Save and restore object state snapshots without breaking encapsulation | `references/behavioral/memento.md` |
| Observer | Subscription mechanism to notify dependents about state events | `references/behavioral/observer.md` |
| State | Alter an object's behavior when its internal state changes | `references/behavioral/state.md` |
| Strategy | Define a family of interchangeable algorithms in separate classes | `references/behavioral/strategy.md` |
| Template Method | Define algorithm skeleton in a base class; override steps in subclasses | `references/behavioral/template-method.md` |
| Visitor | Separate new operations from the object hierarchy they operate on | `references/behavioral/visitor.md` |
