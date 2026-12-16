# Abstract Factory

> **Category:** Creational · **Scope:** Object  
> **Also known as:** Kit

## Intent
Provide an interface for creating families of related or dependent objects without specifying their concrete classes, guaranteeing that products instantiated together are mutually compatible.

## Problem & Trigger Symptoms
- Application code constructs multiple related collaborators (e.g., cloud blob storage, distributed lock manager, and secret vault) with repeated environment `if/switch` checks scattered across modules.
- Mixing components from different families causes subtle runtime failures (e.g., passing an AWS IAM token object to a GCP storage client).
- Adding a new target platform or database vendor requires hunting down every instantiation site to ensure all paired collaborators are updated in lockstep.

## Structure
```mermaid
classDiagram
  class CloudFactory {
    <<interface>>
    +createBlobStore() BlobStore
    +createLockManager() LockManager
  }
  class AwsCloudFactory {
    +createBlobStore() BlobStore
    +createLockManager() LockManager
  }
  class GcpCloudFactory {
    +createBlobStore() BlobStore
    +createLockManager() LockManager
  }
  class BlobStore {
    <<interface>>
    +put(key, data) void
  }
  class LockManager {
    <<interface>>
    +acquire(resource) boolean
  }
  class S3BlobStore
  class GcsBlobStore
  class DynamoLockManager
  class FirestoreLockManager

  CloudFactory <|.. AwsCloudFactory
  CloudFactory <|.. GcpCloudFactory
  BlobStore <|.. S3BlobStore
  BlobStore <|.. GcsBlobStore
  LockManager <|.. DynamoLockManager
  LockManager <|.. FirestoreLockManager
  AwsCloudFactory ..> S3BlobStore : creates
  AwsCloudFactory ..> DynamoLockManager : creates
  GcpCloudFactory ..> GcsBlobStore : creates
  GcpCloudFactory ..> FirestoreLockManager : creates
```
1. **AbstractFactory (`CloudFactory`)** — declares one creation method per distinct product type in the family.
2. **ConcreteFactory (`AwsCloudFactory`, `GcpCloudFactory`)** — implements every creation method to produce a single consistent variant family.
3. **AbstractProduct (`BlobStore`, `LockManager`)** — defines interfaces for each distinct product role within the family.
4. **ConcreteProduct (`S3BlobStore`, `DynamoLockManager`, etc.)** — variant-specific implementations guaranteed to interoperate within their family.
5. **Client (`ArtifactPublisher`)** — consumes only `AbstractFactory` and `AbstractProduct` interfaces, remaining blind to concrete vendor classes.

## Minimal Implementation
```ts
interface BlobStore { put(key: string, data: string): void; }
interface LockManager { acquire(resource: string): boolean; }
interface CloudFactory {
  createBlobStore(): BlobStore;
  createLockManager(): LockManager;
}

class S3BlobStore implements BlobStore {
  put(key: string, data: string) { console.log(`S3 put ${key} (${data.length}B)`); }
}
class DynamoLockManager implements LockManager {
  acquire(resource: string) { console.log(`DynamoDB lock: ${resource}`); return true; }
}
class GcsBlobStore implements BlobStore {
  put(key: string, data: string) { console.log(`GCS put ${key} (${data.length}B)`); }
}
class FirestoreLockManager implements LockManager {
  acquire(resource: string) { console.log(`Firestore lock: ${resource}`); return true; }
}

class AwsCloudFactory implements CloudFactory {
  createBlobStore(): BlobStore { return new S3BlobStore(); }
  createLockManager(): LockManager { return new DynamoLockManager(); }
}
class GcpCloudFactory implements CloudFactory {
  createBlobStore(): BlobStore { return new GcsBlobStore(); }
  createLockManager(): LockManager { return new FirestoreLockManager(); }
}

function publishRelease(factory: CloudFactory, artifact: string): void {
  const locks = factory.createLockManager();
  const blobs = factory.createBlobStore();
  if (locks.acquire("release-upload")) {
    blobs.put("releases/v1.2.0.tar.gz", artifact);
  }
}

publishRelease(new AwsCloudFactory(), "<binary-payload>");
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Your system must work with multiple families of related products and you want compile-time enforcement that products from incompatible families are never mixed.
- **Skip when:** You only create a single product type (use [Factory Method](factory-method.md) or a factory function), or when a simple plain object/record of factory functions `{ createBlobStore, createLockManager }` suffices without dedicated classes.

## How to Implement
1. Map out a matrix of product roles (columns) versus variant families (rows).
2. Define an abstract interface for each product role and ensure every variant implements it.
3. Declare an `AbstractFactory` interface containing one creation method per product role.
4. Implement one `ConcreteFactory` per variant family, returning matching concrete products.
5. Select and instantiate the concrete factory once at application startup and pass it into client services.

## Pros and Cons
### Pros
- ✅ Guarantees compatibility among products instantiated from the same factory.
- ✅ Isolates concrete vendor or platform classes to a single composition root (Open/Closed Principle for new families).
- ✅ Makes swapping an entire runtime backend (e.g., AWS to GCP, or real cloud to an in-memory test kit) a one-line change.

### Cons
- ❌ Adding a *new product type* to the family requires modifying the `AbstractFactory` interface and every concrete factory subclass.
- ❌ High class and interface count when the product matrix is small or unlikely to expand.

## Relations with Other Patterns
- See [Factory Patterns Comparison](../introduction/factory-comparison.md) to compare Abstract Factory against Simple Factory and Factory Method.
- Abstract Factory methods are often implemented via [Factory Method](factory-method.md), or by cloning preconfigured objects with [Prototype](prototype.md).
- Unlike [Builder](builder.md), which constructs a single complex object step-by-step, Abstract Factory returns complete members of a product family immediately.
- Concrete factories are frequently exposed as a [Singleton](singleton.md) or composed behind a [Facade](../structural/facade.md) to simplify subsystem startup.
- Pairs cleanly with [Bridge](../structural/bridge.md) when abstractions need to be paired with specific platform implementations.

## Further Reading
- [Refactoring.Guru — Abstract Factory](https://refactoring.guru/design-patterns/abstract-factory)
