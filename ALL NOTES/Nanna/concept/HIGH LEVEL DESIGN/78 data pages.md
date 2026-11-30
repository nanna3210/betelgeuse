---
notion_page_id: 3f5db6aa-17a8-811a-bd21-dc2c378c7943
---
Yes ✅ you’re absolutely right, Nanna — let’s go a bit **behind the scenes** into how databases actually store data at the **page level**.

---

# ⚡ Data Pages in Databases

- Most relational databases (SQL Server, MySQL InnoDB, PostgreSQL, Oracle, etc.) store data in **fixed-size pages (blocks)**.
    
- In **SQL Server**, a page is **8 KB**.
    
- In **PostgreSQL**, default block size is **8 KB** (can be configured at build time).
    
- In **MySQL (InnoDB)**, default page size is **16 KB** (but can also be 4 KB or 8 KB in some configs).
    

👉 So yes, **8 KB is the most common page size**, but it can vary by database engine.

---

# 🔑 What happens inside a page?

- Each **data page** can store **multiple rows** from a table.
    
- The **number of rows per page** depends on:
    
    - **Row size** (how many bytes one row takes).
        
    - **Fixed vs variable length columns**.
        

Example:

- If a row is 800 bytes → `8 KB / 800 ≈ 10 rows per page`.
    
- If a row is 100 bytes → `8 KB / 100 ≈ 80 rows per page`.
    

---

# 📂 Types of Pages

Databases organize different things in different page types:

1. **Data pages** → Store actual row data.
    
2. **Index pages** → Store B-Tree nodes (pointers + keys).
    
3. **LOB (Large Object) pages** → Store text, blobs, clobs if they don’t fit in a row.
    
4. **IAM (Index Allocation Map)** or equivalent → Track which extents/pages belong to an object.
    

---

# 📊 Storage Hierarchy

- **Page** → Basic storage unit (8 KB).
    
- **Extent** → Group of 8 pages (64 KB).
    
- **File** → Extents are stored in data files on disk.
    

---

# ⚡ Example

Suppose we have a **users table**:

```sql
CREATE TABLE users (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100)
);
```

- Each row might be ~200 bytes.
    
- On an **8 KB page**, we can store about **40 rows per page**.
    
- If we insert 100,000 rows → DB needs `100000 / 40 ≈ 2500 pages`.
    

The **index B-Tree** then points to these pages for fast lookup.

---

# 📊 Mermaid Visualization

```mermaid
flowchart TD
    A[Data_File] --> B[Extent_1_64KB]
    A --> C[Extent_2_64KB]

    B --> P1[Page_1_8KB]
    B --> P2[Page_2_8KB]
    B --> P3[Page_3_8KB]
    B --> P4[Page_4_8KB]

    C --> P5[Page_5_8KB]
    C --> P6[Page_6_8KB]

    P1 --> R1[Row_1]
    P1 --> R2[Row_2]
    P1 --> R3[Row_3]

    P2 --> R4[Row_4]
    P2 --> R5[Row_5]

    P5 --> R6[Row_6]
    P5 --> R7[Row_7]

```

---

✅ So yes — behind the scenes, the **8 KB page** is the fundamental unit, and **multiple rows live inside one page**, unless rows are too large (in which case they spill into LOB pages).

---

Would you like me to also explain **how indexes point to these pages** (like B-Tree leaf nodes mapping to data pages)?