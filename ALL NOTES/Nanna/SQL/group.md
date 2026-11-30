---
notion_page_id: 3f5db6aa-17a8-8150-8119-dc35d13178dd
---
Yesss, this is a **core SQL superpower** 💪  
If you truly understand **GROUP BY**, you level up from “writing queries” → “doing data analysis” 😎

Let’s go step by step, from zero → advanced.

---

# 📦 1️⃣ What Does “Grouping Data” Mean?

Grouping means:

> “Put rows that have the same value into buckets, then calculate something for each bucket.”

Instead of one result for the whole table, you get **one result per group**.

---

## 🧍 Example Table: `employees`

|id|name|department|salary|
|---|---|---|---|
|1|Asha|HR|40000|
|2|Ravi|IT|60000|
|3|Meena|HR|45000|
|4|Arjun|IT|70000|
|5|Tara|Sales|50000|

---

# 🧠 2️⃣ Basic GROUP BY Syntax

```sql
SELECT column_name, AGGREGATE_FUNCTION(column)
FROM table_name
GROUP BY column_name;
```

---

# 💰 3️⃣ Example: Total Salary per Department

```sql
SELECT department, SUM(salary) AS total_salary
FROM employees
GROUP BY department;
```

**Result:**

|department|total_salary|
|---|---|
|HR|85000|
|IT|130000|
|Sales|50000|

👉 SQL grouped all HR rows together, IT together, etc.

---

# 🔢 4️⃣ Counting Rows Per Group

```sql
SELECT department, COUNT(*) AS number_of_employees
FROM employees
GROUP BY department;
```

|department|number_of_employees|
|---|---|
|HR|2|
|IT|2|
|Sales|1|

---

# 📊 5️⃣ Multiple Aggregate Functions Together

You can calculate many things at once.

```sql
SELECT 
    department,
    COUNT(*) AS emp_count,
    SUM(salary) AS total_salary,
    AVG(salary) AS avg_salary,
    MIN(salary) AS lowest_salary,
    MAX(salary) AS highest_salary
FROM employees
GROUP BY department;
```

This gives a **mini report per department** 📈

---

# ⚠️ 6️⃣ Important Rule (VERY IMPORTANT)

When using `GROUP BY`:

> Every column in SELECT must be either  
> ✅ in GROUP BY  
> or  
> ✅ inside an aggregate function

❌ WRONG:

```sql
SELECT name, department, SUM(salary)
FROM employees
GROUP BY department;
```

SQL: ❌ ERROR (Which name should it show?)

✅ CORRECT:

```sql
SELECT department, SUM(salary)
FROM employees
GROUP BY department;
```

---

# 🧩 7️⃣ Grouping by Multiple Columns

```sql
SELECT department, salary, COUNT(*)
FROM employees
GROUP BY department, salary;
```

Now SQL creates groups like:

|department|salary|count|
|---|---|---|
|HR|40000|1|
|HR|45000|1|
|IT|60000|1|

---

# 🔍 8️⃣ Filtering Groups → `HAVING`

`WHERE` filters rows  
`HAVING` filters groups

### Example: Only departments with total salary > 80,000

```sql
SELECT department, SUM(salary) AS total_salary
FROM employees
GROUP BY department
HAVING SUM(salary) > 80000;
```

|department|total_salary|
|---|---|
|HR|85000|
|IT|130000|

---

# 🔄 9️⃣ WHERE vs HAVING (Big Interview Question)

|Clause|Filters|Used With|
|---|---|---|
|WHERE|Rows before grouping|Normal columns|
|HAVING|Groups after grouping|Aggregate functions|

### Example Together

```sql
SELECT department, SUM(salary)
FROM employees
WHERE salary > 45000
GROUP BY department
HAVING SUM(salary) > 60000;
```

Steps:

1. Remove employees with salary ≤ 45000
    
2. Group remaining rows
    
3. Keep only groups whose sum > 60000
    

---

# 🛒 🔥 Real-World Example: Orders Table

|order_id|customer_id|amount|status|
|---|---|---|---|
|1|101|500|SHIPPED|
|2|101|700|PENDING|
|3|102|300|SHIPPED|

### Total spending per customer

```sql
SELECT customer_id, SUM(amount) AS total_spent
FROM orders
GROUP BY customer_id;
```

### Customers who spent more than 800

```sql
SELECT customer_id, SUM(amount) AS total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(amount) > 800;
```

---

# 🧠 10️⃣ GROUP BY with ORDER BY

```sql
SELECT department, SUM(salary) AS total_salary
FROM employees
GROUP BY department
ORDER BY total_salary DESC;
```

➡️ Shows highest-paying departments first

---

# 🧮 11️⃣ GROUP BY with Expressions

```sql
SELECT YEAR(order_date) AS order_year, COUNT(*)
FROM orders
GROUP BY YEAR(order_date);
```

---

# 🎯 Final Mental Model

Imagine SQL doing this:

1. **WHERE** → Filter rows
    
2. **GROUP BY** → Make buckets
    
3. **AGGREGATE FUNCTIONS** → Calculate per bucket
    
4. **HAVING** → Remove unwanted buckets
    
5. **ORDER BY** → Sort result
    

---

If you want, next I can teach you:  
✅ GROUP BY with JOINS  
✅ GROUP BY performance tips  
✅ Common mistakes in real projects