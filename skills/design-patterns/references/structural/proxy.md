# Proxy

> **Category:** Structural · **Scope:** Object  
> **Also known as:** Surrogate

## Intent
Provide a drop-in stand-in that implements the exact same interface as another service to intercept calls and control access, lazy initialization, caching, rate limiting, or remote communication transparently.

## Problem & Trigger Symptoms
- An expensive resource (database connection pool, ML model, warehouse query engine) is constructed eagerly on startup even when rarely used, slowing boot times.
- Access checks, TTL response caching, audit logging, or rate limiting are copy-pasted across every caller or tangled directly into core domain logic.
- You need to guard or cache a third-party service without modifying its source code or breaking callers that depend on its existing interface.

## Structure
```mermaid
classDiagram
  class Client
  class ServiceInterface {
    <<interface>>
    +runQuery(sql, role) QueryResult
  }
  class RealService {
    +runQuery(sql, role) QueryResult
  }
  class ServiceProxy {
    -realService: RealService
    -cache: Map
    +runQuery(sql, role) QueryResult
  }
  Client --> ServiceInterface
  ServiceInterface <|.. RealService
  ServiceInterface <|.. ServiceProxy
  ServiceProxy --> RealService
```
1. **ServiceInterface** — declares the shared contract so clients cannot tell whether they are talking to the real service or a proxy.
2. **RealService** — contains the core expensive or sensitive business operation.
3. **Proxy** — implements `ServiceInterface`, holds (or lazily creates) a reference to `RealService`, and runs interception logic (ACL check, cache lookup, rate limit, remote call) before/after delegating.
4. **Client** — depends strictly on `ServiceInterface` and stays unaware of the proxy layer.

## Minimal Implementation
```typescript
interface QueryResult { rows: string[]; fromCache: boolean }
interface AnalyticsQueryService {
  runQuery(sql: string, role: "admin" | "viewer"): Promise<QueryResult>;
}

// Real Service: expensive warehouse execution
class WarehouseQueryService implements AnalyticsQueryService {
  async runQuery(sql: string): Promise<QueryResult> {
    // Simulated expensive remote warehouse call
    return { rows: [`result_for(${sql})`], fromCache: false };
  }
}

// Proxy: enforces access control, lazy-initializes the warehouse client, and caches results
class GuardedCachingQueryProxy implements AnalyticsQueryService {
  private real?: WarehouseQueryService;
  private readonly cache = new Map<string, { rows: string[]; expiresAt: number }>();

  constructor(private readonly ttlMs = 30_000) {}

  async runQuery(sql: string, role: "admin" | "viewer"): Promise<QueryResult> {
    if (role !== "admin" && /\b(DROP|DELETE|UPDATE)\b/i.test(sql)) {
      throw new Error("Forbidden: write queries require admin role");
    }
    const cached = this.cache.get(sql);
    if (cached && cached.expiresAt > Date.now()) {
      return { rows: cached.rows, fromCache: true };
    }
    this.real ??= new WarehouseQueryService(); // Virtual proxy lazy init
    const fresh = await this.real.runQuery(sql);
    this.cache.set(sql, { rows: fresh.rows, expiresAt: Date.now() + this.ttlMs });
    return fresh;
  }
}

// Client uses the exact same interface seamlessly
const analytics: AnalyticsQueryService = new GuardedCachingQueryProxy(60_000);
await analytics.runQuery("SELECT count(*) FROM orders", "viewer");
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** You need transparent **lazy initialization** (Virtual Proxy), **access control** (Protection Proxy), **response caching** (Caching Proxy), **audit logging**, or **RPC marshaling** (Remote Proxy) without modifying the real service or its callers.
- **Skip when:** Native JS/TS `Proxy` traps or a simple memoization wrapper function (`memoize(fn)`) solve a single-function caching/interception need with less boilerplate.

## How to Implement
1. Extract a `ServiceInterface` matching the real service's public contract if one does not already exist.
2. Create the `Proxy` class implementing `ServiceInterface` and either accepting the real service via constructor or instantiating it lazily on first use.
3. Add the interception policy (cache lookup, permission check, quota enforcement, logging) before and/or after forwarding calls to the real service.
4. Consider a factory or DI container binding that hands clients the proxy wherever `ServiceInterface` is requested.
5. Verify cache invalidation, error propagation, and thread/concurrency safety (e.g., deduplicating in-flight requests).

## Pros and Cons
### Pros
- ✅ Controls service lifecycle, security, and caching transparently without touching callers or the real service (Open/Closed Principle).
- ✅ Keeps the proxy functional even when the real service is not yet initialized or temporarily unavailable (e.g., serving cached values).
### Cons
- ❌ Adds indirection and potential latency; caching proxies introduce subtle stale-data and invalidation bugs.
- ❌ Increases class count when maintaining parallel proxy implementations for large interfaces.

## Relations with Other Patterns
- [Decorator](decorator.md) has a nearly identical structure, but Decorator lets clients dynamically stack composable behavior layers, whereas Proxy keeps the same interface to manage lifecycle, access, or caching transparently (often creating the real service itself).
- [Adapter](adapter.md) exposes a *different* interface to reconcile incompatibilities; Proxy exposes the *exact same* interface as its target.
- [Facade](facade.md) simplifies an entire multi-class subsystem behind a new interface; Proxy stands in front of a single service with an identical interface.

## Further Reading
- [Refactoring.Guru — Proxy](https://refactoring.guru/design-patterns/proxy)
