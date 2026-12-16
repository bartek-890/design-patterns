# Structural Patterns

Structural patterns describe how to compose classes and objects into larger architectures while keeping boundaries decoupled, extensible, and memory-efficient. Rather than relying on rigid inheritance trees, they favor object composition, interface translation, and delegation so individual parts can evolve independently.

## Pattern Catalog

| Pattern | Scope | Also Known As | Intent | Primary Trigger Symptom |
| --- | --- | --- | --- | --- |
| [Adapter](adapter.md) | Object / Class | Wrapper | Translate an incompatible class or SDK interface into the contract expected by clients | Third-party or legacy API signatures leak across domain code |
| [Bridge](bridge.md) | Object | Handle/Body | Decouple an abstraction hierarchy from its implementation hierarchy so both vary independently | Combinatorial M × N subclass explosion across two orthogonal axes |
| [Composite](composite.md) | Object | Object Tree | Compose objects into recursive trees and treat individual leaves and containers uniformly | Repeated `if (isContainer)` branching when traversing nested hierarchies |
| [Decorator](decorator.md) | Object | Wrapper | Attach stackable responsibilities to an object dynamically without altering its interface | Subclass explosion from optional feature combinations (retry, auth, metrics) |
| [Facade](facade.md) | Object | — | Expose a focused, high-level entry point over a complex multi-class subsystem | Callers repeatedly wire 5+ subsystem classes for one routine workflow |
| [Flyweight](flyweight.md) | Object | Cache | Share immutable intrinsic state across huge numbers of fine-grained objects to cut RAM usage | Memory pressure from tens or hundreds of thousands of near-duplicate instances |
| [Proxy](proxy.md) | Object | Surrogate | Place a same-interface stand-in before a service to control access, lifecycle, or caching | Cross-cutting guards (lazy init, ACL, caching, rate limits) tangled into callers or core service |

## Quick Disambiguation

- **Adapter vs. Facade:** [Adapter](adapter.md) conforms an existing interface to a contract clients already expect (`1:1` translation). [Facade](facade.md) invents a brand-new, simplified interface over an entire subsystem (`1:N` coordination).
- **Adapter vs. Bridge:** [Adapter](adapter.md) is typically retrofitted after incompatible interfaces exist. [Bridge](bridge.md) is planned up front to split two independently evolving hierarchies.
- **Decorator vs. Proxy:** [Decorator](decorator.md) lets callers stack composable behaviors dynamically. [Proxy](proxy.md) preserves the exact interface to govern access, caching, or lifecycle—usually managing the real service behind the scenes.
- **Composite vs. Decorator:** [Composite](composite.md) aggregates many children (`1:N`) into a tree. [Decorator](decorator.md) wraps a single target (`1:1`) to augment its behavior.

## Navigation

- [All Design Patterns](../README.md)
- [Creational Patterns](../creational/README.md)
- [Behavioral Patterns](../behavioral/README.md)
