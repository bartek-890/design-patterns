# Factory Method

> **Category:** Creational · **Scope:** Class  
> **Also known as:** Virtual Constructor

## Intent
Define an abstract creation interface in a base class while letting subclasses decide which concrete product class to instantiate, keeping shared workflow logic decoupled from concrete types.

## Problem & Trigger Symptoms
- A core orchestrator directly executes `new SlackClient(...)` or `new EmailClient(...)`, forcing you to edit tested orchestration code whenever a new integration is added.
- Growing `switch` / `if-else` blocks branch on provider strings solely to construct different implementations of the same interface.
- Framework or library authors want callers to plug in custom components without reimplementing the surrounding lifecycle logic.

## Structure
```mermaid
classDiagram
  class AlertDispatcher {
    <<abstract>>
    +dispatch(severity, message) void
    #createChannel()* AlertChannel
  }
  class SlackDispatcher {
    #createChannel() AlertChannel
  }
  class PagerDutyDispatcher {
    #createChannel() AlertChannel
  }
  class AlertChannel {
    <<interface>>
    +send(payload) void
  }
  class SlackChannel {
    +send(payload) void
  }
  class PagerDutyChannel {
    +send(payload) void
  }
  AlertDispatcher <|-- SlackDispatcher
  AlertDispatcher <|-- PagerDutyDispatcher
  AlertChannel <|.. SlackChannel
  AlertChannel <|.. PagerDutyChannel
  AlertDispatcher ..> AlertChannel : uses
  SlackDispatcher ..> SlackChannel : instantiates
  PagerDutyDispatcher ..> PagerDutyChannel : instantiates
```
1. **Creator (`AlertDispatcher`)** — declares the factory method (`createChannel`) and implements shared domain workflow using only the `AlertChannel` interface.
2. **ConcreteCreator (`SlackDispatcher`, `PagerDutyDispatcher`)** — overrides the factory method to return a specific concrete product; may reuse pooled instances instead of allocating new ones every time.
3. **Product (`AlertChannel`)** — defines the contract shared by all objects the creator workflow depends on.
4. **ConcreteProduct (`SlackChannel`, `PagerDutyChannel`)** — implements the product contract for a specific integration or runtime target.

## Minimal Implementation
```ts
interface AlertChannel {
  send(payload: string): void;
}

class SlackChannel implements AlertChannel {
  send(payload: string): void {
    console.log(`[Slack] ${payload}`);
  }
}

class PagerDutyChannel implements AlertChannel {
  send(payload: string): void {
    console.log(`[PagerDuty] ${payload}`);
  }
}

abstract class AlertDispatcher {
  protected abstract createChannel(): AlertChannel;

  dispatch(severity: "WARN" | "CRITICAL", message: string): void {
    const channel = this.createChannel();
    const formatted = `[${new Date().toISOString()}] ${severity}: ${message}`;
    channel.send(formatted);
  }
}

class SlackDispatcher extends AlertDispatcher {
  protected createChannel(): AlertChannel {
    return new SlackChannel();
  }
}

class PagerDutyDispatcher extends AlertDispatcher {
  protected createChannel(): AlertChannel {
    return new PagerDutyChannel();
  }
}

const dispatcher: AlertDispatcher = new PagerDutyDispatcher();
dispatcher.dispatch("CRITICAL", "Primary database replication lag exceeded 30s");
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You have reusable lifecycle or orchestration logic in a base class and need extensibility for subclasses (such as plugin SDKs or test harnesses) to swap the instantiated dependency.
- **Skip when:** Passing a factory callback `() => AlertChannel` or injecting an `AlertChannel` directly via constructor injection solves the coupling without creating parallel subclass hierarchies.

## How to Implement
1. Extract a narrow interface (`Product`) covering only the operations the orchestrator needs.
2. Replace direct `new ConcreteProduct()` calls inside the orchestrator with a call to a protected creation method returning the interface.
3. Make the creation method `abstract` (or provide a sensible default implementation) on the base creator class.
4. Implement one concrete creator subclass per product variant, returning its corresponding concrete product.
5. Configure the chosen creator once at the composition root so downstream code depends only on the base creator.

## Pros and Cons
### Pros
- ✅ Decouples shared workflow code from concrete product implementations (Open/Closed Principle).
- ✅ Centralizes object construction per variant, making it easy to return cached or pooled instances later.
- ✅ Simplifies unit testing by letting test subclasses override the factory method with a fake product.

### Cons
- ❌ Introduces a parallel subclass hierarchy—every new product variant can require a matching creator subclass.
- ❌ Adds indirection compared to direct dependency injection when no shared base-class workflow exists.

## Relations with Other Patterns
- See [Factory Patterns Comparison](../introduction/factory-comparison.md) for how Factory Method differs from Simple Factory and Abstract Factory.
- Many designs start with Factory Method and evolve toward [Abstract Factory](abstract-factory.md), [Prototype](prototype.md), or [Builder](builder.md) as creation grows more complex.
- [Abstract Factory](abstract-factory.md) classes are frequently implemented using a set of Factory Methods.
- Factory Method is a specialization of [Template Method](../behavioral/template-method.md) dedicated to object creation, and often serves as a hook step inside a larger Template Method.

## Further Reading
- [Refactoring.Guru — Factory Method](https://refactoring.guru/design-patterns/factory-method)
