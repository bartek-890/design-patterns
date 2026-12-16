# Flyweight

> **Category:** Structural · **Scope:** Object  
> **Also known as:** Cache

## Intent
Minimize memory consumption when working with massive numbers of fine-grained objects by extracting immutable, shared *intrinsic* state into pooled flyweight instances and keeping unique *extrinsic* state outside.

## Problem & Trigger Symptoms
- Profiling reveals high heap usage or GC pauses caused by tens of thousands to millions of small objects (e.g., syntax-highlighted editor tokens, map tiles, network packet descriptors, glyph render records).
- Most fields on those instances hold identical repeated values (such as font family, color hex, weight, or static metadata) while only a couple of coordinates or IDs differ per instance.
- Naive object duplication exhausts RAM well before CPU becomes the bottleneck.

## Structure
```mermaid
classDiagram
  class Context {
    -line: number
    -col: number
    -text: string
    -style: TokenStyle
    +render() string
  }
  class TokenStyle {
    +scope: string
    +colorHex: string
    +bold: boolean
    +format(line, col, text) string
  }
  class TokenStyleFactory {
    -cache: Map
    +getStyle(scope, colorHex, bold) TokenStyle
  }
  Context --> TokenStyle
  Context ..> TokenStyleFactory
  TokenStyleFactory o-- TokenStyle
```
1. **Flyweight** (`TokenStyle`) — stores purely immutable, shareable *intrinsic* state and accepts *extrinsic* state as method arguments when performing operations.
2. **FlyweightFactory** (`TokenStyleFactory`) — maintains a cache/pool keyed by intrinsic attributes, returning an existing flyweight on cache hit or creating and storing one on miss.
3. **Context** (`RenderedToken`) — holds the lightweight unique *extrinsic* state (e.g., position, text slice) plus a reference to a shared `Flyweight`.

## Minimal Implementation
```typescript
// Flyweight: immutable intrinsic state shared across thousands of tokens
class TokenStyle {
  constructor(
    public readonly scope: string,
    public readonly colorHex: string,
    public readonly bold: boolean
  ) {
    Object.freeze(this);
  }

  format(line: number, col: number, text: string): string {
    return `${line}:${col} [${this.scope} ${this.colorHex}${this.bold ? " bold" : ""}] "${text}"`;
  }
}

// Flyweight Factory: canonicalizes and reuses TokenStyle instances
class TokenStyleFactory {
  private readonly pool = new Map<string, TokenStyle>();

  get(scope: string, colorHex: string, bold: boolean): TokenStyle {
    const key = `${scope}|${colorHex}|${bold}`;
    let style = this.pool.get(key);
    if (!style) {
      style = new TokenStyle(scope, colorHex, bold);
      this.pool.set(key, style);
    }
    return style;
  }

  get uniqueStyleCount(): number { return this.pool.size; }
}

// Context: holds only unique extrinsic fields + pointer to shared flyweight
interface RenderedToken { line: number; col: number; text: string; style: TokenStyle }

const styles = new TokenStyleFactory();
const tokens: RenderedToken[] = [
  { line: 1, col: 0, text: "const", style: styles.get("keyword", "#c678dd", true) },
  { line: 1, col: 6, text: "total", style: styles.get("ident", "#e06c75", false) },
  { line: 2, col: 0, text: "return", style: styles.get("keyword", "#c678dd", true) },
];
// 3 tokens (or 500,000 tokens), yet only 2 TokenStyle objects allocated in memory
console.log(styles.uniqueStyleCount, tokens[0].style.format(1, 0, "const"));
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Memory profiling confirms that a huge count of objects with heavily duplicated immutable state is causing RAM or GC pressure.
- **Skip when:** You only allocate hundreds or a few thousand instances, or when the repeated state is tiny—Flyweight is purely a memory optimization that trades code simplicity and lookup CPU for lower heap footprint.

## How to Implement
1. Profile memory first to confirm repeated object state is the real bottleneck.
2. Partition each object's fields into **intrinsic** (immutable, shared across many instances) and **extrinsic** (unique per instance or mutable).
3. Move intrinsic fields into an immutable `Flyweight` class (`readonly` / `Object.freeze`) and pass extrinsic values as parameters to its methods.
4. Build a `FlyweightFactory` backed by a `Map` keyed by the intrinsic tuple to reuse existing instances.
5. Refactor callers/contexts to request flyweights from the factory instead of calling `new` directly.

## Pros and Cons
### Pros
- ✅ Cuts heap memory usage dramatically when millions of objects share a small set of recurring configurations.
- ✅ Reduces GC scan overhead by replacing redundant object subgraphs with shared references.
### Cons
- ❌ Trades RAM for CPU overhead (cache key hashing/lookups and passing extrinsic arguments on every call).
- ❌ Increases code complexity by splitting a single cohesive object's data across two separate structures.
- ❌ Any accidental mutation of shared intrinsic state corrupts every referencing context simultaneously.

## Relations with Other Patterns
- [Composite](composite.md) trees often share immutable leaf nodes as Flyweights to cut memory overhead across large hierarchies.
- [Singleton](../creational/singleton.md) allows only one global instance of a class (which may be mutable); Flyweight allows *many* distinct, immutable pooled instances indexed by intrinsic state.
- [Facade](facade.md) simplifies an entire subsystem behind one object, whereas Flyweight optimizes storing thousands of fine-grained objects efficiently.
- [State](../behavioral/state.md) and [Strategy](../behavioral/strategy.md) objects that hold no instance fields are frequently shared as Flyweights across contexts.

## Further Reading
- [Refactoring.Guru — Flyweight](https://refactoring.guru/design-patterns/flyweight)
