---
notion_page_id: 3f5db6aa-17a8-8191-8260-cb232611deb7
---
Great question — this touches on how **EntityManager** is designed in JPA and how it compares to heavier components like `EntityManagerFactory`.

---

## ⚖️ Is `EntityManager` Heavy?

- **No, `EntityManager` itself is not heavy.**
    - It’s a lightweight, non-thread-safe object that represents a single persistence context (unit of work).
    - It’s cheap to create compared to `EntityManagerFactory`.
    - The heavy lifting (metadata, connection pools, caching) is done by the `EntityManagerFactory`.

---

## 🔄 Is `EntityManager` Shared?

- **No, `EntityManager` should not be shared across threads.**
    
    - It is **not thread-safe**.
    - Each transaction/request should have its own `EntityManager`.
    - Sharing it across threads can cause race conditions, inconsistent state, and exceptions.
- **What is shared?**
    
    - The `EntityManagerFactory` is heavy and thread-safe.
    - Applications typically create one `EntityManagerFactory` per persistence unit and reuse it across the whole app.
    - From that factory, you create multiple lightweight `EntityManager` instances as needed.

---

## 🧩 Typical Usage Pattern

```java
// Heavy, shared singleton
EntityManagerFactory emf = Persistence.createEntityManagerFactory("myPU");

// Lightweight, per-request
EntityManager em = emf.createEntityManager();
em.getTransaction().begin();

User user = new User("Alice");
em.persist(user);

em.getTransaction().commit();
em.close(); // Always close after use
```

---

## 📊 Mermaid Diagram (Resource Hierarchy)

```mermaid
flowchart TD
    A[Application Startup] --> B[EntityManagerFactory - Heavy, Thread-Safe]
    B --> C[EntityManager - Lightweight, Not Shared]
    C --> D[Persistence Context - Per Transaction]
    D --> E[Managed Entities]
    C --> F[Database Connection]

```

---

## ✅ Best Practices

- Create **one `EntityManagerFactory`** per persistence unit and share it across the application.
- Create a **new `EntityManager` per transaction/request**.
- Never share `EntityManager` between threads.
- In frameworks like **Spring**, `EntityManager` is usually injected and scoped to a transaction automatically.

---

👉 So the answer is:

- **EntityManager is lightweight and not shared.**
- **EntityManagerFactory is heavy and shared.**

Would you like me to also show you a **comparison table of EntityManager vs EntityManagerFactory vs Session vs SessionFactory** so you can see all four side by side?