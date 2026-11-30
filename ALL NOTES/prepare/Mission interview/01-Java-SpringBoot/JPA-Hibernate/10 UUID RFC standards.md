---
notion_page_id: 3f5db6aa-17a8-8188-b63e-d94cabeaecee
---
Awesome topic — UUID versions (RFC types) are **frequently asked in backend + system design interviews** 🔥

---

# 🧠 Topic: UUID RFC Types (Versions)

## 1️⃣ What Is This?

UUIDs are defined by an Internet standard called **RFC 4122**.  
This standard defines **different versions of UUIDs**, each generated in a different way.

A UUID is 128 bits, but **some bits indicate the version (type)**.

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Different systems need UUIDs for different reasons:

- Time-based ordering
    
- Random uniqueness
    
- Deterministic IDs from names
    

UUID versions solve these different needs.

---

## 3️⃣ Core Idea in One Line

> UUID versions define **how the 128-bit value is generated** — time-based, random, or name-based.

---

## 4️⃣ Structure of a UUID

Example UUID:

```
550e8400-e29b-41d4-a716-446655440000
            ^
          Version number
```

The **first digit of the 3rd block** shows the version.

---

## 5️⃣ 🗺 Mermaid Diagram — UUID Version Categories

```mermaid
flowchart LR
    A[UUID] --> B[Time Based]
    A --> C[Name Based]
    A --> D[Random Based]
```

---

# 🧩 UUID Versions Explained

---

## 🔹 Version 1 — Time-Based UUID

### How it works

Generated using:

- Timestamp
    
- MAC address (or node ID)
    

### Pros

✔ Sortable by creation time

### Cons

✖ Can leak machine info  
✖ Not fully random

### Use Case

Database records where time ordering matters.

---

## 🔹 Version 3 — Name-Based (MD5)

### How it works

UUID = Hash(namespace + name) using **MD5**

### Pros

✔ Same input → same UUID

### Cons

✖ MD5 is weak  
✖ Deterministic, not random

### Use Case

Generating consistent IDs for known resources (like URLs).

---

## 🔹 Version 4 — Random UUID (Most Common)

### How it works

Generated using **random numbers**

### Pros

✔ Very hard to predict  
✔ No info leakage

### Cons

✖ Not time sortable

### Use Case

Microservices, distributed systems, public IDs.

👉 **Most commonly used UUID type**

---

## 🔹 Version 5 — Name-Based (SHA-1)

Same as v3, but uses **SHA-1** instead of MD5.

More secure than v3.

---

## 🔹 Version 7 (Modern, Not in Original RFC)

Newer draft standard.

### How it works

- Combines **timestamp + random bits**
    
- Time-ordered like v1
    
- Secure like v4
    

### Why it matters

Better indexing performance in databases.

---

## 6️⃣ Real-Time Example

|System|UUID Version|
|---|---|
|User IDs in microservices|v4|
|Ordered event logs|v7|
|Deterministic resource IDs|v5|

---

## 🏭 Real-Time Use Case

### E-commerce Order Service

- Order IDs generated using **UUID v4**
    
- Prevents collisions across distributed services
    

---

## ⚠️ Common Mistakes

❌ Assuming all UUIDs are random  
❌ Using v1 without considering MAC address exposure  
❌ Using name-based UUIDs when uniqueness must be random

---

## ✅ Best Practice

|Requirement|Recommended Version|
|---|---|
|Random, distributed IDs|v4|
|Time-sortable IDs|v7|
|Deterministic IDs|v5|

---

## 🎯 Interview-Ready Answer

> “UUID versions defined in RFC 4122 specify how UUIDs are generated. Version 1 is time-based, versions 3 and 5 are name-based using hashing, and version 4 is randomly generated and most commonly used in distributed systems.”

---

## 📝 Quick Revision Notes

- UUID = 128 bits
    
- Version number is inside UUID
    
- v1 = time-based
    
- v3/v5 = name-based hash
    
- v4 = random (most used)
    
- v7 = time-ordered modern UUID
    

---

Next smart topic:  
👉 Difference between UUID v4 vs v7 for database indexing