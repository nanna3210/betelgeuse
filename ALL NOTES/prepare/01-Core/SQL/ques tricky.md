---
notion_page_id: 3f5db6aa-17a8-814a-85a3-c7443f822bea
---
Let’s level up 😎  
Here are **Tricky JOIN Interview Problems** + **Window Function Must-Know Questions** — exactly the kind that show up in real SQL rounds.

---

# 🔥 PART 1 — Tricky JOIN Interview Questions

## 🧱 Sample Tables

**Employee**

|id|name|department_id|salary|manager_id|
|---|---|---|---|---|

**Department**

|id|dept_name|
|---|---|

---

### 1️⃣ List Employees With Their Department Names

```sql
SELECT e.name, d.dept_name
FROM Employee e
JOIN Department d ON e.department_id = d.id;
```

---

### 2️⃣ Find Employees Who Do NOT Belong to Any Department

```sql
SELECT e.name
FROM Employee e
LEFT JOIN Department d ON e.department_id = d.id
WHERE d.id IS NULL;
```

---

### 3️⃣ Find Departments With No Employees

```sql
SELECT d.dept_name
FROM Department d
LEFT JOIN Employee e ON d.id = e.department_id
WHERE e.id IS NULL;
```

---

### 4️⃣ Find Employees and Their Managers' Names (Self Join)

```sql
SELECT e.name AS employee, m.name AS manager
FROM Employee e
LEFT JOIN Employee m ON e.manager_id = m.id;
```

---

### 5️⃣ Find Employees Who Earn More Than Their Manager

```sql
SELECT e.name
FROM Employee e
JOIN Employee m ON e.manager_id = m.id
WHERE e.salary > m.salary;
```

---

### 6️⃣ Count Employees in Each Department (Including Empty)

```sql
SELECT d.dept_name, COUNT(e.id) AS total
FROM Department d
LEFT JOIN Employee e ON d.id = e.department_id
GROUP BY d.dept_name;
```

---

### 7️⃣ Find Departments Where Average Salary > Company Average

```sql
SELECT d.dept_name
FROM Employee e
JOIN Department d ON e.department_id = d.id
GROUP BY d.dept_name
HAVING AVG(e.salary) > (SELECT AVG(salary) FROM Employee);
```

---

### 8️⃣ Find Duplicate Department Assignments (Bad Data Detection)

```sql
SELECT department_id, COUNT(*)
FROM Employee
GROUP BY department_id
HAVING COUNT(*) > 1;
```

---

### 9️⃣ Show All Employees and Departments (Even If No Match)

```sql
SELECT e.name, d.dept_name
FROM Employee e
FULL OUTER JOIN Department d
ON e.department_id = d.id;
```

_(Use UNION of LEFT + RIGHT JOIN in MySQL)_

---

### 🔟 Find Employees Who Work in Same Department as 'John'

```sql
SELECT e.name
FROM Employee e
JOIN Employee j ON e.department_id = j.department_id
WHERE j.name = 'John'
AND e.name <> 'John';
```

---

# 🚀 PART 2 — Window Function Interview Questions

Window functions are **interview gold** right now.

---

### 1️⃣ Assign Row Numbers to Employees by Salary

```sql
SELECT name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num
FROM Employee;
```

---

### 2️⃣ Rank Employees by Salary (Skip Ranks)

```sql
SELECT name, salary,
       RANK() OVER (ORDER BY salary DESC) AS rank_num
FROM Employee;
```

---

### 3️⃣ Rank Without Skipping (Dense Rank)

```sql
SELECT name, salary,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rank
FROM Employee;
```

---

### 4️⃣ Find Highest Salary in Each Department

```sql
SELECT *
FROM (
  SELECT e.*,
         RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) rnk
  FROM Employee e
) t
WHERE rnk = 1;
```

---

### 5️⃣ Running Total of Salaries

```sql
SELECT name, salary,
       SUM(salary) OVER (ORDER BY id) AS running_total
FROM Employee;
```

---

### 6️⃣ Find Previous Employee Salary (LAG)

```sql
SELECT name, salary,
       LAG(salary) OVER (ORDER BY salary) AS prev_salary
FROM Employee;
```

---

### 7️⃣ Find Next Employee Salary (LEAD)

```sql
SELECT name, salary,
       LEAD(salary) OVER (ORDER BY salary) AS next_salary
FROM Employee;
```

---

### 8️⃣ Find Salary Difference From Previous Employee

```sql
SELECT name, salary,
       salary - LAG(salary) OVER (ORDER BY salary) AS diff
FROM Employee;
```

---

### 9️⃣ Find Top 2 Salaries Per Department

```sql
SELECT *
FROM (
  SELECT e.*,
         DENSE_RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) rnk
  FROM Employee e
) t
WHERE rnk <= 2;
```

---

### 🔟 Percentage Contribution of Each Employee Salary

```sql
SELECT name, salary,
       ROUND(100.0 * salary / SUM(salary) OVER (), 2) AS percent_share
FROM Employee;
```

---

## 🧠 Interviewer Secret

If you use:

- `PARTITION BY`
    
- `ROW_NUMBER()`
    
- `DENSE_RANK()`
    
- `LAG/LEAD`
    

👉 Interviewer instantly knows you're **advanced level**

---

If you want next, I can give you:

⭐ **Real SQL questions asked by Amazon / Google / Infosys**  
⭐ **30 SQL query practice problems (with tables + answers)**  
⭐ **SQL performance tuning interview questions**

Which path do you want next?