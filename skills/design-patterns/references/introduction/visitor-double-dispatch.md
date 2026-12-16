# Visitor and Double Dispatch

The [Visitor](../behavioral/visitor.md) pattern relies on a technique called **Double Dispatch** to select an operation based on the *runtime types of two objects*: the target element and the operation (visitor) itself. Understanding why single-dispatch languages cannot do this natively explains both why `accept`/`visit` looks indirect and when modern language features make it unnecessary.

## Early (Static) vs Late (Dynamic) Binding

Mainstream OOP languages (Java, C#, C++, TypeScript) perform **single dispatch**:

- **Dynamic (late) binding** chooses *which class's method* to run based on the **runtime type of the receiver** (`obj.method(...)`).
- **Static (early) binding** chooses *which overload* to run based on the **compile-time type of the arguments** (`method(arg)`).

### The Single-Dispatch Trap

Suppose an invoice engine holds heterogeneous billing line items typed as `LineItem` (`SubscriptionCharge`, `UsageCharge`, `CreditAdjustment`). If you overload a `TaxCalculator` with parameter-specific methods:

```ts
// Conceptual single-dispatch behavior (Java / C# / C++ overloads)
class TaxCalculator {
  tax(item: SubscriptionCharge): number { return item.amount * 0.2; }
  tax(item: UsageCharge): number { return item.units * item.rate * 0.1; }
  tax(item: LineItem): number { return 0; } // Fallback chosen at compile time!
}

function totalTax(items: LineItem[], calc: TaxCalculator): number {
  // Static type of `item` is `LineItem`, so overload resolution always binds
  // to `tax(LineItem)` instead of the concrete subtype's overload.
  return items.reduce((sum, item) => sum + calc.tax(item), 0);
}
```

Because argument types are resolved statically, `calc.tax(item)` ignores the concrete runtime subtype of `item`.

## How Double Dispatch Solves It

Double dispatch routes the call through **two consecutive dynamic dispatches** so both runtime types are known:

```mermaid
sequenceDiagram
    participant Client
    participant Item as "item: UsageCharge (typed as LineItem)"
    participant Visitor as "visitor: TaxVisitor (typed as BillingVisitor)"

    Client->>Item: 1. item.accept(visitor) [dynamic dispatch on Item]
    Note over Item: Inside UsageCharge.accept, `this` has exact static type UsageCharge
    Item->>Visitor: 2. visitor.visitUsage(this) [dynamic dispatch on Visitor]
    Visitor-->>Client: returns computed tax
```

1. **First dispatch**: `item.accept(visitor)` resolves dynamically to `UsageCharge.accept`.
2. **Second dispatch**: Inside `UsageCharge.accept`, the compiler knows `this` is `UsageCharge`, so `visitor.visitUsage(this)` resolves dynamically to `TaxVisitor.visitUsage` with full type safety.

## Idiomatic Implementation (Billing Line Items)

```ts
interface BillingVisitor<R> {
  visitSubscription(item: SubscriptionCharge): R;
  visitUsage(item: UsageCharge): R;
  visitCredit(item: CreditAdjustment): R;
}

interface LineItem {
  accept<R>(visitor: BillingVisitor<R>): R;
}

class SubscriptionCharge implements LineItem {
  constructor(public readonly monthlyFee: number) {}
  accept<R>(v: BillingVisitor<R>): R { return v.visitSubscription(this); }
}

class UsageCharge implements LineItem {
  constructor(public readonly units: number, public readonly unitPrice: number) {}
  accept<R>(v: BillingVisitor<R>): R { return v.visitUsage(this); }
}

class CreditAdjustment implements LineItem {
  constructor(public readonly amount: number) {}
  accept<R>(v: BillingVisitor<R>): R { return v.visitCredit(this); }
}

class TaxVisitor implements BillingVisitor<number> {
  visitSubscription(item: SubscriptionCharge): number { return item.monthlyFee * 0.2; }
  visitUsage(item: UsageCharge): number { return item.units * item.unitPrice * 0.1; }
  visitCredit(_item: CreditAdjustment): number { return 0; }
}
```

Adding a new operation (e.g., `AuditSummaryVisitor` or `ErpExportVisitor`) requires zero changes to `LineItem` classes, and the compiler enforces handling every concrete item type.

## Modern Alternatives: Pattern Matching & Multimethods

Before adopting Visitor + Double Dispatch, check whether the language provides native multi-branch dispatch:

- **Discriminated unions + exhaustive pattern matching** (TypeScript, Rust `enum`/`match`, Swift, Kotlin `sealed class`): replaces `accept`/`visit` boilerplate with a plain `switch` or `match` checked for exhaustiveness by the compiler.
- **Native multimethods / multiple dispatch** (Julia, Clojure `defmulti`, Common Lisp CLOS): dispatches natively on the runtime types of *all* arguments without inverted `accept` hooks.

Use classic **Visitor** when working in a single-dispatch OOP class hierarchy (such as Java/C# ASTs or DOM trees) where element types are stable and you must add external operations cleanly without polluting element classes.

## Further Reading

- [Refactoring.Guru — Visitor and Double Dispatch](https://refactoring.guru/design-patterns/visitor-double-dispatch)
- [Visitor Pattern](../behavioral/visitor.md)
