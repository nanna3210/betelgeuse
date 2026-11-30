---
notion_page_id: 3f5db6aa-17a8-81d6-b4ed-e3bb6f03c66b
---
In **Spring Data JPA**, you _can_ use `EntityManager` directly — even though most of the time repositories already wrap it for you.

---

## **1️⃣ Injecting `EntityManager`**

You use `@PersistenceContext` instead of `@Autowired` because `EntityManager` is **not thread-safe** — Spring will give you a **proxy** that delegates to the right `EntityManager` for the current transaction.

```java
@Service
public class UserService {

    @PersistenceContext
    private EntityManager entityManager;

    public User getUser(Long id) {
        return entityManager.find(User.class, id);
    }

    public void saveUser(User user) {
        entityManager.persist(user);
    }
}
```

---

## **2️⃣ If you have multiple persistence units**

You must specify the **unit name** (from your `.persistenceUnit(...)` config or `persistence.xml`) so Spring knows which database to connect to.

```java
@Service
public class MySQLUserService {

    @PersistenceContext(unitName = "mysqlUnit")
    private EntityManager mysqlEntityManager;

    public void save(User user) {
        mysqlEntityManager.persist(user);
    }
}
```

```java
@Service
public class PostgresAuditService {

    @PersistenceContext(unitName = "postgresUnit")
    private EntityManager postgresEntityManager;

    public AuditLog getLog(Long id) {
        return postgresEntityManager.find(AuditLog.class, id);
    }
}
```

---

## **3️⃣ Why/When you’d use it**

- **Custom queries** not easily expressed with repository methods
    
- **Batch inserts/updates** for performance
    
- **Entity lifecycle control** (detach, merge, flush, clear)
    
- **Native SQL execution** via:
    
    ```java
    entityManager.createNativeQuery("SELECT * FROM users").getResultList();
    ```
    

---

## **4️⃣ Important points**

- **Don’t store** an `EntityManager` in a field for later — always let Spring inject it per use.
    
- Always run inside a **transaction** when persisting or updating, either:
    
    - Annotate the method with `@Transactional`
        
    - Or manually handle `EntityTransaction` if working outside Spring’s transaction management.
        

---

If you want, I can show you a **Spring Data JPA + multi-persistence-unit example** where `@PersistenceContext(unitName = "...")` injects the right `EntityManager` for each DB — it’s the cleaner way than manually wiring `EntityManagerFactory`. That would match exactly what you asked about earlier with MySQL and Postgres.