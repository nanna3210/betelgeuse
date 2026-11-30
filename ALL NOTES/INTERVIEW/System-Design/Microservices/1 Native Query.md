---
notion_page_id: 3f5db6aa-17a8-814e-8087-c4de3fab5f17
---
Perfect, Nanna! Let’s go step by step to understand **Native Queries in Spring Data JPA** — what they are, how to implement them, and best practices. I’ll also include examples for both **repository method** and **EntityManager usage**.

---

## 🧩 1. What is a Native Query?

- A **native query** is a **raw SQL query** executed directly on the database.
    
- Unlike JPQL, it is **database-specific**, meaning you can use all DB-specific functions and syntax.
    
- Use it when JPQL **cannot express complex queries** or you need **optimized SQL**.
    

---

## 🧩 2. How to define Native Queries in Spring Data JPA

### Option A: Using `@Query` with `nativeQuery = true`

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    @Query(value = "SELECT * FROM customer WHERE email = :email", nativeQuery = true)
    Customer findByEmailNative(@Param("email") String email);

    @Modifying
    @Transactional
    @Query(value = "UPDATE customer SET name = :name WHERE id = :id", nativeQuery = true)
    int updateCustomerName(@Param("id") Long id, @Param("name") String name);
}
```

**Notes:**

- `nativeQuery = true` → tells Spring it’s a raw SQL query.
    
- `@Modifying` → needed for update/delete queries.
    
- `@Transactional` → needed for update/delete.
    

---

### Option B: Using `@NamedNativeQuery` on the Entity

```java
@Entity
@NamedNativeQuery(
    name = "Customer.findByEmailNative",
    query = "SELECT * FROM customer WHERE email = :email",
    resultClass = Customer.class
)
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
}
```

Usage in `EntityManager`:

```java
@Autowired
private EntityManager em;

Customer customer = em.createNamedQuery("Customer.findByEmailNative", Customer.class)
                      .setParameter("email", "nanna@example.com")
                      .getSingleResult();
```

---

## 🧩 3. Update / Delete with Native Query

```java
@Modifying
@Transactional
@Query(value = "DELETE FROM customer WHERE id = :id", nativeQuery = true)
int deleteByIdNative(@Param("id") Long id);
```

- Returns number of rows affected.
    
- Must be executed in a **transaction**.
    

---

## 🧩 4. Using Projections with Native Queries

If you don’t want full entity mapping, you can return **DTOs**:

### Step 1: DTO

```java
public class CustomerInfoDTO {
    private String name;
    private String email;

    public CustomerInfoDTO(String name, String email) {
        this.name = name;
        this.email = email;
    }
    // getters
}
```

### Step 2: Repository

```java
@Query(value = "SELECT name, email FROM customer WHERE city = :city", nativeQuery = true)
List<Object[]> findCustomerInfoByCity(@Param("city") String city);
```

### Step 3: Convert to DTO

```java
List<Object[]> results = repo.findCustomerInfoByCity("Odisha");
List<CustomerInfoDTO> dtoList = results.stream()
    .map(r -> new CustomerInfoDTO((String) r[0], (String) r[1]))
    .collect(Collectors.toList());
```

---

### Option: Native Query + Interface Projection

```java
public interface CustomerProjection {
    String getName();
    String getEmail();
}

@Query(value = "SELECT name, email FROM customer WHERE city = :city", nativeQuery = true)
List<CustomerProjection> findCustomerProjectionByCity(@Param("city") String city);
```

- Spring automatically maps columns to interface methods.
    

---

## 🧩 5. Advantages of Native Queries

- Use **DB-specific features** (window functions, `LIMIT`, `GROUP_CONCAT`, etc.).
    
- Can be **faster** than JPQL for complex queries.
    
- Can return **partial columns** without creating entity objects.
    

---

## 🧩 6. Disadvantages / Caveats

- Database-dependent → less portable.
    
- **Not checked at compile-time** → wrong SQL fails at runtime.
    
- Mapping results to entities or DTOs requires care (`resultClass` or projections).
    

---

## 🧩 7. Full Example: Native Query in Repository

```java
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    // Fetch customer by email
    @Query(value = "SELECT * FROM customer WHERE email = :email", nativeQuery = true)
    Customer findByEmailNative(@Param("email") String email);

    // Update customer name
    @Modifying
    @Transactional
    @Query(value = "UPDATE customer SET name = :name WHERE id = :id", nativeQuery = true)
    int updateCustomerName(@Param("id") Long id, @Param("name") String name);

    // Delete customer
    @Modifying
    @Transactional
    @Query(value = "DELETE FROM customer WHERE id = :id", nativeQuery = true)
    int deleteByIdNative(@Param("id") Long id);
}
```

---

### ⚡ Summary

|Feature|JPQL|Native Query|
|---|---|---|
|Query Language|JPQL/HQL|Raw SQL|
|Database-dependent|No|Yes|
|Supports Entity Mapping|Yes|Yes (with `resultClass`)|
|Supports DTOs|Yes|Yes (Object[] or projection)|
|Precompile|No|Can be named query|

---

💡 **Pro Tip:**

- Use **JPQL** for portability and safety.
    
- Use **native queries** only when JPQL cannot handle your use-case or you need **optimized SQL**.
    

---

If you want, I can create a **demo Spring Boot project** showing:

1. Repository with **JPQL query**
    
2. Repository with **Native query**
    
3. Returning **entity**, **DTO**, and **interface projection**
    

This way you can test all types in one place.

Do you want me to do that?