---
notion_page_id: 3f5db6aa-17a8-812d-b8af-c32b57e77b75
---
Boom 💥 this is a **very popular interview follow-up**  
Let’s break it down clearly.

---

# 🧠 Topic: Why Hibernate Cannot Batch Inserts with `IDENTITY`

## 1️⃣ What Is This?

Hibernate supports **JDBC batching** to insert multiple rows in one database round trip.  
But when using `GenerationType.IDENTITY`, batching is **disabled automatically**.

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Understanding this helps you:

- Avoid hidden performance bottlenecks
    
- Choose the right ID strategy for high-load systems
    

---

## 3️⃣ Core Idea in One Line

> Hibernate can’t batch inserts with `IDENTITY` because it must wait for the database to generate the ID after each insert.

---

## 4️⃣ How It Works (Step-by-Step)

### 🔹 With IDENTITY

1. Hibernate prepares an INSERT
    
2. Sends it to DB
    
3. DB generates ID
    
4. Hibernate reads generated key
    
5. Only then it can continue
    

Each insert **depends on DB response** → cannot batch

---

### 🔹 With SEQUENCE

1. Hibernate gets IDs before insert
    
2. IDs are known in advance
    
3. Hibernate groups many INSERTS into one batch
    
4. Sends them together
    

---

## 5️⃣ 🗺 Mermaid Diagram — IDENTITY (No Batching)

```mermaid
sequenceDiagram
    participant Hibernate
    participant DB

    Hibernate->>DB: INSERT row 1
    DB-->>Hibernate: Generated ID 1
    Hibernate->>DB: INSERT row 2
    DB-->>Hibernate: Generated ID 2
    Hibernate->>DB: INSERT row 3
    DB-->>Hibernate: Generated ID 3
```

⛔ Must wait after each insert

---

## 6️⃣ 🗺 Mermaid Diagram — SEQUENCE (Batching Possible)

```mermaid
sequenceDiagram
    participant Hibernate
    participant DB_Sequence
    participant DB

    Hibernate->>DB_Sequence: nextval(book_seq)
    DB_Sequence-->>Hibernate: IDs 1–50
    Hibernate->>DB: Batch INSERT rows (1,2,3)
```

✅ IDs already known → batch insert

---

## 7️⃣ Technical Reason

JDBC batching requires:

✔ All parameters known before execution

But with IDENTITY:

❌ Primary key is generated **during** execution  
❌ Hibernate must call `getGeneratedKeys()` after each insert  
❌ Breaks batching

---

## 8️⃣ Real-Time Example

Imagine inserting 5,000 audit log records:

|Strategy|DB Calls|
|---|---|
|IDENTITY|5,000 insert calls|
|SEQUENCE|100 batch calls (with allocationSize=50)|

Huge difference in performance 🚀

---

## 9️⃣ Real-Time Use Case

|Application|Strategy|
|---|---|
|High-frequency logging|SEQUENCE|
|Bulk data imports|SEQUENCE|
|Small CRUD app|IDENTITY is fine|

---

## 🔟 Code Context

```java
@Id
@GeneratedValue(strategy = GenerationType.IDENTITY)
private Long id;
```

Hibernate disables batching internally when it detects IDENTITY.

---

## ⚠️ Common Misunderstanding

“Hibernate batching is enabled, so inserts are batched” ❌  
Not true if IDENTITY is used.

---

## ✅ Best Practice

|Situation|Strategy|
|---|---|
|Bulk inserts / high performance|SEQUENCE|
|Simple app / MySQL default|IDENTITY|

---

## 🎯 Interview-Ready Answer

> “Hibernate cannot batch inserts with IDENTITY because the database generates the primary key during execution, and Hibernate must retrieve that key immediately. Since batching requires all parameters to be known beforehand, IDENTITY breaks batching.”

---

## 📝 Quick Revision Notes

- IDENTITY → ID generated after insert
    
- Hibernate must wait for DB response
    
- Prevents JDBC batching
    
- SEQUENCE allows ID pre-generation
    
- SEQUENCE better for bulk inserts
    

---

Next powerful topic:  
👉 Hibernate `TABLE` strategy — how it works and why it’s slow