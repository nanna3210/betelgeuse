---
notion_page_id: 3f5db6aa-17a8-819f-8926-fd0e594d73cb
---
Exactly — this is referring to Hibernate’s **first‑level cache**, which is tightly bound to the `Session`. Let’s unpack it carefully.

---

## 🔑 What It Means

- Each Hibernate `Session` maintains its **own private cache** called the **first‑level cache**.
- This cache is essentially the **persistence context** for that session.
- It stores all entities that have been loaded, saved, or updated during the lifetime of that session.
- It is **mandatory** and cannot be disabled — every session has it.

---

## ⚡ Characteristics

- **Scope**: Bound to a single `Session`. When the session is closed, the cache is gone.
- **Identity Map**: Ensures that within one session, there is only one Java object instance per database row (per primary key).
- **Automatic**: You don’t need to configure it; Hibernate always uses it.
- **Purpose**:
    - Avoids repeated SQL queries for the same entity in one session.
    - Provides dirty checking (tracks changes to entities).
    - Ensures consistency inside the transaction.

---

## 🧩 Example

```java
Session session = sessionFactory.openSession();
session.beginTransaction();

User u1 = session.get(User.class, 1L); // SQL SELECT executed
User u2 = session.get(User.class, 1L); // No SQL, returned from first-level cache

System.out.println(u1 == u2); // true (same object instance)

session.getTransaction().commit();
session.close();
```

- The second call to `get()` does not hit the database — Hibernate returns the cached entity from the session’s private cache.

---

## 📊 Mermaid Diagram (Session Private Cache)

```mermaid
flowchart TD
    A[Session] --> B[First-Level Cache]
    B --> C[Managed Entities]
    C --> D[Dirty Checking]
    B --> E[Identity Map - One instance per PK]
    A --> F[Database Connection]
    F --> G[Database]
    B --> F: Only query DB if entity not cached
```

---

## ✅ Key Points

- **Every session has its own private cache** (first‑level cache).
- It is **not shared** between sessions.
- It ensures **object identity** and **performance** within a transaction.
- For caching across sessions, Hibernate provides the **second‑level cache** (optional, configurable, shared across sessions).

---

## 🏭 Real-Life Use Case

- In a web application, each HTTP request might open a new Hibernate session.
- Within that request, repeated lookups of the same entity are served from the session’s private cache, reducing database hits.
- But across requests (different sessions), you’d need a second‑level cache if you want to avoid hitting the DB again.

---

👉 So when we say _“Every Session in Hibernate has its own private cache”_, we’re talking about the **first‑level cache (persistence context)** — a per‑session identity map that guarantees consistency and reduces redundant queries.

Would you like me to also show you a **comparison diagram of first‑level cache vs second‑level cache** so you can see how they differ in scope and usage?