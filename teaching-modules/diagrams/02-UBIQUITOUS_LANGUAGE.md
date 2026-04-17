# Diagram 02: Ubiquitous Language Map

> **Use in:** Series 2, Episode 1 — "DDD in 20 Minutes: The Big Picture"
> **Purpose:** Bridge real-world vocabulary to domain terms. Lock in the idea that the team agrees on ONE word and uses it everywhere.

---

## Layer 1: SEE IT — Everyday Words

> 🎬 REVEAL: Show the left column first. Ask: "What do you call these things?"

| What you see in your kitchen           | What you'd naturally say              |
| -------------------------------------- | ------------------------------------- |
| The fridge, the pantry, the spice rack | "My shelves", "Where I keep things"   |
| A carton of milk, a bag of rice        | "My stuff", "My groceries", "My food" |
| "Best before: April 20, 2026"          | "When it goes off", "The expiry"      |
| Dairy, Produce, Canned Goods           | "What type it is", "The category"     |
| "I check the fridge every few days"    | "My routine", "When I check"          |

**Narration:**

> "Everyone already uses these words. The problem? Different people use different words for the same thing. 'Groceries', 'food', 'stuff', 'items' — which one is it? In DDD, the team picks ONE word. And everyone — developers, designers, the product owner — uses that word in meetings, in Jira tickets, in the code, in the database. Everywhere."

---

## Layer 2: NAME IT — The Ubiquitous Language

> 🎬 REVEAL: Show both columns. Draw the arrow connection between each row.

| Real World                                 | Domain Term        | Why This Name                                                                                                                    | Used In                               |
| ------------------------------------------ | ------------------ | -------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- |
| A physical shelf (fridge, pantry, freezer) | **Shelf**          | It holds items. It has a name and location. You add and remove items from it.                                                    | Code, database, API, UI, conversation |
| A product sitting on a shelf               | **Item**           | The central thing we track. Not "Product" (too commercial), not "Food" (too narrow).                                             | Code, database, API, UI, conversation |
| The "best before" date on packaging        | **ExpiryDate**     | Not just a `Date` — it carries meaning. Is it expired? Expiring soon? How many days left?                                        | Code, conversation                    |
| "Dairy", "Produce", "Canned Goods"         | **Category**       | How you group items. A fixed label. No identity of its own — "Dairy" is "Dairy" no matter which item carries it.                 | Code, UI filters, conversation        |
| "Remind me 3 days before it expires"       | **ReminderPolicy** | A rule about when to alert. Different items might have different policies. The word "Policy" signals it's a rule, not an action. | Code, settings UI, conversation       |

**Narration:**

> "Notice we didn't say 'Product' or 'Grocery' or 'Thing'. We said 'Item'. The entire team uses 'Item' everywhere. When we say 'Item' in a meeting, everyone knows we mean the exact same thing as `Item.ts` in the code. There's no translation step. That's the power of ubiquitous language."

---

## Concept Map

> 🎬 REVEAL: Show the full map. Trace relationships out loud.

```mermaid
mindmap
  root((ShelfLife<br/>Domain))
    **Shelf**
      Fridge
      Pantry
      Freezer
      Has a name
      Has a location
      Contains Items
    **Item**
      Central entity
      Has identity
      Tracks quantity
      Lives on a Shelf
    **ExpiryDate**
      Best before date
      Can be expired
      Days remaining
      Expiring soon?
    **Category**
      Dairy
      Produce
      Canned Goods
      Frozen
      Grains
    **ReminderPolicy**
      Days before expiry
      Enabled or disabled
      Per-item rule
```

---

## Anti-Pattern: What Happens Without Ubiquitous Language

> 🎬 REVEAL: Show this as a "what NOT to do" contrast.

```
MEETING:      "So the user's grocery..."
JIRA TICKET:  "When a product expires..."
CODE:         class FoodEntry { dueDate: string; type: string; }
DATABASE:     table: products  column: expiration
API:          POST /api/food-items  body: { foodType: "dairy" }
UI:           "Your groceries" / "Pantry items" / "Tracked products"

→ 6 DIFFERENT WORDS for the same thing.
→ Every developer has to mentally translate every time.
→ Bugs hide in the translation gaps.
```

vs.

```
MEETING:      "When an Item's ExpiryDate..."
JIRA TICKET:  "Item expiry reminder logic"
CODE:         class Item { expiryDate: ExpiryDate; category: Category; }
DATABASE:     collection: items  field: expiryDate
API:          POST /api/items  body: { category: "Dairy" }
UI:           "Your Items" / "Items on this Shelf"

→ ONE language everywhere.
→ Zero translation. Code reads like the conversation.
```

**Narration:**

> "This is the entire pitch for ubiquitous language. No translation layer. When someone says 'the Item's ExpiryDate', you know exactly which class, which field, which database column, and which UI label they mean. That's not a nice-to-have — that's how you stop bugs from hiding in the cracks between people."
