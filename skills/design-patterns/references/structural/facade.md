# Facade

> **Category:** Structural · **Scope:** Object

## Intent
Provide a unified, simplified high-level interface to a complex subsystem of collaborating classes, libraries, or services so typical callers execute common workflows without coupling to internal orchestration details.

## Problem & Trigger Symptoms
- Controllers, CLI handlers, or UI components repeatedly instantiate and coordinate 4–8 subsystem classes in a strict call order (initialize, reserve, calculate, charge, emit event) for one routine use case.
- Internal refactors to one subsystem class (e.g., changing tax engine or notification queue APIs) break dozens of unrelated call sites across the codebase.
- New contributors struggle to discover the "happy path" through a sprawling internal package or low-level third-party SDK.

## Structure
```mermaid
classDiagram
  class Client
  class CheckoutFacade {
    -inventory: InventoryService
    -tax: TaxCalculator
    -payments: PaymentProcessor
    -mailer: ReceiptMailer
    +placeOrder(cart) OrderReceipt
  }
  class InventoryService {
    +reserve(items) string
  }
  class TaxCalculator {
    +compute(items, region) number
  }
  class PaymentProcessor {
    +capture(totalCents, token) string
  }
  class ReceiptMailer {
    +send(email, orderId) void
  }
  Client --> CheckoutFacade
  CheckoutFacade --> InventoryService
  CheckoutFacade --> TaxCalculator
  CheckoutFacade --> PaymentProcessor
  CheckoutFacade --> ReceiptMailer
```
1. **Facade** — exposes a concise, task-oriented API tailored to what clients actually need and orchestrates calls across subsystem objects in the right sequence.
2. **Subsystem Classes** — implement the underlying domain or infrastructure capabilities; they have no knowledge of the facade and can still be used directly by advanced callers.
3. **Client** — interacts with the facade instead of wiring subsystem classes manually.

## Minimal Implementation
```typescript
interface CartItem { sku: string; qty: number; unitCents: number }
interface CheckoutInput { email: string; region: string; paymentToken: string; items: CartItem[] }

// Complex subsystem classes with independent contracts
class InventoryService {
  reserve(items: CartItem[]): string { return `res_${items.length}_${Date.now()}`; }
}
class TaxCalculator {
  compute(subtotalCents: number, region: string): number {
    return Math.round(subtotalCents * (region === "EU" ? 0.2 : 0.08));
  }
}
class PaymentProcessor {
  capture(totalCents: number, token: string): string { return `pay_${token}_${totalCents}`; }
}
class ReceiptMailer {
  send(email: string, paymentId: string): void { console.log(`Receipt ${paymentId} -> ${email}`); }
}

// Facade exposing a single coarse-grained workflow
class CheckoutFacade {
  constructor(
    private readonly inventory = new InventoryService(),
    private readonly tax = new TaxCalculator(),
    private readonly payments = new PaymentProcessor(),
    private readonly mailer = new ReceiptMailer()
  ) {}

  placeOrder(input: CheckoutInput) {
    const reservationId = this.inventory.reserve(input.items);
    const subtotal = input.items.reduce((s, i) => s + i.qty * i.unitCents, 0);
    const total = subtotal + this.tax.compute(subtotal, input.region);
    const paymentId = this.payments.capture(total, input.paymentToken);
    this.mailer.send(input.email, paymentId);
    return { reservationId, paymentId, totalCents: total };
  }
}

// Route handler stays thin and decoupled from subsystem ordering
const checkout = new CheckoutFacade();
const receipt = checkout.placeOrder({
  email: "dev@example.com", region: "US", paymentToken: "tok_42",
  items: [{ sku: "SKU-1", qty: 2, unitCents: 1500 }],
});
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Clients need a clean entry point into a multi-class subsystem, when isolating an application boundary from a volatile third-party library, or when structuring layered architecture seams.
- **Skip when:** The subsystem is already just one or two simple classes, or when a plain exported module function (`placeOrder(deps, input)`) covers the workflow without an extra class wrapper.

## How to Implement
1. Identify the recurring high-level workflows that force callers to coordinate multiple subsystem objects directly.
2. Design a minimal facade interface centered on caller goals—avoid mirroring every low-level subsystem method.
3. Inject subsystem dependencies into the facade (or supply sensible defaults) so the facade remains unit-testable.
4. Keep the facade focused on delegation, sequencing, and error translation rather than embedding deep domain algorithms.
5. Split into multiple focused facades if one facade grows into an unbounded catch-all service.

## Pros and Cons
### Pros
- ✅ Decouples clients from subsystem internals, call ordering, and breaking vendor updates.
- ✅ Dramatically simplifies common call sites while leaving direct subsystem access open for power users.
### Cons
- ❌ Can degenerate into a "God object" if every application feature is funnelled through a single facade class.
- ❌ Overly restrictive facades may tempt callers to bypass them anyway if essential configuration options are hidden.

## Relations with Other Patterns
- [Adapter](adapter.md) wraps an existing class to match a specific interface clients already expect; Facade invents a brand-new, simpler interface over an entire subsystem.
- [Abstract Factory](../creational/abstract-factory.md) can substitute for Facade when the goal is purely hiding *how* subsystem objects are created rather than orchestrating their runtime interactions.
- [Mediator](../behavioral/mediator.md) centralizes bidirectional communication *between* peer components that know the mediator; Facade provides a unidirectional entry point *into* a subsystem that knows nothing about the facade.
- [Singleton](../creational/singleton.md) is sometimes used for stateless facades, though dependency injection is generally preferred for testability.
- [Proxy](proxy.md) shares the same interface as its single target service; Facade exposes a different, higher-level interface over multiple services.

## Further Reading
- [Refactoring.Guru — Facade](https://refactoring.guru/design-patterns/facade)
