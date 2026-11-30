---
notion_page_id: 3f5db6aa-17a8-8192-b2f0-eb4a1a556b13
---
Yes ✅ — you absolutely can do this in **Spring Boot**:

```java
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.springframework.stereotype.Repository;

@Repository
public class PostDao {

    @PersistenceContext
    private EntityManager entityManager;

    public void save(Post post) {
        entityManager.persist(post);
    }
}
```

---

## 🔎 Why This Works

- In **Spring Boot**, the `EntityManagerFactory` bean is auto‑configured from your `application.properties`.
- Spring then creates a **managed `EntityManager` proxy** (called a `SharedEntityManager`).
- When you use `@PersistenceContext`, Spring injects that proxy into your class.
- You don’t need to manually create or close the `EntityManager` — Spring handles its lifecycle.

---

## ⚡ How It Fits in the Flow

1. You add DB properties in `application.properties`.
2. Spring Boot auto‑creates:
    - `DataSource`
    - `EntityManagerFactory`
    - `TransactionManager`
3. With `@PersistenceContext`, you get an `EntityManager` bean injected.
4. You can use it for custom queries, persisting entities, etc.
5. Transactions are handled automatically if you annotate methods with `@Transactional`.

---

## 🛠️ When to Use This

- If you want **fine‑grained control** over queries (e.g., JPQL, Criteria API).
- If you’re writing a **DAO class** manually.
- If you need something beyond what Spring Data JPA repositories (`JpaRepository`) give you.

👉 But in most modern Spring Boot projects, you’ll use **Spring Data JPA repositories** (`extends JpaRepository`) for standard CRUD, and only fall back to `@PersistenceContext EntityManager` when you need custom queries.

---

Would you like me to show you a **side‑by‑side example**:

- One using `JpaRepository` (the easy way),
- One using `@PersistenceContext EntityManager` (the manual way),  
    so you can see when each approach makes sense?