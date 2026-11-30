---
notion_page_id: 3f5db6aa-17a8-8107-95b7-ef9235838fe7
---
Great question 👌 — let’s tie **B-Tree traversal** back into **databases (DBs)**, since that’s where it’s most important.

---

# 🌳 B-Trees in Databases

- Databases (like MySQL, PostgreSQL, Oracle) use **B-Trees (and B+ Trees)** for **indexes**.
    
- Why?
    
    - **Balanced height** → keeps reads/writes efficient (`O(log n)`).
        
    - **Disk friendly** → each node = one **data block/page** (usually 4KB / 8KB).
        
    - **Traversal = following pointers** across disk pages.
        

---

## 📘 Example Table

Imagine we have a table:

|EmpID|Name|Dept|
|---|---|---|
|5|Alice|HR|
|6|Bob|IT|
|7|Carol|IT|
|10|David|HR|
|12|Eva|Sales|
|17|Frank|IT|
|20|Grace|HR|
|30|Henry|Sales|

And we create an **index on EmpID**:

```sql
CREATE INDEX idx_empid ON Employee(EmpID);
```

The DB will build a **B+ Tree**.

---

## 🔎 Index B+ Tree (Order = 3)

After inserting `[5,6,7,10,12,17,20,30]`:

```
             [10 | 20]   ← Root Node (Index Page)
            /    |    \
 [5 | 6 | 7]  [12 | 17]  [30]   ← Leaf Nodes (Data Pointers)
```

- **Root**: index page → holds separators (`10`, `20`)
    
- **Leaves**: contain keys **+ pointers to actual table rows**
    

---

## ✅ Traversal in DB Context

### 1. **In-order Traversal**

- DB follows **left → key → right** rule.
    
- Gives sorted EmpIDs: `5, 6, 7, 10, 12, 17, 20, 30`
    
- That’s how DB can run:
    
    ```sql
    SELECT * FROM Employee ORDER BY EmpID;
    ```
    
    efficiently without scanning the whole table.
    

---

### 2. **Searching**

If you run:

```sql
SELECT * FROM Employee WHERE EmpID = 17;
```

Traversal looks like:

1. Root `[10 | 20]` → 17 is between `10` and `20` → follow middle pointer.
    
2. Middle node `[12 | 17]` → found key `17`.
    
3. Use pointer to fetch Frank’s row in the table.
    

👉 Only **2 page reads** instead of scanning 8 rows.

---

### 3. **Range Queries**

```sql
SELECT * FROM Employee WHERE EmpID BETWEEN 6 AND 17;
```

Traversal:

- Start at 6 (root → left leaf).
    
- Sequentially read leaf nodes until reaching 17.
    
- Return rows `[6, 7, 10, 12, 17]`.
    

👉 This is why **range queries** are super fast on B+ Tree indexes.

---

## 📊 Mermaid DB B+ Tree Diagram

```mermaid
graph TD
    Root["Root: [10 | 20]"]
    L1["Leaf: [5 | 6 | 7] → rows"]
    L2["Leaf: [12 | 17] → rows"]
    L3["Leaf: [30] → rows"]

    Root --> L1
    Root --> L2
    Root --> L3
```

---

✅ **Summary (DB context):**

- **Traversal** in B/B+ Trees = how DBs walk through index nodes.
    
- **Search** = guided traversal down the tree (logarithmic steps).
    
- **Range queries** = sequential traversal across leaves.
    
- **In-order traversal** = what makes `ORDER BY`, `BETWEEN`, and index scans efficient.
    

---

Do you want me to also explain **the difference between B-Tree and B+ Tree in databases** with diagrams? That’s the key to understanding **why DBs actually prefer B+ Trees**.