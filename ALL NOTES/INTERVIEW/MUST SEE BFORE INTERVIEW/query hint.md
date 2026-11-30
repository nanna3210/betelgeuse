---
notion_page_id: 3f5db6aa-17a8-81f3-812f-d0fd9ef31cdc
---
# Query Hints in JPA/Hibernate

Query hints are **instructions given to JPA provider (Hibernate)** or the **database** to optimize query execution.

They are not part of the query itself. Instead, they tell Hibernate:

- How to cache data
    
- How long to wait for query execution
    
- Whether entities should be read-only
    
- How many records to fetch at a time
    
- How to lock data
    
- Database-specific optimizations
    

---

# Why Query Hints?

Suppose you have:

```java
List<Customer> customers =
        entityManager.createQuery(
                "SELECT c FROM Customer c",
                Customer.class)
                .getResultList();
```

Hibernate executes normally.

But if you know:

- Data won't be updated
    
- Query may take long time
    
- Results should be cached
    

then hints help Hibernate optimize.

---

# Syntax

## JPQL

```java
TypedQuery<Customer> query =
    entityManager.createQuery(
        "SELECT c FROM Customer c",
        Customer.class);

query.setHint("hint_name", value);
```

Example:

```java
query.setHint("org.hibernate.readOnly", true);
```

---

## Named Query

```java
@NamedQuery(
    name = "Customer.findAll",
    query = "SELECT c FROM Customer c",
    hints = {
        @QueryHint(
            name = "org.hibernate.readOnly",
            value = "true"
        )
    }
)
```

---

# Common JPA Query Hints

---

## 1. Timeout Hint

Limits execution time.

```java
query.setHint(
    "javax.persistence.query.timeout",
    5000
);
```

Meaning:

```text
Wait max 5000 milliseconds.
```

If exceeded:

```java
QueryTimeoutException
```

---

### SQL Equivalent

Database may execute:

```sql
SET QUERY_TIMEOUT 5000
```

depending on database support.

---

# 2. Read Only Hint

Tells Hibernate:

```text
I only want to read data.
Don't track changes.
```

```java
query.setHint(
    "org.hibernate.readOnly",
    true
);
```

---

Without hint:

```java
Customer c = query.getSingleResult();
```

Hibernate stores entity in:

```text
Persistence Context
```

and performs dirty checking.

---

With read-only:

```java
query.setHint(
    "org.hibernate.readOnly",
    true
);
```

Hibernate skips dirty checking.

### Benefit

Less memory.

Faster performance.

---

# 3. Cacheable Query

If second-level cache is enabled.

```java
query.setHint(
    "org.hibernate.cacheable",
    true
);
```

Example:

```java
List<Customer> customers =
        entityManager.createQuery(
        "FROM Customer",
        Customer.class)
        .setHint(
            "org.hibernate.cacheable",
            true
        )
        .getResultList();
```

---

First call:

```text
Database Hit
```

Second call:

```text
Hibernate Cache
```

No database access.

---

# 4. Cache Region

Store cache in specific region.

```java
query.setHint(
    "org.hibernate.cacheRegion",
    "customerCache"
);
```

Example:

```java
query.setHint(
    "org.hibernate.cacheable",
    true
);

query.setHint(
    "org.hibernate.cacheRegion",
    "customerCache"
);
```

---

# 5. Fetch Size

Important for huge datasets.

```java
query.setHint(
    "org.hibernate.fetchSize",
    100
);
```

Meaning:

```text
Fetch 100 rows at a time
```

instead of:

```text
Fetch all rows
```

---

Example:

```java
SELECT * FROM customer;
```

10 lakh records.

Without fetch size:

```text
All records loaded
```

Memory issue.

---

With:

```java
query.setHint(
    "org.hibernate.fetchSize",
    100
);
```

Database sends:

```text
100 rows
100 rows
100 rows
...
```

---

# 6. Comment Hint

Adds SQL comment.

```java
query.setHint(
    "org.hibernate.comment",
    "Customer Report Query"
);
```

Generated SQL:

```sql
/* Customer Report Query */
select * from customer;
```

Useful for DBA debugging.

---

# 7. Flush Mode Hint

Controls synchronization.

Normally:

```java
AUTO
```

Before query execution:

```text
Hibernate flushes pending changes
```

Example:

```java
customer.setName("John");
```

Before query:

```java
SELECT ...
```

Hibernate executes:

```sql
UPDATE customer ...
SELECT ...
```

---

To avoid:

```java
query.setHint(
    "org.hibernate.flushMode",
    FlushMode.MANUAL
);
```

---

# Locking Hints

Used in concurrent transactions.

---

## Pessimistic Read

```java
query.setLockMode(
    LockModeType.PESSIMISTIC_READ
);
```

Generated SQL:

```sql
SELECT *
FROM customer
FOR SHARE;
```

or DB equivalent.

---

## Pessimistic Write

```java
query.setLockMode(
    LockModeType.PESSIMISTIC_WRITE
);
```

Generated SQL:

```sql
SELECT *
FROM customer
FOR UPDATE;
```

Prevents others from updating.

---

# Example in Spring Data JPA

Entity:

```java
@Entity
@NamedQuery(
    name = "Customer.findAll",
    query = "SELECT c FROM Customer c",
    hints = {
        @QueryHint(
            name = "org.hibernate.readOnly",
            value = "true"
        )
    }
)
public class Customer {
}
```

---

Repository:

```java
@Repository
public interface CustomerRepository
        extends JpaRepository<Customer, Long> {

    @QueryHints({
        @QueryHint(
            name = "org.hibernate.readOnly",
            value = "true"
        )
    })
    List<Customer> findByStatus(String status);
}
```

---

# Real Interview Examples

## Example 1: Reporting Screen

```java
@GetMapping("/reports")
```

Millions of rows.

Use:

```java
@QueryHints({
 @QueryHint(
   name="org.hibernate.readOnly",
   value="true"
 ),
 @QueryHint(
   name="org.hibernate.fetchSize",
   value="100"
 )
})
```

---

## Example 2: Dashboard Data

Data changes rarely.

Use cache.

```java
@QueryHints({
 @QueryHint(
   name="org.hibernate.cacheable",
   value="true"
 )
})
```

---

## Example 3: Prevent Concurrent Update

Bank Account:

```java
Account account =
entityManager.find(
    Account.class,
    id,
    LockModeType.PESSIMISTIC_WRITE
);
```

Generates:

```sql
SELECT *
FROM account
WHERE id=?
FOR UPDATE
```

---

# Most Asked Interview Question

### Difference between Fetch Size and Page Size

|Fetch Size|Page Size|
|---|---|
|JDBC concept|Application concept|
|Controls rows transferred from DB|Controls rows shown to user|
|Transparent to user|User-visible|
|Improves memory usage|Improves UI performance|

Example:

```java
fetchSize = 100
pageSize = 20
```

Database fetches:

```text
100 rows at a time
```

UI shows:

```text
20 rows per page
```

---

# Frequently Used Query Hints in Enterprise Projects

|Hint|Purpose|
|---|---|
|javax.persistence.query.timeout|Query timeout|
|org.hibernate.readOnly|Disable dirty checking|
|org.hibernate.fetchSize|Batch row retrieval|
|org.hibernate.cacheable|Enable query cache|
|org.hibernate.cacheRegion|Cache region|
|org.hibernate.comment|SQL comment|
|org.hibernate.flushMode|Flush behavior|
|LockModeType.PESSIMISTIC_WRITE|Row locking|

### Interview Answer (1-minute version)

> Query hints are provider-specific or JPA-standard instructions that influence query execution without changing the query result. They are used for performance optimization, caching, fetch size tuning, read-only queries, query timeout configuration, and locking strategies. In Spring Data JPA they can be applied using `@QueryHints`, `@QueryHint`, or `query.setHint()` on the `EntityManager` query.