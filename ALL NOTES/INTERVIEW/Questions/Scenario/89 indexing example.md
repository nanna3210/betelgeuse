---
notion_page_id: 3f5db6aa-17a8-819d-9c5f-e28f9f4da308
---
Perfect idea 🚀 — let’s do a **hands-on demo with MySQL** so you can see how indexing + B+ Tree works in practice.

---

# 🛠 Step 1: Create Sample Table

We’ll create an `Employee` table with and without indexes.

```sql
CREATE DATABASE demo_index;
USE demo_index;

-- Create Employee table
CREATE TABLE Employee (
    EmpID INT PRIMARY KEY,
    Name VARCHAR(50),
    Dept VARCHAR(50)
);
```

---

# 🛠 Step 2: Insert Sample Data

```sql
INSERT INTO Employee (EmpID, Name, Dept) VALUES
(5, 'Alice', 'HR'),
(6, 'Bob', 'Finance'),
(7, 'Charlie', 'IT'),
(12, 'David', 'Finance'),
(17, 'Eve', 'HR'),
(20, 'Frank', 'IT'),
(25, 'Grace', 'Finance'),
(30, 'Ivy', 'HR');
```

---

# 🛠 Step 3: Query Without Index

Right now, the only index is on `EmpID` (because it’s the primary key).  
Let’s query using **another column** that is not indexed:

```sql
EXPLAIN SELECT * FROM Employee WHERE Name = 'Eve';
```

👉 You’ll see:

- `type = ALL` (full table scan).
    
- MySQL scans **all rows** to find Eve.
    

---

# 🛠 Step 4: Add Index

Let’s add an index on `Name`.

```sql
CREATE INDEX idx_name ON Employee(Name);
```

Now re-run:

```sql
EXPLAIN SELECT * FROM Employee WHERE Name = 'Eve';
```

👉 You’ll see:

- `type = ref` (index lookup).
    
- MySQL uses `idx_name`.
    
- Much faster → it navigates the **B+ Tree** for `Eve` instead of scanning all rows.
    

---

# 🛠 Step 5: Range Query Example

```sql
EXPLAIN SELECT * FROM Employee WHERE EmpID BETWEEN 7 AND 25;
```

- MySQL will use the **clustered index on EmpID** (because it’s the primary key).
    
- It will **navigate the B+ Tree** to `7` → then follow the **linked leaves** up to `25`.
    
- This is efficient compared to scanning the entire table.
    

---

# 🛠 Step 6: See the Indexes

```sql
SHOW INDEXES FROM Employee;
```

You’ll see:

- `PRIMARY` (clustered index on EmpID).
    
- `idx_name` (non-clustered index on Name).
    

---

# 📊 Visualizing the Flow

If you run:

```sql
SELECT * FROM Employee WHERE EmpID BETWEEN 7 AND 25;
```

👉 Internally:

```mermaid
graph TD
    Root["Root: [10 | 20]"]
    C1["Leaf: [5, 6, 7]"]
    C2["Leaf: [12, 17]"]
    C3["Leaf: [20, 25, 30]"]

    Root --> C1
    Root --> C2
    Root --> C3

    %% highlight range
    C1 -->|start: 7| C2
    C2 -->|next| C3
```

- Start at Root → Leaf with 7.
    
- Scan sequentially in sorted order: 7, 12, 17, 20, 25.
    

---

⚡ Now, you’ll actually see the difference in query plan (`EXPLAIN`) between full scan vs index scan.

👉 Do you want me to also show you how to **measure execution time** with and without index so you can compare performance in practice?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

