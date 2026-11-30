---
notion_page_id: 3f5db6aa-17a8-81bb-85d1-d4ea882cc83b
---
Perfect — let’s look at a **side‑by‑side demo** so you can see how `@PersistenceContext` and `@Autowired` behave when injecting an `EntityManager` in **Spring Boot**.

---

## 📝 Example Entity

```java
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;

@Entity
public class Post {
    @Id
    @GeneratedValue
    private Long id;
    private String title;

    // getters and setters
}
```

---

## 🏛️ Using `@PersistenceContext`

```java
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class PostDaoWithPersistenceContext {

    @PersistenceContext
    private EntityManager entityManager;

    @Transactional
    public void save(Post post) {
        entityManager.persist(post);
    }
}
```

- Here, Spring injects a **`SharedEntityManager` proxy**.
- It’s transaction‑aware and thread‑safe.
- This is the **JPA‑standard way**.

---

## 🌱 Using `@Autowired`

```java
import jakarta.persistence.EntityManager;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class PostDaoWithAutowired {

    @Autowired
    private EntityManager entityManager;

    @Transactional
    public void save(Post post) {
        entityManager.persist(post);
    }
}
```

- This also works in Spring Boot because Spring wires the same proxy bean.
- But it’s **Spring‑specific**, not JPA‑standard.
- You lose the ability to configure scope (`TRANSACTION` vs `EXTENDED`) that `@PersistenceContext` supports.

---

## 📊 Side‑by‑Side Comparison

|Aspect|`@PersistenceContext`|`@Autowired`|
|---|---|---|
|Origin|JPA standard|Spring DI|
|What gets injected|`SharedEntityManager` proxy|Same proxy (works)|
|Transaction awareness|✅ Yes|✅ Yes|
|Scope options|✅ TRANSACTION / EXTENDED|❌ Not available|
|Best practice|✅ Recommended|⚠️ Works, but less idiomatic|

---

## ✅ Key Takeaway

- In **Spring Boot**, both annotations inject the same proxy, so both work.
- **Best practice**: use `@PersistenceContext` for `EntityManager` because it’s the JPA‑standard and makes your intent clearer.
- Use `@Autowired` for normal Spring beans (services, repositories), but stick to `@PersistenceContext` for `EntityManager`.

---

👉 Next step: I can show you how this fits into a **full Spring Boot flow** with `application.properties`, `Post` entity, and a `PostRepository` using Spring Data JPA. That way you’ll see how `EntityManager` injection compares to the easier `JpaRepository` approach. Would you like me to build that example?