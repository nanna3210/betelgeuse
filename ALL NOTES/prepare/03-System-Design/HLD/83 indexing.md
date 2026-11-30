---
notion_page_id: 3f5db6aa-17a8-8141-b6bb-d36a18eefc2c
---
Perfect 👍 let’s make it very concrete with an **example + diagrams**.

---

## 📌 Example Table

Suppose we have a table `Employees`:

|EmployeeID|Name|Department|
|---|---|---|
|101|Alice|HR|
|105|Bob|IT|
|110|Charlie|Finance|
|120|David|IT|

---

## 1️⃣ **Clustered Index Example**

- If we create a **clustered index** on `EmployeeID`:
    
    - The table is **physically stored in order of EmployeeID**.
        
    - The index tree’s **leaf nodes contain the actual rows**.
        

### 🔹 Diagram (Clustered Index)

```mermaid
flowchart TB
    Root[Clustered Index Root - EmployeeID]
    Root --> I1[Key 105]
    Root --> I2[Key 120]

    I1 --> L1[Row EmployeeID 101 Alice HR]
    I1 --> L2[Row EmployeeID 105 Bob IT]
    I2 --> L3[Row EmployeeID 110 Charlie Finance]
    I2 --> L4[Row EmployeeID 120 David IT]


```

👉 Here:

- Data is sorted by `EmployeeID`.
    
- No separate storage — the **table itself IS the index**.
    

---

## 2️⃣ **Non-Clustered Index Example**

- Suppose we create a **non-clustered index** on `Name`.
    
- This creates a separate structure:
    
    - Sorted by `Name`.
        
    - Each entry **points back** to the row in the clustered index (or heap).
        

### 🔹 Diagram (Non-Clustered Index)

```mermaid
flowchart TB
    Root2[Non-Clustered Index Root - Name]
    Root2 --> I3[Key Alice]
    Root2 --> I4[Key Bob]
    Root2 --> I5[Key Charlie]
    Root2 --> I6[Key David]

    I3 --> P1[Pointer to Row with EmployeeID 101]
    I4 --> P2[Pointer to Row with EmployeeID 105]
    I5 --> P3[Pointer to Row with EmployeeID 110]
    I6 --> P4[Pointer to Row with EmployeeID 120]


```

👉 Here:

- The table is still ordered by `EmployeeID` (clustered index).
    
- The non-clustered index is an **extra lookup table** (sorted by `Name`) → it must go back to the clustered index to get the full row.
    

---

## 📌 Key Difference in Action

- If you query:
    
    ```sql
    SELECT * FROM Employees WHERE EmployeeID = 110;
    ```
    
    → DB can **directly navigate clustered index** (fast).
    
- If you query:
    
    ```sql
    SELECT * FROM Employees WHERE Name = 'Charlie';
    ```
    
    → DB uses **non-clustered index (Name)** → finds `EmployeeID = 110` → then jumps to clustered index to fetch row.
    

---

⚡ Would you like me to also show a **side-by-side diagram** (clustered vs non-clustered) in **one picture**, so you can compare visually?