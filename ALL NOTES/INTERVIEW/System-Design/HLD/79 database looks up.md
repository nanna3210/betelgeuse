---
notion_page_id: 3f5db6aa-17a8-811a-8388-defd34c4ff6e
---
Nice 🔥 Nanna, let’s walk through **what happens when the database looks up Row 5** (with and without an index).

---

# 1️⃣ Case A: **Without Index (Full Table Scan)**

- The database **doesn’t know** where Row 5 lives.
    
- It will **scan page by page** in the table’s heap (unordered pages).
    

### Flow:

1. Query: `SELECT * FROM users WHERE id = 5;`
    
2. DB engine opens the **first extent**.
    
3. Reads **Page 1** → finds rows 1, 2, 3.
    
4. Reads **Page 2** → finds rows 4, 5 → ✅ found row.
    
5. Stops scanning.
    

👉 Time complexity: **O(n)** (linear scan).

---

# 2️⃣ Case B: **With Index (B-Tree)**

- Suppose `id` column has a **clustered index** (primary key).
    
- The index is stored as a **B-Tree** (root → intermediate → leaf → data page).
    
- Lookup is now like searching in a phone book.
    

### Flow:

1. Query: `SELECT * FROM users WHERE id = 5;`
    
2. DB engine starts at the **Root Page of the index**.
    
3. Follows pointer down to the **Leaf Page** where `id = 5` should be.
    
4. Leaf node has a pointer to **Page 2 in the data file**.
    
5. Reads Page 2 → jumps directly to Row 5.
    

👉 Time complexity: **O(log n)** (tree traversal).

---

# 📊 Mermaid Sequence (Index Lookup for Row 5)

```mermaid
sequenceDiagram
    participant Client
    participant QueryEngine
    participant IndexRoot as Index_Root_Page
    participant IndexLeaf as Index_Leaf_Page
    participant DataPage as Data_Page_2

    Client->>QueryEngine: SELECT * FROM users WHERE id=5
    QueryEngine->>IndexRoot: Search for key=5
    IndexRoot->>IndexLeaf: Traverse B-Tree
    IndexLeaf->>DataPage: Pointer to Page_2
    DataPage->>QueryEngine: Return Row 5
    QueryEngine->>Client: Send Row 5
```

---

# ✅ Key Insight

- **Without index:** Row 5 found by scanning Page 1 → Page 2 (slow if millions of rows).
    
- **With index:** Row 5 found via **B-Tree pointer** → directly to Page 2 → Row 5 (fast).
    

---

👉 Do you want me to also **draw a flowchart of the B-Tree structure** (Root → Intermediate → Leaf → Data Pages) so you can visually see how Row 5 is located?


Perfect 👍 Let’s build **two diagrams** side by side:

- **Case A → Without Index (Full Table Scan)**
    
- **Case B → With Index (B-Tree Lookup)**
    

---

## 📊 Case A: Without Index (Full Table Scan)

```mermaid
flowchart TD
    Q[Query: Find Row_5] --> DF[Data File]

    DF --> P1[Page_1]
    P1 --> R1[Row_1]
    P1 --> R2[Row_2]
    P1 --> R3[Row_3]

    DF --> P2[Page_2]
    P2 --> R4[Row_4]
    P2 --> R5[Row_5 ✅ Found]
```

👉 Flow: DB scans **Page 1 → Page 2 → Row 5**.  
👉 Cost = **linear scan** (`O(n)`).

---

## 📊 Case B: With Index (B-Tree Lookup)

```mermaid
flowchart TD
    Q2[Query: Find Row_5] --> IR[Index_Root]
    IR --> IL[Index_Leaf]
    IL --> P2B[Page_2]
    P2B --> R5B[Row_5 ✅ Found]
```

👉 Flow: Query → Index Root → Index Leaf → Direct pointer to **Page 2 → Row 5**.  
👉 Cost = **logarithmic lookup** (`O(log n)`).

---

⚡ Key Difference:

- **Without Index:** Must scan rows sequentially until Row 5 is found.
    
- **With Index:** Index **jumps directly** to the page and row.
    

---

Do you want me to also show you a **combined sequence diagram** (side-by-side flow of full scan vs index lookup) so you can compare the step-by-step journey clearly?