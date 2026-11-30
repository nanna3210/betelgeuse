---
notion_page_id: 3f5db6aa-17a8-81fd-a865-d880ee2afa6b
---
Ah! You’re asking about **`@MappedSuperclass`** in **JPA (Java Persistence API)**. Let’s break it down carefully.

---

## 1️⃣ What is `@MappedSuperclass`?

`@MappedSuperclass` is an annotation in JPA used to define a **base class** whose properties **can be inherited by entity classes**, but **it itself is not a table** in the database.

- It’s **not an entity**, so you **cannot query it directly**.
    
- It allows **code reuse** for common fields like `id`, `createdAt`, `updatedAt`.
    

---

## 2️⃣ How It Works

When you annotate a class with `@MappedSuperclass`, its fields are **mapped to the database columns of the child entities**.

Example:

```java
import jakarta.persistence.*;
import java.time.LocalDateTime;

@MappedSuperclass
public abstract class BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    // getters and setters
}
```

---

## 3️⃣ Using `@MappedSuperclass` in an Entity

```java
import jakarta.persistence.Entity;

@Entity
public class User extends BaseEntity {

    private String name;
    private String email;

    // getters and setters
}
```

**What happens in the database:**  
The `User` table will have columns:  
`id`, `createdAt`, `updatedAt`, `name`, `email`

Notice: **`BaseEntity` has no table of its own.**

---

## 4️⃣ Benefits / Use Cases

1. **Code Reuse:** Avoid repeating common fields in every entity (`id`, timestamps, audit info).
    
2. **Consistency:** Centralized handling for fields like `createdAt` and `updatedAt`.
    
3. **Maintainability:** If you want to add a common field, just add it in the `@MappedSuperclass`.
    

---

## 5️⃣ Important Points

- `@MappedSuperclass` **cannot be queried directly** with JPQL or Criteria API.
    
- Relationships (`@OneToMany`, `@ManyToOne`) **can be inherited**.
    
- If you want the superclass **to be a table itself**, you’d use **`@Inheritance`** instead.
    

---

💡 **TL;DR:**  
`@MappedSuperclass` = “I’m not a table, but my fields should appear in all child tables.”

---

If you want, I can also draw a **small diagram showing how `@MappedSuperclass` fields appear in child entity tables** — it makes it super easy to visualize.

Do you want me to make that diagram?