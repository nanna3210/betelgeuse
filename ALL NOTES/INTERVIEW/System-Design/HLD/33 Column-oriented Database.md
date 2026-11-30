---
notion_page_id: 3f5db6aa-17a8-8173-bc7f-c4a85a9a6dad
---
Perfect 👍 Let’s do the same for a **Column-oriented Database** (like Cassandra, HBase).

---

## 📌 How a Column-oriented Database Stores Data

- **Data is stored by columns, not rows**.
    
- Each **row** has a unique **Row Key** (like a primary key).
    
- Data is grouped into **Column Families**.
    
- Each column can be queried independently → great for analytics & time-series data.
    

---

## 🛒 Example: User Purchases

Instead of storing like a row in SQL:

|UserID|Name|Purchase1|Purchase2|Purchase3|
|---|---|---|---|---|
|101|Alice|Shoes|Dress|Bag|
|102|Bob|Watch|Shirt|—|

A **Column DB** stores it like:

- **Row Key = 101**
    
    - Name → "Alice"
        
    - Purchase:
        
        - col1: Shoes
            
        - col2: Dress
            
        - col3: Bag
            
- **Row Key = 102**
    
    - Name → "Bob"
        
    - Purchase:
        
        - col1: Watch
            
        - col2: Shirt
            

---

## 🔗 Mermaid Diagram (Column Store)

```mermaid
graph TD
    subgraph Row101["Row Key: 101 (Alice)"]
        A1[Name = Alice]
        A2[Purchase1 = Shoes]
        A3[Purchase2 = Dress]
        A4[Purchase3 = Bag]
    end

    subgraph Row102["Row Key: 102 (Bob)"]
        B1[Name = Bob]
        B2[Purchase1 = Watch]
        B3[Purchase2 = Shirt]
    end
```

---

✅ This shows how:

- Each **row** is identified by a key (`101`, `102`).
    
- **Columns** are grouped inside column families.
    
- Queries can read only required columns (e.g., get all purchases without reading "Name").
    

---

👉 Do you want me to also make a **side-by-side SQL Table vs Column DB representation diagram**, so the difference becomes crystal clear?