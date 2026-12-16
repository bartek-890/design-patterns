# What Is a Design Pattern?

A **software design pattern** is a named, reusable blueprint for structuring collaborating types or modules to solve a recurring design problem within a specific context. It captures the *shape of dependencies* and the *division of responsibilities* rather than a fixed snippet of code.

Two implementations of the same pattern rarely look identical: each adapts the pattern's roles to the host language's idioms, type system, and domain constraints.

## Anatomy of a Pattern Specification

Standard pattern catalogs document every pattern using a consistent structure so engineers can evaluate fit before writing code:

- **Intent**: One-sentence summary of the problem addressed and the core mechanism.
- **Motivation / Problem**: Concrete forces and code smells (tight coupling, branching explosion, rigid inheritance) that make a naive design hard to change.
- **Structure**: The participating roles (interfaces, concrete collaborators, clients) and the direction of dependencies between them.
- **Applicability**: Preconditions that must be true for the pattern to pay off—and signals that it is premature.
- **Consequences**: Concrete benefits alongside the costs introduced (extra indirection, more types, debugging friction).
- **Relations**: How the pattern differs from look-alike patterns or composes with adjacent ones.

## Pattern vs Algorithm vs Library vs Idiom

Design patterns sit at the component-interaction layer—above low-level syntax idioms and below full system architectures.

| Concept | Scope | What It Defines | How You Adopt It | Example |
| --- | --- | --- | --- | --- |
| **Algorithm** | Single computation | Deterministic step-by-step procedure with complexity guarantees | Implement or call a function | Dijkstra's shortest path, binary search |
| **Idiom** | Single language | Low-level coding convention tied to one language's semantics | Follow local syntax rules | Python context manager (`with`), Rust RAII guard |
| **Design Pattern** | Collaborating types/modules | Structural or behavioral blueprint across multiple roles | Adapt roles to your own types | Strategy, Adapter, Observer |
| **Library / Framework** | Packaged dependency | Executable code you import and invoke (or plug into) | Install via package manager | Express, SQLAlchemy, React |

## Same Intent, Different Realizations

Because a pattern describes *roles and dependency direction* rather than fixed syntax, its implementation varies by language. For example, **Strategy** isolates interchangeable pricing logic behind a narrow contract:

- **Class-based OOP**: Define a `DiscountPolicy` interface with concrete classes (`VolumeDiscount`, `SeasonalDiscount`) injected into `CheckoutService`.
- **Functional / Multi-paradigm**: Pass a `(subtotal: number) => number` function parameter directly into `calculateTotal`.

Both preserve the exact same architectural seam—`CheckoutService` stays decoupled from concrete discount rules—while matching host-language idioms.

## Recognizing a True Pattern Use

Before labeling code as a pattern—or introducing one—verify three criteria:

1. **Named variation axis**: There is a concrete dimension that changes independently (e.g., storage backend, pricing rule, serialization format).
2. **Boundary enforcement**: Callers depend on an abstraction (interface, protocol, function signature) instead of concrete implementations.
3. **Net trade-off win**: The decoupling gained outweighs the added files, indirection, and cognitive overhead.

If a single straightforward function or module achieves the same isolation with less ceremony, prefer the simpler construct (see [Criticism & Simplicity Gate](criticism.md)).

## Further Reading

- [Refactoring.Guru — What's a Design Pattern?](https://refactoring.guru/design-patterns/what-is-pattern)
