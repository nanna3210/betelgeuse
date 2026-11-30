---
notion_page_id: 3f5db6aa-17a8-8137-8afc-d801b4b5d121
---

## Tables — Logical View vs Physical Reality


## 1️⃣ What Is a Table? (Logical Understanding)

At beginner level, a table represents:

- **An entity** (users, orders, products)
    
- **Columns** = attributes of that entity
    
- **Rows** = individual records
    

Example:

```sql
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  full_name VARCHAR(100),
  email VARCHAR(120) UNIQUE
);
```

Here:

- `users` → entity
    
- `user_id`, `full_name`, `email` → attributes
    
- Each row → one user
    

## 🧾 Logical Structure (How We See It)

```mermaid
flowchart TD
  A[Table: users] --> B[Columns]
  A --> C[Rows]
```

This is how developers think.

But this is **not how the database stores it internally**.

---

## 2️⃣ Physical Reality (How Database Stores It)

A table is actually:

```mermaid
flowchart TD
  A[Table] --> B[File on Disk]
  B --> C[Pages / Blocks]
  C --> D[Rows Stored as Bytes]
```

So internally:

```text
Table
  ↓
File
  ↓
Pages
  ↓
Rows (in binary format)
```

Important:

Database does NOT store a table as a grid.  
It stores it as a file divided into pages.

---

## What Is a Page?

A **page** is the smallest unit of disk read.

Typical size:

- 8KB (PostgreSQL)
    
- 16KB (MySQL InnoDB)
    

Page structure:

```mermaid
flowchart TD
  A[Page] --> B[Header]
  A --> C[Row 1]
  A --> D[Row 2]
  A --> E[Row 3]
  A --> F[Free Space]
```

When the database reads data, it reads **an entire page**, not one row.

---

## Mental Model — Warehouse

Think like this:

```mermaid
flowchart TD
  A[Warehouse] --> B[Boxes]
  B --> C[Items]
```

Warehouse = Table  
Boxes = Pages  
Items = Rows

If you want one item, you open the entire box.

That’s how database works.

---

## Dry Run Example (Step-by-Step Thinking)

Query:

```sql
SELECT user_id, email FROM users;
```

What you think happens:

> It reads only `user_id` and `email`.

What actually happens:

```mermaid
flowchart TD
  A[Query] --> B[Locate Table File]
  B --> C[Read Page 1]
  C --> D[Extract Full Rows]
  D --> E[Remove Unwanted Columns]
  E --> F[Return Result]
```

Important concept:

Even though you select only 2 columns,  
database reads the full row from the page.

Projection (column filtering) happens **after reading**.

---

## Why This Matters

If your table has:

- 1 million rows
    
- 40 rows per page
    

Then:

1,000,000 / 40 = 25,000 pages

A full table scan means reading 25,000 pages.

Now you understand why indexes are important.

---

## Logical Model vs Physical Model

|Logical View (Developer)|Physical View (Database)|
|---|---|
|Table|File|
|Rows|Binary records inside pages|
|Columns|Byte offsets in row|
|SELECT column|Read full page → extract column|

Understanding this difference is the beginning of senior-level thinking.

---

## 🧪 Lab Exercise (Beginner Friendly)

### Step 1 — Create Table

```sql
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  full_name VARCHAR(100),
  email VARCHAR(120)
);
```

### Step 2 — Insert Data

```sql
INSERT INTO users VALUES
(1, 'Ravi Kumar', 'ravi@gmail.com'),
(2, 'Priya Das', 'priya@gmail.com'),
(3, 'Arjun Rao', 'arjun@gmail.com');
```

### Step 3 — Run Query

```sql
SELECT email FROM users;
```

Think deeply:

- It shows only one column.
    
- But internally, database reads the full page.
    
- Then extracts only `email`.
    

---

## 🧠 Beginner Checkpoint Questions

1. What is a table physically?
    
2. What is a page?
    
3. Does database read one row or one page?
    
4. Why does SELECT only one column still read full rows?
    
5. Why can full table scan be slow?
    

If you can answer these confidently, you understand storage basics.

---

# 🏗 What This Chapter Enables

Now you are ready to understand:

- How B-Tree index works
    
- Why index reduces page reads
    
- Why random I/O is slower
    
- Why long-running transactions cause bloat
    
- Why MVCC needs version storage
    

Storage is the root.
---

## Extra Depth - Real World Scenarios

### Scenario 1: Optional Data
If only 10 percent of users have a profile photo, do not add a `photo_url` column with many NULLs. Instead:
- Keep `users` table minimal
- Create `user_profiles` table with optional fields

```mermaid
erDiagram
  USERS ||--o| USER_PROFILES : has
  USERS {
    int user_id PK
    string full_name
  }
  USER_PROFILES {
    int user_id PK, FK
    string photo_url
  }
```

### Scenario 2: Fast Lookups
If you search by email frequently, add a UNIQUE index on `email`.

```sql
CREATE UNIQUE INDEX idx_users_email ON users(email);
```

### Scenario 3: Growth Planning
If table grows beyond millions of rows, table scans become expensive. Indexing and good modeling become mandatory.

## Micro-Lab - Index Effect
1. Create `users` with 1,000,000 rows.
2. Query by email without index.
3. Add index on email and rerun.
4. Compare execution plans.

