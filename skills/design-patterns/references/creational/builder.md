# Builder

> **Category:** Creational · **Scope:** Object

## Intent
Separate the step-by-step construction of a complex object from its final representation so the same assembly process can produce different configurations cleanly and safely.

## Problem & Trigger Symptoms
- Telescoping constructors with 6+ positional parameters (`new HttpRequest("POST", url, headers, null, 5000, 3, true, null)`), making call sites unreadable and error-prone.
- Subclass explosion caused by trying to model every combination of optional features through inheritance (`AuthenticatedRetryingJsonRequest`, `MultipartCachedRequest`, etc.).
- Partially initialized objects leaking into the rest of the system because callers must construct an empty instance and remember to call several setters in a fragile order.

## Structure
```mermaid
classDiagram
  class RequestDirector {
    +buildSignedWebhook(builder, url, body) HttpRequestSpec
  }
  class RequestBuilder {
    <<interface>>
    +method(verb) RequestBuilder
    +url(endpoint) RequestBuilder
    +header(key, value) RequestBuilder
    +timeout(ms) RequestBuilder
    +retries(count) RequestBuilder
    +body(payload) RequestBuilder
    +build() HttpRequestSpec
  }
  class HttpRequestBuilder {
    -HttpRequestSpec spec
    +method(verb) HttpRequestBuilder
    +url(endpoint) HttpRequestBuilder
    +header(key, value) HttpRequestBuilder
    +timeout(ms) HttpRequestBuilder
    +retries(count) HttpRequestBuilder
    +body(payload) HttpRequestBuilder
    +build() HttpRequestSpec
  }
  class HttpRequestSpec {
    +string method
    +string url
    +Map headers
    +number timeoutMs
    +number maxRetries
    +string body
  }
  RequestDirector ..> RequestBuilder : orchestrates
  RequestBuilder <|.. HttpRequestBuilder
  HttpRequestBuilder ..> HttpRequestSpec : builds
```
1. **Builder (`RequestBuilder`)** — declares the discrete construction steps shared across builder implementations.
2. **ConcreteBuilder (`HttpRequestBuilder`)** — tracks intermediate state, enforces invariants at `build()`, and produces a finalized representation.
3. **Product (`HttpRequestSpec`)** — the resulting immutable or structured object; different concrete builders need not share a common product base class.
4. **Director (`RequestDirector`, optional)** — encapsulates reusable build recipes (step order and defaults) so callers do not repeat common presets.

## Minimal Implementation
```ts
interface HttpRequestSpec {
  readonly method: "GET" | "POST" | "PUT";
  readonly url: string;
  readonly headers: Readonly<Record<string, string>>;
  readonly timeoutMs: number;
  readonly maxRetries: number;
  readonly body?: string;
}

class HttpRequestBuilder {
  private _method: HttpRequestSpec["method"] = "GET";
  private _url = "";
  private _headers: Record<string, string> = {};
  private _timeoutMs = 5_000;
  private _maxRetries = 0;
  private _body?: string;

  method(verb: HttpRequestSpec["method"]): this { this._method = verb; return this; }
  url(endpoint: string): this { this._url = endpoint; return this; }
  header(key: string, value: string): this { this._headers[key] = value; return this; }
  retries(count: number): this { this._maxRetries = Math.max(0, count); return this; }
  body(payload: string): this { this._body = payload; return this; }
  timeout(ms: number): this {
    if (ms <= 0) throw new RangeError("Timeout must be positive");
    this._timeoutMs = ms;
    return this;
  }

  build(): HttpRequestSpec {
    if (!this._url) throw new Error("Request URL is required");
    if (this._method === "GET" && this._body !== undefined) {
      throw new Error("GET requests cannot include a body");
    }
    return Object.freeze({
      method: this._method,
      url: this._url,
      headers: Object.freeze({ ...this._headers }),
      timeoutMs: this._timeoutMs,
      maxRetries: this._maxRetries,
      body: this._body,
    });
  }
}

const request = new HttpRequestBuilder()
  .method("POST")
  .url("https://api.example.com/v1/webhooks")
  .header("Content-Type", "application/json")
  .timeout(3_000)
  .retries(2)
  .body(JSON.stringify({ event: "deploy.succeeded" }))
  .build();
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Construction involves multi-step accumulation (e.g., query ASTs, HTTP specs, test data fixtures), cross-field validation before sealing an immutable object, or generating multiple representations (e.g., SQL string vs. explain plan) from the same build steps.
- **Skip when:** A single options object with defaults (`createClient({ url, timeoutMs = 5000 })`) in TypeScript/JavaScript or keyword arguments in Python already provides named optional fields cleanly without staged assembly.

## How to Implement
1. Identify the discrete configuration steps and cross-field invariants required to produce a valid product.
2. Create a builder class storing mutable draft state and returning `this` from each setter for fluent chaining (optional but idiomatic).
3. Put cross-field validation and immutability freezing inside `build()`, returning a fresh product and optionally resetting draft state.
4. If multiple target representations share the same build steps, extract a `Builder` interface and implement one concrete builder per output representation.
5. Add a `Director` (or static preset helpers) only when specific step sequences are reused across multiple call sites.

## Pros and Cons
### Pros
- ✅ Eliminates telescoping constructors and guarantees products are validated before anyone can observe them.
- ✅ Allows reusing the exact same construction recipe to produce different representations.
- ✅ Isolates complex assembly and defaulting logic from the domain object's runtime behavior.

### Cons
- ❌ Adds boilerplate classes and duplicated field declarations when a simple options object would do.
- ❌ Missing required fields are often caught only at runtime in `build()` unless you invest in type-state (staged) builders.

## Relations with Other Patterns
- [Abstract Factory](abstract-factory.md) focuses on creating families of related objects immediately; Builder focuses on assembling one complex object step by step.
- Builders are commonly used to assemble recursive [Composite](../structural/composite.md) trees such as ASTs, UI layouts, or policy hierarchies.
- You can combine Builder with [Bridge](../structural/bridge.md): the director plays the abstraction role while different concrete builders act as implementations.
- Designs often evolve from [Factory Method](factory-method.md) toward Builder when object parameterization outgrows a single creation call.

## Further Reading
- [Refactoring.Guru — Builder](https://refactoring.guru/design-patterns/builder)
