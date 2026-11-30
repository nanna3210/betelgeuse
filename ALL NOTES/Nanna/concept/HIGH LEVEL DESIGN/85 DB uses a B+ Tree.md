---
notion_page_id: 3f5db6aa-17a8-81df-8b85-ccf7b04d6cb8
---
Perfect timing 🚀 — this is the **heart of database indexing**. Let me break it down step by step with **how a DB uses a B+ Tree in operations** like search, insert, delete, range queries.

---

# 🌳 Why DBs Use **B+ Trees** (Not plain B-Trees)

- **B-Tree**: Keys + data stored in all nodes (internal + leaf).
    
- **B+ Tree**:
    
    - Internal nodes = **only keys + child pointers** (like navigation).
        
    - Leaf nodes = **all actual keys + row pointers** (and linked together).
        
    - Leaves are linked in a **linked list** for fast sequential scans.
        

👉 This design is disk/page friendly, keeps the tree shallow, and speeds up **range queries**.

---

# 🛠 How DB Uses B+ Trees

### 1. **Searching (Point Lookup)**

Query:

```sql
SELECT * FROM Employee WHERE EmpID = 17;
```

Flow:

1. Start at **Root Page**. Compare 17 against separator keys.
    
    - If keys are `[10 | 20]`, 17 lies between → go to middle child.
        
2. Traverse to **Leaf Page** `[12 | 17]`.
    
3. Found 17 → follow row pointer → fetch full row (Frank).
    

⚡ Cost: `O(log n)` page reads (usually **2–3 disk I/Os max**).

---

### 2. **Range Queries**

Query:

```sql
SELECT * FROM Employee WHERE EmpID BETWEEN 12 AND 30;
```

Flow:

1. Root → find 12 → go to leaf `[12 | 17]`.
    
2. Read rows 12, 17.
    
3. Follow **leaf-level linked list** to next leaf `[20 | 30]`.
    
4. Read rows 20, 30.
    

👉 No need to traverse back up the tree — just scan **leaf chain**.  
This is why `BETWEEN`, `ORDER BY`, and `LIKE 'abc%'` are so fast with indexes.

---

### 3. **Insertion**

Query:

```sql
INSERT INTO Employee VALUES (25, 'Ivy', 'HR');
```

Flow:

1. Traverse tree → find leaf `[20 | 30]`.
    
2. Insert key 25.
    
    - If leaf has space → just insert in sorted order.
        
    - If leaf is **full** → **split leaf** into `[20 | 25]` and `[30]`.
        
    - Promote separator `30` into parent node.
        
3. DB maintains balance automatically.
    

---

### 4. **Deletion**

Query:

```sql
DELETE FROM Employee WHERE EmpID = 12;
```

Flow:

1. Traverse to leaf `[12 | 17]`.
    
2. Delete 12.
    
3. If page underflows (too empty), DB **merges nodes** or **borrows from siblings** to maintain balance.
    

---

### 5. **Index-only Scan (no row fetch)**

Query:

```sql
SELECT EmpID FROM Employee;
```

- Since **all keys are in leaf nodes**, DB can just scan the **leaf linked list** without touching the table heap → much faster.
    
- That’s why in Postgres/MySQL EXPLAIN, you’ll see **index-only scan**.
    

---

# 📊 Mermaid Diagram (B+ Tree in DB)

```mermaid
graph TD
    Root["Root Node: [10 | 20] (Index Page)"]
    L1["Leaf: [5 | 6 | 7] → Row Pointers"]
    L2["Leaf: [12 | 17] → Row Pointers"]
    L3["Leaf: [20 | 25 | 30] → Row Pointers"]

    Root --> L1
    Root --> L2
    Root --> L3

    %% Leaf-level linked list
    L1 -->|Next| L2
    L2 -->|Next| L3
```

---

# ✅ Summary

- DB **uses B+ Tree** for indexes.
    
- **Search**: traverse root → leaf (log n).
    
- **Range queries**: scan leaves via linked list.
    
- **Insert/Delete**: split/merge nodes to keep balance.
    
- **Index-only scans**: use leaf-level keys without table lookup.
    

👉 The **linked leaf nodes** make B+ Trees especially good for **database workloads** compared to plain B-Trees.

---

Would you like me to also show you how this ties into **clustered vs non-clustered indexes** (where the B+ Tree either stores the whole row in leaves vs just pointers)? That’s where things get even more interesting.

Exactly 👍 — you caught one of the **key properties of a B+ Tree** used in databases:

➡️ The **bottom (leaf level)** of the tree is always **sorted by key values**.

Let me explain why and what it means in practice:

---

## 🌳 B+ Tree Property

- **Internal nodes** (root + intermediate levels) = just _keys_ for navigation.
    
- **Leaf nodes** = contain **all actual keys in sorted order** + **row pointers (RIDs)**.
    
- **Leaves are linked** together in a **doubly-linked list** for fast traversal.
    

So at the **bottom of the tree**:

- All keys appear in sorted order.
    
- Makes **range queries & ORDER BY queries** efficient.
    

---

## 🔎 Example

Suppose Employee table indexed by `EmpID`:

```
5, 6, 7, 12, 17, 20, 25, 30
```

### B+ Tree Structure:

```mermaid
graph TD
    Root["Root: [10 | 20]"]
    C1["Leaf: [5, 6, 7]"]
    C2["Leaf: [12, 17]"]
    C3["Leaf: [20, 25, 30]"]

    Root --> C1
    Root --> C2
    Root --> C3

    %% Leaf chain
    C1 -->|next| C2
    C2 -->|next| C3
```

At the **bottom (leaf level)**:

```
[5,6,7] → [12,17] → [20,25,30]
```

👉 This sequence is **sorted** and directly linked.

---

## ✅ Benefits of Sorted Leaf Level

1. **Range Queries**
    
    ```sql
    SELECT * FROM Employee WHERE EmpID BETWEEN 6 AND 25;
    ```
    
    - DB finds leaf with 6.
        
    - Then follows linked list → 6,7,12,17,20,25.
        
    - No need to jump back up the tree.
        
2. **ORDER BY**
    
    ```sql
    SELECT * FROM Employee ORDER BY EmpID;
    ```
    
    - DB just scans leaf level left → right.
        
    - Already sorted, so **no extra sorting step** needed.
        
3. **Index-Only Scans**  
    Since all keys are at leaf level, DB can answer some queries without touching the base table.
    

---

✅ So yes — the **bottom of the B+ Tree is sorted**.  
That’s exactly why databases prefer **B+ Trees over B-Trees**:

- B-Tree would scatter data across all levels.
    
- B+ Tree keeps all data _sorted at the leaf level_ → perfect for range queries.
    

---

Do you want me to also show with an example how a query like  
`WHERE EmpID BETWEEN 7 AND 25`  
would actually **traverse the tree step by step** (search, then scan leaves)?