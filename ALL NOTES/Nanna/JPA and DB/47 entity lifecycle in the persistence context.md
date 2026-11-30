---
notion_page_id: 3f5db6aa-17a8-8106-9dd8-c89a75621cba
---
Perfect — let’s map out the **entity lifecycle in the persistence context** with a **state diagram**. This shows how an entity moves between states (Transient, Managed, Detached, Removed) as you interact with JPA/Hibernate.

---

## 🔑 Entity Lifecycle States

1. **Transient**
    
    - A new object created with `new`.
    - Not associated with any persistence context.
    - Example: `User u = new User("Alice");`
2. **Managed (Persistent)**
    
    - The entity is associated with a persistence context (`EntityManager` or `Session`).
    - Any changes are tracked and automatically synchronized with the database at flush/commit.
    - Example: `em.persist(u);`
3. **Detached**
    
    - Entity was once managed, but the persistence context is closed or the entity was explicitly detached.
    - Changes are no longer tracked.
    - Example: `em.close();` → entity becomes detached.
4. **Removed**
    
    - Entity is marked for deletion in the persistence context.
    - Will be deleted from the database at flush/commit.
    - Example: `em.remove(u);`

---

## 📊 Mermaid State Diagram

```mermaid
stateDiagram-v2
    [*] --> Transient : new Entity()
    Transient --> Managed : em.persist(entity) / session.save(entity)
    Managed --> Removed : em.remove(entity) / session.delete(entity)
    Managed --> Detached : em.detach(entity) / em.close() / session.evict(entity)
    Detached --> Managed : em.merge(entity) / session.update(entity)
    Removed --> [*] : commit/flush deletes from DB
    Managed --> [*] : commit/flush synchronizes changes
```

---

## 🧩 Explanation of Transitions

- **Transient → Managed**: When you call `persist()` or `save()`, the entity enters the persistence context.
- **Managed → Detached**: Closing the `EntityManager`/`Session` or explicitly detaching removes it from the context.
- **Detached → Managed**: You can reattach with `merge()` or `update()`.
- **Managed → Removed**: Marked for deletion with `remove()`/`delete()`.
- **Removed → End**: Deleted from the database at commit.
- **Managed → End**: Changes flushed to DB at commit.

---

## ✅ Key Takeaways

- Persistence context is the **in-memory identity map** that tracks entities.
- Lifecycle states define how entities interact with the persistence context.
- Understanding these states helps avoid bugs like `LazyInitializationException` (common when accessing detached entities).

---

Would you like me to also show you a **sequence diagram** of a transaction (EntityManager → Persistence Context → Database) so you can see how these states play out during a typical request/commit cycle?