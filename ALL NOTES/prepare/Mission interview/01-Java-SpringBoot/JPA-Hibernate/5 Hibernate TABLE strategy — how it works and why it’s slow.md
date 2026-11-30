---
notion_page_id: 3f5db6aa-17a8-81f5-9dd7-c72ba95523a2
---
Nice — this one is asked less often, but when it comes, it separates **surface learners from deep Hibernate folks** 😎

---

# 🧠 Topic: Hibernate `GenerationType.TABLE` — How It Works & Why It’s Slow

## 1️⃣ What Is This?

`GenerationType.TABLE` is an ID generation strategy where Hibernate uses a **separate database table to simulate a sequence**.

Instead of using a real database sequence, Hibernate stores the next ID in a table row.

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Some databases **don’t support sequences** and may not have good auto-increment support.

So Hibernate provides a **portable fallback** that works on almost any database.

---

## 3️⃣ Core Idea in One Line

> `TABLE` strategy generates IDs by reading and updating a special table row that stores the next ID value.

---

## 4️⃣ How It Works (Step-by-Step)

1. Hibernate needs a new ID
    
2. It reads the current value from a sequence table
    
3. It increments the value
    
4. Updates the table with the new value
    
5. Uses the old value as the entity ID
    

---

## 5️⃣ 🗺 Mermaid Diagram — TABLE Strategy Flow

```mermaid
sequenceDiagram
    participant Hibernate
    participant SeqTable as ID_Table
    participant DB

    Hibernate->>SeqTable: SELECT next_val
    SeqTable-->>Hibernate: returns 101
    Hibernate->>SeqTable: UPDATE next_val = 102
    Hibernate->>DB: INSERT row with ID = 101
```

---

## 6️⃣ Example Table Structure

```sql
create table hibernate_sequence (
    next_val bigint
);
insert into hibernate_sequence values (1);
```

---

## 7️⃣ Example Code

```java
@Id
@GeneratedValue(strategy = GenerationType.TABLE)
private Long id;
```

---

## 8️⃣ Why It Is Slow

### ❌ Extra Database Calls

For **every ID**, Hibernate must:

- SELECT from sequence table
    
- UPDATE sequence table
    

That’s **2 extra queries per insert**

---

### ❌ Table-Level Locking

When many inserts happen:

- All threads try to update the same row
    
- Causes **locking & contention**
    
- Slows down high-traffic systems
    

---

## 9️⃣ Performance Comparison

|Strategy|Extra Queries per Insert|Locking|Performance|
|---|---|---|---|
|IDENTITY|0|No|Medium|
|SEQUENCE|0 (with allocation)|No|Fast|
|TABLE|2|Yes|Slow ❌|

---

## 🔟 Real-Time Example

Imagine a system logging 2,000 events/sec:

With TABLE:

- 2,000 SELECTs
    
- 2,000 UPDATEs
    
- Heavy locking
    
- DB becomes bottleneck
    

---

## 🏭 Real-Time Use Case

TABLE is only used in:

- Very old legacy systems
    
- Databases without sequence/auto-increment
    
- Rare cross-DB portability requirements
    

Modern systems almost never use it.

---

## ⚠️ Common Mistakes

❌ Using TABLE thinking it's same as SEQUENCE  
❌ Not realizing it causes locking  
❌ Using it in high-throughput systems

---

## ✅ Best Practice

|If DB supports|Use|
|---|---|
|Sequences|SEQUENCE ✅|
|Auto Increment|IDENTITY ✅|
|Nothing else|TABLE (last resort)|

---

## 🎯 Interview-Ready Answer

> “The TABLE strategy simulates a sequence using a database table. Hibernate reads and updates a row to generate each ID, which causes extra queries and row locking, making it much slower than SEQUENCE or IDENTITY. It’s mainly a legacy fallback.”

---

## 📝 Quick Revision Notes

- Uses a table to store next ID
    
- Requires SELECT + UPDATE per ID
    
- Causes locking issues
    
- Slowest generation strategy
    
- Only for legacy portability
    

---

Next smart topic in this chain:  
👉 UUID vs Numeric IDs in Hibernate