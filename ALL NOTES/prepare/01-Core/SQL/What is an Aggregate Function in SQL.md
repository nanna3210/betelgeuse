---
notion_page_id: 3f5db6aa-17a8-819d-a880-eec1f071839b
---
Alright Nanna, let’s make this super clear and interview-ready 👇

## 📊 What is an **Aggregate Function** in SQL?

An **aggregate function** performs a **calculation on multiple rows** and returns **a single value**.

Think of it like:

> “Take a whole column of data → crunch it → give me ONE result.”

---

## 🔢 Most Common SQL Aggregate Functions

### 1️⃣ `COUNT()` – Counts rows

Returns how many rows match a condition.

```sql
SELECT COUNT(*) FROM orders;
```

➡️ Total number of orders in the table.

```sql
SELECT COUNT(email) FROM users;
```

➡️ Counts only rows where `email` is NOT NULL.

---

### 2️⃣ `SUM()` – Adds values

Used with numeric columns.

```sql
SELECT SUM(amount) FROM payments;
```

➡️ Total money received.

---

### 3️⃣ `AVG()` – Finds average

```sql
SELECT AVG(salary) FROM employees;
```

➡️ Average salary of all employees.

---

### 4️⃣ `MIN()` – Smallest value

```sql
SELECT MIN(price) FROM products;
```

➡️ Cheapest product price.

---

### 5️⃣ `MAX()` – Largest value

```sql
SELECT MAX(score) FROM exams;
```

➡️ Highest score.

---

## 🧠 Important: Aggregate Functions Ignore NULLs

Except `COUNT(*)`, all others skip NULL values.

---

## 🧩 Using Aggregate Functions with `GROUP BY`

This is where things get powerful 🔥  
You can aggregate **per group**, not just whole table.

### Example: Total salary per department

```sql
SELECT department_id, SUM(salary)
FROM employees
GROUP BY department_id;
```

|department_id|total_salary|
|---|---|
|1|50000|
|2|72000|

➡️ Now SQL is calculating **separately for each department**

---

## 🎯 Real-World Example (E-commerce)

```sql
SELECT customer_id, COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id;
```

➡️ “How many orders did each customer place?”

---

## 🧠 Simple Way to Remember

|Function|Meaning|
|---|---|
|COUNT|How many?|
|SUM|Total|
|AVG|Average|
|MIN|Lowest|
|MAX|Highest|

---

If you want, next I can explain **HAVING vs WHERE** (this is where most people get confused with aggregates).