---
notion_page_id: 3f5db6aa-17a8-8177-924a-e29061645d0c
---
Love it — this is exactly how senior engineers answer in interviews 👇

# 🚨 Scenario 7 — API Suddenly Became Slow in Production

### 🧩 System Context

E-commerce backend using **PostgreSQL**  
API: **GET /orders/{customerId}** → shows customer’s recent orders

**Orders table size:** 25 million rows  
Traffic spike during sale event 📈

---

## 🐢 Problem Observed

Suddenly dashboards showed:

|Metric|Before|After Issue|
|---|---|---|
|Avg API response|**220 ms**|**4.6 sec**|
|P95 latency|**480 ms**|**8.2 sec**|
|DB CPU|**45%**|**96%**|
|API timeout errors|0.2%|**7.5%**|

Clearly a **database bottleneck**.

---

## 🔍 Investigation Steps

### 1️⃣ Checked Slow Query Logs

Found this query:

```sql
SELECT *
FROM Orders
WHERE customer_id = 88221
ORDER BY order_date DESC;
```

⚠ No LIMIT  
⚠ SELECT *  
⚠ Sorting large result set

---

### 2️⃣ Checked Execution Plan

```sql
EXPLAIN ANALYZE
SELECT *
FROM Orders
WHERE customer_id = 88221
ORDER BY order_date DESC;
```

Result showed:

- **Bitmap Heap Scan**
    
- Sorting **42,000 rows**
    
- Execution time: **3.9 sec**
    

Even though an index existed on `customer_id`, sorting caused extra cost.

---

## ⚡ Optimizations Applied

### ✅ 1. Added Composite Index

```sql
CREATE INDEX idx_orders_customer_date
ON Orders(customer_id, order_date DESC);
```

Now DB can fetch already sorted rows.

---

### ✅ 2. Added LIMIT (API Only Needed Recent Orders)

```sql
SELECT order_id, order_date, total_amount
FROM Orders
WHERE customer_id = 88221
ORDER BY order_date DESC
LIMIT 20;
```

---

### ✅ 3. Removed SELECT *

Reduced row size transferred over network.

---

## 🚀 Results After Optimization

|Metric|Before|After|
|---|---|---|
|Avg API response|4.6 sec|**180 ms**|
|P95 latency|8.2 sec|**390 ms**|
|DB CPU|96%|**52%**|
|Timeout errors|7.5%|**0.3%**|
|Query execution time|3.9 sec|**24 ms**|

### Performance Gain

⚡ **~190× faster query execution**

---

## 🎯 Interview-Perfect Answer

> “Our order history API slowed from 200ms to over 4 seconds during high traffic. The root cause was sorting thousands of rows without a composite index. By adding an index on (customer_id, order_date DESC), limiting results to the latest 20, and avoiding SELECT *, we reduced query time from nearly 4 seconds to 24ms and restored API latency below 200ms.”

That answer shows:  
✔ Performance debugging approach  
✔ Index design knowledge  
✔ Understanding of API-level optimization

---

Say **NEXT** and we go to:

🧠 **Caching vs Database Optimization scenario (when NOT to hit the DB at all)**
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

