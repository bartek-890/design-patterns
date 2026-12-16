# Mediator

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** Intermediary, Controller

## Intent
Reduce chaotic many-to-many dependencies between collaborating objects by routing their interactions through a central coordinator object.

## Problem & Trigger Symptoms
- Peer components (form widgets, workflow modules, or domain services) hold direct references to one another, forming a tangled dependency web where changing one component breaks several others.
- Reusable components become impossible to reuse in another context because their coordination logic is hardwired into their own methods (e.g., `CouponField` directly toggling `ShippingSelector` and `PayButton`).
- Cross-cutting synchronization rules (recalculate tax when address or coupon changes, disable submit until valid) are scattered across multiple classes.

## Structure
```mermaid
classDiagram
  class CheckoutMediator {
    <<interface>>
    +notify(sender: CheckoutWidget, event: string) void
  }
  class OrderCheckoutCoordinator {
    -address: AddressSection
    -coupon: CouponSection
    -submit: SubmitButton
    +notify(sender: CheckoutWidget, event: string) void
  }
  class CheckoutWidget {
    <<abstract>>
    #mediator: CheckoutMediator
    +setMediator(m: CheckoutMediator) void
  }
  class AddressSection
  class CouponSection
  class SubmitButton
  CheckoutMediator <|.. OrderCheckoutCoordinator
  CheckoutWidget --> CheckoutMediator
  CheckoutWidget <|-- AddressSection
  CheckoutWidget <|-- CouponSection
  CheckoutWidget <|-- SubmitButton
  OrderCheckoutCoordinator --> AddressSection
  OrderCheckoutCoordinator --> CouponSection
  OrderCheckoutCoordinator --> SubmitButton
```
1. **Mediator (`CheckoutMediator`)** — Minimal notification contract components use to report state changes without knowing who reacts.
2. **ConcreteMediator (`OrderCheckoutCoordinator`)** — Holds references to managed components and encapsulates all cross-component coordination rules.
3. **Component (`CheckoutWidget`)** — Base or interface storing only a mediator reference; components never reference sibling components directly.
4. **ConcreteComponents (`AddressSection`, `CouponSection`, `SubmitButton`)** — Implement isolated local behavior and call `mediator.notify(this, event)` on meaningful transitions.

## Minimal Implementation
```typescript
type CheckoutEvent = "addressChanged" | "couponApplied" | "submitClicked";

interface CheckoutMediator {
  notify(sender: CheckoutWidget, event: CheckoutEvent): void;
}

abstract class CheckoutWidget {
  constructor(protected mediator?: CheckoutMediator) {}
  setMediator(mediator: CheckoutMediator): void {
    this.mediator = mediator;
  }
}

class AddressSection extends CheckoutWidget {
  country = "";
  setCountry(country: string): void {
    this.country = country;
    this.mediator?.notify(this, "addressChanged");
  }
}

class CouponSection extends CheckoutWidget {
  discountPercent = 0;
  applyCode(code: string): void {
    this.discountPercent = code === "SAVE20" ? 20 : 0;
    this.mediator?.notify(this, "couponApplied");
  }
}

class SubmitButton extends CheckoutWidget {
  enabled = false;
  click(): void {
    if (this.enabled) this.mediator?.notify(this, "submitClicked");
  }
}

class OrderCheckoutCoordinator implements CheckoutMediator {
  taxRate = 0;
  submitted = false;

  constructor(
    private readonly address: AddressSection,
    private readonly coupon: CouponSection,
    private readonly submit: SubmitButton
  ) {
    [address, coupon, submit].forEach((w) => w.setMediator(this));
  }

  notify(_sender: CheckoutWidget, event: CheckoutEvent): void {
    if (event === "addressChanged") {
      this.taxRate = this.address.country === "DE" ? 0.19 : 0.08;
      this.submit.enabled = this.address.country.length > 0;
    } else if (event === "couponApplied") {
      this.submit.enabled = this.address.country.length > 0 && this.coupon.discountPercent <= 50;
    } else if (event === "submitClicked") {
      this.submitted = true;
    }
  }
}

const address = new AddressSection();
const coupon = new CouponSection();
const submit = new SubmitButton();
const coordinator = new OrderCheckoutCoordinator(address, coupon, submit);
address.setCountry("DE");
coupon.applyCode("SAVE20");
submit.click();
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Several peers have complex interdependent rules that prevent reusing individual components or make interaction flows hard to trace.
- **Skip when:** Only 2 components interact directly (a simple callback or dependency injection suffices), or components only need fire-and-forget broadcasts with no centralized policy (use [Observer](observer.md) or a typed event bus instead).

## How to Implement
1. Identify the cluster of tightly coupled peer classes whose cross-references hurt reuse or readability.
2. Define a narrow `Mediator` interface (typically a single `notify(sender, event, payload)` method).
3. Replace direct peer references inside each component with a single reference to the `Mediator`.
4. Move cross-component orchestration logic into a concrete `Mediator` class that coordinates the peers.
5. Guard against the mediator becoming a God Object by splitting unrelated workflows into separate coordinators.

## Pros and Cons
### Pros
- ✅ Replaces O(n²) peer-to-peer wiring with O(n) star topology around one coordinator.
- ✅ Makes individual components easier to test and reuse in other contexts.
- ✅ Centralizes complex interaction rules in one inspectable place.
### Cons
- ❌ The concrete mediator can silently grow into a bloated God Object if responsibilities are not bounded.
- ❌ Adds an indirection layer that can feel heavy for simple parent-child interactions.

## Relations with Other Patterns
- Differs from [Facade](../structural/facade.md): a Facade provides a simplified one-way entry point to a subsystem whose classes are unaware of it; a Mediator enables bidirectional coordination among peer components that explicitly notify it.
- Often implemented using [Observer](observer.md) so components publish events to the mediator without tight typing, though Mediator enforces centralized orchestration whereas Observer distributes reaction logic across independent subscribers.
- Contrasts with [Chain of Responsibility](chain-of-responsibility.md) and [Command](command.md) as alternative ways to decouple senders from receivers.

## Further Reading
- [Refactoring.Guru — Mediator](https://refactoring.guru/design-patterns/mediator)
