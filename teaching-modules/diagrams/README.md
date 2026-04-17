# ShelfLife Visual Teaching Diagrams

> **Teaching Framework: "See It, Name It, Code It"**
>
> Every DDD concept is taught in 3 layers. The viewer sees the same idea at each level, so the mapping from real world → code becomes intuitive.

```
Layer 1: SEE IT    →  A physical shelf in your kitchen with food items
Layer 2: NAME IT   →  Ubiquitous language diagram (Shelf, Item, ExpiryDate)
Layer 3: CODE IT   →  The actual TypeScript implementation
```

---

## Diagram Index

| #   | Diagram                                                      | Series/Episode | Purpose                                                   |
| --- | ------------------------------------------------------------ | -------------- | --------------------------------------------------------- |
| 01  | [Domain Overview](01-DOMAIN_OVERVIEW.md)                     | S2E1 intro     | Full ShelfLife domain — the "big picture" before any code |
| 02  | [Ubiquitous Language](02-UBIQUITOUS_LANGUAGE.md)             | S2E1           | Real-world names → domain terms mapping                   |
| 03  | [Entity vs Value Object](03-ENTITY_VS_VALUE_OBJECT.md)       | S2E2-E3        | The core DDD building block distinction                   |
| 04  | [Aggregate Root Boundary](04-AGGREGATE_ROOT_BOUNDARY.md)     | S2E4           | How Item protects its children                            |
| 05  | [Repository Pattern](05-REPOSITORY_PATTERN.md)               | S2E5           | Interface + 3 stack implementations                       |
| 06  | [Clean Architecture Layers](06-CLEAN_ARCHITECTURE_LAYERS.md) | S3E1-E2        | 4-layer diagram with dependency direction                 |
| 07  | [Use Case Flow](07-USE_CASE_FLOW.md)                         | S3E3           | "Add milk to fridge" traced through every layer           |
| 08  | [Layer Mapping Master](08-LAYER_MAPPING_MASTER.md)           | S3 recap       | The master "See It, Name It, Code It" reference           |

---

## How to Use These in Video Production

### During Recording (Screen-Share)

1. Open the `.md` file in VS Code with Mermaid preview enabled
2. Screen-record the diagram, then toggle to the matching code file
3. The "toggle" between diagram ↔ code is the signature teaching move

### For Polished Versions (Thumbnails, Carousels)

1. Use these as the source blueprint
2. Recreate in **Canva** (branded, polished) or **Excalidraw** (hand-drawn aesthetic)
3. Export as PNG for thumbnails, carousel slides, and video overlays

### Progressive Reveal in Videos

Each diagram file includes `> 🎬 REVEAL:` notes indicating how to progressively show the diagram during narration — don't show everything at once.

---

## VS Code Setup

Install the **Markdown Preview Mermaid Support** extension to render diagrams inline:

```
ext install bierner.markdown-mermaid
```
