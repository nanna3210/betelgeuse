---
notion_page_id: 3f5db6aa-17a8-81c9-be35-d7fb41ecdb32
---
In Hibernate, you don’t write `SELECT * FROM users` directly like in SQL — instead you use **HQL (Hibernate Query Language)**, which is object‑oriented and works with **entity names and properties**, not table names and columns.

---

## 🔎 Equivalent HQL for `SELECT * FROM users`

Assume you have an entity class:

```java
@Entity
@Table(name = "users")
public class User {
    @Id
    private Long id;
    private String name;
    private String email;
    // getters/setters
}
```

### HQL Query

```java
Query query = session.createQuery("FROM User", User.class);
List<User> users = query.list();
```

- `"FROM User"` → means “select all rows from the `User` entity.”
- Hibernate translates this into SQL:
    
    ```sql
    SELECT * FROM users;
    ```
    
- The result is a list of `User` objects, not raw rows.

---

## ⚡ Variations

- With alias:
    
    ```java
    Query query = session.createQuery("FROM User u", User.class);
    List<User> users = query.list();
    ```
    
- With condition:
    
    ```java
    Query query = session.createQuery("FROM User u WHERE u.email = :email", User.class);
    query.setParameter("email", "alice@example.com");
    User user = query.uniqueResult();
    ```
    

---

## ✅ Key Difference from SQL

- **SQL**: Works with tables and columns (`SELECT * FROM users`).
- **HQL**: Works with entities and fields (`FROM User`).
- Hibernate automatically maps entity fields to table columns and generates the SQL under the hood.

---

👉 So the HQL equivalent of `SELECT * FROM users` is simply:

```java
FROM User
```

Would you like me to also show you the **JPQL equivalent** (since JPA uses JPQL, which is almost identical to HQL), so you can see how it looks in a Spring Data JPA repository?