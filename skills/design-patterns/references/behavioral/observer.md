# Observer

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** Event-Subscriber, Listener

## Intent
Define a one-to-many subscription mechanism so that when a subject changes state or emits an event, all registered dependents are notified automatically without tight coupling.

## Problem & Trigger Symptoms
- A core domain service (e.g., incident tracker or order processor) imports and invokes telemetry, webhook delivery, audit logging, and alerting services directly inside its mutation methods.
- Consumers resort to tight polling loops checking whether a resource changed, wasting CPU, I/O, or API quota.
- Adding or disabling a downstream reaction at runtime (such as a temporary debugging hook or tenant webhook) requires modifying and redeploying the publisher.

## Structure
```mermaid
classDiagram
  class IncidentListener {
    <<interface>>
    +onIncident(event: IncidentEvent) void
  }
  class IncidentBus {
    -listeners: Map
    +subscribe(type: string, listener: IncidentListener) Disposer
    +publish(event: IncidentEvent) void
  }
  class MetricsCollector {
    +onIncident(event: IncidentEvent) void
  }
  class PagerWebhook {
    +onIncident(event: IncidentEvent) void
  }
  IncidentListener <|.. MetricsCollector
  IncidentListener <|.. PagerWebhook
  IncidentBus o--> IncidentListener
```
1. **Subject / Publisher (`IncidentBus`)** — Maintains the subscriber registry and broadcasts typed events whenever domain state changes.
2. **Observer (`IncidentListener`)** — Uniform notification interface implemented by all interested consumers.
3. **ConcreteObservers (`MetricsCollector`, `PagerWebhook`)** — React independently to pushed event payloads without knowing about the publisher's internals or sibling listeners.

## Minimal Implementation
```typescript
type IncidentEventType = "opened" | "resolved";

interface IncidentEvent {
  type: IncidentEventType;
  incidentId: string;
  severity: "sev1" | "sev2" | "sev3";
}

interface IncidentListener {
  onIncident(event: IncidentEvent): void;
}

class IncidentBus {
  private readonly listeners = new Map<IncidentEventType, Set<IncidentListener>>();

  subscribe(type: IncidentEventType, listener: IncidentListener): () => void {
    const bucket = this.listeners.get(type) ?? new Set<IncidentListener>();
    bucket.add(listener);
    this.listeners.set(type, bucket);
    return () => bucket.delete(listener);
  }

  publish(event: IncidentEvent): void {
    for (const listener of this.listeners.get(event.type) ?? []) {
      listener.onIncident(event);
    }
  }
}

class MetricsCollector implements IncidentListener {
  counts: Record<string, number> = {};
  onIncident(event: IncidentEvent): void {
    const key = `${event.type}:${event.severity}`;
    this.counts[key] = (this.counts[key] ?? 0) + 1;
  }
}

class PagerWebhook implements IncidentListener {
  dispatched: string[] = [];
  onIncident(event: IncidentEvent): void {
    if (event.severity === "sev1") this.dispatched.push(event.incidentId);
  }
}

const bus = new IncidentBus();
const metrics = new MetricsCollector();
const pager = new PagerWebhook();

const unsubMetrics = bus.subscribe("opened", metrics);
bus.subscribe("opened", pager);

bus.publish({ type: "opened", incidentId: "INC-402", severity: "sev1" });
unsubMetrics();
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** One state change must fan out to an open-ended, dynamically changing set of independent side effects or views.
- **Skip when:** There is only one fixed consumer (inject a direct collaborator or callback instead), or your runtime already provides a standard primitive like Node's `EventEmitter`, DOM `EventTarget`, or reactive signals — wrap those rather than inventing custom pub/sub scaffolding.

## How to Implement
1. Design immutable, self-contained event payloads carrying the data subscribers need (push model) to avoid forcing subscribers to query back into the publisher.
2. Define a single-method `Observer` interface (or typed callback signature) and a subscription registry supporting both `subscribe` and `unsubscribe` (returning a disposer function prevents leaks).
3. Emit notifications *after* the publisher's internal state is fully consistent.
4. Decide failure and ordering semantics explicitly: isolate listener exceptions so one failing subscriber cannot abort delivery to others, and document whether dispatch is synchronous or asynchronous.
5. Always unsubscribe short-lived observers on teardown to avoid memory leaks (lapsed listener problem).

## Pros and Cons
### Pros
- ✅ Open/Closed: new downstream consumers attach without modifying the publisher.
- ✅ Supports dynamic runtime registration and clean separation between core domain logic and side effects.
### Cons
- ❌ Notification order is typically unspecified and cascading event chains can become hard to trace.
- ❌ Forgotten unsubscriptions cause retained-reference memory leaks; synchronous listeners can also slow down publishers.

## Relations with Other Patterns
- Compare with [Mediator](mediator.md): Observer lets subscribers attach/detach freely and distributes reaction logic across listeners; Mediator centralizes bidirectional coordination among a known group of peers.
- Compare with [Chain of Responsibility](chain-of-responsibility.md): CoR passes a request sequentially until one handler consumes it; Observer broadcasts to *every* subscribed listener.
- Often used with [Command](command.md) when subscribers enqueue commands in response to domain events.

## Further Reading
- [Refactoring.Guru — Observer](https://refactoring.guru/design-patterns/observer)
