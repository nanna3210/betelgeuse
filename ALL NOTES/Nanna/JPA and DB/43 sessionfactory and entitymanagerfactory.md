---
notion_page_id: 3f5db6aa-17a8-817d-9bd0-fc592c87ed55
---
In **pure Hibernate (without JPA)**, the `EntityManager` does **not** exist.

- Hibernate’s **native API** is built around `Session` and `SessionFactory`.
- The `EntityManager` and `EntityManagerFactory` are **JPA-standard interfaces**, introduced by the Java Persistence API to unify ORM across vendors (Hibernate, EclipseLink, OpenJPA, etc.).
- Hibernate can act as a **JPA provider**, which means it implements the JPA specification. In that case, Hibernate provides an `EntityManager` under the hood, but it’s really a wrapper around Hibernate’s own `Session`.

---

## 🔎 Breakdown

- **Pure Hibernate (native API)**
    
    - You use `SessionFactory` → `Session`.
    - Example:
        
        ```java
        SessionFactory sessionFactory = new Configuration().configure().buildSessionFactory();
        Session session = sessionFactory.openSession();
        session.beginTransaction();
        session.save(new User("Alice"));
        session.getTransaction().commit();
        session.close();
        ```
        
- **Hibernate as JPA Provider**
    
    - You use `EntityManagerFactory` → `EntityManager`.
    - Internally, Hibernate maps `EntityManager` calls to its own `Session` API.
    - Example:
        
        ```java
        EntityManagerFactory emf = Persistence.createEntityManagerFactory("myPU");
        EntityManager em = emf.createEntityManager();
        em.getTransaction().begin();
        em.persist(new User("Bob"));
        em.getTransaction().commit();
        em.close();
        ```
        

---

## 🏭 Industry Note

- If you’re writing **Hibernate-only applications**, you stick with `SessionFactory`/`Session`.
- If you want **portability across JPA providers**, you use `EntityManagerFactory`/`EntityManager`.
- In practice, many teams use JPA (`EntityManager`) with Hibernate underneath, because it gives flexibility to switch providers while still leveraging Hibernate’s advanced features if needed.

---

👉 So the answer is: **No, `EntityManager` doesn’t exist in pure Hibernate. It only appears when Hibernate is used as a JPA provider, where it wraps Hibernate’s native `Session`.**

Would you like me to show you a **side-by-side mapping table** of `EntityManager` methods vs `Session` methods (so you can see how they correspond internally)?

Alright, let’s go deeper into the **relationship between Hibernate’s `Session`/`SessionFactory` and JPA’s `EntityManager`/`EntityManagerFactory`**, because this is one of those areas where people often get confused.

---

## 1. **Pure Hibernate vs JPA**

- **Pure Hibernate**:
    
    - Hibernate started as its own ORM framework before JPA even existed.
    - Its native API revolves around `SessionFactory` (bootstrap) and `Session` (unit of work).
    - If you use Hibernate directly, you never touch `EntityManager`.
- **JPA (Java Persistence API)**:
    
    - Introduced later as a standard specification to unify ORM across vendors.
    - Defines `EntityManagerFactory` and `EntityManager` as the standard API.
    - Hibernate implements JPA, so when you use JPA with Hibernate, Hibernate provides an `EntityManager` under the hood.

---

## 2. **How They Map Internally**

Hibernate essentially **adapts its native API to JPA**:

|JPA Interface|Hibernate Equivalent|Notes|
|---|---|---|
|`EntityManagerFactory`|`SessionFactory`|Both are heavyweight, thread-safe factories created once per app.|
|`EntityManager`|`Session`|Both represent a single persistence context (unit of work).|
|`em.persist(entity)`|`session.save(entity)`|Persist a new entity.|
|`em.merge(entity)`|`session.update(entity)`|Update an existing entity.|
|`em.remove(entity)`|`session.delete(entity)`|Delete an entity.|
|`em.find(Entity.class, id)`|`session.get(Entity.class, id)`|Retrieve by primary key.|
|`em.createQuery("JPQL...")`|`session.createQuery("HQL...")`|JPQL vs HQL (very similar).|

So when you call `EntityManager` methods in JPA with Hibernate as the provider, Hibernate internally delegates to its `Session`.

---

## 3. **Conceptual Flow**

```mermaid
flowchart TD
    A[Application Startup] --> B[EntityManagerFactory (JPA)]
    B -->|Hibernate Provider| C[SessionFactory (Hibernate)]
    C --> D[EntityManager (JPA)]
    D -->|Delegates to| E[Session (Hibernate)]
    E --> F[Database Operations]
```

---

## 4. **Why This Matters**

- If you’re writing **Hibernate-only code**, you use `SessionFactory`/`Session`.
- If you want **portable code across JPA providers**, you use `EntityManagerFactory`/`EntityManager`.
- In practice, many teams use JPA (`EntityManager`) for portability, but still rely on Hibernate-specific features when needed (like batch fetching, natural IDs, second-level cache tuning).

---

## 5. **Real-Life Example**

Imagine you’re building a microservice:

- If you use **pure Hibernate**, you might write:
    
    ```java
    Session session = sessionFactory.openSession();
    session.beginTransaction();
    session.save(new Order("Laptop"));
    session.getTransaction().commit();
    session.close();
    ```
    
- If you use **JPA with Hibernate as provider**:
    
    ```java
    EntityManager em = emf.createEntityManager();
    em.getTransaction().begin();
    em.persist(new Order("Laptop"));
    em.getTransaction().commit();
    em.close();
    ```
    

Both do the same thing, but the second one is portable — you could swap Hibernate for EclipseLink without changing your code (at least in theory).

---

## 6. **Best Practice**

- Use **JPA (`EntityManager`)** if you want standard, portable code.
- Use **Hibernate (`Session`)** if you need advanced Hibernate-specific features.
- In Spring Boot, you usually interact with `EntityManager` indirectly via `JpaRepository`, but Hibernate is still the engine underneath.

---

👉 So to answer your original question more fully:

- **No, `EntityManager` doesn’t exist in pure Hibernate.**
- It only exists when Hibernate is used as a **JPA provider**, where it’s essentially a wrapper around Hibernate’s `Session`.

Would you like me to show you a **side-by-side annotated code example** where the same operation is done once with `Session` and once with `EntityManager`, so you can see the exact parallels in action?