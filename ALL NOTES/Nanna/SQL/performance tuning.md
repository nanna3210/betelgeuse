---
notion_page_id: 3f5db6aa-17a8-8100-8814-def89f11bbf9
---
Nice 😄 Let’s move to the next level.

# ⚡ SQL Performance Tuning — Interview Questions & Concepts

This round checks whether you can write SQL **that scales**, not just works.

---

## 🧠 1️⃣ Why Is Your Query Slow?

**Common Causes**

- Missing indexes
    
- Too many joins
    
- Selecting unnecessary columns (`SELECT *`)
    
- Functions in WHERE clause
    
- Large table scans
    

### ❌ Bad

```sql
SELECT * FROM Orders WHERE YEAR(order_date) = 2024;
```

### ✅ Better

```sql
SELECT order_id, customer_id, order_date
FROM Orders
WHERE order_date >= '2024-01-01'
AND order_date < '2025-01-01';
```

👉 Functions prevent index usage.

---

## 📚 2️⃣ What Is an Index and How Does It Help?

An **index** is like a book index — it avoids scanning the entire table.

### Types:

- **Clustered index** → table stored in index order
    
- **Non-clustered index** → separate structure with pointers
    

Interviewers often ask this in companies like **Amazon**.

---

## 🧩 3️⃣ When Can an Index NOT Be Used?

- Using functions (`UPPER(name)`)
    
- Leading wildcard (`LIKE '%abc'`)
    
- Inequality on large ranges (`!=`, `NOT IN`)
    
- Data type mismatch
    
- Low selectivity column (e.g., gender)
    

---

## 🔍 4️⃣ Difference Between `EXISTS` and `IN` (Performance)

|Case|Better Choice|
|---|---|
|Subquery returns large result|EXISTS|
|Small static list|IN|

### Example

```sql
SELECT name
FROM Employee e
WHERE EXISTS (
  SELECT 1 FROM Orders o WHERE o.emp_id = e.id
);
```

`EXISTS` stops at first match → faster for big tables.

---

## 🔄 5️⃣ Why Is `SELECT *` Bad?

- Pulls unnecessary data
    
- Prevents covering index usage
    
- More network load
    

Always select only needed columns.

---

## 🧮 6️⃣ What Is Query Execution Plan?

Execution plan shows:

- Index scan vs full scan
    
- Join methods (Nested loop, Hash join, Merge join)
    
- Estimated cost
    

### Commands

- **MySQL / PostgreSQL**
    

```sql
EXPLAIN SELECT * FROM Orders WHERE customer_id = 10;
```

---

## 🔗 7️⃣ Which Join Is Faster?

|Join Type|Use Case|
|---|---|
|INNER JOIN|Fastest when indexes exist|
|LEFT JOIN|Slightly slower|
|CROSS JOIN|Expensive|

Performance depends on **indexes + data size**, not just join type.

---

## 📉 8️⃣ How to Optimize a Slow JOIN?

✅ Add index on join columns  
✅ Filter early (WHERE before JOIN if possible)  
✅ Avoid joining unnecessary tables

---

## 🗂 9️⃣ What Is a Covering Index?

An index that contains **all columns** needed by the query.

```sql
CREATE INDEX idx_orders_customer_date
ON Orders(customer_id, order_date);
```

Now this query can be satisfied **without touching the table**:

```sql
SELECT customer_id, order_date
FROM Orders
WHERE customer_id = 10;
```

---

## 🧱 🔟 What Is Partitioning?

Large tables split into smaller chunks.

### Types

- Range partition (by date)
    
- Hash partition
    
- List partition
    

Used in **very large datasets** (millions/billions rows).

---

## 🔥 1️⃣1️⃣ Difference: DELETE vs TRUNCATE (Performance)

|DELETE|TRUNCATE|
|---|---|
|Row by row|Whole table|
|Slower|Much faster|
|Can rollback|Usually cannot|
|Triggers fire|Triggers don't|

---

## ⚙️ 1️⃣2️⃣ What Is Denormalization?

Adding redundancy to **reduce joins** and improve read performance.

Tradeoff:  
⚡ Faster reads  
❌ More storage + update complexity

---

## 🧠 1️⃣3️⃣ What Is Cardinality?

Number of **unique values** in a column.

- High cardinality → good index candidate
    
- Low cardinality → bad index (e.g., boolean)
    

---

## 🧵 1️⃣4️⃣ What Causes Deadlocks?

Two transactions waiting on each other’s locks.

**Prevention**

- Keep transactions short
    
- Access tables in same order
    
- Use proper indexes
    

---

## 📊 1️⃣5️⃣ How to Optimize GROUP BY Queries?

- Index grouped columns
    
- Pre-aggregate in smaller tables
    
- Use materialized views if repeated often
    

---

## 🏁 Interview Tip

If asked **“How would you tune a slow query?”**, say this order:

1. Check execution plan
    
2. Add proper indexes
    
3. Remove `SELECT *`
    
4. Rewrite subqueries as joins (if needed)
    
5. Partition large tables
    

That answer sounds 🔥 in interviews.

---

### 🚀 Next Option

Say **NEXT** and we’ll go into:

**Interactive SQL Practice Round**  
I’ll give you questions → you write queries → I review like an interviewer 😎