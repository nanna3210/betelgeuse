---
notion_page_id: 3f5db6aa-17a8-8197-8b81-faf6e105ba1b
---
Ah — I see where the confusion is coming from.  
Let’s unpack this carefully.

---

### **What `@Repository` Actually Does for Exceptions**

When you annotate a DAO (data access) class with `@Repository`, Spring:

1. Marks it as a **candidate for component scanning** (so it becomes a Spring bean).
    
2. Activates **exception translation** via `PersistenceExceptionTranslationPostProcessor`.
    
3. Wraps vendor-specific persistence exceptions (like `SQLException`, `HibernateException`) into **Spring’s `DataAccessException` hierarchy**.
    

---

### **Why You See Exceptions Like `QueryTimeoutException` or `DuplicateKeyException`**

These are **subclasses** of `DataAccessException`.  
Spring translates database-specific exceptions into these **granular** runtime exceptions so that you can catch them **without caring about the underlying DB vendor**.

**Example mapping:**

|DB Exception (Vendor)|Spring Exception (Translated)|
|---|---|
|`java.sql.SQLTimeoutException`|`QueryTimeoutException`|
|MySQL: `com.mysql.jdbc.exceptions.jdbc4.MySQLIntegrityConstraintViolationException`|`DuplicateKeyException`|
|Oracle: `ORA-00001 unique constraint`|`DuplicateKeyException`|

---

**Example:**

```java
@Repository
public class UserRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public void insertUser(User user) {
        jdbcTemplate.update(
            "INSERT INTO users (id, name) VALUES (?, ?)",
            user.getId(), user.getName()
        );
    }
}
```

If the insert violates a **primary key constraint**, Spring throws:

```plaintext
org.springframework.dao.DuplicateKeyException
```

instead of a raw MySQL/Oracle/SQL exception.

---

### **So the truth is**

- `@Repository` **does give you access to more granular exception types** like `QueryTimeoutException`, `DuplicateKeyException`, `DataIntegrityViolationException`, etc.
    
- But these aren’t “magically handled” — you still need to **catch them yourself** if you want custom behavior.
    
- Without `@Repository`, you’d just get the raw vendor exception (less portable and more messy).
    

---

If you want, I can give you a **full list of Spring’s `DataAccessException` subclasses** so you see all the granular exceptions you can catch when using `@Repository`.  
That list is quite handy for writing robust DAO code.