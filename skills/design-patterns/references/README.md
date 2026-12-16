# Design Patterns Reference Catalog

Progressive-disclosure reference library for the 22 classic Gang of Four (GoF) design patterns and foundational architecture guides. Load only the 1–2 files relevant to the current task.

## Introduction & Foundations

| Guide | Summary |
| --- | --- |
| [What Is a Design Pattern?](introduction/what-is-pattern.md) | Pattern anatomy, intent vs implementation, and how patterns differ from algorithms or libraries. |
| [Why Learn Design Patterns?](introduction/why-learn-patterns.md) | Shared vocabulary, dependency boundaries, code review clarity, and architectural trade-offs. |
| [Classification of Patterns](introduction/classification.md) | GoF 2D matrix (Purpose × Scope) and how idioms, design patterns, and architectural patterns differ in scale. |
| [History of Design Patterns](introduction/history.md) | From Alexander (1977) and Cunningham/Beck (1987) to GoF (1994) and modern multi-paradigm evolution. |
| [Criticism & Simplicity Gate](introduction/criticism.md) | Over-engineering risks, language-feature replacements, and Gate 0 simplicity checks. |
| [Factory Comparison](introduction/factory-comparison.md) | Creation Method, Static Creation Method, Simple Factory, Factory Method, and Abstract Factory side by side. |
| [Visitor & Double Dispatch](introduction/visitor-double-dispatch.md) | Static vs dynamic binding, single-dispatch limits, the `accept`/`visit` mechanism, and modern alternatives. |

## Creational Patterns

See [Creational Overview](creational/README.md) for object-instantiation trade-offs and selection criteria.

| Pattern | Core Responsibility |
| --- | --- |
| [Factory Method](creational/factory-method.md) | Delegate product instantiation to subclasses via an overridable creation hook. |
| [Abstract Factory](creational/abstract-factory.md) | Instantiate coordinated families of related products without coupling to concrete classes. |
| [Builder](creational/builder.md) | Construct complex objects step by step using reusable assembly steps. |
| [Prototype](creational/prototype.md) | Produce new instances by cloning configured exemplars rather than calling constructors directly. |
| [Singleton](creational/singleton.md) | Restrict a type to a single shared instance with controlled global access. |

## Structural Patterns

See [Structural Overview](structural/README.md) for composition strategies and wrapper distinctions.

| Pattern | Core Responsibility |
| --- | --- |
| [Adapter](structural/adapter.md) | Translate an existing component's interface into one expected by a caller. |
| [Bridge](structural/bridge.md) | Decouple an abstraction hierarchy from its implementation hierarchy so both vary independently. |
| [Composite](structural/composite.md) | Represent recursive part–whole trees so leaves and containers share a uniform interface. |
| [Decorator](structural/decorator.md) | Layer composable behaviors around an object at runtime using matching-interface wrappers. |
| [Facade](structural/facade.md) | Expose a narrow, task-focused entry point over a complex multi-module subsystem. |
| [Flyweight](structural/flyweight.md) | Share immutable intrinsic state across many fine-grained objects to lower memory overhead. |
| [Proxy](structural/proxy.md) | Stand in for another service with the same interface to control access, caching, or lifecycle. |

## Behavioral Patterns

See [Behavioral Overview](behavioral/README.md) for communication topologies and algorithm decoupling.

| Pattern | Core Responsibility |
| --- | --- |
| [Chain of Responsibility](behavioral/chain-of-responsibility.md) | Route a request sequentially through handlers until one processes or terminates it. |
| [Command](behavioral/command.md) | Encapsulate an action and its parameters as a standalone object for queuing, logging, or undo. |
| [Iterator](behavioral/iterator.md) | Expose sequential traversal over a collection without leaking its internal representation. |
| [Mediator](behavioral/mediator.md) | Centralize complex many-to-many component interactions inside a single coordinator. |
| [Memento](behavioral/memento.md) | Capture and restore an object's internal snapshot without breaking encapsulation. |
| [Observer](behavioral/observer.md) | Broadcast state changes dynamically from a publisher to any number of subscribed listeners. |
| [State](behavioral/state.md) | Delegate state-dependent behavior and transitions to dedicated state objects. |
| [Strategy](behavioral/strategy.md) | Encapsulate interchangeable algorithms behind a common interface injected at runtime. |
| [Template Method](behavioral/template-method.md) | Fix an invariant workflow in a base class while letting subclasses override individual steps. |
| [Visitor](behavioral/visitor.md) | Add new operations across a stable element hierarchy using double dispatch. |

## Further Reading

- [Refactoring.Guru — Design Patterns Catalog](https://refactoring.guru/design-patterns/catalog)
- Erich Gamma, Richard Helm, Ralph Johnson, and John Vlissides, *Design Patterns: Elements of Reusable Object-Oriented Software* (1994)
