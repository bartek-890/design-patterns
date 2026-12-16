# Prototype

> **Category:** Creational · **Scope:** Object  
> **Also known as:** Clone

## Intent
Create new objects by copying an existing configured instance (the prototype) instead of constructing them from scratch, decoupling callers from concrete classes and avoiding repeated expensive setup.

## Problem & Trigger Symptoms
- You need an exact copy of an object whose concrete subclass is unknown at the call site (you only hold an interface reference) or whose private fields cannot be inspected externally.
- Constructing an instance from scratch repeats costly work—such as parsing YAML configs, validating schemas, or loading baseline policies—only to tweak one or two fields afterward.
- Subclassing every preconfigured preset (`NodeCiJob`, `NodeCiWithCoverageJob`, `DockerReleaseJob`) leads to rigid class proliferation.

## Structure
```mermaid
classDiagram
  class CloneableJob {
    <<interface>>
    +clone() CloneableJob
  }
  class PipelineJobTemplate {
    +string image
    +List steps
    +Map env
    +clone() PipelineJobTemplate
  }
  class JobTemplateRegistry {
    -templates Map
    +register(name, proto) void
    +createFrom(name) CloneableJob
  }
  CloneableJob <|.. PipelineJobTemplate
  JobTemplateRegistry o--> CloneableJob : stores prototypes
```
1. **Prototype (`CloneableJob`)** — declares the `clone()` contract so callers can duplicate instances polymorphically.
2. **ConcretePrototype (`PipelineJobTemplate`)** — implements `clone()`, copying both public and private state and deep-cloning nested mutable structures to prevent aliasing bugs.
3. **PrototypeRegistry (`JobTemplateRegistry`, optional)** — stores named, pre-initialized prototypes and hands out fresh clones on demand.

## Minimal Implementation
```ts
interface Cloneable<T> {
  clone(): T;
}

class PipelineJobTemplate implements Cloneable<PipelineJobTemplate> {
  constructor(
    public image: string,
    public steps: string[],
    public env: Map<string, string>,
    private readonly validatedAt: Date = new Date(),
  ) {}

  clone(): PipelineJobTemplate {
    return new PipelineJobTemplate(
      this.image,
      [...this.steps],
      new Map(this.env),
      new Date(this.validatedAt.getTime()),
    );
  }
}

class JobTemplateRegistry {
  private readonly templates = new Map<string, PipelineJobTemplate>();

  register(name: string, prototype: PipelineJobTemplate): void {
    this.templates.set(name, prototype);
  }

  createFrom(name: string): PipelineJobTemplate {
    const prototype = this.templates.get(name);
    if (!prototype) throw new Error(`Unknown template: ${name}`);
    return prototype.clone();
  }
}

const registry = new JobTemplateRegistry();
registry.register(
  "node-ci",
  new PipelineJobTemplate("node:22-alpine", ["npm ci", "npm test"], new Map([["CI", "true"]])),
);

const prJob = registry.createFrom("node-ci");
prJob.steps.push("npm run lint");
prJob.env.set("BRANCH", "feat/auth");

const mainJob = registry.createFrom("node-ci");
// mainJob.steps is still ["npm ci", "npm test"] — no shared-state corruption
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Callers must copy objects polymorphically behind an interface, private/encapsulated state must be preserved during duplication, or creating preconfigured instances from scratch is measurably expensive.
- **Skip when:** Objects are plain data records—prefer `{ ...obj }`, `structuredClone(obj)`, or immutable data helpers—or when a simple factory function returning fresh literals is clearer and avoids mutation hazards.

## How to Implement
1. Declare a `Prototype` interface with a `clone()` method (or add `clone()` to an existing base hierarchy).
2. Implement `clone()` on each concrete class, explicitly deep-copying nested mutable collections, dates, and child objects.
3. Handle circular references explicitly (e.g., via a `WeakMap` visited table) if your object graph can contain cycles.
4. Optionally introduce a `PrototypeRegistry` to cache pre-validated baseline instances by key or tag.
5. Replace direct constructor calls at client sites with `prototype.clone()` or `registry.createFrom(key)`.

## Pros and Cons
### Pros
- ✅ Clones objects without coupling callers to their concrete classes.
- ✅ Eliminates repetitive initialization code and replaces preset subclass hierarchies with runtime templates.
- ✅ Preserves private or internal state that external copy utilities cannot access.

### Cons
- ❌ Deep-cloning complex object graphs with circular references, open sockets, or event listeners is error-prone.
- ❌ Shallow-copy mistakes silently leak mutable references between the prototype and its clones.

## Relations with Other Patterns
- [Abstract Factory](abstract-factory.md) can store a set of prototypes and return clones instead of calling `new` inside subclasses.
- [Composite](../structural/composite.md) and [Decorator](../structural/decorator.md) structures benefit from Prototype when duplicating deep nested trees.
- [Memento](../behavioral/memento.md) can use Prototype to snapshot an originator's state when full object duplication is straightforward.
- Unlike [Factory Method](factory-method.md), Prototype avoids subclassing creators, though it requires an initial configured instance instead.
- A `PrototypeRegistry` is often wired as a [Singleton](singleton.md) or injected via DI at startup.

## Further Reading
- [Refactoring.Guru — Prototype](https://refactoring.guru/design-patterns/prototype)
