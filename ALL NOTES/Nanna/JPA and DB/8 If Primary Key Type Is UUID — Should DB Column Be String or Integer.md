---
notion_page_id: 3f5db6aa-17a8-81ca-879a-d57c765f95e7
---
Excellent question — this touches **database design + performance + Hibernate mapping** 🔥

---

# 🧠 Topic: If Primary Key Type Is UUID — Should DB Column Be String or Integer?

## 1️⃣ What Is This?

When using **UUID as a primary key** in Hibernate, you must decide **how the UUID is stored in the database**.

Options:

- Store as **String (CHAR/VARCHAR)**
    
- Store as **Binary**
    
- ❌ Never store as Integer
    

---

## 2️⃣ Why Is It Used? (Problem It Solves)

UUIDs are **128-bit values**, not numbers.  
So choosing the correct column type affects:

- Storage size
    
- Index performance
    
- Query speed
    

---

## 3️⃣ Core Idea in One Line

> A UUID should be stored as **BINARY(16)** or **CHAR(36)** — never as Integer.

---

## 4️⃣ Why Integer Is Wrong ❌

An Integer is **32 bits**  
A UUID is **128 bits**

Trying to store UUID in Integer would:

- Lose uniqueness
    
- Cause overflow
    
- Break identity logic
    

So **Integer is not an option**.

---

## 5️⃣ 🗺 Mermaid Diagram — UUID Storage Options

```mermaid
flowchart LR
    A["UUID Generated"] --> B{"DB Column Type"}
    B --> C["CHAR(36) - String Form"]
    B --> D["BINARY(16) - Compact Form"]
    C --> E["Larger Storage, Easy Read"]
    D --> F["Smaller Storage, Faster Index"]
```

---

## 6️⃣ Option 1 — Store as STRING (CHAR/VARCHAR)

### Example

```sql
id CHAR(36) PRIMARY KEY
```

Example UUID:

```
550e8400-e29b-41d4-a716-446655440000
```

### ✅ Pros

✔ Human readable  
✔ Easy debugging

### ❌ Cons

✖ Takes 36 bytes  
✖ Larger indexes → slower joins

---

## 7️⃣ Option 2 — Store as BINARY(16) (Recommended)

```sql
id BINARY(16) PRIMARY KEY
```

### Why Better?

UUID = 128 bits = **16 bytes**  
Binary storage is compact and faster for indexing.

### ✅ Pros

✔ Smaller index  
✔ Faster performance  
✔ Industry best practice

### ❌ Cons

✖ Not human-readable in DB directly

---

## 8️⃣ Hibernate Mapping for UUID

### Java Entity

```java
@Id
@GeneratedValue
@org.hibernate.annotations.UuidGenerator
@Column(columnDefinition = "BINARY(16)")
private UUID id;
```

Hibernate handles conversion automatically.

---

## 9️⃣ Real-Time Example

### Microservices Order System

Each order ID must be globally unique across services → UUID used.

DB column:

```
id BINARY(16)
```

Fast, compact, scalable.

---

## 🏭 Real-Time Use Cases

|System|UUID Storage Type|
|---|---|
|Microservices|BINARY(16)|
|Public APIs|CHAR(36)|
|High-performance DB|BINARY(16)|

---

## ⚠️ Common Mistakes

❌ Using VARCHAR(255) for UUID  
❌ Using Integer or Long  
❌ Forgetting to index the UUID column

---

## ✅ Best Practice Summary

|Storage Type|Use When|
|---|---|
|CHAR(36)|Simplicity, debugging|
|BINARY(16)|Performance & production systems|

---

## 🎯 Interview-Ready Answer

> “A UUID should be stored as either CHAR(36) or BINARY(16) in the database. BINARY(16) is preferred for performance and smaller index size. UUIDs should never be stored as Integer because they are 128-bit values.”

---

## 📝 Quick Revision Notes

- UUID = 128 bits → 16 bytes
    
- Integer cannot store UUID
    
- CHAR(36) = readable, larger
    
- BINARY(16) = compact, faster
    
- Use BINARY(16) in production
    

---

Next strong topic suggestion:  
👉 Hibernate Hi/Lo Optimizer (advanced ID generation performance)