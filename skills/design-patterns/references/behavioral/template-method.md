# Template Method

> **Category:** Behavioral · **Scope:** Class

## Intent
Define the invariant skeleton of a multi-step algorithm in a base class while deferring specific steps to subclasses, preserving overall execution order and invariants without code duplication.

## Problem & Trigger Symptoms
- Multiple sibling classes (e.g., Stripe, S3, and Postgres ingestion jobs) copy-paste the same orchestration workflow—open connection, fetch batch, normalize records, validate schema, persist, emit metrics, close—differing only in two or three inner steps.
- When a cross-cutting step changes (such as adding structured error telemetry or transaction cleanup), engineers must update every copy and inevitably miss one.
- Callers need guarantees that lifecycle steps always run in a strict order (setup -> work -> teardown) that subclasses cannot accidentally bypass.

## Structure
```mermaid
classDiagram
  class EtlPipeline {
    <<abstract>>
    +run() PipelineReport
    #extract() RawRow[]
    #transform(rows: RawRow[]) CleanRow[]
    #load(rows: CleanRow[]) number
    #onComplete(report: PipelineReport) void
  }
  class BillingCsvPipeline {
    #extract() RawRow[]
    #load(rows: CleanRow[]) number
  }
  class PartnerApiPipeline {
    #extract() RawRow[]
    #transform(rows: RawRow[]) CleanRow[]
    #load(rows: CleanRow[]) number
    #onComplete(report: PipelineReport) void
  }
  EtlPipeline <|-- BillingCsvPipeline
  EtlPipeline <|-- PartnerApiPipeline
```
1. **AbstractClass (`EtlPipeline`)** — Implements the final/non-overridden template method (`run()`) orchestrating abstract required steps, concrete shared steps, and optional hook methods (`onComplete()`).
2. **ConcreteClasses (`BillingCsvPipeline`, `PartnerApiPipeline`)** — Override the abstract primitive operations (and optionally default steps or hooks) without altering the overall pipeline sequence.

## Minimal Implementation
```typescript
interface RawRow {
  id: string;
  amount: string;
}
interface CleanRow {
  id: string;
  amountCents: number;
}
interface PipelineReport {
  source: string;
  extracted: number;
  loaded: number;
}

abstract class EtlPipeline {
  constructor(protected readonly source: string) {}

  // Template method: fixed execution sequence
  run(): PipelineReport {
    const raw = this.extract();
    const cleaned = this.transform(raw).filter((r) => r.amountCents > 0);
    const loaded = this.load(cleaned);
    const report: PipelineReport = { source: this.source, extracted: raw.length, loaded };
    this.onComplete(report);
    return report;
  }

  protected abstract extract(): RawRow[];
  protected abstract load(rows: CleanRow[]): number;

  // Default step: subclasses may override if parsing differs
  protected transform(rows: RawRow[]): CleanRow[] {
    return rows.map((r) => ({ id: r.id, amountCents: Math.round(Number(r.amount) * 100) }));
  }

  // Optional hook: no-op by default
  protected onComplete(_report: PipelineReport): void {}
}

class BillingCsvPipeline extends EtlPipeline {
  private readonly stored: CleanRow[] = [];
  protected extract(): RawRow[] {
    return [{ id: "inv-1", amount: "49.95" }, { id: "inv-2", amount: "-5.00" }];
  }
  protected load(rows: CleanRow[]): number {
    this.stored.push(...rows);
    return rows.length;
  }
}

class PartnerApiPipeline extends EtlPipeline {
  logs: string[] = [];
  protected extract(): RawRow[] {
    return [{ id: "ext-9", amount: "12000" }]; // already in cents
  }
  protected transform(rows: RawRow[]): CleanRow[] {
    return rows.map((r) => ({ id: r.id, amountCents: Number(r.amount) }));
  }
  protected load(rows: CleanRow[]): number {
    return rows.length;
  }
  protected onComplete(report: PipelineReport): void {
    this.logs.push(`${report.source}: loaded ${report.loaded}/${report.extracted}`);
  }
}

const report = new BillingCsvPipeline("billing-csv").run(); // { source: "billing-csv", extracted: 2, loaded: 1 }
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Several classes share an identical multi-step control flow with strict ordering guarantees, and only bounded internal steps or optional hooks vary.
- **Skip when:** You need to swap steps dynamically at runtime, combine steps independently (e.g., any extractor with any loader), or avoid inheritance hierarchies — prefer composition via [Strategy](strategy.md) or a higher-order pipeline function accepting step callbacks `{ extract, transform, load }`.

## How to Implement
1. Break the duplicated workflow into distinct sequential phases (mandatory variable steps, shared invariant steps, and optional hooks).
2. Create an abstract base class containing the template method that calls those steps in fixed order (mark it non-overridable if the language supports `final`/`sealed`).
3. Declare mandatory variant steps as `protected abstract` methods and give optional hooks clean empty/default implementations.
4. Keep the number of abstract steps small (typically 2-4); too many steps makes subclasses brittle and hard to understand.
5. Refactor duplicated sibling classes to extend the base class and delete their copied orchestration code.

## Pros and Cons
### Pros
- ✅ Eliminates duplicated control-flow boilerplate across sibling implementations.
- ✅ Enforces invariant ordering, error handling, and lifecycle hooks from one central base class (Hollywood Principle: "don't call us, we'll call you").
### Cons
- ❌ Relies on inheritance, tightly coupling subclasses to the base class and preventing runtime step mixing.
- ❌ Violating Liskov Substitution is easy if a subclass tries to suppress a required base step.
- ❌ Deep hierarchies with many hooks become difficult to trace across files.

## Relations with Other Patterns
- [Factory Method](../creational/factory-method.md) is a specialization of Template Method that defers object instantiation to subclasses, and often appears as one step inside a larger Template Method.
- Compare with [Strategy](strategy.md): Template Method varies *parts* of an algorithm statically via inheritance; Strategy replaces the *entire* algorithm (or individual pluggable steps) dynamically via composition.

## Further Reading
- [Refactoring.Guru — Template Method](https://refactoring.guru/design-patterns/template-method)
