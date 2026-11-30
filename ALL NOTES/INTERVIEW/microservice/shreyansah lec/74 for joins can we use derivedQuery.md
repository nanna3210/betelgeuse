---
notion_page_id: 3f5db6aa-17a8-8178-b369-e84e6683c9ea
---
Excellent question, Nanna — and very important one! 👏

Let’s break this down clearly:

---

## 🧩 Short Answer

👉 **No**, **Spring Data JPA’s derived query methods (`findBy...`) cannot directly define JOINs**.  
However — there are **indirect ways** you can make derived queries perform joins **automatically**, depending on how your **entity relationships** are mapped.

Let’s explain both **what you can** and **cannot** do.

---

## ✅ 1. What you _can_ do (automatic joins via entity relationships)

If your JPA entities are properly related (`@OneToMany`, `@ManyToOne`, `@OneToOne`, etc.),  
then **Spring Data JPA automatically generates joins under the hood** — even in derived queries.

---

### Example 1: `@ManyToOne` join (common case)

```java
@Entity
public class Order {
    @Id
    private Long id;

    private Double amount;

    @ManyToOne
    private Customer customer;
}

@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
}
```

**Repository derived query:**

```java
public interface OrderRepository extends JpaRepository<Order, Long> {
    List<Order> findByCustomerName(String name);
}
```

🧠 **How this works:**

- `customer` is a relationship field.
    
- `name` is a field of `Customer`.
    
- `findByCustomerName` tells Spring to _navigate the relationship_.
    

🔍 **JPQL Generated Internally:**

```sql
SELECT o FROM Order o
JOIN o.customer c
WHERE c.name = :name
```

💡 You didn’t write a join — JPA created it automatically based on the mapping.

---

### Example 2: Nested property navigation

You can go as deep as you want:

```java
List<Order> findByCustomerAddressCity(String city);
```

If `Customer` has an `Address` entity and that has a `city` field,  
Spring Data JPA will create **multiple joins automatically**.

Generated JPQL:

```sql
SELECT o FROM Order o
JOIN o.customer c
JOIN c.address a
WHERE a.city = :city
```

---

## 🚫 2. What you _cannot_ do (manual or cross-entity joins)

You **cannot** use derived queries for:

- Joining **two unrelated entities** (no mapped relationship).
    
- Performing **custom JOIN conditions**.
    
- Using **LEFT JOIN**, **RIGHT JOIN**, or **FETCH JOIN** explicitly.
    

❌ Example (invalid):

```java
List<Order> findByCustomerIdAndProductName(Long customerId, String productName);
```

— unless `Order` has a relationship to `Product`, this will fail.

---

## 🧰 3. What to use _instead_ (when you need custom joins)

When you need manual or complex joins, use one of the following:

### a. `@Query` (JPQL)

```java
@Query("""
    SELECT o FROM Order o
    JOIN o.customer c
    JOIN o.product p
    WHERE c.id = :customerId AND p.name = :productName
""")
List<Order> findOrdersByCustomerAndProduct(
    @Param("customerId") Long customerId,
    @Param("productName") String productName
);
```

### b. `@Query(nativeQuery = true)`

If you need SQL-level control:

```java
@Query(
  value = "SELECT * FROM orders o JOIN customer c ON o.customer_id = c.id WHERE c.name = :name",
  nativeQuery = true
)
List<Order> findOrdersByCustomerName(@Param("name") String name);
```

### c. Specification / Criteria API (for dynamic joins)

For highly dynamic queries:

```java
Specification<Order> spec = (root, query, cb) -> {
    Join<Order, Customer> customer = root.join("customer");
    return cb.equal(customer.get("name"), "Nanna");
};
```

---

## ⚡ Summary

|Feature|Derived Query (`findBy...`)|@Query (JPQL/SQL)|
|---|---|---|
|Auto join via mapped entity|✅ Yes|✅ Yes|
|Custom join (unrelated entities)|❌ No|✅ Yes|
|LEFT/RIGHT/FETCH join|❌ No|✅ Yes|
|Complex WHERE clauses|⚠️ Limited|✅ Yes|
|Easier to read/write|✅|⚠️ Can get verbose|

---

### 💡 Pro Tip:

If your join is **based on a relationship** — use **derived query**.  
If your join is **custom or dynamic** — use **`@Query` or Specification**.

---

Would you like me to show you a **real working code example** where a derived query automatically performs a join (with SQL logs visible)?  
That will make the concept crystal clear.