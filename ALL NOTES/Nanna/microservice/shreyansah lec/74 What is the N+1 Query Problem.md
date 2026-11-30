---
notion_page_id: 3f5db6aa-17a8-8190-b348-d387f7395490
---
Excellent question again, Nanna 👏 — this is one of the **most important performance issues** in JPA and Hibernate.

Let’s go step-by-step — very clearly — so you’ll understand **what the N+1 problem is**, **why it happens**, and **how to fix it**.

---

## 🧩 1. What is the N+1 Query Problem?

In simple terms:

> The **N+1 problem** happens when JPA (Hibernate) executes **one query to fetch a list of entities**,  
> and then **another query for each entity** to fetch its related data.

So instead of **1 query**, Hibernate ends up executing **N + 1 queries**  
(where **N** = number of entities fetched).

---

### 🧠 Example Scenario

Let’s say you have these entities:

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;

    @OneToMany(mappedBy = "customer", fetch = FetchType.LAZY)
    private List<Order> orders;
}

@Entity
public class Order {
    @Id
    private Long id;
    private Double amount;

    @ManyToOne
    private Customer customer;
}
```

---

### Now imagine this code:

```java
List<Customer> customers = customerRepository.findAll();

for (Customer c : customers) {
    System.out.println(c.getName() + " has " + c.getOrders().size() + " orders");
}
```

---

### 🔍 What Hibernate actually does:

1️⃣ Query 1 — Fetch all customers

```sql
SELECT * FROM customer;
```

2️⃣ Query 2 — For Customer 1, fetch orders

```sql
SELECT * FROM orders WHERE customer_id = 1;
```

3️⃣ Query 3 — For Customer 2, fetch orders

```sql
SELECT * FROM orders WHERE customer_id = 2;
```

4️⃣ Query 4 — For Customer 3, fetch orders

```sql
SELECT * FROM orders WHERE customer_id = 3;
```

… and so on 😵‍💫

If you have **100 customers**, you’ll run **1 (main query) + 100 (per customer)** = **101 queries**!

That’s the **N+1 query problem**.

---

## ⚠️ 2. Why it’s a problem

- **Performance killer:** Too many SQL round-trips.
    
- **Memory overhead:** Hibernate loads data per query.
    
- **Slow APIs:** Your endpoints become slower as data grows.
    

Especially bad when using REST APIs that serialize related data.

---

## 🧰 3. Why it happens

The default fetch type of `@OneToMany` and `@ManyToMany` is **LAZY**,  
meaning Hibernate won’t load related entities until you actually access them.

That’s why this line triggers extra queries:

```java
c.getOrders().size(); // triggers query for each customer
```

---

## ✅ 4. How to fix the N+1 problem

There are **4 main strategies** to solve it:

---

### 🧩 A. Use `JOIN FETCH` in JPQL

You can fetch related data in **one query** using JPQL:

```java
@Query("""
       SELECT c FROM Customer c
       JOIN FETCH c.orders
       """)
List<Customer> findAllCustomersWithOrders();
```

🧠 Now Hibernate runs **just one query**:

```sql
SELECT c.*, o.* 
FROM customer c
JOIN orders o ON o.customer_id = c.id;
```

All customers and their orders are loaded in a single go.

---

### 🧩 B. Use `@EntityGraph` (Spring Data shortcut)

Instead of JPQL, you can use this elegant way:

```java
@EntityGraph(attributePaths = "orders")
@Query("SELECT c FROM Customer c")
List<Customer> findAllWithOrders();
```

💡 Works like `JOIN FETCH`, but is cleaner and reusable.

---

### 🧩 C. Change Fetch Type (only if needed)

You could set:

```java
@OneToMany(mappedBy = "customer", fetch = FetchType.EAGER)
private List<Order> orders;
```

But ⚠️ **not recommended** for large datasets — it always joins and loads all related entities, even if you don’t need them.

---

### 🧩 D. Use Batch Fetching

If you still want to keep `LAZY` loading,  
you can tell Hibernate to load multiple collections together instead of one-by-one.

Add this in your entity:

```java
@OneToMany(mappedBy = "customer", fetch = FetchType.LAZY)
@BatchSize(size = 10)
private List<Order> orders;
```

Hibernate will then load orders in groups of 10 customers instead of one by one:

```sql
SELECT * FROM orders WHERE customer_id IN (?,?,?,...,?);
```

---

## 📈 5. Example Before and After

### ❌ Before

```sql
SELECT * FROM customer;             -- 1 query
SELECT * FROM orders WHERE customer_id = 1;  -- +1
SELECT * FROM orders WHERE customer_id = 2;  -- +1
SELECT * FROM orders WHERE customer_id = 3;  -- +1
```

Total = 4 queries

---

### ✅ After (using JOIN FETCH)

```sql
SELECT c.*, o.* 
FROM customer c 
JOIN orders o ON o.customer_id = c.id;
```

Total = 1 query ✅  
Faster and cleaner.

---

## 🧩 6. How to detect N+1 problems

Enable Hibernate logs in `application.yml`:

```yaml
spring.jpa.show-sql: true
logging.level.org.hibernate.SQL: debug
logging.level.org.hibernate.type.descriptor.sql.BasicBinder: trace
```

Look for repeated SQL queries — especially ones with `WHERE ... = ?` happening in a loop.

---

## ⚡ Summary

|Cause|Effect|Solution|
|---|---|---|
|Lazy loading in loops|Multiple SQL queries|Use `JOIN FETCH` or `@EntityGraph`|
|Eager loading everywhere|Unnecessary data fetch|Avoid global `EAGER`|
|Need partial batching|Still too many queries|Use `@BatchSize`|
|Unknown issue|Can’t detect|Enable Hibernate SQL logs|

---

### 💡 Pro Tip:

Use **`JOIN FETCH`** or **`@EntityGraph`** in all queries that return lists with child relationships.  
You’ll eliminate 90% of N+1 issues in real projects.

---

Would you like me to show you a **real JPQL example** (Customer + Order) where I first show the N+1 queries happening, and then fix it with `JOIN FETCH` so you can compare the SQL logs side by side?