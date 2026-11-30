---
notion_page_id: 3f5db6aa-17a8-816d-830c-d4b7bf379c81
---
Excellent question again, Nanna 👏 — this is one of the **most important concepts** when you move beyond basic derived queries in Spring Data JPA.

Let’s go **step by step** to understand **how to write JPQL (Java Persistence Query Language)**, with syntax, examples, and best practices 👇

---

## 🧩 1. What is JPQL?

JPQL stands for **Java Persistence Query Language** — it’s similar to SQL but works with **entities and their fields**, not with database tables or columns.

✅ Example difference:

|SQL|JPQL|
|---|---|
|`SELECT * FROM orders WHERE customer_id = 10;`|`SELECT o FROM Order o WHERE o.customer.id = 10`|

🧠 JPQL operates on **Java entity objects**, not on the actual table names.

---

## ⚙️ 2. JPQL Query Syntax

Basic format:

```java
SELECT entity_alias FROM EntityName entity_alias WHERE condition
```

Example:

```java
SELECT o FROM Order o WHERE o.amount > 100
```

---

## 🧰 3. Writing JPQL Queries in Spring Boot

There are two main ways:

### ✅ a. Using `@Query` annotation (most common)

You define JPQL directly inside the repository interface.

```java
public interface OrderRepository extends JpaRepository<Order, Long> {

    @Query("SELECT o FROM Order o WHERE o.amount > :amount")
    List<Order> findExpensiveOrders(@Param("amount") double amount);
}
```

Here:

- `Order` → your Entity class (not table)
    
- `o.amount` → field of the entity
    
- `:amount` → named parameter
    

---

### ✅ b. Using `EntityManager` (manual approach)

If you need more control:

```java
@PersistenceContext
private EntityManager em;

public List<Order> getExpensiveOrders(double amount) {
    String jpql = "SELECT o FROM Order o WHERE o.amount > :amount";
    return em.createQuery(jpql, Order.class)
             .setParameter("amount", amount)
             .getResultList();
}
```

---

## 📘 4. JPQL Examples (with real-world queries)

### Example 1: Simple WHERE condition

```java
@Query("SELECT c FROM Customer c WHERE c.city = :city")
List<Customer> findCustomersByCity(@Param("city") String city);
```

---

### Example 2: Using relationships (JOIN)

```java
@Query("""
       SELECT o FROM Order o
       JOIN o.customer c
       WHERE c.name = :name
       """)
List<Order> findOrdersByCustomerName(@Param("name") String name);
```

🧠 `JOIN o.customer` → uses the mapped relationship (`@ManyToOne` or `@OneToMany`).

---

### Example 3: Selecting specific fields

```java
@Query("SELECT c.name, c.email FROM Customer c")
List<Object[]> findAllCustomerNamesAndEmails();
```

You’ll get a list of `Object[]` — each array containing `[name, email]`.

---

### Example 4: Using `ORDER BY` and `LIKE`

```java
@Query("SELECT p FROM Product p WHERE p.name LIKE %:keyword% ORDER BY p.price DESC")
List<Product> searchProducts(@Param("keyword") String keyword);
```

---

### Example 5: Update and Delete

JPQL can also modify data using `@Modifying`:

```java
@Modifying
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
int updateProductPrice(@Param("id") Long id, @Param("price") Double price);
```

```java
@Modifying
@Query("DELETE FROM Product p WHERE p.stock = 0")
void deleteOutOfStockProducts();
```

_(Requires `@Transactional` on the method or class)_

---

## ⚡ 5. Using JPQL with Pagination and Sorting

```java
@Query("SELECT o FROM Order o WHERE o.status = :status")
Page<Order> findByStatus(@Param("status") String status, Pageable pageable);
```

Usage:

```java
Pageable pageable = PageRequest.of(0, 10, Sort.by("amount").descending());
Page<Order> orders = orderRepository.findByStatus("DELIVERED", pageable);
```

---

## 🧩 6. JPQL vs Native SQL

|Feature|JPQL|Native SQL|
|---|---|---|
|Works on|Entities|Tables|
|Portability|✅ Database-independent|❌ DB-specific|
|Join syntax|Uses entity relationships|Uses table names|
|Performance|Usually good|Can be faster for complex queries|
|Use case|80% of business logic|Advanced reports / DB-specific logic|

---

## 🪄 7. Tips for Writing Clean JPQL

✅ Use **entity names** (case-sensitive)  
✅ Always use **entity field names**, not column names  
✅ Use **named parameters** (`:param`) over positional (`?1`)  
✅ Use `JOIN FETCH` to avoid `LazyInitializationException`  
✅ Test JPQL with `spring.jpa.show-sql=true` in `application.yml`

---

## 🧠 Example: Complex Query (JOIN + ORDER + Projection)

```java
@Query("""
       SELECT new com.example.dto.OrderInfoDTO(o.id, c.name, o.amount)
       FROM Order o
       JOIN o.customer c
       WHERE o.status = :status
       ORDER BY o.amount DESC
       """)
List<OrderInfoDTO> findOrderInfoByStatus(@Param("status") String status);
```

➡️ Here, JPQL creates `OrderInfoDTO` objects directly — no manual mapping needed.

---

Would you like me to show a **real working example** (entities + repository + JPQL + output) so you can try it in your project?  
I can create one using `Order` and `Customer` to show joins, sorting, and pagination all together.