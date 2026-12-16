# Behavioral Design Patterns

Behavioral patterns govern how objects and classes divide responsibilities, communicate, and orchestrate control flow at runtime. While creational patterns focus on instantiation and structural patterns focus on object composition, behavioral patterns untangle complex interactions—routing requests, encapsulating operations, managing state transitions, and decoupling publishers from subscribers.

## Pattern Catalog

| Pattern | Scope | Primary Mechanism | Best Fit |
| --- | --- | --- | --- |
| [Chain of Responsibility](chain-of-responsibility.md) | Object | Sequential handler pipeline | Ordered validation, auth, rate-limiting, or fallback handling |
| [Command](command.md) | Object | Reified request object | Queued jobs, transactional undo/redo, audit logs, macro replay |
| [Iterator](iterator.md) | Object | Stateful traversal cursor | Streaming or traversing complex/paginated collections uniformly |
| [Mediator](mediator.md) | Object | Hub-and-spoke coordinator | Untangling many-to-many component cross-talk in UIs or workflows |
| [Memento](memento.md) | Object | Opaque state snapshot | Checkpointing, rollback, and history without exposing internals |
| [Observer](observer.md) | Object | One-to-many pub/sub | Broadcasting state or domain events to independent listeners |
| [State](state.md) | Object | State-delegated transitions | Lifecycles whose methods behave differently per phase |
| [Strategy](strategy.md) | Object | Interchangeable algorithm | Swapping interchangeable policies (pricing, compression, routing) |
| [Template Method](template-method.md) | Class | Inheritance-based skeleton | Enforcing a fixed multi-step algorithm with overridable hooks |
| [Visitor](visitor.md) | Object | Double-dispatch operation | Adding new analyses/compilers over a stable AST or object hierarchy |

## Quick Selection Guide

- **Need to pass a request through ordered checks or fallbacks?** → [Chain of Responsibility](chain-of-responsibility.md)
- **Need to queue, log, schedule, or undo an operation?** → [Command](command.md)
- **Need lazy or uniform traversal over a custom structure or paginated API?** → [Iterator](iterator.md)
- **Components have N-to-N dependencies on each other?** → [Mediator](mediator.md)
- **Need private state snapshots for rollback without breaking encapsulation?** → [Memento](memento.md)
- **One state change must notify an unknown set of downstream consumers?** → [Observer](observer.md)
- **Large conditionals switch on an object's lifecycle status and mutate it?** → [State](state.md)
- **Conditionals select among interchangeable algorithms chosen by the caller?** → [Strategy](strategy.md)
- **Subclasses repeat the same workflow skeleton with small step variations?** → [Template Method](template-method.md)
- **Many distinct operations run over a fixed hierarchy of node types?** → [Visitor](visitor.md) (see also [Double Dispatch](../introduction/visitor-double-dispatch.md))
