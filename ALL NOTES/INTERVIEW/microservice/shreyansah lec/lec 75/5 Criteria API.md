---
notion_page_id: 3f5db6aa-17a8-810d-a154-c74f3f24f5ed
---
Excellent question, Nanna 👏 — this one is super important for mastering **enterprise-level JPA**. Let’s go step-by-step into the **JPA Criteria API** — what it is, why it was introduced, how it works, and how to use it effectively with full examples.

---

## 🧩 1. Why JPA Criteria API Came

Before the **Criteria API**, we had only two ways to query in JPA:

1. **JPQL (Java Persistence Query Language)** – object-oriented version of SQL
    
    ```java
    @Query("SELECT c FROM Customer c WHERE c.city = :city")
    List<Customer> findByCity(String city);
    ```
    
    ✅ Clean but **static** (query is fixed at compile time).
    
2. **Native SQL** – raw SQL directly on the database
    
    ```java
    @Query(value = "SELECT * FROM customer WHERE city = :city", nativeQuery = true)
    List<Customer> findByCity(String city);
    ```
    
    ✅ Powerful but **not type-safe** and **DB-dependent**.
    

So the **problem** was:

- JPQL → compile-time fixed, not dynamic.
    
- Native SQL → not type-safe, hard to maintain.
    

👉 **Solution:** Introduce a **type-safe**, **dynamic**, **object-based query builder**:

### ✅ **JPA Criteria API (since JPA 2.0)**

---

## 🧩 2. What is JPA Criteria API?

It’s a **Java API** that lets you build JPQL queries dynamically using **Java objects**, **metamodels**, and **builders**.

You build queries **programmatically** (using objects) rather than writing strings.

---

### Example:

**JPQL:**

```java
SELECT c FROM Customer c WHERE c.city = 'Bhubaneswar'
```

**Criteria API equivalent:**

```java
CriteriaBuilder cb = em.getCriteriaBuilder();
CriteriaQuery<Customer> query = cb.createQuery(Customer.class);
Root<Customer> root = query.from(Customer.class);
query.select(root).where(cb.equal(root.get("city"), "Bhubaneswar"));

List<Customer> results = em.createQuery(query).getResultList();
```

---

## 🧩 3. Key Components of Criteria API

|Component|Purpose|
|---|---|
|`CriteriaBuilder`|Entry point for building queries. (Like a query factory)|
|`CriteriaQuery`|Represents the query object (like SELECT … FROM …).|
|`Root<T>`|Represents an entity in the FROM clause.|
|`Predicate`|Represents WHERE conditions.|
|`Expression`|Represents column values or computed expressions.|
|`TypedQuery`|Executes the built query.|

---

## 🧩 4. Full Example — Step-by-Step

Let’s use an entity:

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
    private String city;
    private Integer age;
}
```

### ✅ Example: Dynamic search query

```java
@Autowired
private EntityManager em;

public List<Customer> searchCustomers(String name, String city, Integer minAge) {
    CriteriaBuilder cb = em.getCriteriaBuilder();
    CriteriaQuery<Customer> query = cb.createQuery(Customer.class);
    Root<Customer> root = query.from(Customer.class);

    List<Predicate> predicates = new ArrayList<>();

    if (name != null) {
        predicates.add(cb.like(root.get("name"), "%" + name + "%"));
    }
    if (city != null) {
        predicates.add(cb.equal(root.get("city"), city));
    }
    if (minAge != null) {
        predicates.add(cb.greaterThanOrEqualTo(root.get("age"), minAge));
    }

    query.select(root).where(cb.and(predicates.toArray(new Predicate[0])));

    return em.createQuery(query).getResultList();
}
```

✅ **Dynamic:** The query changes based on which parameters are present.  
✅ **Type-safe:** You can’t reference non-existing fields — compiler catches it.

---

## 🧩 5. Sorting and Pagination

```java
public List<Customer> getCustomersSortedAndPaged(String city, int page, int size) {
    CriteriaBuilder cb = em.getCriteriaBuilder();
    CriteriaQuery<Customer> cq = cb.createQuery(Customer.class);
    Root<Customer> root = cq.from(Customer.class);

    cq.select(root)
      .where(cb.equal(root.get("city"), city))
      .orderBy(cb.asc(root.get("name"))); // sorting

    TypedQuery<Customer> query = em.createQuery(cq);
    query.setFirstResult(page * size); // offset
    query.setMaxResults(size);         // limit

    return query.getResultList();
}
```

---

## 🧩 6. Using Aggregations (COUNT, SUM, AVG)

```java
public Long countCustomersByCity(String city) {
    CriteriaBuilder cb = em.getCriteriaBuilder();
    CriteriaQuery<Long> cq = cb.createQuery(Long.class);
    Root<Customer> root = cq.from(Customer.class);

    cq.select(cb.count(root)).where(cb.equal(root.get("city"), city));

    return em.createQuery(cq).getSingleResult();
}
```

---

## 🧩 7. Joins Example

```java
@Entity
public class Order {
    @Id
    private Long id;

    @ManyToOne
    private Customer customer;

    private Double amount;
}
```

Now query all customers with orders > 5000:

```java
CriteriaBuilder cb = em.getCriteriaBuilder();
CriteriaQuery<Customer> cq = cb.createQuery(Customer.class);
Root<Order> orderRoot = cq.from(Order.class);
Join<Order, Customer> customerJoin = orderRoot.join("customer");

cq.select(customerJoin)
  .where(cb.greaterThan(orderRoot.get("amount"), 5000.0));

List<Customer> customers = em.createQuery(cq).getResultList();
```

---

## 🧩 8. DTO Projection (Selecting Specific Fields)

```java
public List<CustomerDTO> getCustomerNames() {
    CriteriaBuilder cb = em.getCriteriaBuilder();
    CriteriaQuery<CustomerDTO> cq = cb.createQuery(CustomerDTO.class);
    Root<Customer> root = cq.from(Customer.class);

    cq.select(cb.construct(CustomerDTO.class, root.get("name"), root.get("city")));

    return em.createQuery(cq).getResultList();
}
```

✅ Automatically maps columns to constructor parameters.

---

## 🧩 9. Advantages of Criteria API

|Advantage|Explanation|
|---|---|
|✅ **Type-safe**|Field names validated at compile-time (no typos).|
|✅ **Dynamic queries**|Can build queries at runtime based on conditions.|
|✅ **No SQL injection**|Always uses parameter binding.|
|✅ **Database independent**|Works with any database (unlike native queries).|
|✅ **Supports joins, aggregation, subqueries**|Complete SQL-level flexibility.|

---

## 🧩 10. Disadvantages of Criteria API

|Disadvantage|Explanation|
|---|---|
|❌ **Verbose**|Queries become long and less readable.|
|❌ **Complex for beginners**|Hard to visualize compared to SQL/JPQL.|
|❌ **Not ideal for simple queries**|Better to use `@Query` or derived queries.|
|❌ **Harder debugging**|Dynamically generated SQL not easily visible.|

---

## 🧩 11. When to Use Criteria API

✅ **Use it when:**

- You need **dynamic filtering** (search screens, reports, dashboards).
    
- You want **type safety**.
    
- You need **complex joins or subqueries** built at runtime.
    

❌ **Avoid it when:**

- Your query is simple and static — just use JPQL or a derived query.
    

---

## 🧩 12. Alternatives

|Option|When to Use|
|---|---|
|**JPQL / @Query**|Static, simple queries|
|**Criteria API**|Dynamic, type-safe, programmatic|
|**QueryDSL**|Even more readable and type-safe DSL for Criteria|
|**Native SQL**|When you must use database-specific features|

---

## 🧩 13. Real-World Usage Tip

In modern enterprise Spring Boot apps:

- People often **wrap Criteria API** using **Specifications** (`JpaSpecificationExecutor`) for **cleaner reusability**.
    

Example:

```java
public interface CustomerRepository extends JpaRepository<Customer, Long>, JpaSpecificationExecutor<Customer> {}
```

Then define specifications:

```java
Specification<Customer> hasCity(String city) = 
    (root, query, cb) -> cb.equal(root.get("city"), city);
```

Combine dynamically:

```java
customerRepository.findAll(where(hasCity("Bhubaneswar")).and(hasAgeGreaterThan(25)));
```

✅ Cleaner and reusable dynamic Criteria logic.

---

Would you like me to show how to **use Criteria API with `JpaSpecificationExecutor`** (Spring’s cleaner version of dynamic Criteria queries)?  
It’s the most **elegant and production-friendly** way to use Criteria in Spring Boot.