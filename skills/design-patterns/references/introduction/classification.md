# Classification of Design Patterns

The Gang of Four organized design patterns along two orthogonal axes—**Purpose** (what the pattern accomplishes) and **Scope** (whether it operates primarily through static class inheritance or dynamic object composition). Patterns also sit within a broader hierarchy of design abstraction levels.

## The GoF 2D Matrix (Purpose × Scope)

| Purpose | Class Scope (Inheritance, compile-time) | Object Scope (Composition, runtime) |
| --- | --- | --- |
| **Creational** (object instantiation) | [Factory Method](../creational/factory-method.md) | [Abstract Factory](../creational/abstract-factory.md), [Builder](../creational/builder.md), [Prototype](../creational/prototype.md), [Singleton](../creational/singleton.md) |
| **Structural** (type & object assembly) | [Adapter (class)](../structural/adapter.md) | [Adapter (object)](../structural/adapter.md), [Bridge](../structural/bridge.md), [Composite](../structural/composite.md), [Decorator](../structural/decorator.md), [Facade](../structural/facade.md), [Flyweight](../structural/flyweight.md), [Proxy](../structural/proxy.md) |
| **Behavioral** (communication & algorithms) | [Template Method](../behavioral/template-method.md) | [Chain of Responsibility](../behavioral/chain-of-responsibility.md), [Command](../behavioral/command.md), [Iterator](../behavioral/iterator.md), [Mediator](../behavioral/mediator.md), [Memento](../behavioral/memento.md), [Observer](../behavioral/observer.md), [State](../behavioral/state.md), [Strategy](../behavioral/strategy.md), [Visitor](../behavioral/visitor.md) |

*(Note: The original 1994 GoF book also listed Interpreter under Class Behavioral; this catalog focuses on the 22 widely used general-purpose patterns.)*

## Purpose Categories

- **Creational**: Decouple *what* is created, *how* it is assembled, and *when* it is instantiated from the code that uses it.
- **Structural**: Combine types and objects into larger assemblies while keeping interfaces cohesive, flexible, and memory-efficient.
- **Behavioral**: Assign runtime responsibilities, encapsulate algorithms, and organize communication flows between collaborating objects.

## Class Scope vs Object Scope

- **Class-scoped patterns** rely on inheritance relationships fixed at compile time. They are compact when a single static hierarchy suffices, but cannot be reconfigured dynamically and risk rigid base-class coupling.
- **Object-scoped patterns** rely on composition and delegation between object references at runtime. Modern architectures strongly prefer Object scope because collaborators can be swapped, mocked in tests, and combined without subclass explosion.

## Abstraction Scale: Idioms, Design Patterns, and Architectural Patterns

Design patterns are one tier in a three-level taxonomy of reusable engineering knowledge:

| Level | Blast Radius | Language Coupling | Typical Examples |
| --- | --- | --- | --- |
| **Idiom** | A few lines or one function | High (single language) | Go error wrapping (`%w`), TypeScript discriminated union narrowing, C++ RAII |
| **Design Pattern** | A handful of collaborating types/modules | Low (portable across OOP/multi-paradigm languages) | Strategy, Adapter, Composite, State, Command |
| **Architectural Pattern** | Entire service, application, or distributed system | Very low (cross-stack) | Hexagonal (Ports & Adapters), Event-Driven Architecture, CQRS, Microkernel |

## Choosing the Right Starting Axis

```mermaid
flowchart LR
    P["Design Pain"] --> Q{"Primary Responsibility?"}
    Q -- "Object creation" --> C["Creational (5)"]
    Q -- "Interface / object assembly" --> S["Structural (7)"]
    Q -- "Algorithms & collaboration" --> B["Behavioral (10)"]
    C & S & B --> R["Prefer Object Scope (Composition) over Class Scope (Inheritance)"]
```

When diagnosing a codebase problem:

1. Start with **Purpose**: Is the pain about *creating* objects, *shaping/wrapping* interfaces, or *coordinating behavior*?
2. Default to **Object scope** (composition) unless a framework explicitly demands subclassing (e.g., Template Method hooks).
3. Verify whether the problem is actually at the **Idiom** level (solvable with a language construct) or **Architectural** level (requiring a process/module boundary change).

## Further Reading

- [Refactoring.Guru — Classification of Patterns](https://refactoring.guru/design-patterns/classification)
