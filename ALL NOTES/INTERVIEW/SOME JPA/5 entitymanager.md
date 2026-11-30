---
notion_page_id: 3f5db6aa-17a8-815c-9942-e57bda39d93e
---
An **`EntityManager`** is the main **JPA interface** used to interact with the database for your entity objects.

You can think of it as the **"gateway"** between your Java objects and the underlying database table rows.

---

## **1️⃣ What it does**

With an `EntityManager`, you can:

- **Persist** new entities (`em.persist(...)`)
    
- **Find** entities by their ID (`em.find(...)`)
    
- **Update** entities (by modifying them inside a transaction)
    
- **Remove** entities (`em.remove(...)`)
    
- **Run JPQL/SQL queries** (`em.createQuery(...)`, `em.createNativeQuery(...)`)
    
- **Manage the persistence context** (the in-memory "cache" of managed entities)
    

---

## **2️⃣ Lifecycle in JPA**

- When you call `em.persist(entity)`, it **doesn’t immediately hit the DB** — it puts the entity in the **persistence context** (managed state).
    
- Changes are **flushed** to the database **when the transaction commits** or when you call `em.flush()` manually.
    
- The `EntityManager` is tied to a **persistence unit** (which defines which DB and entities it manages).
    

---

## **3️⃣ Example**

```java
EntityManager em = entityManagerFactory.createEntityManager();
EntityTransaction tx = em.getTransaction();

try {
    tx.begin();

    User user = new User();
    user.setName("Alice");
    em.persist(user); // Entity is now managed

    User foundUser = em.find(User.class, 1L); // Fetch from DB
    foundUser.setName("Updated Alice"); // Auto-updates at commit

    tx.commit(); // Changes flushed to DB
} catch (Exception e) {
    tx.rollback();
} finally {
    em.close(); // Important: close after use
}
```

---

## **4️⃣ Relationship to `EntityManagerFactory`**

- `EntityManagerFactory` = **big factory object**, heavyweight, created once per persistence unit.
    
- `EntityManager` = lightweight, short-lived, created per transaction or request.
    

You usually **don’t** create `EntityManager` manually in Spring — Spring injects it for you via `@PersistenceContext`, and it handles opening/closing.

---

## **5️⃣ In Spring Data JPA**

You rarely interact with `EntityManager` directly — the repositories do it for you.  
Example:

```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
}
```

This internally uses `EntityManager` to run `persist`, `find`, etc.

---

If you want, I can give you a **diagram showing how `EntityManager` sits between your entities, the persistence unit, and the database** so you can see exactly how it works inside JPA.