---
notion_page_id: 3f5db6aa-17a8-81fd-83f6-fe8ff05a15b0
---
Yesss, this is the good stuff 😎🔥  
Here are **20 super-important practical SQL interview questions with solutions** — the ones interviewers _love_.

---

## 🧱 Assume This Table

```sql
Employee(
  id INT,
  name VARCHAR(50),
  salary INT,
  department VARCHAR(50),
  manager_id INT
)
```

---

### 1️⃣ Find the **2nd Highest Salary**

```sql
SELECT MAX(salary) 
FROM Employee 
WHERE salary < (SELECT MAX(salary) FROM Employee);
```

---

### 2️⃣ Find the **Nth Highest Salary** (e.g., 3rd)

```sql
SELECT salary
FROM (
  SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) rnk
  FROM Employee
) t
WHERE rnk = 3;
```

---

### 3️⃣ Find Employees Who Earn More Than Their Manager

```sql
SELECT e.name
FROM Employee e
JOIN Employee m ON e.manager_id = m.id
WHERE e.salary > m.salary;
```

---

### 4️⃣ Find Duplicate Records (by name)

```sql
SELECT name, COUNT(*)
FROM Employee
GROUP BY name
HAVING COUNT(*) > 1;
```

---

### 5️⃣ Delete Duplicate Rows (Keep One)

```sql
DELETE FROM Employee
WHERE id NOT IN (
  SELECT MIN(id)
  FROM Employee
  GROUP BY name, salary
);
```

---

### 6️⃣ Find Employees Without a Manager

```sql
SELECT *
FROM Employee
WHERE manager_id IS NULL;
```

---

### 7️⃣ Find Top 3 Highest Salaries

```sql
SELECT DISTINCT salary
FROM Employee
ORDER BY salary DESC
LIMIT 3;
```

_(Use `FETCH FIRST 3 ROWS ONLY` in some databases)_

---

### 8️⃣ Count Employees in Each Department

```sql
SELECT department, COUNT(*) AS total_employees
FROM Employee
GROUP BY department;
```

---

### 9️⃣ Find Departments With More Than 5 Employees

```sql
SELECT department
FROM Employee
GROUP BY department
HAVING COUNT(*) > 5;
```

---

### 🔟 Find the Highest Salary in Each Department

```sql
SELECT department, MAX(salary) AS highest_salary
FROM Employee
GROUP BY department;
```

---

### 1️⃣1️⃣ Get Employees With Highest Salary in Each Department

```sql
SELECT e.*
FROM Employee e
JOIN (
  SELECT department, MAX(salary) AS max_salary
  FROM Employee
  GROUP BY department
) d
ON e.department = d.department
AND e.salary = d.max_salary;
```

---

### 1️⃣2️⃣ Find Employees Joined in the Last 30 Days

```sql
SELECT *
FROM Employee
WHERE join_date >= CURRENT_DATE - INTERVAL '30 days';
```

---

### 1️⃣3️⃣ Find the Total Salary of Each Department

```sql
SELECT department, SUM(salary) AS total_salary
FROM Employee
GROUP BY department;
```

---

### 1️⃣4️⃣ Find Employees Whose Name Starts With 'A'

```sql
SELECT *
FROM Employee
WHERE name LIKE 'A%';
```

---

### 1️⃣5️⃣ Find Employees With Salary Between 50k and 100k

```sql
SELECT *
FROM Employee
WHERE salary BETWEEN 50000 AND 100000;
```

---

### 1️⃣6️⃣ Get the Last Record Inserted

```sql
SELECT *
FROM Employee
ORDER BY id DESC
LIMIT 1;
```

---

### 1️⃣7️⃣ Remove All Records but Keep Table Structure

```sql
TRUNCATE TABLE Employee;
```

---

### 1️⃣8️⃣ Update Salary of All Employees by 10%

```sql
UPDATE Employee
SET salary = salary * 1.10;
```

---

### 1️⃣9️⃣ Swap Two Column Values

```sql
UPDATE Employee
SET salary = manager_id,
    manager_id = salary;
```

---

### 2️⃣0️⃣ Find Employees Who Have the Same Salary

```sql
SELECT *
FROM Employee
WHERE salary IN (
  SELECT salary
  FROM Employee
  GROUP BY salary
  HAVING COUNT(*) > 1
);
```

---

## 💡 Pro Tip for Interviews

When solving SQL questions:

1. First think in **plain English**
    
2. Then translate to **GROUP BY / JOIN / SUBQUERY**
    
3. Finally optimize using **window functions**
    

---

If you want, next I can give you:  
✅ **Tricky JOIN interview problems**  
✅ **Window function interview set**  
✅ **Real company SQL test questions**

Pick your next boss level 🚀