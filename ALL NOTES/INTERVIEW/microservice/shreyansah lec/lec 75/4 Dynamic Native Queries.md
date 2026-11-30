---
notion_page_id: 3f5db6aa-17a8-819f-8422-e988d5cc6d73
---
Perfect, Nanna! Let’s go **deep into Dynamic Native Queries** in Spring Data JPA. I’ll explain **what they are, why we need them, how to implement them, and all best practices** with examples.

---

# 🧩 1. What is a Dynamic Native Query?

- A **native query** is raw SQL executed against the database.
    
- A **dynamic native query** is **built at runtime**, depending on conditions or parameters.
    
- Use cases:
    
    - Optional filters (e.g., search by name, city, age).
        
    - Complex reports with variable conditions.
        
    - Queries that cannot be known at compile time.
        

---

# 🧩 2. Why not just `@Query`?

- `@Query` with `nativeQuery = true` is **static** — the SQL is fixed at compile time.
    
- For example:
    

```java
@Query(value = "SELECT * FROM customer WHERE city = :city", nativeQuery = true)
List<Customer> findByCity(@Param("city") String city);
```

✅ Works if `city` is always present.

❌ But if **city is optional** and sometimes you want to filter by `name` too, static query fails.

---

# 🧩 3. How to implement Dynamic Native Queries

There are **3 main approaches**:

---

## Approach A: Using `EntityManager` + StringBuilder / String concatenation

```java
@Autowired
private EntityManager em;

public List<Customer> searchCustomers(String name, String city, Integer minAge) {
    String sql = "SELECT * FROM customer WHERE 1=1";
    
    if (name != null) sql += " AND name LIKE :name";
    if (city != null) sql += " AND city = :city";
    if (minAge != null) sql += " AND age >= :minAge";
    
    Query query = em.createNativeQuery(sql, Customer.class);
    
    if (name != null) query.setParameter("name", "%" + name + "%");
    if (city != null) query.setParameter("city", city);
    if (minAge != null) query.setParameter("minAge", minAge);
    
    return query.getResultList();
}
```

✅ **Pros:** Flexible, simple.  
⚠️ **Cons:** Easy to make SQL injection mistakes if not careful. Always use **parameters**, not string concatenation for values.

---

## Approach B: Using `CriteriaBuilder` + `CriteriaQuery` + `Root`

- JPA **Criteria API** supports **dynamic queries**, but only **JPQL**, not native SQL.
    
- So for **native dynamic queries**, this is less common.
    

---

## Approach C: Spring Data JPA + `JpaSpecificationExecutor`

- Can build **dynamic WHERE clauses** in a **type-safe way**.
    
- Works with JPQL or Criteria API.
    
- But for **true native SQL**, we still often use `EntityManager`.
    

---

## Approach D: `Querydsl` for native queries

- `Querydsl` allows building dynamic queries with **type-safe SQL**.
    
- Advanced option for production apps.
    

---

# 🧩 4. Dynamic Native Query with DTO Mapping

If you want to select **partial fields**, map to **DTO**, and filter dynamically:

### Step 1: DTO

```java
public class CustomerDTO {
    private String name;
    private String email;

    public CustomerDTO(String name, String email) {
        this.name = name;
        this.email = email;
    }
    // getters
}
```

### Step 2: Repository / Service with `EntityManager`

```java
public List<CustomerDTO> searchCustomerDTO(String name, String city) {
    String sql = "SELECT name, email FROM customer WHERE 1=1";
    
    if (name != null) sql += " AND name LIKE :name";
    if (city != null) sql += " AND city = :city";
    
    Query query = em.createNativeQuery(sql);
    
    if (name != null) query.setParameter("name", "%" + name + "%");
    if (city != null) query.setParameter("city", city);
    
    List<Object[]> results = query.getResultList();
    
    return results.stream()
        .map(r -> new CustomerDTO((String) r[0], (String) r[1]))
        .collect(Collectors.toList());
}
```

✅ Returns **typed DTOs** directly.

---

# 🧩 5. Tips for Dynamic Native Queries

1. **Always use parameters** (`:param`) to prevent **SQL injection**.
    
2. **Avoid concatenating user input** directly into SQL.
    
3. Use **`1=1` trick** to simplify adding `AND` clauses dynamically.
    
4. **Partial fields / DTOs**: map `Object[]` → DTO or use `@SqlResultSetMapping` if needed.
    
5. For **complex queries** with optional filters, consider **Querydsl** or **Spring Data Specifications**.
    

---

# 🧩 6. Dynamic Named Native Query (Advanced)

You can define a **NamedNativeQuery**, then **modify parameters dynamically**:

```java
@NamedNativeQuery(
    name = "Customer.findDynamic",
    query = "SELECT * FROM customer WHERE (:name IS NULL OR name LIKE :name) AND (:city IS NULL OR city = :city)",
    resultClass = Customer.class
)
```

Usage:

```java
List<Customer> list = em.createNamedQuery("Customer.findDynamic", Customer.class)
                        .setParameter("name", name != null ? "%" + name + "%" : null)
                        .setParameter("city", city)
                        .getResultList();
```

✅ Handles optional filters dynamically in **SQL itself**.

---

# 🧩 7. Advantages of Dynamic Native Queries

- **Flexible filters** at runtime.
    
- Can return **partial fields** or **DTOs**.
    
- Can use **database-specific SQL functions**.
    
- Works well for **reporting** or **complex search pages**.
    

---

# 🧩 8. Disadvantages

- More **verbose** than derived queries.
    
- Less **type-safe** unless mapping carefully to DTOs.
    
- **Harder to maintain** than JPQL or Criteria API.
    
- Still requires **manual parameter binding** for safety.
    

---

💡 **Pro Tip:**

- For **dynamic filters on small tables**, dynamic native queries are fine.
    
- For **large-scale, complex filtering**, consider **Querydsl** or **Spring Data Specifications** — safer and cleaner.
    

---

If you want, I can make a **full working Spring Boot example** showing:

1. **Dynamic native query with multiple optional filters**
    
2. **Partial field DTO mapping**
    
3. **@SqlResultSetMapping + NamedNativeQuery dynamic approach**
    

This will be like a **production-ready search feature**.

Do you want me to do that?