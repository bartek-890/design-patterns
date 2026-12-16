# Strategy

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** Policy

## Intent
Define a family of interchangeable algorithms, encapsulate each behind a common interface, and let the host object swap them at runtime without altering its own code.

## Problem & Trigger Symptoms
- A core service accumulates growing `if/else` or `switch` blocks selecting among algorithmic variants (pricing models, compression codecs, retry backoffs, eviction policies, or sort comparators).
- Every time product or infrastructure introduces a new algorithm variant, engineers edit the same central class, risking regressions in unrelated variants and bloating its constructor dependencies.
- Algorithm-specific lookup tables, thresholds, or helper libraries pollute the host class even when that variant is not active.

## Structure
```mermaid
classDiagram
  class PricingPolicy {
    <<interface>>
    +quoteCents(shipment: Shipment) number
  }
  class FreightQuoter {
    -policy: PricingPolicy
    +setPolicy(policy: PricingPolicy) void
    +quote(shipment: Shipment) number
  }
  class FlatRatePolicy {
    +quoteCents(shipment: Shipment) number
  }
  class WeightTierPolicy {
    +quoteCents(shipment: Shipment) number
  }
  class ExpressZonePolicy {
    +quoteCents(shipment: Shipment) number
  }
  FreightQuoter o--> PricingPolicy
  PricingPolicy <|.. FlatRatePolicy
  PricingPolicy <|.. WeightTierPolicy
  PricingPolicy <|.. ExpressZonePolicy
```
1. **Strategy (`PricingPolicy`)** — Common interface declaring the algorithm's input and output contract.
2. **ConcreteStrategies (`FlatRatePolicy`, `WeightTierPolicy`, `ExpressZonePolicy`)** — Independent implementations of the algorithm, unaware of each other and of the host's internals.
3. **Context (`FreightQuoter`)** — Holds a strategy reference and delegates the computation to it; callers select or swap the strategy externally.

## Minimal Implementation
```typescript
interface Shipment {
  weightKg: number;
  zone: "domestic" | "regional" | "international";
}

interface PricingPolicy {
  quoteCents(shipment: Shipment): number;
}

class FlatRatePolicy implements PricingPolicy {
  constructor(private readonly flatCents: number) {}
  quoteCents(): number {
    return this.flatCents;
  }
}

class WeightTierPolicy implements PricingPolicy {
  quoteCents(shipment: Shipment): number {
    const base = 600;
    const perKg = shipment.weightKg > 10 ? 180 : 250;
    return base + Math.ceil(shipment.weightKg) * perKg;
  }
}

class ExpressZonePolicy implements PricingPolicy {
  private readonly multipliers = { domestic: 1.2, regional: 1.8, international: 3.0 };
  quoteCents(shipment: Shipment): number {
    return Math.round((1200 + shipment.weightKg * 300) * this.multipliers[shipment.zone]);
  }
}

class FreightQuoter {
  constructor(private policy: PricingPolicy) {}
  setPolicy(policy: PricingPolicy): void {
    this.policy = policy;
  }
  quote(shipment: Shipment): number {
    return this.policy.quoteCents(shipment);
  }
}

const quoter = new FreightQuoter(new WeightTierPolicy());
const standard = quoter.quote({ weightKg: 4.2, zone: "domestic" }); // 1850
quoter.setPolicy(new ExpressZonePolicy());
const express = quoter.quote({ weightKg: 4.2, zone: "domestic" });  // 2952
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You have multiple interchangeable algorithms that vary independently of the caller, require isolated unit testing, or must be selected/swapped dynamically via configuration or DI.
- **Skip when:** There are only 2 simple, stateless branches that rarely change, or a single function signature suffices — in TypeScript/JavaScript, passing a plain function `(shipment: Shipment) => number` or a `Record<PolicyKey, PricingFn>` map avoids class boilerplate while delivering the exact same decoupling.

## How to Implement
1. Identify the varying algorithm inside the host class and the minimal data it needs to execute.
2. Declare a narrow `Strategy` interface (or function type) taking only that data—avoid passing the entire host object unless strictly needed.
3. Move each branch of the conditional into its own concrete strategy implementation.
4. Inject the strategy into the context via constructor (or setter for runtime switching) and delete the branching logic from the context.
5. Let the composition root or caller select the appropriate concrete strategy (optionally via a registry/factory).

## Pros and Cons
### Pros
- ✅ Replaces branching conditionals with clean polymorphism (Open/Closed Principle).
- ✅ Isolates algorithm-specific dependencies and makes each variant trivial to test in isolation.
- ✅ Favors composition over subclassing the context for every behavioral variant.
### Cons
- ❌ Clients must know which strategy to select and how variants differ in trade-offs.
- ❌ Wrapping one-line lambdas in full strategy classes adds needless indirection in functional-capable languages.

## Relations with Other Patterns
- Compare with [State](state.md): both delegate via composition, but Strategies are independent and selected by the caller, whereas States represent lifecycle phases that trigger transitions to other states.
- Compare with [Template Method](template-method.md): Template Method customizes steps of an algorithm via inheritance (class scope); Strategy swaps the entire algorithm via composition at runtime (object scope).
- Compare with [Decorator](../structural/decorator.md): Decorator wraps an object to layer additional behavior while preserving its interface; Strategy replaces the core algorithm inside a context.
- Compare with [Command](command.md): Strategy defines *how* to compute a task; Command reifies *what* operation to invoke, queue, or undo.

## Further Reading
- [Refactoring.Guru — Strategy](https://refactoring.guru/design-patterns/strategy)
