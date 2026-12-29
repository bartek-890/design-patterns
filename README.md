<div align="center">

# Design Patterns — Universal Agent Skill

**Original, MIT-licensed catalog of all 22 classic Gang of Four (GoF) design patterns packaged as a high-signal, zero-dependency Agent Skill.**

[![Agent Skills](https://img.shields.io/badge/Agent_Skills-agentskills.io-111827?style=flat-square)](https://agentskills.io)
[![Patterns](https://img.shields.io/badge/GoF_Patterns-22_Patterns-2563EB?style=flat-square)](#complete-pattern-catalog)
[![References](https://img.shields.io/badge/References-33_Original_Files-059669?style=flat-square)](skills/design-patterns/references/README.md)
[![Agents](https://img.shields.io/badge/Compatible-40%2B_AI_Agents-7C3AED?style=flat-square)](#installation)
[![License: MIT](https://img.shields.io/badge/License-MIT-F59E0B?style=flat-square)](LICENSE)

*Works out of the box with **Claude Code**, **Antigravity**, **Cursor**, **OpenAI Codex**, **Gemini CLI**, **GitHub Copilot**, **Windsurf**, **OpenCode**, **Cline**, **Roo Code**, and any agent supporting the open `SKILL.md` standard.*

</div>

---

## Quick Start

Install globally across your detected coding agents with one command:

```bash
npx skills add bartek-890/design-patterns -g
```

Or install only in the current project:

```bash
npx skills add bartek-890/design-patterns
```

---

## How It Works

Instead of dumping a textbook into your context window, the skill uses **progressive disclosure** — keeping [SKILL.md](skills/design-patterns/SKILL.md) under 150 lines as a diagnostic router that loads only the 1–2 reference files needed for your task.

```mermaid
flowchart LR
    P["User Prompt<br/>(Code Smell, Refactor, Review)"] --> S["SKILL.md<br/>(Router & Workflows)"]
    S --> G{"Gate 0:<br/>Simpler native<br/>solution?"}
    G -- "Yes" --> N["Recommend Native Idiom<br/>(Closure, Union, Module)"]
    G -- "No" --> D["Smell Diagnosis"]
    D --> R["Read 1-2 Files Only<br/>from references/"]
    R --> O["Idiomatic Implementation,<br/>Role Mapping & Trade-offs"]
```

### Why It's Effective

| Lever | What It Delivers |
| --- | --- |
| **Progressive Disclosure** | Loads only the 1–2 relevant pattern files on demand — keeping context lean and focused. |
| **Simplicity Gate (Gate 0)** | Stops agents from over-engineering simple code when closures, discriminated unions, or modules suffice. |
| **Code Smell → Pattern Routing** | Diagnoses real symptoms (giant `switch`, telescoping constructors, subclass explosion, `N:N` coupling) even when you don't name a pattern. |
| **Confused-Pair Disambiguation** | Separates commonly mixed pairs using the *Relations with Other Patterns* section of each reference file (*Strategy vs State*, *Adapter vs Facade*, *Decorator vs Proxy*, *Composite vs Decorator*, *Factory Method vs Abstract Factory*). |
| **Native Mermaid UML & TypeScript** | 100% original MIT-licensed prose, Mermaid `classDiagram`s, realistic software-engineering TypeScript skeletons, and zero external image dependencies. |
| **Zero Runtime Dependencies** | Pure Markdown with no vendor-specific tool calls — portable across every AI coding agent. |

---

## Complete Pattern Catalog

Every reference card is original, concise, and self-contained with **Intent**, **Problem & Trigger Symptoms**, **Mermaid Structure**, **Minimal TypeScript Implementation**, **When to Use & When to Skip**, **How to Implement**, **Pros & Cons**, and **Relations with Other Patterns**.

### Creational Patterns (5) — [Overview](skills/design-patterns/references/creational/README.md)

| Pattern | When to Reach for It | Reference |
| --- | --- | --- |
| **Factory Method** | Subclasses decide which concrete product class to instantiate | [factory-method.md](skills/design-patterns/references/creational/factory-method.md) |
| **Abstract Factory** | Create families of related objects without coupling to concrete classes | [abstract-factory.md](skills/design-patterns/references/creational/abstract-factory.md) |
| **Builder** | Construct complex objects step by step; eliminate telescoping constructors | [builder.md](skills/design-patterns/references/creational/builder.md) |
| **Prototype** | Clone existing objects without depending on their concrete classes | [prototype.md](skills/design-patterns/references/creational/prototype.md) |
| **Singleton** | Ensure a single instance with a controlled global access point | [singleton.md](skills/design-patterns/references/creational/singleton.md) |

### Structural Patterns (7) — [Overview](skills/design-patterns/references/structural/README.md)

| Pattern | When to Reach for It | Reference |
| --- | --- | --- |
| **Adapter** | Bridge objects with incompatible interfaces | [adapter.md](skills/design-patterns/references/structural/adapter.md) |
| **Bridge** | Split abstraction and implementation into independent hierarchies | [bridge.md](skills/design-patterns/references/structural/bridge.md) |
| **Composite** | Compose tree hierarchies and treat containers & leaves uniformly | [composite.md](skills/design-patterns/references/structural/composite.md) |
| **Decorator** | Stack dynamic behaviors via composable wrapper objects | [decorator.md](skills/design-patterns/references/structural/decorator.md) |
| **Facade** | Expose a simple interface over a complex library or subsystem | [facade.md](skills/design-patterns/references/structural/facade.md) |
| **Flyweight** | Share common immutable state across thousands of objects to save RAM | [flyweight.md](skills/design-patterns/references/structural/flyweight.md) |
| **Proxy** | Control access, lazy initialization, caching, or logging around a service | [proxy.md](skills/design-patterns/references/structural/proxy.md) |

### Behavioral Patterns (10) — [Overview](skills/design-patterns/references/behavioral/README.md)

| Pattern | When to Reach for It | Reference |
| --- | --- | --- |
| **Chain of Responsibility** | Pass requests along a pipeline of handlers (middleware, validators) | [chain-of-responsibility.md](skills/design-patterns/references/behavioral/chain-of-responsibility.md) |
| **Command** | Encapsulate requests as objects for queuing, logging, and `undo/redo` | [command.md](skills/design-patterns/references/behavioral/command.md) |
| **Iterator** | Traverse collections sequentially without exposing internal structure | [iterator.md](skills/design-patterns/references/behavioral/iterator.md) |
| **Mediator** | Replace chaotic `N:N` coupling with a central coordinator | [mediator.md](skills/design-patterns/references/behavioral/mediator.md) |
| **Memento** | Capture and restore state snapshots without breaking encapsulation | [memento.md](skills/design-patterns/references/behavioral/memento.md) |
| **Observer** | Notify dynamic subscribers automatically when state events occur | [observer.md](skills/design-patterns/references/behavioral/observer.md) |
| **State** | Alter an object's behavior as its internal state transitions | [state.md](skills/design-patterns/references/behavioral/state.md) |
| **Strategy** | Swap interchangeable algorithms cleanly at runtime | [strategy.md](skills/design-patterns/references/behavioral/strategy.md) |
| **Template Method** | Fix an algorithm skeleton in a base class; override steps in subclasses | [template-method.md](skills/design-patterns/references/behavioral/template-method.md) |
| **Visitor** | Add new operations to an object hierarchy without modifying its classes | [visitor.md](skills/design-patterns/references/behavioral/visitor.md) |

### Introduction & Deep-Dive Guides (7)

- [What's a design pattern?](skills/design-patterns/references/introduction/what-is-pattern.md) · [Why should I learn patterns?](skills/design-patterns/references/introduction/why-learn-patterns.md) · [Classification](skills/design-patterns/references/introduction/classification.md) · [History](skills/design-patterns/references/introduction/history.md) · [Criticism & Over-Engineering](skills/design-patterns/references/introduction/criticism.md)
- **Deep Dives:** [Factory Comparison (Simple vs Factory Method vs Abstract Factory)](skills/design-patterns/references/introduction/factory-comparison.md) · [Visitor and Double Dispatch](skills/design-patterns/references/introduction/visitor-double-dispatch.md)

---

## Example Prompts

Once installed, agents trigger the skill automatically — or invoke it explicitly with `/design-patterns`:

- **Diagnosis & Selection:** *"I have a growing `switch` dispatching 6 payment providers — do I need a design pattern here, or is a simpler TypeScript idiom better?"*
- **Idiomatic Refactoring:** *"Refactor this 8-parameter telescoping constructor into a Builder and walk through the implementation checklist."*
- **Disambiguation:** *"Compare State vs Strategy for our order fulfillment lifecycle and map the roles to our existing modules."*
- **Code Review:** *"Review this Decorator chain for role purity, dependency direction, and maintainability trade-offs."*

---

## Installation

### Option 1: Universal CLI (`npx skills`) — Recommended

```bash
npx skills add bartek-890/design-patterns -g   # Global (all projects)
npx skills add bartek-890/design-patterns      # Current project only
```

### Option 2: Offline / Local Installer (`install.sh`)

```bash
git clone https://github.com/bartek-890/design-patterns.git
cd design-patterns

./install.sh --global                          # Universal ~/.agents/skills/
./install.sh --global --target all             # All supported agents
./install.sh --project /path/to/repo           # Workspace-local install
./install.sh --global --symlink                # Symlink for live local edits
./install.sh --global --target all --dry-run   # Preview without modifying files
./install.sh --global --uninstall              # Clean removal
```

Supported `--target` values: `agents` (default), `claude`, `cursor`, `codex`, `gemini`, `copilot`, `windsurf`, `all`.

<details>
<summary><strong>Option 3: Manual Installation Paths by Agent</strong></summary>

Copy `skills/design-patterns` into your agent's skills directory:

| Agent | Project Path | Global Path |
| --- | --- | --- |
| **Universal Standard** (Antigravity, Codex, OpenCode, Copilot, Cursor, Gemini CLI) | `.agents/skills/design-patterns` | `~/.agents/skills/design-patterns` |
| **Claude Code** | `.claude/skills/design-patterns` | `~/.claude/skills/design-patterns` |
| **Cursor** | `.cursor/skills/design-patterns` | `~/.cursor/skills/design-patterns` |
| **OpenAI Codex** | `.agents/skills/design-patterns` | `~/.codex/skills/design-patterns` |
| **Gemini CLI** | `.gemini/skills/design-patterns` | `~/.gemini/skills/design-patterns` |
| **GitHub Copilot** | `.github/skills/design-patterns` | `~/.copilot/skills/design-patterns` |
| **Windsurf** | `.windsurf/skills/design-patterns` | `~/.codeium/windsurf/skills/design-patterns` |

</details>

---

## Repository Layout

```text
.
├── README.md
├── LICENSE
├── install.sh                         # POSIX installer (copy / symlink / dry-run / uninstall)
└── skills/
    └── design-patterns/               # Self-contained Agent Skill (agentskills.io spec)
        ├── SKILL.md                   # Diagnostic router, Gate 0, & workflows
        └── references/
            ├── README.md              # Full catalog index
            ├── introduction/          # 5 intro articles + 2 deep-dive guides
            ├── creational/            # 5 Creational patterns + overview
            ├── structural/            # 7 Structural patterns + overview
            └── behavioral/            # 10 Behavioral patterns + overview
```

## License

Released in full under the [MIT License](LICENSE). All prose, TypeScript implementations, and Mermaid UML diagrams in this repository are original works based on standard software engineering concepts introduced in *Design Patterns: Elements of Reusable Object-Oriented Software* (Gamma, Helm, Johnson, Vlissides, 1994).
