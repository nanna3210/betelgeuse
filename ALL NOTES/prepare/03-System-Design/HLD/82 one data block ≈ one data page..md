---
notion_page_id: 3f5db6aa-17a8-813f-8617-f2fc46b7c76f
---
Exactly ✅ — in most relational databases, **one data block ≈ one data page**.

But let me be precise:

---

### 📌 General Rule

- **Oracle** calls the smallest unit a **Data Block** (default 8 KB, but can be 2 KB, 4 KB, 16 KB, 32 KB).
    
- **SQL Server** calls it a **Page** (always 8 KB).
    
- **PostgreSQL** calls it a **Page** (default 8 KB).
    
- **MySQL InnoDB** calls it a **Page** (default 16 KB, but can be configured).
    

So, depending on the database vendor, the terminology changes, but **functionally they mean the same thing**.

---

### 📌 Important Point

👉 A **page/block** is the smallest **I/O unit**:

- When the DB reads from disk, it always reads a whole page/block (e.g., 8 KB).
    
- When it writes, it writes back the whole page/block, not individual rows.
    

So:

- **1 Data Page in SQL Server/Postgres** = **1 Data Block in Oracle**
    

---

### ⚡ Example

If your row size = 200 bytes, and page/block size = 8 KB (8192 bytes):

- One block can hold roughly **40 rows** (8192 ÷ 200).
    
- If you query row #5000, the DB will load the **entire block containing it** into memory.
    

---

Would you like me to draw a **diagram showing 1 extent (64 KB) → 8 pages/blocks (8 KB each) → rows inside each page/block**, so you can visualize the 1:1 relationship?