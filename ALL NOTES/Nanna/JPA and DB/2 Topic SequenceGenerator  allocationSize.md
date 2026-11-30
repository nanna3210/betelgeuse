---
notion_page_id: 3f5db6aa-17a8-81e3-bfe9-c21c471242c3
---
Awesome — this is the **natural continuation** of `GenerationType.SEQUENCE` 🔥  
Let’s break down **`@SequenceGenerator` and `allocationSize`** clearly.

---

# 🧠 Topic: `@SequenceGenerator` & `allocationSize`

## 1️⃣ What Is This?

`@SequenceGenerator` defines **how Hibernate uses a database sequence** to generate IDs.

It works together with:

```java
@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "book_seq")
```

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Using just `SEQUENCE` works, but:

- You may want a **custom sequence name**
    
- You may want **performance optimization**
    
- You may want **control over ID allocation**
    

That’s where `@SequenceGenerator` comes in.

---

## 3️⃣ Core Idea in One Line

> `@SequenceGenerator` configures the sequence source, and `allocationSize` controls how many IDs Hibernate prefetches at once.

---

## 4️⃣ How It Works (Step-by-Step)

1. Hibernate needs a new ID
    
2. It asks the database sequence for a value
    
3. Instead of fetching one ID, Hibernate fetches a **block of IDs**
    
4. Hibernate stores them in memory
    
5. Inserts happen without hitting DB again until block is used
    

---

## 5️⃣ 🗺 Mermaid Diagram

```mermaid
sequenceDiagram
    participant App
    participant Hibernate
    participant DB_Sequence

    App->>Hibernate: Save Entity
    Hibernate->>DB_Sequence: nextval(book_seq)
    DB_Sequence-->>Hibernate: returns 1
    Note right of Hibernate: Reserves IDs 1–50 in memory
    Hibernate->>DB: Insert row with ID = 1

```

---

## 6️⃣ Example Code

```java
@Id
@GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "book_seq")
@SequenceGenerator(
    name = "book_seq",
    sequenceName = "book_seq",
    allocationSize = 50
)
private Long id;
```

---

## 7️⃣ What Is `allocationSize`?

`allocationSize` tells Hibernate:

> “How many IDs should I reserve in one database call?”

### Default Value = **50**

---

## 8️⃣ Why IDs Jump (Important Concept)

If `allocationSize = 50`:

|Event|Sequence Value in DB|ID Given|
|---|---|---|
|App starts|DB returns 1|IDs 1–50 reserved|
|Only 1 insert|Uses ID 1||
|App restarts|DB returns 51|IDs 51–100 reserved|

So IDs go: **1 → 51 → 101 → 151…**

---

## 9️⃣ Real-Time Example

An order service using PostgreSQL:

- 10,000 orders inserted per minute
    
- Without allocation → 10,000 DB calls
    
- With allocationSize=50 → 200 DB calls
    

Huge performance boost 🚀

---

## 🔟 Real-Time Use Case

High-traffic systems:

- Banking transactions
    
- E-commerce orders
    
- Logging systems
    

Where performance matters more than perfectly sequential IDs.

---

## ⚠️ Common Mistakes

❌ Thinking ID jumps mean data loss  
❌ Setting allocationSize=1 in production (hurts performance)  
❌ Not matching DB sequence increment with allocationSize

---

## ✅ Best Practices

|Environment|allocationSize|
|---|---|
|Development|1 (nice clean IDs)|
|Production|50 or 100|

If you set:

```java
allocationSize = 1
```

Hibernate will fetch one ID at a time → no jumps but slower.

---

## 🎯 Interview-Ready Answer

> “`@SequenceGenerator` defines how Hibernate interacts with a database sequence. The `allocationSize` property allows Hibernate to prefetch a block of IDs, reducing database round trips and improving insert performance, but it may cause gaps in ID values.”

---

## 📝 Quick Revision Notes

- Works only with `GenerationType.SEQUENCE`
    
- Default `allocationSize = 50`
    
- Improves performance by reducing DB calls
    
- Causes ID jumps after app restarts
    
- Use 1 in dev, higher in prod
    

---

Next topic suggestion:  
👉 Difference between `IDENTITY` vs `SEQUENCE` performance comparison