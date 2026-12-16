# Command

> **Category:** Behavioral · **Scope:** Object  
> **Also known as:** Action, Transaction

## Intent
Encapsulate a request and its parameters as a standalone object so callers can parameterize invocations, queue or schedule execution, log operations, and support undo or compensation.

## Problem & Trigger Symptoms
- UI buttons, CLI subcommands, and background workers directly call domain service methods, duplicating validation, logging, retry, and rollback logic across every entry point.
- You need a transaction history, undo stack, deferred execution queue, or audit replay log, but raw method calls vanish as soon as their stack frame exits.
- Invoker classes (schedulers, dispatchers, toolbars) become tightly coupled to concrete business services and explode into subclasses for each operation.

## Structure
```mermaid
classDiagram
  class LedgerCommand {
    <<interface>>
    +execute() void
    +undo() void
  }
  class DepositCommand {
    -ledger: AccountLedger
    -accountId: string
    -amountCents: number
    +execute() void
    +undo() void
  }
  class TransferCommand {
    -ledger: AccountLedger
    -fromId: string
    -toId: string
    -amountCents: number
    +execute() void
    +undo() void
  }
  class AccountLedger {
    +credit(id: string, cents: number) void
    +debit(id: string, cents: number) void
  }
  class TransactionRunner {
    -history: LedgerCommand[]
    +run(cmd: LedgerCommand) void
    +rollbackLast() void
  }
  LedgerCommand <|.. DepositCommand
  LedgerCommand <|.. TransferCommand
  DepositCommand --> AccountLedger
  TransferCommand --> AccountLedger
  TransactionRunner o--> LedgerCommand
```
1. **Command (`LedgerCommand`)** — Declares a uniform execution interface (plus optional `undo()` / `serialize()`).
2. **ConcreteCommands (`DepositCommand`, `TransferCommand`)** — Bind a receiver with the exact arguments required to run and reverse one domain action.
3. **Receiver (`AccountLedger`)** — Owns the actual domain state and business rules.
4. **Invoker (`TransactionRunner`)** — Triggers commands, maintains queues or history stacks, and handles retries or rollback without knowing concrete domain operations.

## Minimal Implementation
```typescript
class AccountLedger {
  private balances = new Map<string, number>();
  balanceOf(id: string): number { return this.balances.get(id) ?? 0; }
  credit(id: string, cents: number): void {
    this.balances.set(id, this.balanceOf(id) + cents);
  }
  debit(id: string, cents: number): void {
    if (this.balanceOf(id) < cents) throw new Error(`Insufficient funds in ${id}`);
    this.balances.set(id, this.balanceOf(id) - cents);
  }
}

interface LedgerCommand {
  readonly label: string;
  execute(): void;
  undo(): void;
}

class DepositCommand implements LedgerCommand {
  readonly label: string;
  constructor(private ledger: AccountLedger, private accountId: string, private cents: number) {
    this.label = `deposit:${accountId}:${cents}`;
  }
  execute(): void { this.ledger.credit(this.accountId, this.cents); }
  undo(): void { this.ledger.debit(this.accountId, this.cents); }
}

class TransferCommand implements LedgerCommand {
  readonly label: string;
  constructor(
    private ledger: AccountLedger,
    private fromId: string,
    private toId: string,
    private cents: number
  ) {
    this.label = `transfer:${fromId}->${toId}:${cents}`;
  }
  execute(): void {
    this.ledger.debit(this.fromId, this.cents);
    this.ledger.credit(this.toId, this.cents);
  }
  undo(): void {
    this.ledger.debit(this.toId, this.cents);
    this.ledger.credit(this.fromId, this.cents);
  }
}

class TransactionRunner {
  private history: LedgerCommand[] = [];
  run(cmd: LedgerCommand): void {
    cmd.execute();
    this.history.push(cmd);
  }
  rollbackLast(): void {
    this.history.pop()?.undo();
  }
}

const ledger = new AccountLedger();
const runner = new TransactionRunner();
runner.run(new DepositCommand(ledger, "acct-a", 10_000));
runner.run(new TransferCommand(ledger, "acct-a", "acct-b", 3_500));
runner.rollbackLast(); // acct-a restored to 10_000, acct-b to 0
```

## When to Use & When to Skip (Simplicity Gate)
- **Use when:** Operations need queuing, scheduling, logging, transactional rollback/undo, retry policies, or macro composition across multiple invokers.
- **Skip when:** You only need a one-shot callback with no undo, serialization, or metadata — a plain closure `() => ledger.credit(id, 100)` or a typed function reference is far simpler.

## How to Implement
1. Define a minimal `Command` interface with `execute()` (and `undo()` only if reversal is required).
2. Create one concrete command per domain action, injecting the receiver and immutable action parameters via constructor.
3. Keep business invariants inside the receiver; commands should orchestrate and capture prior state needed for undo, not duplicate domain logic.
4. Update invokers (queues, dispatchers, UI controls) to accept the `Command` interface instead of calling receivers directly.
5. Push executed commands onto a history log or serialize their payload when audit trails or durable job queues are needed.

## Pros and Cons
### Pros
- ✅ Decouples invokers from business receivers, enabling uniform logging, queuing, and retries.
- ✅ Makes undo/redo, compensating transactions, and macro commands straightforward.
- ✅ Open/Closed: adding a new action requires only a new command class.
### Cons
- ❌ Proliferates small boilerplate classes when simple functions or closures would suffice.
- ❌ Implementing true `undo()` can be brittle if the receiver's state mutates through non-command paths.

## Relations with Other Patterns
- Pairs naturally with [Memento](memento.md) when an operation's inverse cannot be computed algebraically and must restore a prior snapshot instead.
- [Composite](../structural/composite.md) lets you group multiple commands into a single macro command executed atomically.
- [Prototype](../creational/prototype.md) can clone command instances before storing them in a history stack.
- Unlike [Strategy](strategy.md) (which swaps *how* a single task is computed), Command encapsulates *what* action to execute and *when* to run it.

## Further Reading
- [Refactoring.Guru — Command](https://refactoring.guru/design-patterns/command)
