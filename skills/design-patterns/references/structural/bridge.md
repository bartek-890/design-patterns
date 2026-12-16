# Bridge

> **Category:** Structural · **Scope:** Object  
> **Also known as:** Handle/Body

## Intent
Decouple a high-level abstraction from its low-level implementation by splitting them into two independent class hierarchies linked by composition, allowing both dimensions to evolve separately.

## Problem & Trigger Symptoms
- A domain model varies along two orthogonal axes (e.g., alert workflow × delivery transport, query builder × SQL dialect, UI widget × rendering backend), causing an M × N subclass explosion (`EscalatingSlackAlert`, `EscalatingEmailAlert`, `DigestSlackAlert`, ...).
- Adding one new delivery transport forces creating subclasses for every workflow variant, duplicating orchestration logic across platforms.
- High-level policy classes are tightly coupled to platform or driver details, making them impossible to test without real transport infrastructure.

## Structure
```mermaid
classDiagram
  class Abstraction {
    #impl: Implementation
    +dispatch(msg) void
  }
  class RefinedAbstraction {
    +dispatch(msg) void
  }
  class Implementation {
    <<interface>>
    +send(subject, body) void
  }
  class ConcreteImplA {
    +send(subject, body) void
  }
  class ConcreteImplB {
    +send(subject, body) void
  }
  Abstraction o-- Implementation
  Abstraction <|-- RefinedAbstraction
  Implementation <|.. ConcreteImplA
  Implementation <|.. ConcreteImplB
```
1. **Abstraction** — exposes high-level control logic and holds a reference to an `Implementation` object rather than performing low-level work directly.
2. **RefinedAbstraction** — extends `Abstraction` with specialized workflows or policies (e.g., escalation, batching) independent of the transport.
3. **Implementation** — defines the low-level primitive operations common to all concrete platforms or drivers.
4. **ConcreteImplementation** — contains platform-specific logic fulfilling `Implementation`.

## Minimal Implementation
```typescript
// Implementation hierarchy: low-level delivery transports
interface DeliveryChannel {
  send(title: string, body: string, urgent: boolean): Promise<void>;
}

class SlackChannel implements DeliveryChannel {
  constructor(private readonly webhookUrl: string) {}
  async send(title: string, body: string, urgent: boolean) {
    console.log(`[Slack ${this.webhookUrl}] ${urgent ? "🚨 " : ""}${title}: ${body}`);
  }
}

class PagerDutyChannel implements DeliveryChannel {
  constructor(private readonly routingKey: string) {}
  async send(title: string, body: string, urgent: boolean) {
    console.log(`[PagerDuty ${this.routingKey}] sev=${urgent ? "P1" : "P3"} ${title} - ${body}`);
  }
}

// Abstraction hierarchy: high-level alerting workflows
class Alert {
  constructor(protected readonly channel: DeliveryChannel) {}
  async trigger(service: string, detail: string) {
    await this.channel.send(`Alert: ${service}`, detail, false);
  }
}

class EscalatingAlert extends Alert {
  async trigger(service: string, detail: string) {
    await this.channel.send(`CRITICAL: ${service}`, `${detail} (on-call paged)`, true);
  }
}

// Combine any workflow with any transport at runtime (M + N classes instead of M * N)
const criticalToPager = new EscalatingAlert(new PagerDutyChannel("rk_prod_01"));
await criticalToPager.trigger("payments-api", "5xx rate exceeded 5%");
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You have two genuinely orthogonal dimensions of variation that both grow over time, or you need to switch platform/driver implementations at runtime without duplicating high-level policies.
- **Skip when:** Only one dimension actually varies—use plain [Strategy](../behavioral/strategy.md) or a single injected interface/function instead of building two parallel class hierarchies.

## How to Implement
1. Identify the two independent axes of change: high-level concepts/workflows (`Abstraction`) and low-level drivers/platforms (`Implementation`).
2. Design a minimal, cohesive `Implementation` interface exposing only the primitive operations the abstraction needs.
3. Implement each concrete driver/platform against `Implementation`.
4. Build the base `Abstraction` holding a reference to `Implementation` via constructor injection, delegating low-level work to it.
5. Add `RefinedAbstraction` subclasses for distinct high-level behaviors without referencing concrete implementations.

## Pros and Cons
### Pros
- ✅ Eliminates M × N combinatorial subclass growth, reducing it to M + N independent classes.
- ✅ Allows changing or mocking the implementation at runtime without altering client-facing abstractions.
- ✅ Enforces clean separation between high-level policy and platform-specific details (Single Responsibility & Open/Closed Principles).
### Cons
- ❌ Adds structural indirection and extra files when one of the two hierarchies has only a single concrete class.
- ❌ Can feel over-engineered if the "abstraction" layer is just a thin passthrough with no real workflow logic.

## Relations with Other Patterns
- [Adapter](adapter.md) resolves incompatibilities between existing interfaces after the fact; Bridge is an upfront architectural split separating two evolving hierarchies.
- [Abstract Factory](../creational/abstract-factory.md) pairs well with Bridge when specific abstractions must only be paired with matching implementation families.
- [Strategy](../behavioral/strategy.md) shares a nearly identical UML diagram, but Strategy swaps a single algorithm inside one concrete context, whereas Bridge connects two full, independently extensible hierarchies.
- [State](../behavioral/state.md) also delegates to a composed object, but State encapsulates lifecycle transitions driven by internal state changes rather than orthogonal platform independence.

## Further Reading
- [Refactoring.Guru — Bridge](https://refactoring.guru/design-patterns/bridge)
