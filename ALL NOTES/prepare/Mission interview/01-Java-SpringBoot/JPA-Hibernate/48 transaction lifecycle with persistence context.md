---
notion_page_id: 3f5db6aa-17a8-8156-a9c5-d283d9bbe41c
---
Excellent — let’s visualize the **transaction lifecycle with persistence context** using a **sequence diagram**. This will show how the `EntityManager` (or Hibernate `Session`) interacts with the persistence context and database during a typical request/commit cycle.

---

## 📊 Mermaid Sequence Diagram

```mermaid
sequenceDiagram
    participant App as Application Code
    participant EM as EntityManager / Session
    participant PC as Persistence Context
    participant DB as Database

    App->>EM: createEntityManager() / openSession()
    EM->>PC: Initialize persistence context

    App->>EM: em.find(User, id) / session.get(User, id)
    EM->>PC: Check if entity exists in context
    PC-->>EM: Return managed entity (if cached)
    EM->>DB: Query DB if not in context
    DB-->>EM: Return entity data
    EM->>PC: Store entity in persistence context

    App->>EM: Modify entity fields
    EM->>PC: Track changes (dirty checking)

    App->>EM: em.persist(entity) / session.save(entity)
    EM->>PC: Add new entity to context

    App->>EM: em.remove(entity) / session.delete(entity)
    EM->>PC: Mark entity as removed

    App->>EM: em.getTransaction().commit()
    EM->>PC: Flush changes
    PC->>DB: Execute SQL INSERT/UPDATE/DELETE
    DB-->>PC: Confirm changes
    EM->>PC: Clear persistence context
    EM->>App: Transaction complete
```

---

## 🔎 Explanation of Flow

1. **Bootstrap**: Application creates an `EntityManager` or `Session`. This initializes a persistence context.
2. **Find/Get**: When fetching an entity, the persistence context is checked first (identity map). If not found, a DB query is executed and the entity is cached in the context.
3. **Modify**: Any changes to managed entities are tracked automatically (dirty checking).
4. **Persist/Save**: New entities are added to the persistence context.
5. **Remove/Delete**: Entities are marked for deletion in the persistence context.
6. **Commit**: On transaction commit, the persistence context flushes all changes to the database (INSERT/UPDATE/DELETE).
7. **Clear**: After commit, the persistence context may be cleared, detaching entities.

---

## ✅ Key Takeaways

- The persistence context acts as a **buffer/cache** between your code and the database.
- It ensures **consistency** (same entity instance per PK) and **efficiency** (minimizes DB calls).
- Commit/flush is the moment when all tracked changes are synchronized with the database.

---

Would you like me to also expand this into a **combined architecture + lifecycle diagram** (class + sequence merged) so you can see both the static structure and dynamic flow in one view?