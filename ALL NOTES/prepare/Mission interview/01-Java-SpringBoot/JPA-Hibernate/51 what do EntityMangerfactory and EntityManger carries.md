---
notion_page_id: 3f5db6aa-17a8-8155-879a-ecd96d4939bc
---
Ah, I see what happened 👍. The Mermaid parser in Obsidian is stricter — it doesn’t allow parentheses or commas inside node labels. That’s why you got the parse error. Let’s fix the diagram first, then I’ll explain what **EntityManager** actually carries compared to **EntityManagerFactory**.

---

## ✅ Fixed Mermaid Diagram (No Parentheses/Commas)

```mermaid
flowchart TD
    A[Application Startup] --> B[EntityManagerFactory - Heavy, Thread-Safe]
    B --> C[EntityManager - Lightweight, Not Shared]
    C --> D[Persistence Context - Per Transaction]
    D --> E[Managed Entities]
    C --> F[Database Connection]
```

This version avoids parentheses and commas in labels, so Obsidian should render it correctly.

---

## 🔎 What Each Carries

### **EntityManagerFactory**

- Heavy, shared, thread-safe.
- Holds **global configuration**:
    - Database URL
    - Driver class
    - Username/password
    - Dialect (e.g., MySQL, PostgreSQL)
    - Connection pool settings
    - Metadata about entities (mappings, annotations)
    - Second-level cache configuration
- Created once per persistence unit and reused across the app.

### **EntityManager**

- Lightweight, **not shared**, tied to a single persistence context.
- Holds **transaction-scoped state**:
    - The **persistence context** (identity map of managed entities).
    - Snapshots of entity states for dirty checking.
    - References to active transactions.
    - First-level cache (entities loaded in this transaction).
    - Pending operations (persist, remove, update).
- Exists only for the duration of a transaction/request.
- Not thread-safe because it tracks live entity instances and their changes.

---

## ⚡ Why EntityManager Cannot Be Shared

- Each `EntityManager` maintains its own **persistence context**.
- If two threads share the same `EntityManager`, they’d be modifying the same identity map and transaction state → leading to race conditions, inconsistent data, and corrupted persistence context.
- That’s why frameworks like Spring scope `EntityManager` to a transaction/request automatically.

---

## ✅ Summary

- **EntityManagerFactory** = heavy, shared, global configuration (DB URL, driver, credentials, entity metadata).
- **EntityManager** = lightweight, per-transaction state (persistence context, managed entities, dirty checking, transaction reference).
- **EntityManager cannot be shared** because it carries live, mutable transaction-scoped data.

---

Would you like me to now expand this into a **side-by-side comparison table** of what exactly is stored in `EntityManagerFactory` vs `EntityManager` (like a checklist of config vs runtime state)? That would make the distinction crystal clear.