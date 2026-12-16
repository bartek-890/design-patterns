# Chain of Responsibility

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** CoR, Chain of Command

## Intent
Decouple a request sender from its receivers by passing the request along a linked chain of handlers, where each handler either processes the request, short-circuits it, or forwards it to the next handler.

## Problem & Trigger Symptoms
- A single entry point (such as an API gateway or message consumer) accumulates deeply nested `if` guards for authentication, rate limiting, quota checks, schema validation, and caching.
- Processing order must vary across endpoints or environments (e.g., public vs. internal routes), forcing duplicated orchestration code or boolean feature flags.
- Adding a new cross-cutting check requires editing a monolithic handler function, breaking the Open/Closed Principle and making isolated unit testing painful.

## Structure
```mermaid
classDiagram
  class HttpHandler {
    <<interface>>
    +setNext(next: HttpHandler) HttpHandler
    +handle(req: ApiRequest) ApiResponse
  }
  class BaseHandler {
    <<abstract>>
    -next: HttpHandler
    +setNext(next: HttpHandler) HttpHandler
    +handle(req: ApiRequest) ApiResponse
  }
  class AuthHandler {
    +handle(req: ApiRequest) ApiResponse
  }
  class RateLimitHandler {
    +handle(req: ApiRequest) ApiResponse
  }
  class SchemaHandler {
    +handle(req: ApiRequest) ApiResponse
  }
  class Client
  HttpHandler <|.. BaseHandler
  BaseHandler --> HttpHandler : next
  BaseHandler <|-- AuthHandler
  BaseHandler <|-- RateLimitHandler
  BaseHandler <|-- SchemaHandler
  Client --> HttpHandler
```
1. **Handler (`HttpHandler`)** — Declares the request-handling method and optional chain-linking method.
2. **BaseHandler (`BaseHandler`)** — Optional abstract base storing the `next` reference and implementing default pass-through forwarding.
3. **ConcreteHandlers (`AuthHandler`, `RateLimitHandler`, `SchemaHandler`)** — Inspect the request, either returning a response early (short-circuit) or delegating to `super.handle(req)`.
4. **Client** — Assembles the chain once (or per route) and dispatches requests to the head handler without knowing which link handles them.

## Minimal Implementation
```typescript
interface ApiRequest {
  token?: string;
  clientIp: string;
  body: Record<string, unknown>;
}
interface ApiResponse {
  status: number;
  message: string;
}

interface HttpHandler {
  setNext(next: HttpHandler): HttpHandler;
  handle(req: ApiRequest): ApiResponse;
}

abstract class BaseHandler implements HttpHandler {
  private next?: HttpHandler;
  setNext(next: HttpHandler): HttpHandler {
    this.next = next;
    return next;
  }
  handle(req: ApiRequest): ApiResponse {
    return this.next ? this.next.handle(req) : { status: 200, message: "OK" };
  }
}

class AuthHandler extends BaseHandler {
  handle(req: ApiRequest): ApiResponse {
    if (!req.token?.startsWith("Bearer ")) {
      return { status: 401, message: "Missing bearer token" };
    }
    return super.handle(req);
  }
}

class RateLimitHandler extends BaseHandler {
  private hits = new Map<string, number>();
  constructor(private readonly maxHits: number) { super(); }
  handle(req: ApiRequest): ApiResponse {
    const count = (this.hits.get(req.clientIp) ?? 0) + 1;
    this.hits.set(req.clientIp, count);
    if (count > this.maxHits) return { status: 429, message: "Rate limit exceeded" };
    return super.handle(req);
  }
}

class SchemaHandler extends BaseHandler {
  handle(req: ApiRequest): ApiResponse {
    if (typeof req.body.orderId !== "string") {
      return { status: 400, message: "orderId must be a string" };
    }
    return super.handle(req);
  }
}

// Assemble pipeline
const auth = new AuthHandler();
auth.setNext(new RateLimitHandler(2)).setNext(new SchemaHandler());
const res = auth.handle({ token: "Bearer xyz", clientIp: "10.0.0.1", body: { orderId: "ORD-9" } });
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Multiple independent checks or fallbacks must process a request in configurable order, and any step may short-circuit or enrich the request.
- **Skip when:** The pipeline is a fixed 2-3 step sequence (plain sequential calls are clearer), or your language/framework already favors a lightweight array of middleware functions `(req, next) => res` over class hierarchies.

## How to Implement
1. Define a single `Handler` interface with a `handle(request)` method and return contract.
2. Create an optional `BaseHandler` storing `next` and forwarding unhandled requests to it.
3. Extract each cohesive guard, filter, or fallback into its own concrete handler class.
4. Decide whether handlers short-circuit on failure, short-circuit on match, or always forward after side effects.
5. Wire the chain at composition time (returning `next` from `setNext` enables fluent chaining) and ensure the tail handles the terminal case safely.

## Pros and Cons
### Pros
- ✅ Decouples request dispatchers from concrete processing steps and their ordering.
- ✅ Honors Single Responsibility and Open/Closed: new checks are added as standalone handlers.
- ✅ Allows dynamic per-route or per-tenant chain composition at runtime.
### Cons
- ❌ Requests can fall off the end unhandled if no terminal fallback is configured.
- ❌ Debugging stack traces across long runtime-assembled chains can be harder than flat code.

## Relations with Other Patterns
- [Command](command.md), [Mediator](mediator.md), and [Observer](observer.md) also decouple senders from receivers: CoR passes a request sequentially until handled; Command binds a sender to a specific operation; Mediator centralizes routing; Observer broadcasts to all subscribers.
- Often combined with [Composite](../structural/composite.md), where a child component forwards unhandled events up to its parent container.
- Shares a recursive-wrapper structure with [Decorator](../structural/decorator.md), except Decorators typically wrap and augment the same interface around a target without breaking the flow, whereas CoR handlers can stop propagation independently.

## Further Reading
- [Refactoring.Guru — Chain of Responsibility](https://refactoring.guru/design-patterns/chain-of-responsibility)
