# Composite

> **Category:** Structural · **Scope:** Object  
> **Also known as:** Object Tree

## Intent
Compose objects into recursive tree structures to represent part–whole hierarchies, allowing clients to invoke operations on individual leaf objects and nested containers uniformly.

## Problem & Trigger Symptoms
- Domain entities form a recursive hierarchy (e.g., folders containing files and subfolders, RBAC policy groups containing rules and sub-groups, UI containers holding nested widgets).
- Client code is littered with `if (node.type === "folder") { ...recurse... } else { ... }` checks whenever computing aggregates, rendering, or validating the tree.
- Adding a new node kind requires updating traversal switch statements across multiple call sites.

## Structure
```mermaid
classDiagram
  class Client
  class Component {
    <<interface>>
    +name: string
    +getSizeBytes() number
    +findByExtension(ext) List~string~
  }
  class Leaf {
    +name: string
    -bytes: number
    +getSizeBytes() number
    +findByExtension(ext) List~string~
  }
  class Composite {
    +name: string
    -children: List~Component~
    +add(child) void
    +getSizeBytes() number
    +findByExtension(ext) List~string~
  }
  Client --> Component
  Component <|.. Leaf
  Component <|.. Composite
  Composite o-- Component
```
1. **Component** — declares the shared interface for both simple leaves and complex containers so clients remain oblivious to tree depth.
2. **Leaf** — represents an indivisible terminal element with no children; executes the actual base work.
3. **Composite** — holds a collection of child `Component`s (leaves or nested composites) and implements operations by delegating to children and aggregating results.
4. **Client** — manipulates any single item or entire subtree uniformly through `Component`.

## Minimal Implementation
```typescript
interface StorageNode {
  readonly name: string;
  getSizeBytes(): number;
  findByExtension(ext: string): string[];
}

class FileAsset implements StorageNode {
  constructor(
    public readonly name: string,
    private readonly bytes: number
  ) {}

  getSizeBytes(): number {
    return this.bytes;
  }

  findByExtension(ext: string): string[] {
    return this.name.endsWith(ext) ? [this.name] : [];
  }
}

class FolderNode implements StorageNode {
  private readonly children: StorageNode[] = [];
  constructor(public readonly name: string) {}

  add(node: StorageNode): this {
    this.children.push(node);
    return this;
  }

  getSizeBytes(): number {
    return this.children.reduce((sum, child) => sum + child.getSizeBytes(), 0);
  }

  findByExtension(ext: string): string[] {
    return this.children.flatMap((child) =>
      child.findByExtension(ext).map((p) => `${this.name}/${p}`)
    );
  }
}

// Client treats a single file and a deeply nested workspace identically
const workspace = new FolderNode("workspace")
  .add(new FileAsset("README.md", 2_048))
  .add(new FolderNode("src").add(new FileAsset("index.ts", 4_096)).add(new FileAsset("utils.ts", 1_536)));

const totalBytes: number = workspace.getSizeBytes(); // 7680
const tsFiles: string[] = workspace.findByExtension(".ts"); // ["workspace/src/index.ts", "workspace/src/utils.ts"]
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Your core model is naturally a recursive tree and clients need to run uniform aggregate or traversal operations over both leaves and subtrees.
- **Skip when:** The hierarchy has a fixed depth (e.g., always `Team -> Members` with no nested teams) or when discriminated unions plus a standalone recursive function are cleaner in functional TypeScript.

## How to Implement
1. Verify that the domain genuinely forms a recursive part–whole tree rather than a flat or fixed two-level relationship.
2. Define the `Component` interface with only the operations meaningful for both leaves and containers.
3. Implement `Leaf` classes performing the base-case computation.
4. Implement `Composite` classes storing a `Component[]` list, exposing child-management methods (`add`/`remove`) on the composite (preferred for type safety) or on `Component`, and delegating domain operations recursively.
5. Guard against cycles (a folder added as its own descendant) if trees are mutated dynamically at runtime.

## Pros and Cons
### Pros
- ✅ Simplifies client code via uniform recursive polymorphism—no type-checking branches needed to process whole subtrees.
- ✅ Makes adding new leaf or container types trivial without changing existing traversal callers (Open/Closed Principle).
### Cons
- ❌ Harder to enforce strict structural constraints (e.g., "a leaf may not contain children" or "only type X can sit under type Y") solely through the shared `Component` interface.
- ❌ Adding many unrelated operations to `Component` bloats every leaf and composite; use [Visitor](../behavioral/visitor.md) when operations change more often than node types.

## Relations with Other Patterns
- [Decorator](decorator.md) looks structurally similar (recursive composition), but Decorator wraps *one* child (`1:1`) to add responsibilities, whereas Composite aggregates *many* children (`1:N`) and summarizes their results.
- [Visitor](../behavioral/visitor.md) can execute new cross-cutting operations over an entire Composite tree without modifying node classes.
- [Iterator](../behavioral/iterator.md) provides depth-first or breadth-first traversal over a Composite tree without exposing its internal child storage.
- [Flyweight](flyweight.md) can share immutable leaf nodes across multiple branches of a Composite tree to save memory.
- [Builder](../creational/builder.md) helps construct complex, deeply nested Composite trees step by step.

## Further Reading
- [Refactoring.Guru — Composite](https://refactoring.guru/design-patterns/composite)
