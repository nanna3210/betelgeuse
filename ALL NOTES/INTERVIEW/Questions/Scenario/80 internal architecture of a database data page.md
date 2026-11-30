---
notion_page_id: 3f5db6aa-17a8-8136-a0e9-fa0d42660362
---

Great question 👍 You’re asking about the **internal architecture of a database data page** (like in SQL Server, PostgreSQL, MySQL – all use the same general idea). Let me break it down for you:

---

## 🏗️ Structure of a Data Page

A data page is usually **8 KB (8192 bytes)** in most databases.  
It is divided into **3 main parts**:

1. **Page Header (fixed size, ~96 bytes)**
    
    - Metadata about the page.
        
    - Stores:
        
        - Page ID (which file & which page number)
            
        - Page type (data, index, IAM, etc.)
            
        - Free space info
            
        - Transaction/LSN (for recovery)
            
        - Checksum/version
            
2. **Data Records (variable size)**
    
    - Actual rows/tuples are stored here.
        
    - Rows are not necessarily stored in strict order → DB uses an **offset table** to locate them.
        
    - Each row can be:
        
        - **In-row** data (fits inside the page)
            
        - **Overflow/LOB pointer** (for very large values like text, BLOBs)
            
3. **Row Offset Table (slot array, grows backwards from page end)**
    
    - Contains **pointers to the rows** in the page.
        
    - Each entry in this slot array is 2 bytes → tells “where inside the page the row starts”.
        
    - Rows may move inside the page during updates, but **offset table keeps logical ordering**.
        

---

## 📊 Diagram: Data Page Layout

```mermaid
flowchart TB
    A[Page Start] --> H[Page Header ~96 bytes]
    H --> D1[Row 1 - Data Record]
    D1 --> D2[Row 2 - Data Record]
    D2 --> Dn[Row N - Data Record]
    Dn --> F[Free Space]
    F --> OT[Row Offset Table - Slot Array]
    OT --> AE[Page End]


```

---

## Example (Suppose 3 rows in page)

- **Header**: PageID=42, Type=Data, FreeSpace=1024B, LSN=XYZ
    
- **Data**:
    
    - Row1: {ID=1, Name=Alice}
        
    - Row2: {ID=2, Name=Bob}
        
    - Row3: {ID=3, Name=Charlie}
        
- **Offset Table**:
    
    - Slot 0 → Row3 address
        
    - Slot 1 → Row2 address
        
    - Slot 2 → Row1 address
        

👉 Notice: Even if Row2 physically shifts after an update, offset table ensures queries can still find it.

---

✅ So in summary:

- **Header** = page metadata
    
- **Data Records** = actual row contents
    
- **Offset Table** = logical row directory
    

---

Would you like me to also draw the **internal view of a row (record structure)** (like fixed-length cols, variable-length cols, NULL bitmap) to complete the picture?

Great question 👌 — let’s break it down.

### 📌 What is the **Offset Array** (a.k.a. **Slot Array**) in a database page?

At the **end of every data page**, databases (like SQL Server, PostgreSQL, MySQL InnoDB) keep a small structure called the **Row Offset Array**.

It is basically a **list of pointers (offsets)** that tell the engine _where each row starts inside the page_.

---

### 🔹 Why is it needed?

- Rows inside a page are not guaranteed to be in order (due to updates, deletes, fragmentation).
    
- Instead of scanning blindly, the DB engine looks at the **offset array** to quickly jump to the location of a row.
    
- This allows efficient row access, even if rows move around inside the page.
    

---

### 🔹 What does it hold?

Each entry in the offset array holds:

- The **byte offset** (distance from the start of the page) where the corresponding row begins.
    
- Usually **2 bytes per row** (since a page is 8 KB = 8192 bytes, a 2-byte pointer is enough).
    

So, if a page has 100 rows → the offset array has 100 pointers (200 bytes total).

---

### 🔹 Example

Suppose we have a page (8 KB) with 3 rows.

|Row|Offset in page|Stored in Offset Array|
|---|---|---|
|Row 1|120 bytes|120|
|Row 2|250 bytes|250|
|Row 3|400 bytes|400|

At the **end of the page**, the array looks like:

```
[400] [250] [120]
```

👉 Notice: offsets are usually stored **in reverse order** (last row inserted has the first slot).

---

### 🔹 Analogy

Think of a **book’s index at the end**:

- Rows = content of the book.
    
- Offset array = index at the back telling you exactly where each chapter starts.
    

---

⚡ Would you like me to draw an **Obsidian-friendly diagram** showing a **Page with Rows + Offset Array at the end** so you can visualize this?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

