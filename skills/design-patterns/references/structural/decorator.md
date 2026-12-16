# Decorator

> **Category:** Structural · **Scope:** Object  
> **Also known as:** Wrapper

## Intent
Attach additional responsibilities to an object dynamically by wrapping it in stackable layers that share the same interface, offering a flexible composition alternative to subclassing.

## Problem & Trigger Symptoms
- Optional cross-cutting behaviors (retries, auth headers, request timing, compression, caching) must be combined in arbitrary permutations, causing a combinatorial subclass explosion (`RetryingAuthHttpClient`, `TimedRetryingHttpClient`, ...).
- A core service class accumulates boolean feature flags (`enableRetry`, `withMetrics`, `signRequests`) and sprawling `if` guards inside a single method.
- Behavior must be toggled or reordered per call site or environment at runtime without altering the underlying concrete class.

## Structure
```mermaid
classDiagram
  class Component {
    <<interface>>
    +send(req) HttpResponse
  }
  class ConcreteComponent {
    +send(req) HttpResponse
  }
  class BaseDecorator {
    #wrapped: Component
    +send(req) HttpResponse
  }
  class AuthDecorator {
    +send(req) HttpResponse
  }
  class RetryDecorator {
    +send(req) HttpResponse
  }
  Component <|.. ConcreteComponent
  Component <|.. BaseDecorator
  BaseDecorator o-- Component
  BaseDecorator <|-- AuthDecorator
  BaseDecorator <|-- RetryDecorator
```
1. **Component** — defines the shared contract implemented by both the core object and every wrapper.
2. **ConcreteComponent** — provides the base behavior that decorators augment.
3. **BaseDecorator** — holds a reference to a wrapped `Component` and defaults to forwarding calls to it.
4. **ConcreteDecorator** — executes extra logic before and/or after delegating to the wrapped `Component`.

## Minimal Implementation
```typescript
interface HttpRequest { url: string; headers: Record<string, string> }
interface HttpResponse { status: number; body: string }
interface HttpClient { send(req: HttpRequest): Promise<HttpResponse> }

// Core component
class FetchHttpClient implements HttpClient {
  async send(req: HttpRequest): Promise<HttpResponse> {
    const res = await fetch(req.url, { headers: req.headers });
    return { status: res.status, body: await res.text() };
  }
}

// Base decorator forwarding to the wrapped client
abstract class HttpClientDecorator implements HttpClient {
  constructor(protected readonly inner: HttpClient) {}
  send(req: HttpRequest): Promise<HttpResponse> {
    return this.inner.send(req);
  }
}

class AuthHeaderDecorator extends HttpClientDecorator {
  constructor(inner: HttpClient, private readonly token: string) {
    super(inner);
  }
  send(req: HttpRequest): Promise<HttpResponse> {
    return this.inner.send({ ...req, headers: { ...req.headers, Authorization: `Bearer ${this.token}` } });
  }
}

class RetryDecorator extends HttpClientDecorator {
  constructor(inner: HttpClient, private readonly maxAttempts = 3) {
    super(inner);
  }
  async send(req: HttpRequest): Promise<HttpResponse> {
    let res = await this.inner.send(req);
    for (let attempt = 1; attempt < this.maxAttempts && res.status >= 500; attempt++) {
      res = await this.inner.send(req);
    }
    return res;
  }
}

// Stack responsibilities dynamically at the composition root
const client: HttpClient = new RetryDecorator(
  new AuthHeaderDecorator(new FetchHttpClient(), "tok_live_987"),
  3
);
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You need to compose optional, orthogonal enhancements around an existing interface at runtime without modifying the core class or exploding the inheritance hierarchy.
- **Skip when:** A single-method contract can be wrapped more cleanly with higher-order functions / middleware arrays (`(next) => (req) => ...`), or when only one fixed enhancement exists and direct composition suffices.

## How to Implement
1. Ensure the target domain is modeled as a primary `Component` interface with a small, focused method surface.
2. Verify that `ConcreteComponent` implements only the core responsibility without cross-cutting flags.
3. Create an optional `BaseDecorator` implementing `Component`, storing a `wrapped: Component` field, and forwarding calls by default.
4. Implement one `ConcreteDecorator` per concern, executing its work before and/or after `this.inner.method(...)`.
5. Assemble the decorator stack at the composition root, documenting order dependencies (e.g., whether retries wrap auth signing or vice versa).

## Pros and Cons
### Pros
- ✅ Composes arbitrary combinations of responsibilities at runtime without subclass explosion.
- ✅ Keeps each cross-cutting concern isolated in a small, testable class (Single Responsibility & Open/Closed Principles).
### Cons
- ❌ Behavior can subtly depend on wrapper nesting order (e.g., caching outside vs. inside authentication), making misconfigurations hard to trace.
- ❌ Deep wrapper stacks add debugging noise in stack traces and boilerplate assembly code.
- ❌ Removing a specific decorator from the middle of an already-built stack is awkward.

## Relations with Other Patterns
- [Proxy](proxy.md) shares the same wrapping structure, but Proxy usually manages the lifecycle, access control, or caching of a service transparently on its own, whereas Decorator lets clients explicitly stack composable enhancements.
- [Adapter](adapter.md) changes the interface of the wrapped object; Decorator preserves the exact same interface while extending behavior.
- [Composite](composite.md) aggregates `1:N` children into a tree; Decorator wraps `1:1` to layer behavior.
- [Chain of Responsibility](../behavioral/chain-of-responsibility.md) also chains handlers sequentially, but a CoR handler can short-circuit and stop propagation, whereas decorators typically augment and continue along the same contract.
- [Strategy](../behavioral/strategy.md) replaces an internal algorithm from the inside; Decorator changes an object's behavior from the outside.

## Further Reading
- [Refactoring.Guru — Decorator](https://refactoring.guru/design-patterns/decorator)
