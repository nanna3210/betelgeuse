---
notion_page_id: 3f5db6aa-17a8-8142-9d72-d6045512bed8
---
Perfect, Nanna! Let’s do a **step-by-step tutorial on Named Queries in JPA/Spring Data JPA**. I’ll cover **what they are, how to define, use, and best practices**, with examples.

---

## 🧩 1. What is a Named Query?

- A **Named Query** is a **predefined JPQL or SQL query** with a name.
    
- Defined **once**, can be **reused anywhere**.
    
- Improves **readability, maintainability**, and sometimes **performance**, because the query can be **precompiled** at startup.
    

---

## 🧩 2. Where to define Named Queries

### Option A: On the Entity using `@NamedQuery`

```java
@Entity
@NamedQuery(
    name = "Customer.findByEmail",
    query = "SELECT c FROM Customer c WHERE c.email = :email"
)
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
}
```

- `name` → unique identifier for the query.
    
- `query` → JPQL query string.
    
- Parameters use **named parameters** (`:email`).
    

---

### Option B: Multiple Named Queries

```java
@Entity
@NamedQueries({
    @NamedQuery(
        name = "Customer.findByEmail",
        query = "SELECT c FROM Customer c WHERE c.email = :email"
    ),
    @NamedQuery(
        name = "Customer.findByCity",
        query = "SELECT c FROM Customer c WHERE c.city = :city"
    )
})
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
    private String city;
}
```

---

### Option C: Using `orm.xml` (optional)

- Can define named queries **outside the entity**, in XML mapping.
    
- Useful if you want **entity class clean**, but less common in Spring Boot.
    

---

## 🧩 3. Using Named Queries in Spring Data JPA

### Option A: Method-based repository

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    @Query(name = "Customer.findByEmail")
    Optional<Customer> findByEmail(@Param("email") String email);
}
```

- `name` → matches the `@NamedQuery` name.
    
- Spring automatically finds and executes it.
    

---

### Option B: Using `EntityManager`

```java
@Autowired
private EntityManager em;

public Customer getCustomerByEmail(String email) {
    return em.createNamedQuery("Customer.findByEmail", Customer.class)
             .setParameter("email", email)
             .getSingleResult();
}
```

---

## 🧩 4. Named Native Query

- You can also define **native SQL queries** using `@NamedNativeQuery`.
    

```java
@Entity
@NamedNativeQuery(
    name = "Customer.findByEmailNative",
    query = "SELECT * FROM customer WHERE email = :email",
    resultClass = Customer.class
)
public class Customer {
}
```

Usage in `EntityManager`:

```java
Customer c = em.createNamedQuery("Customer.findByEmailNative", Customer.class)
               .setParameter("email", "nanna@example.com")
               .getSingleResult();
```

---

## 🧩 5. Parameters

- Named queries use **named parameters**: `:paramName`.
    
- Can also use **positional parameters**: `?1`, `?2`.
    
- Example:
    

```java
@NamedQuery(
    name = "Customer.findByEmailAndCity",
    query = "SELECT c FROM Customer c WHERE c.email = :email AND c.city = :city"
)
```

Usage:

```java
Customer c = em.createNamedQuery("Customer.findByEmailAndCity", Customer.class)
               .setParameter("email", "nanna@example.com")
               .setParameter("city", "Odisha")
               .getSingleResult();
```

---

## 🧩 6. Advantages of Named Queries

1. **Centralized management** → easier to maintain.
    
2. **Reusable** → can be called from multiple repositories/services.
    
3. **Precompiled at startup** → slight performance benefit over dynamic queries.
    
4. Works well for **complex queries**.
    

---

## 🧩 7. Disadvantages / Considerations

1. Not very flexible → parameters can be passed, but query itself is fixed.
    
2. Changing a query requires **recompilation or redeployment**.
    
3. Harder to read for small/simple queries — sometimes derived queries are easier.
    

---

## 🧩 8. Example: Full Usage

### Entity:

```java
@Entity
@NamedQuery(
    name = "Customer.findByEmail",
    query = "SELECT c FROM Customer c WHERE c.email = :email"
)
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
}
```

### Repository:

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    @Query(name = "Customer.findByEmail")
    Optional<Customer> findByEmail(@Param("email") String email);
}
```

### Service:

```java
@Service
public class CustomerService {

    @Autowired
    private CustomerRepository repo;

    public Customer getByEmail(String email) {
        return repo.findByEmail(email).orElse(null);
    }
}
```

---

✅ **Tip:** For complex queries with joins and multiple parameters, Named Queries help you **avoid long strings inside repository methods**.

---

If you want, I can make a **cheat sheet comparing**:

- **Derived queries**
    
- **JPQL queries**
    
- **Named queries**
    
- **Native queries**
    

With examples, pros, and cons — so you can decide quickly which to use in a project.

Do you want me to do that?