# Creational Design Patterns

Creational patterns abstract and control object instantiation so systems remain decoupled from concrete classes, complex initialization sequences, and rigid construction logic. Instead of scattering `new ConcreteClass(...)` calls across business workflows, they delegate *what* gets built, *how* it is assembled, and *how many* instances exist to dedicated mechanisms.

## Pattern Catalog

| Pattern | Scope | Core Mechanism | Primary Trigger Symptom |
| :--- | :--- | :--- | :--- |
| [Factory Method](factory-method.md) | Class | Subclasses override a creation hook inside a base workflow | Core business logic is hard-wired to one concrete dependency via `new` |
| [Abstract Factory](abstract-factory.md) | Object | Factory interface produces families of mutually compatible objects | Code mixes incompatible concrete pairs across environments or vendors |
| [Builder](builder.md) | Object | Step-by-step fluent assembly separated from final representation | Telescoping constructors or dozens of optional configuration parameters |
| [Prototype](prototype.md) | Object | Deep-copying preconfigured instances via a cloning interface | Object setup is expensive or callers need copies without knowing concrete types |
| [Singleton](singleton.md) | Object | Private constructor with a single shared access point | Multiple components require coordinated access to one shared runtime resource |

## Choosing Among Factory Patterns

Factory terminology is frequently conflated in everyday engineering discussions. If you are deciding between a plain factory function/helper, Factory Method, and Abstract Factory, read [Factory Patterns Comparison](../introduction/factory-comparison.md) before introducing class hierarchies.

## Modern Language Reality Check

In TypeScript, Python, Go, and other modern languages, first-class functions, ES module caching, structured options objects, and `structuredClone` often replace heavy creational boilerplate. Before introducing any creational pattern, verify that the simpler language-native alternative in each pattern's **When to Use & When to Skip** section is genuinely insufficient.
