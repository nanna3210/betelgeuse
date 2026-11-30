---
notion_page_id: 3f5db6aa-17a8-817f-8236-fd5f7e8c87d1
---
Love that approach — we’ll build this like a pro, step by step 💪  
We’ll start with:

# ⭐ Real SQL Interview Questions — Company Style (Set 1)

These are the _style_ of questions asked in companies like **Amazon, Google, Infosys, TCS**

---

## 🧱 Question 1: Find the Second Highest Salary (No LIMIT)

**Table: Employee**

|id|name|salary|
|---|---|---|

### ✅ Solution

```sql
SELECT MAX(salary) AS second_highest
FROM Employee
WHERE salary < (SELECT MAX(salary) FROM Employee);
```

### 🧠 What Interviewer Checks

- Understanding of **subqueries**
    
- Handling ranking **without LIMIT/TOP**
    

---

## 🧱 Question 2: Find Employees Earning More Than Department Average

| id | name | salary | department_id |

### ✅ Solution

```sql
SELECT e.name, e.salary
FROM Employee e
JOIN (
    SELECT department_id, AVG(salary) AS avg_sal
    FROM Employee
    GROUP BY department_id
) d ON e.department_id = d.department_id
WHERE e.salary > d.avg_sal;
```

### 🧠 Concept Tested

- Aggregation
    
- JOIN with grouped result
    

---

## 🧱 Question 3: Find Duplicate Emails

| id | name | email |

### ✅ Solution

```sql
SELECT email, COUNT(*)
FROM Employee
GROUP BY email
HAVING COUNT(*) > 1;
```

### 🧠 Concept Tested

- GROUP BY + HAVING
    

---

## 🧱 Question 4: Find Employees Who Joined Most Recently

| id | name | join_date |

### ✅ Solution

```sql
SELECT *
FROM Employee
WHERE join_date = (SELECT MAX(join_date) FROM Employee);
```

### 🧠 Concept Tested

- Subquery with MAX
    

---

## 🧱 Question 5: Find Employees Who Never Made a Sale

**Employee** | **Sales**

| emp_id | sale_id |

### ✅ Solution

```sql
SELECT e.name
FROM Employee e
LEFT JOIN Sales s ON e.id = s.emp_id
WHERE s.sale_id IS NULL;
```

### 🧠 Concept Tested

- LEFT JOIN + NULL filtering
    

---

## 🧱 Question 6: Find Top 3 Salaries Per Department

### ✅ Solution

```sql
SELECT *
FROM (
  SELECT *,
         DENSE_RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) rnk
  FROM Employee
) t
WHERE rnk <= 3;
```

### 🧠 Concept Tested

- Window functions
    
- PARTITION BY
    

---

## 🧱 Question 7: Find Consecutive Login Days (User Activity Problem)

| user_id | login_date |

### ✅ Solution

```sql
SELECT user_id, login_date
FROM (
  SELECT user_id,
         login_date,
         login_date - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS grp
  FROM Logins
) t
GROUP BY user_id, grp
HAVING COUNT(*) >= 3;
```

### 🧠 Concept Tested

- Advanced window grouping trick
    
- Pattern detection in dates
    

---

## 🧱 Question 8: Swap Male/Female Values in One Query

| id | name | gender |

### ✅ Solution

```sql
UPDATE Employee
SET gender = CASE 
    WHEN gender = 'Male' THEN 'Female'
    ELSE 'Male'
END;
```

### 🧠 Concept Tested

- CASE statement
    

---

## 🧱 Question 9: Find the Missing IDs in a Sequence

|id|
|---|

### ✅ Solution

```sql
SELECT t1.id + 1 AS missing_id
FROM Employee t1
LEFT JOIN Employee t2 ON t1.id + 1 = t2.id
WHERE t2.id IS NULL;
```

### 🧠 Concept Tested

- Self join gap detection
    

---

## 🧱 Question 🔟: Get the First Order Per Customer

| order_id | customer_id | order_date |

### ✅ Solution

```sql
SELECT *
FROM (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) rn
  FROM Orders
) t
WHERE rn = 1;
```

### 🧠 Concept Tested

- ROW_NUMBER
    
- First/last record per group
    

---

## ✅ Covered Skills So Far

✔ Subqueries  
✔ Aggregation  
✔ Joins  
✔ Window Functions  
✔ CASE  
✔ Gap detection  
✔ Group filtering

---

### 🚀 Next Step (Tell me “NEXT” when ready)

We’ll move to:

**Set 2 — Harder Real Interview Problems**

- Gaps & Islands
    
- Running totals
    
- Median salary
    
- Hierarchy queries
    
- Rolling averages
    

Ready when you are 😎