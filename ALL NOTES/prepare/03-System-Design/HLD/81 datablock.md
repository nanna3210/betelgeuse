---
notion_page_id: 3f5db6aa-17a8-81ea-8e1a-c6d2d6606409
---
Good one 👍 — let’s clarify.

### 📌 What is a **Data Block**?

A **data block** is the **smallest unit of storage** that a database uses to read or write data from disk.

- In **Oracle**, it’s literally called a _data block_.
    
- In **SQL Server**, it’s called a _page_ (usually 8 KB).
    
- In **PostgreSQL**, it’s also called a _page_ (8 KB by default).
    
- In **MySQL InnoDB**, it’s called a _page_ (16 KB by default).
    

So, the term “block” = “page” depending on the database engine.

---

### 🔹 Structure of a Data Block

A block is not just raw data — it has **internal sections**:

1. **Block Header**
    
    - Metadata about the block (ID, transaction info, type, free space pointer).
        
2. **Table Directory / Row Directory**
    
    - Keeps track of rows stored in this block.
        
3. **Free Space**
    
    - Space available for new inserts/updates.
        
4. **Row Data (Records)**
    
    - The actual table rows (data values).
        
5. **Offset/Slot Array**
    
    - Pointers to rows inside the block (so the DB can find rows fast).
        

---

### 🔹 Relationship Between Block, Extent, and Segment

- **Block** = smallest unit (e.g., 8 KB).
    
- **Extent** = a group of blocks (e.g., 64 KB = 8 blocks).
    
- **Segment** = collection of extents that belong to one object (table, index, etc.).
    
- **Tablespace** = collection of segments.
    

---

### 🔹 Example (Oracle default: 8 KB block)

- If you have a table with 1 million rows, those rows are stored across many **blocks**.
    
- When you run a query, the DB engine fetches whole **blocks** from disk into memory, not individual rows.
    
- That’s why indexing and clustering are important → they reduce the number of blocks that must be read.
    

---

⚡ Do you want me to make an **Obsidian-friendly diagram** showing:  
**Tablespace → Segment → Extent → Block → Row** hierarchy?