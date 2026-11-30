---
notion_page_id: 3f5db6aa-17a8-81e1-b7e3-ea4c5fc0d40b
---
Excellent question again, Nanna 🌟 — this is one that every good Spring Boot + JPA developer needs to understand clearly.

Let’s break it down carefully — the **advantages** and **disadvantages** of using **JPQL (Java Persistence Query Language)** vs alternatives like **derived queries** and **native SQL**.

---

## 🧩 What is JPQL?

**JPQL (Java Persistence Query Language)** is an **object-oriented query language** used in JPA.  
It looks like SQL but operates on **entities**, **not tables**.

Example:

```java
@Query("SELECT c FROM Customer c WHERE c.city = :city")
List<Customer> findByCity(@Param("city") String city);
```

✅ Works on **entities and their fields**, not on raw database tables or columns.  
✅ JPQL gets translated into SQL by your JPA provider (like Hibernate).

---

## ✅ Advantages of JPQL

### 1. **Database Independent**

JPQL queries are **portable across databases**.

```java
SELECT c FROM Customer c WHERE c.city = :city
```

works on **MySQL, PostgreSQL, Oracle, H2**, etc. — no database-specific syntax.

💡 Native SQL often breaks if you switch databases.

---

### 2. **Entity-Oriented**

You query **objects**, not tables.

```java
SELECT o FROM Order o JOIN o.customer c WHERE c.name = :name
```

→ No need to remember column names, only **entity field names**.

This makes queries:

- cleaner,
    
- safer to refactor,
    
- easier to maintain.
    

---

### 3. **Supports Joins via Relationships**

JPQL allows you to easily join mapped entities without manual `JOIN` conditions.

```java
SELECT o FROM Order o JOIN o.customer c WHERE c.city = :city
```

Spring (through Hibernate) automatically uses mapped relationships.

---

### 4. **Compile-time Checking**

If you use the `@Query` annotation with entity fields, Spring validates them during application startup.  
If you refer to a non-existing field, you’ll see a clear error — not a silent SQL failure.

---

### 5. **Works with JPA Features (Pagination, Sorting, Fetching)**

You can use JPQL queries with:

- `Pageable` for pagination
    
- `Sort`
    
- `EntityGraph` for controlling lazy loading
    
- `@Modifying` for updates/deletes
    

Example:

```java
@Query("SELECT c FROM Customer c WHERE c.active = true")
Page<Customer> findActiveCustomers(Pageable pageable);
```

---

### 6. **Readable and Close to SQL**

For developers used to SQL, JPQL is intuitive and easier to write than Criteria API.

---

## ❌ Disadvantages of JPQL

### 1. **Limited Database-Specific Features**

Because JPQL is database-agnostic, you **cannot use vendor-specific features** like:

- MySQL `LIMIT`
    
- PostgreSQL `ILIKE`
    
- Oracle `ROWNUM`
    
- JSON or array functions
    
- Window functions
    

👉 If you need those, you must switch to **native SQL**.

---

### 2. **No Compile-Time Type Safety (as strings)**

JPQL queries inside `@Query` are **strings**, so:

- No compile-time syntax checking in IDE
    
- Typos in field names only fail at runtime
    

Example mistake:

```java
@Query("SELECT c FROM Customer c WHERE c.citty = :city") // typo -> runtime error
```

---

### 3. **Cannot Access Unmapped Columns**

JPQL works only on entity fields.  
If your table has extra columns that aren’t mapped in the entity — JPQL can’t see them.

Native SQL can, though.

---

### 4. **Complex Queries Become Hard to Maintain**

For very large or dynamic queries with multiple joins, unions, or conditions,  
JPQL strings can become messy.

Example:

```java
@Query("""
    SELECT o FROM Order o
    JOIN o.customer c
    WHERE (c.city = :city OR c.country = :country)
    AND (o.totalAmount > :min OR o.status = :status)
""")
```

Hard to debug and reuse — Criteria API or Specification might be better for such cases.

---

### 5. **Less Control Over Query Execution Plan**

Because JPA translates JPQL to SQL,  
you don’t have **full control over SQL hints, indexes, or optimizer usage**.

In performance-critical queries, sometimes you need native SQL tuning.

---

### 6. **Limited in Advanced Aggregations**

JPQL supports basic aggregate functions (`COUNT`, `SUM`, `AVG`, `MAX`, `MIN`),  
but no support for:

- Window functions (`ROW_NUMBER`, `RANK`)
    
- Common table expressions (CTE)
    
- Group by with multiple columns returning custom projections
    

---

## 🧭 Summary

|Feature|JPQL|Derived Query|Native SQL|
|---|---|---|---|
|Database independence|✅|✅|❌|
|Works on entities|✅|✅|❌|
|Complex joins|✅|⚠️ Auto only|✅|
|Vendor-specific SQL|❌|❌|✅|
|Type-safe (compile time)|❌|✅|❌|
|Pagination support|✅|✅|✅|
|Easy to write|✅|✅|⚠️ Complex|
|Access unmapped columns|❌|❌|✅|
|Performance tuning control|⚠️ Limited|⚠️ Limited|✅|

---

## 💡 Pro Tip

Use them like this in real projects:

|Situation|Best Choice|
|---|---|
|Simple filters|**Derived Query**|
|Moderate logic, joins, dynamic filters|**JPQL (@Query)**|
|Database-specific optimization|**Native Query**|
|Dynamic runtime filtering|**Specification / Criteria API**|

---

Would you like me to show you a **side-by-side example** of the _same query_ written in **derived query**, **JPQL**, and **native SQL** — so you can visually compare all three?