---
notion_page_id: 3f5db6aa-17a8-8126-9859-e82ce54b5526
---
Let’s gooo 🚀 — **Set 2: Harder Real SQL Interview Problems**  
These are the ones that separate _good_ from _seriously strong_ candidates.

---

# 🧠 1️⃣ Gaps & Islands (Consecutive Dates Problem)

**Table: Logins**

| user_id | login_date |

### 🎯 Find users who logged in **3 or more consecutive days**

```sql
SELECT user_id
FROM (
  SELECT user_id,
         login_date,
         login_date - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS grp
  FROM Logins
) t
GROUP BY user_id, grp
HAVING COUNT(*) >= 3;
```

👉 Classic **“islands”** problem using window functions.

---

# 📈 2️⃣ Running Total (Cumulative Sum)

**Table: Sales**

| sale_date | amount |

```sql
SELECT sale_date,
       amount,
       SUM(amount) OVER (ORDER BY sale_date) AS running_total
FROM Sales;
```

Used in finance/reporting dashboards a lot.

---

# 📊 3️⃣ Find Median Salary

**Table: Employee**

```sql
SELECT AVG(salary) AS median_salary
FROM (
  SELECT salary,
         ROW_NUMBER() OVER (ORDER BY salary) AS rn,
         COUNT(*) OVER () AS total
  FROM Employee
) t
WHERE rn IN (FLOOR((total+1)/2), CEIL((total+1)/2));
```

Median questions are **very common in product companies**.

---

# 🌲 4️⃣ Employee Hierarchy (Manager → Employee Tree)

**Table: Employee**

| id | name | manager_id |

### 🎯 Get all employees under a manager (Recursive Query)

```sql
WITH RECURSIVE emp_tree AS (
  SELECT id, name, manager_id
  FROM Employee
  WHERE id = 1  -- manager

  UNION ALL

  SELECT e.id, e.name, e.manager_id
  FROM Employee e
  JOIN emp_tree t ON e.manager_id = t.id
)
SELECT * FROM emp_tree;
```

This is asked in companies like **Amazon** for org-structure problems.

---

# 📉 5️⃣ Rolling 7-Day Average Sales

```sql
SELECT sale_date,
       AVG(amount) OVER (
         ORDER BY sale_date
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) AS rolling_avg
FROM Sales;
```

Tests window frame understanding.

---

# 🔁 6️⃣ Find Customers Who Bought on Consecutive Days

**Table: Orders**

| customer_id | order_date |

```sql
SELECT customer_id
FROM (
  SELECT customer_id,
         order_date,
         order_date - ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) grp
  FROM Orders
) t
GROUP BY customer_id, grp
HAVING COUNT(*) > 1;
```

Variation of gaps & islands.

---

# 🧮 7️⃣ Percentage of Department Contribution

```sql
SELECT department_id,
       SUM(salary) AS dept_total,
       ROUND(100.0 * SUM(salary) / SUM(SUM(salary)) OVER (), 2) AS percent_share
FROM Employee
GROUP BY department_id;
```

Used in business reporting questions.

---

# 🏆 8️⃣ Find Top Performer Each Month

**Table: Sales**

| emp_id | sale_amount | sale_date |

```sql
SELECT *
FROM (
  SELECT emp_id,
         DATE_TRUNC('month', sale_date) AS month,
         SUM(sale_amount) AS total_sales,
         RANK() OVER (
           PARTITION BY DATE_TRUNC('month', sale_date)
           ORDER BY SUM(sale_amount) DESC
         ) rnk
  FROM Sales
  GROUP BY emp_id, DATE_TRUNC('month', sale_date)
) t
WHERE rnk = 1;
```

---

# 🔍 9️⃣ Detect Salary Outliers (Above 2× Dept Average)

```sql
SELECT *
FROM Employee e
JOIN (
  SELECT department_id, AVG(salary) avg_sal
  FROM Employee
  GROUP BY department_id
) d ON e.department_id = d.department_id
WHERE e.salary > 2 * d.avg_sal;
```

---

# 🧩 🔟 Find Longest Streak of Activity

```sql
SELECT user_id, MAX(streak) AS longest_streak
FROM (
  SELECT user_id,
         COUNT(*) AS streak
  FROM (
    SELECT user_id,
           login_date,
           login_date - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) grp
    FROM Logins
  ) x
  GROUP BY user_id, grp
) y
GROUP BY user_id;
```

---

## 🧠 What You Just Mastered

These are **advanced SQL interview patterns**:

✅ Gaps & Islands  
✅ Running totals  
✅ Median calculation  
✅ Recursive hierarchy  
✅ Rolling averages  
✅ Ranking per group  
✅ Contribution %  
✅ Outlier detection

If you can solve these in an interview — you're **top-tier SQL** 💪

---

### Next Level Options

Say **NEXT** and we’ll go to:

🔹 Real SQL Case Study (mini project style question)  
🔹 SQL Performance Tuning Interview Questions  
🔹 30 Practice Problems (I’ll quiz you interactively)

Your move 😎