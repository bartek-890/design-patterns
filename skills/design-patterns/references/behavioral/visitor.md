# Visitor

> **Category:** Behavioral · **Scope:** Object

## Intent
Separate algorithms from the object structure they operate on by dispatching each element to a type-specific method on an external visitor, enabling new operations without modifying element classes.

## Problem & Trigger Symptoms
- A stable hierarchy of domain nodes (such as a query AST, compiler IR, or billing line-item tree) keeps accumulating unrelated methods: `typeCheck()`, `toSql()`, `estimateCost()`, `prettyPrint()`, `collectMetrics()`.
- Each new analysis or export pass forces editing every node class, mixing core data representation with cross-cutting concerns and triggering widespread recompilation.
- Moving operations outside the hierarchy using `instanceof` chains breaks type safety and forces fragile runtime downcasting.

## Structure
```mermaid
classDiagram
  class ExprNode {
    <<interface>>
    +accept(visitor: ExprVisitor) unknown
  }
  class LiteralNode {
    +value: LiteralValue
    +accept(visitor: ExprVisitor) unknown
  }
  class FieldNode {
    +column: string
    +accept(visitor: ExprVisitor) unknown
  }
  class BinaryOpNode {
    +op: string
    +left: ExprNode
    +right: ExprNode
    +accept(visitor: ExprVisitor) unknown
  }
  class ExprVisitor {
    <<interface>>
    +visitLiteral(node: LiteralNode) unknown
    +visitField(node: FieldNode) unknown
    +visitBinaryOp(node: BinaryOpNode) unknown
  }
  class SqlCompilerVisitor
  class ReferencedColumnsVisitor
  ExprNode <|.. LiteralNode
  ExprNode <|.. FieldNode
  ExprNode <|.. BinaryOpNode
  ExprVisitor <|.. SqlCompilerVisitor
  ExprVisitor <|.. ReferencedColumnsVisitor
  ExprNode ..> ExprVisitor : double dispatch
```
1. **Element (`ExprNode`)** — Declares `accept(visitor)` to initiate double dispatch (see [Visitor & Double Dispatch](../introduction/visitor-double-dispatch.md)).
2. **ConcreteElements (`LiteralNode`, `FieldNode`, `BinaryOpNode`)** — Implement `accept(v)` by calling the exact typed method on the visitor (`v.visitBinaryOp(this)`).
3. **Visitor (`ExprVisitor`)** — Declares one `visit<ConcreteElement>` method per element class in the hierarchy.
4. **ConcreteVisitors (`SqlCompilerVisitor`, `ReferencedColumnsVisitor`)** — Implement one cohesive cross-cutting operation across every concrete element type.

## Minimal Implementation
```typescript
interface ExprVisitor<R> {
  visitLiteral(node: LiteralNode): R;
  visitField(node: FieldNode): R;
  visitBinaryOp(node: BinaryOpNode): R;
}

interface ExprNode {
  accept<R>(visitor: ExprVisitor<R>): R;
}

class LiteralNode implements ExprNode {
  constructor(readonly value: string | number) {}
  accept<R>(visitor: ExprVisitor<R>): R { return visitor.visitLiteral(this); }
}

class FieldNode implements ExprNode {
  constructor(readonly column: string) {}
  accept<R>(visitor: ExprVisitor<R>): R { return visitor.visitField(this); }
}

class BinaryOpNode implements ExprNode {
  constructor(readonly op: "=" | ">" | "AND", readonly left: ExprNode, readonly right: ExprNode) {}
  accept<R>(visitor: ExprVisitor<R>): R { return visitor.visitBinaryOp(this); }
}

class SqlCompilerVisitor implements ExprVisitor<string> {
  visitLiteral(n: LiteralNode): string {
    return typeof n.value === "string" ? `'${n.value}'` : String(n.value);
  }
  visitField(n: FieldNode): string { return `"${n.column}"`; }
  visitBinaryOp(n: BinaryOpNode): string {
    return `(${n.left.accept(this)} ${n.op} ${n.right.accept(this)})`;
  }
}

class ReferencedColumnsVisitor implements ExprVisitor<Set<string>> {
  visitLiteral(): Set<string> { return new Set(); }
  visitField(n: FieldNode): Set<string> { return new Set([n.column]); }
  visitBinaryOp(n: BinaryOpNode): Set<string> {
    return new Set([...n.left.accept(this), ...n.right.accept(this)]);
  }
}

const ast = new BinaryOpNode("AND",
  new BinaryOpNode("=", new FieldNode("region"), new LiteralNode("eu")),
  new BinaryOpNode(">", new FieldNode("amount"), new LiteralNode(100))
);
const sql = ast.accept(new SqlCompilerVisitor());             // (("region" = 'eu') AND ("amount" > 100))
const cols = [...ast.accept(new ReferencedColumnsVisitor())]; // ["region", "amount"]
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** The element hierarchy is stable (new node types are rare), you frequently add new multi-type operations, and your language lacks algebraic data types / exhaustive pattern matching.
- **Skip when:** New element subclasses are added frequently (every new node forces updating *every* visitor), or you are in TypeScript/Rust/Swift where a discriminated union (`type Expr = { kind: "literal"; ... } | { kind: "field"; ... }`) plus an exhaustive `switch` gives identical compile-time safety with far less boilerplate.

## How to Implement
1. Verify the element hierarchy is stable enough to absorb the cost of updating all visitors whenever a node class is added.
2. Define the `Visitor<R>` interface with one explicitly typed `visitX(node: X)` method per concrete element class.
3. Add `accept<R>(visitor: Visitor<R>): R` to the base element interface and implement the one-line double-dispatch call in each concrete element.
4. Expose read-only accessors on element classes for any data visitors require (without breaking invariants).
5. Implement each new pass (type-checking, serialization, optimization) as a standalone `ConcreteVisitor` class.

## Pros and Cons
### Pros
- ✅ Open/Closed for operations: add new analyses or compilers without touching element classes.
- ✅ Groups all logic for one cross-cutting operation in a single class instead of scattering it across nodes.
- ✅ Visitors can accumulate state cleanly across recursive traversals.
### Cons
- ❌ Hard to add new concrete element classes: every existing visitor must implement the new `visit` method.
- ❌ Visitors may require exposing getters on element internals that would otherwise remain private.

## Relations with Other Patterns
- Relies on double dispatch to resolve both element and visitor types cleanly; see [Visitor & Double Dispatch](../introduction/visitor-double-dispatch.md).
- Frequently paired with [Composite](../structural/composite.md) to run operations across recursive tree structures, and with [Iterator](iterator.md) to traverse heterogeneous collections.
- Can be viewed as a type-safe, multi-target cousin of [Command](command.md) that dispatches one operation across distinct element types.

## Further Reading
- [Refactoring.Guru — Visitor](https://refactoring.guru/design-patterns/visitor)
