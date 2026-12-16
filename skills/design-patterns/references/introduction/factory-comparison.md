# Factory Comparison

"Factory" is one of the most overloaded terms in software engineering. Five distinct concepts—ranging from a single helper method to full GoF patterns—are routinely conflated. Distinguishing them prevents over-engineering simple instantiation or under-designing extensible boundaries.

## Side-by-Side Comparison

| Mechanism | Category | Mechanism | Varies What? | Open for Extension Without Editing? |
| --- | --- | --- | --- | --- |
| **1. Creation Method** | Method idiom | Instance/helper method wrapping `new` | Naming & default assembly | No |
| **2. Static Creation Method** | Method idiom | `static` method returning an instance | Named constructors, validation, or caching | No |
| **3. Simple Factory** | Design idiom | Dedicated function/class branching on a key/config | One concrete product chosen at runtime | No (new type edits the `switch`) |
| **4. [Factory Method](../creational/factory-method.md)** | GoF pattern | Base class declares hook; subclasses override creation | One product per creator subclass | Yes (add a new subclass) |
| **5. [Abstract Factory](../creational/abstract-factory.md)** | GoF pattern | Interface creating a coordinated family of products | Entire matching suite of products | Yes (add a new factory implementation) |

## Decision Flow

```mermaid
flowchart TD
    A["Need clearer or decoupled instantiation?"] --> B{"Multiple concrete types?"}
    B -- "No: clarify intent or cache" --> C["1. Creation Method / 2. Static Creation Method"]
    B -- "Yes" --> D{"Need a matching family of products?"}
    D -- "Yes" --> E["5. Abstract Factory"]
    D -- "No: single product type" --> F{"Should callers add types without editing factory?"}
    F -- "No: closed set of variants" --> G["3. Simple Factory"]
    F -- "Yes: extensible hierarchy" --> H["4. Factory Method"]
```

## TypeScript Examples (Telemetry Exporters)

```ts
interface TelemetryExporter { send(metric: string, value: number): void; }
```

### 1. Creation Method & 2. Static Creation Method

Wraps `new` behind descriptive domain intent (and optional validation or instance reuse):

```ts
class OtlpExporter implements TelemetryExporter {
  private constructor(private readonly endpoint: string, private readonly tls: boolean) {}
  static secure(endpoint: string): OtlpExporter { return new OtlpExporter(endpoint, true); } // Static Creation Method
  withFallback(backup: string): OtlpExporter { return new OtlpExporter(backup, this.tls); } // Creation Method
  send(metric: string, value: number): void { /* POST to OTLP */ }
}
```

### 3. Simple Factory (Idiom)

Centralizes selection logic in one function or class—ideal for a small, closed set of variants:

```ts
type ExporterKind = "otlp" | "prometheus" | "console";
function createExporter(kind: ExporterKind, endpoint: string): TelemetryExporter {
  switch (kind) {
    case "otlp": return OtlpExporter.secure(endpoint);
    case "prometheus": return new PrometheusExporter(endpoint);
    case "console": return new ConsoleExporter();
  }
}
```

### 4. Factory Method (GoF Pattern)

Base workflow depends only on `TelemetryExporter`; subclasses override which concrete product is instantiated:

```ts
abstract class MetricsReporter {
  protected abstract createExporter(): TelemetryExporter;
  reportLatency(ms: number): void { this.createExporter().send("request.latency_ms", ms); }
}

class CloudMetricsReporter extends MetricsReporter {
  protected createExporter(): TelemetryExporter { return OtlpExporter.secure("https://telemetry.internal"); }
}
```

### 5. Abstract Factory (GoF Pattern)

Produces a **compatible family** of telemetry primitives (exporter + sampler) so cloud and local components never mix:

```ts
interface SpanSampler { shouldSample(traceId: string): boolean; }
interface TelemetryKitFactory {
  createExporter(): TelemetryExporter;
  createSampler(): SpanSampler;
}

class CloudTelemetryFactory implements TelemetryKitFactory {
  createExporter(): TelemetryExporter { return OtlpExporter.secure("https://telemetry.internal"); }
  createSampler(): SpanSampler { return new HeadRatioSampler(0.1); }
}
```

## Upgrade Triggers

- Start with a **Static Creation Method** or **Simple Factory**—most codebases never need more.
- Upgrade to **Factory Method** when a reusable base workflow must delegate product creation to third-party or subclass extensions.
- Upgrade to **Abstract Factory** only when multiple related products must stay mutually compatible across environments or themes.

## Further Reading

- [Refactoring.Guru — Factory Comparison](https://refactoring.guru/design-patterns/factory-comparison)
- [Factory Method](../creational/factory-method.md) · [Abstract Factory](../creational/abstract-factory.md)
