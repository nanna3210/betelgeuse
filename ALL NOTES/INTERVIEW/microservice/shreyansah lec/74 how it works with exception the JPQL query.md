---
notion_page_id: 3f5db6aa-17a8-81cc-953a-f029940ebd82
---

Very sharp question again, Nanna 👏 — and it’s an advanced one!

Let’s go step by step to understand **how JPQL queries behave with exceptions** in **Spring Data JPA** — both in read and write operations.

---

## 🧩 1. JPQL runs inside a transactional JPA context

When you execute a JPQL query:

- Spring uses an **EntityManager** behind the scenes.
    
- EntityManager translates your **JPQL** into **SQL**.
    
- The SQL runs inside a **transactional context** (either automatically or explicitly).
    

If anything goes wrong — Spring and Hibernate throw specific **runtime exceptions** that you can handle.

---

## ⚙️ 2. Common exceptions thrown by JPQL

Here’s a list of **common exception types** and when they occur 👇

|Exception|When It Happens|Example|
|---|---|---|
|`javax.persistence.NoResultException`|When a query with `getSingleResult()` finds no data|`query.getSingleResult()` but no row returned|
|`javax.persistence.NonUniqueResultException`|When `getSingleResult()` finds multiple rows|Query expected 1 but got many|
|`org.springframework.dao.DataAccessException`|Generic parent of Spring data errors|Wrapping lower-level JPA/Hibernate exceptions|
|`javax.persistence.PersistenceException`|Any persistence (JPA) issue|Invalid JPQL syntax, bad mapping|
|`org.hibernate.QueryException`|Invalid JPQL syntax or field name|Misspelling entity/field|
|`javax.persistence.TransactionRequiredException`|Update/Delete JPQL without a transaction|Forgot `@Transactional` or `@Modifying`|
|`org.springframework.dao.EmptyResultDataAccessException`|Expected one entity, found none|Repository `findById(id).get()` without checking presence|
|`org.hibernate.LazyInitializationException`|Accessed lazy field outside of transaction|Accessing relation after session closed|

---

## 🧠 3. Example Scenarios

### Example 1: No result found (Single Result)

```java
@Query("SELECT c FROM Customer c WHERE c.email = :email")
Customer findByEmail(@Param("email") String email);
```

If email doesn’t exist → Hibernate throws:

```
javax.persistence.NoResultException
```

💡 To prevent this:  
Use `Optional<Customer>` instead:

```java
Optional<Customer> findByEmail(String email);
```

---

### Example 2: Wrong JPQL syntax

```java
@Query("SELECT c FROM Custmer c") // Typo: "Custmer"
List<Customer> findAllCustomers();
```

➡️ Throws `org.hibernate.QueryException`:

```
org.hibernate.QueryException: could not resolve entity reference: Custmer
```

💡 Fix by using exact entity name.

---

### Example 3: Update without `@Modifying`

```java
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
void updatePrice(@Param("id") Long id, @Param("price") Double price);
```

➡️ Throws:

```
javax.persistence.TransactionRequiredException: Executing an update/delete query
```

💡 Fix:

```java
@Modifying
@Transactional
@Query("UPDATE Product p SET p.price = :price WHERE p.id = :id")
void updatePrice(@Param("id") Long id, @Param("price") Double price);
```

---

### Example 4: Lazy initialization issue

```java
Customer c = customerRepository.findById(1L).get();
c.getOrders().size(); // ⚠️ throws LazyInitializationException if outside of transaction
```

➡️ Hibernate:

```
could not initialize proxy - no Session
```

💡 Fix:

- Use `@Transactional`
    
- Or use `JOIN FETCH` in JPQL:
    
    ```java
    @Query("SELECT c FROM Customer c JOIN FETCH c.orders WHERE c.id = :id")
    Customer findCustomerWithOrders(@Param("id") Long id);
    ```
    

---

## 💡 4. Exception Translation in Spring

Spring wraps JPA exceptions into **Spring Data exceptions** via **`PersistenceExceptionTranslationPostProcessor`**.

Example:

- JPA’s `EntityNotFoundException` → Spring’s `EmptyResultDataAccessException`
    
- JPA’s `ConstraintViolationException` → Spring’s `DataIntegrityViolationException`
    

This means you can safely catch **Spring’s higher-level exceptions** instead of vendor-specific ones.

```java
try {
    repository.findById(100L).orElseThrow();
} catch (DataAccessException e) {
    log.error("Database error", e);
}
```

---

## 🧰 5. How to handle JPQL exceptions properly

✅ **For read queries**

- Use `Optional<T>` for single results.
    
- Use `try/catch` for custom EntityManager queries.
    

✅ **For write queries**

- Use `@Transactional` + `@Modifying`.
    
- Handle `DataIntegrityViolationException` for constraint issues.
    

✅ **For debugging**  
Add this to `application.yml`:

```yaml
spring.jpa.show-sql: true
spring.jpa.properties.hibernate.format_sql: true
logging.level.org.hibernate.SQL: debug
logging.level.org.hibernate.type.descriptor.sql.BasicBinder: trace
```

So if a JPQL query fails, you’ll see the exact SQL Hibernate tried to run.

---

## 🪄 Example: JPQL with proper exception handling

```java
@Service
public class CustomerService {

    @Autowired
    private CustomerRepository repo;

    public Customer getCustomerByEmail(String email) {
        try {
            return repo.findByEmail(email)
                       .orElseThrow(() -> new RuntimeException("Customer not found!"));
        } catch (DataAccessException e) {
            throw new RuntimeException("Database access error", e);
        }
    }
}
```

---

## ⚡ Summary

|Type|Example|Solution|
|---|---|---|
|`NoResultException`|`getSingleResult()` found nothing|Use `Optional`|
|`NonUniqueResultException`|Multiple found|Use `List<T>`|
|`QueryException`|Wrong JPQL syntax|Verify entity/field names|
|`TransactionRequiredException`|Update/Delete without transaction|Add `@Transactional` + `@Modifying`|
|`LazyInitializationException`|Lazy field accessed outside transaction|Use `JOIN FETCH` or `@Transactional`|

---

Would you like me to show you a **demo JPQL query that triggers and catches these exceptions** (e.g., `NoResultException`, `QueryException`, `TransactionRequiredException`) with actual sample code and logs?  
It’ll make you see exactly how JPA reacts internally when a query fails.