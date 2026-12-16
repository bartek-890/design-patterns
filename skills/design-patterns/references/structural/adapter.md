# Adapter

> **Category:** Structural · **Scope:** Object / Class  
> **Also known as:** Wrapper

## Intent
Convert the interface of an existing class, legacy module, or third-party SDK into the interface a client expects, allowing incompatible types to collaborate without modifying either side.

## Problem & Trigger Symptoms
- Domain services directly import vendor-specific DTOs, snake_case payloads, or legacy error codes, coupling business logic to external breaking changes.
- Swapping or supporting multiple providers (e.g., payment processors, telemetry sinks, auth SDKs) forces `if (provider === "legacy")` translation blocks across callers.
- Unit tests require mocking an awkward, non-idiomatic third-party client with dozens of unrelated methods.

## Structure
```mermaid
classDiagram
  class Client
  class Target {
    <<interface>>
    +charge(req) ChargeResult
  }
  class ObjectAdapter {
    -adaptee: Adaptee
    +charge(req) ChargeResult
  }
  class Adaptee {
    +submitTransaction(cents, curr) LegacyReceipt
  }
  Client --> Target
  Target <|.. ObjectAdapter
  ObjectAdapter --> Adaptee
```
1. **Client** — contains business logic and depends strictly on the `Target` interface.
2. **Target** — the clean domain contract that client code expects to call.
3. **Adaptee** — the incompatible external or legacy class whose interface cannot (or should not) be changed directly.
4. **Adapter** — implements `Target`, holds a reference to `Adaptee` (Object Adapter, preferred), and translates inputs, outputs, and errors between the two contracts. A *Class Adapter* achieves this via multiple inheritance in languages that support it, though composition is far more flexible.

## Minimal Implementation
```typescript
// Target contract expected by the domain
interface ChargeRequest { orderId: string; amountDollars: number; currency: "USD" | "EUR" }
interface ChargeResult { transactionId: string; approved: boolean }
interface PaymentGateway { charge(req: ChargeRequest): Promise<ChargeResult> }

// Incompatible legacy SDK (Adaptee)
class LegacyCardProcessor {
  async submitTransaction(cents: number, isoCode: string, ref: string) {
    return { tx_ref: `leg_${ref}_${cents}`, status_code: 200 };
  }
}

// Object Adapter translating domain calls to the legacy SDK
class LegacyPaymentAdapter implements PaymentGateway {
  constructor(private readonly legacy: LegacyCardProcessor) {}

  async charge(req: ChargeRequest): Promise<ChargeResult> {
    const cents = Math.round(req.amountDollars * 100);
    const receipt = await this.legacy.submitTransaction(cents, req.currency, req.orderId);
    return { transactionId: receipt.tx_ref, approved: receipt.status_code === 200 };
  }
}

// Client stays completely decoupled from LegacyCardProcessor
async function checkout(gateway: PaymentGateway, orderId: string) {
  return gateway.charge({ orderId, amountDollars: 49.99, currency: "USD" });
}
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You must integrate a third-party library, legacy service, or external schema whose contract differs from your domain model, or you want an anti-corruption layer so vendor upgrades stay isolated to one file.
- **Skip when:** You own both classes and can refactor one interface directly; or when a single stateless mapping function (`toChargeResult(raw)`) handles the conversion without needing an object wrapper.

## How to Implement
1. Identify the clean domain interface (`Target`) that client code should depend on—keep it free of vendor types.
2. Confirm the incompatible service (`Adaptee`) and list every mismatch: method names, parameter units, async semantics, and error formats.
3. Create an `Adapter` class implementing `Target` and accepting `Adaptee` via constructor injection.
4. Implement each `Target` method by converting arguments, delegating to `Adaptee`, and normalizing return values and exceptions.
5. Wire the `Adapter` at the composition root so clients only ever reference `Target`.

## Pros and Cons
### Pros
- ✅ Isolates data and protocol conversion logic from core business rules (Single Responsibility Principle).
- ✅ Lets you swap or add new third-party providers without editing existing client code (Open/Closed Principle).
- ✅ Simplifies testing by allowing clean in-memory fakes of the `Target` interface.
### Cons
- ❌ Adds an extra layer of indirection and mapping boilerplate for every adapted operation.
- ❌ Can hide semantic mismatches (e.g., different retry, idempotency, or pagination guarantees) if translation is too lossy.

## Relations with Other Patterns
- [Bridge](bridge.md) is designed up front to let two hierarchies evolve independently; Adapter is typically applied retroactively to make existing incompatible types work together.
- [Facade](facade.md) defines a new, simplified interface over an entire subsystem, whereas Adapter conforms an existing object to a contract clients already expect.
- [Decorator](decorator.md) and [Proxy](proxy.md) keep the *same* interface as the wrapped object; Adapter *changes* the interface.
- [Strategy](../behavioral/strategy.md) often pairs with Adapter when each interchangeable algorithm wraps a different vendor SDK behind one uniform contract.

## Further Reading
- [Refactoring.Guru — Adapter](https://refactoring.guru/design-patterns/adapter)
