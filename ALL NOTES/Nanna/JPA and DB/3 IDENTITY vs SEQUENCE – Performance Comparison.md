---
notion_page_id: 3f5db6aa-17a8-81d5-bb7e-edb504bbcaf7
---
Love this topic — this is a **classic performance + interview question** 🚀  
Let’s make it Obsidian-ready and crystal clear.

---

# 🧠 Topic: `IDENTITY` vs `SEQUENCE` – Performance Comparison

## 1️⃣ What Is This?

Both are **JPA ID generation strategies**, but they differ in **how IDs are generated and how Hibernate interacts with the database**.

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Choosing the wrong strategy can:

❌ Slow down bulk inserts  
❌ Reduce batching efficiency  
❌ Increase database round trips

The right strategy can massively improve **insert performance**.

---

## 3️⃣ Core Idea in One Line

> `IDENTITY` generates IDs during insert, while `SEQUENCE` generates IDs before insert — enabling batching and better performance.

---

## 4️⃣ How They Work (Step-by-Step)

### 🔹 IDENTITY Flow

1. Hibernate executes INSERT
    
2. Database generates ID
    
3. Hibernate retrieves generated key
    
4. Repeat for every row
    

### 🔹 SEQUENCE Flow

1. Hibernate asks sequence for ID(s)
    
2. IDs are ready before INSERT
    
3. Hibernate batches multiple INSERTS together
    

---

## 5️⃣ 🗺 Mermaid Diagram – IDENTITY

```mermaid
sequenceDiagram
    participant App
    participant Hibernate
    participant DB

    App->>Hibernate: Save 3 Entities
    Hibernate->>DB: INSERT row 1
    DB-->>Hibernate: ID = 1
    Hibernate->>DB: INSERT row 2
    DB-->>Hibernate: ID = 2
    Hibernate->>DB: INSERT row 3
    DB-->>Hibernate: ID = 3
```

🔴 One DB round trip **per row**

---

## 6️⃣ 🗺 Mermaid Diagram – SEQUENCE

```mermaid
sequenceDiagram
    participant App
    participant Hibernate
    participant DB_Sequence
    participant DB

    App->>Hibernate: Save 3 Entities
    Hibernate->>DB_Sequence: nextval(book_seq)
    DB_Sequence-->>Hibernate: returns 1–50 block
    Hibernate->>DB: Batch INSERT rows (1,2,3)
```

🟢 One sequence call + **batched inserts**

---

## 7️⃣ Performance Comparison

|Feature|IDENTITY|SEQUENCE|
|---|---|---|
|When ID is generated|After INSERT|Before INSERT|
|Batch Inserts|❌ Not supported|✅ Supported|
|DB Calls for 1000 inserts|1000+|~20 (with allocationSize=50)|
|Performance|Slower|Faster|
|Best for|Simple apps|High-performance systems|

---

## 8️⃣ Real-Time Example

### E-commerce Order System

During a flash sale:

- 10,000 orders inserted per minute
    

|Strategy|DB Calls|Result|
|---|---|---|
|IDENTITY|10,000|DB becomes bottleneck|
|SEQUENCE|~200|Smooth performance|

---

## 9️⃣ Real-Time Use Case

|System Type|Strategy Used|
|---|---|
|Banking transactions|SEQUENCE|
|High-volume logging|SEQUENCE|
|Small CRUD app|IDENTITY|

---

## 🔟 Code Comparison

### IDENTITY (MySQL)

```java
@Id
@GeneratedValue(strategy = GenerationType.IDENTITY)
private Long id;
```

### SEQUENCE (PostgreSQL)

```java
@Id
@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "book_seq")
@SequenceGenerator(name = "book_seq", sequenceName = "book_seq", allocationSize = 50)
private Long id;
```

---

## ⚠️ Common Mistakes

❌ Using IDENTITY for bulk inserts  
❌ Using SEQUENCE in MySQL without real sequence support  
❌ Setting allocationSize=1 in high-load systems

---

## ✅ Best Practices

|Database|Best Strategy|
|---|---|
|**MySQL**|`IDENTITY`|
|**PostgreSQL**|`SEQUENCE`|
|**Oracle Database**|`SEQUENCE`|

---

## 🎯 Interview-Ready Answer

> “IDENTITY generates the primary key at insert time, which prevents Hibernate from batching inserts. SEQUENCE generates IDs before insert, allowing Hibernate to batch operations and significantly improve performance, especially in high-throughput systems.”

---

## 📝 Quick Revision Notes

- IDENTITY = ID after insert → no batching
    
- SEQUENCE = ID before insert → batching enabled
    
- SEQUENCE much faster for bulk inserts
    
- allocationSize improves performance further
    
- Choose strategy based on database
    

---

Next topic suggestion:  
👉 Why Hibernate cannot batch inserts with IDENTITY