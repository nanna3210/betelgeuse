---
notion_page_id: 3f5db6aa-17a8-81dd-8c96-cf6d0b62cf94
---
Ooooh this is a **senior-level interview move** 😎  
They LOVE when you answer with **before/after metrics** instead of just theory.

Here are **realistic performance tuning scenarios** you can literally say in interviews 👇

---

# 🚀 Scenario 1 — Missing Index on Large Table

### 🧩 Problem

An e-commerce system had a slow query fetching orders for a customer:

```sql
SELECT order_id, order_date, total_amount
FROM Orders
WHERE customer_id = 45821;
```

**Table Size:** 12 million rows  
**DB:** PostgreSQL

### 🐢 Before Optimization

- No index on `customer_id`
    
- Execution Plan → **Seq Scan (Full Table Scan)**
    
- Avg Response Time: **4.8 seconds**
    
- CPU usage spiked to **85%**
    

### ⚡ Optimization

```sql
CREATE INDEX idx_orders_customer_id ON Orders(customer_id);
```

### 🚀 After Optimization

- Execution Plan → **Index Scan**
    
- Avg Response Time: **35 milliseconds**
    
- CPU usage dropped to **12%**
    
- Query became **~137x faster**
    

### 🎯 Interview Soundbite

> “We reduced a 4.8-second full table scan to a 35ms indexed lookup by adding a B-tree index on the filtering column.”

---

# 🚀 Scenario 2 — Function in WHERE Clause Blocking Index

### 🧩 Problem

```sql
SELECT *
FROM Users
WHERE LOWER(email) = 'john@example.com';
```

**Table Size:** 5 million users  
**DB:** MySQL

### 🐢 Before Optimization

- Index existed on `email`
    
- But function `LOWER(email)` prevented index usage
    
- Query Time: **2.9 seconds**
    

### ⚡ Optimization

Option 1 — Store normalized data

```sql
ALTER TABLE Users ADD email_lower VARCHAR(255);
UPDATE Users SET email_lower = LOWER(email);

CREATE INDEX idx_users_email_lower ON Users(email_lower);
```

Query changed to:

```sql
SELECT *
FROM Users
WHERE email_lower = 'john@example.com';
```

### 🚀 After Optimization

- Index used properly
    
- Query Time: **18 milliseconds**
    
- Improvement: **~160x faster**
    

### 🎯 Interview Soundbite

> “Removing the function from the WHERE clause allowed the index to be used, reducing query time from seconds to milliseconds.”

---

# 🚀 Scenario 3 — SELECT * Causing Slow Reports

### 🧩 Problem

```sql
SELECT *
FROM Transactions
WHERE transaction_date BETWEEN '2025-01-01' AND '2025-01-31';
```

**Table Size:** 30 million rows  
Each row had large JSON and text columns.

### 🐢 Before Optimization

- Pulled **all 28 columns**
    
- Network payload: **480 MB per request**
    
- Query Time: **6.2 seconds**
    

### ⚡ Optimization

```sql
SELECT transaction_id, customer_id, amount, transaction_date
FROM Transactions
WHERE transaction_date BETWEEN '2025-01-01' AND '2025-01-31';
```

Added index:

```sql
CREATE INDEX idx_transactions_date ON Transactions(transaction_date);
```

### 🚀 After Optimization

- Data transferred: **22 MB**
    
- Query Time: **410 milliseconds**
    
- Improvement: **~15x faster**
    
- Network load reduced **~95%**
    

### 🎯 Interview Soundbite

> “Avoiding SELECT * and using a covering index reduced both IO and network transfer dramatically.”

---

# 🚀 Scenario 4 — Slow JOIN on Unindexed Foreign Key

### 🧩 Problem

```sql
SELECT o.order_id, c.name
FROM Orders o
JOIN Customers c ON o.customer_id = c.id
WHERE o.order_date >= '2025-01-01';
```

**Orders:** 20M rows  
**Customers:** 2M rows

### 🐢 Before Optimization

- No index on `Orders.customer_id`
    
- Join used **Hash Join with full scan**
    
- Query Time: **8.4 seconds**
    

### ⚡ Optimization

```sql
CREATE INDEX idx_orders_customer_id ON Orders(customer_id);
CREATE INDEX idx_orders_date ON Orders(order_date);
```

### 🚀 After Optimization

- Join switched to **Nested Loop + Index Lookup**
    
- Query Time: **520 milliseconds**
    
- Improvement: **~16x faster**
    

### 🎯 Interview Soundbite

> “Indexing the foreign key column transformed a hash join over millions of rows into an indexed nested loop.”

---

# 🚀 Scenario 5 — Aggregation on Huge Table (Used Partitioning)

### 🧩 Problem

```sql
SELECT DATE(order_date), SUM(total_amount)
FROM Orders
GROUP BY DATE(order_date);
```

**Table Size:** 150 million rows

### 🐢 Before Optimization

- Full table scan for every report
    
- Query Time: **18 seconds**
    

### ⚡ Optimization

Partitioned table by year:

```sql
PARTITION BY RANGE (YEAR(order_date))
```

Also added:

```sql
CREATE INDEX idx_orders_date ON Orders(order_date);
```

### 🚀 After Optimization

- Only relevant partitions scanned
    
- Query Time: **1.9 seconds**
    
- Improvement: **~9.5x faster**
    

### 🎯 Interview Soundbite

> “Partition pruning reduced scanned data from 150M rows to only one year’s partition.”

---

# 🏆 How To Answer in Interview (Perfect Format)

> “We had a query taking **8 seconds** due to a full table scan on a 20M row table. After adding an index on the join column, the execution plan switched to an index nested loop, and response time dropped to **under 500 ms**, improving performance by **over 15x**.”

That kind of answer = **instant senior-level impression**.

---

If you want, next I can give:

👉 **Deadlock production scenario with numbers**  
👉 **Real API slowdown investigation story**  
👉 **Caching vs DB optimization scenario**

Pick one 🎯
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

