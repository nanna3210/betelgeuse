---
notion_page_id: 3f5db6aa-17a8-812a-849e-e8bd64d67c67
---
Perfect choice — **`GenerationType`** is foundational for JPA + Hibernate 🔥  
Let’s build a solid, Obsidian-ready note.

---

# 🧠 Topic: JPA `GenerationType`

## 1️⃣ What Is This?

`GenerationType` defines **how the primary key (ID) of an entity is generated** when a new record is saved to the database.

It is used with:

```java
@GeneratedValue(strategy = GenerationType.X)
```

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Every database row needs a **unique identifier**.

Instead of manually assigning IDs, Hibernate/JPA can **automatically generate them** using different strategies depending on the database.

---

## 3️⃣ Core Idea in One Line

> `GenerationType` tells Hibernate **who generates the ID and how** — the database or Hibernate itself.

---

## 4️⃣ How It Works (Step-by-Step)

1. You create a new entity object
    
2. You call `save()` / `persist()`
    
3. Hibernate checks the `GenerationType`
    
4. Based on the strategy, it gets/generates an ID
    
5. The record is inserted with that ID
    

---

## 5️⃣ 🗺 Mermaid Diagram (Visual Flow)

```mermaid
flowchart LR
    A[Entity Save Called] --> B{GenerationType}
    B -->|IDENTITY| C[DB Auto Increment Generates ID]
    B -->|SEQUENCE| D[DB Sequence Provides ID]
    B -->|TABLE| E[Hibernate Uses Sequence Table]
    B -->|AUTO| F[Hibernate Chooses Strategy]
    C --> G[Insert Row]
    D --> G
    E --> G
    F --> G
```

---

# 🧩 Types of Generation Strategies

---

## 6️⃣ `IDENTITY`

```java
@GeneratedValue(strategy = GenerationType.IDENTITY)
```

### ✔ What It Is

Database auto-generates ID using AUTO_INCREMENT / SERIAL.

### 🗄 Common DBs

- **MySQL**
    
- **SQL Server**
    

### 💡 Real-Time Example

In an e-commerce app, each order gets an auto-incremented ID from MySQL.

### 🏭 Real-Time Use Case

Used in systems where DB handles scaling of IDs without app logic.

### ⚠️ Limitation

Hibernate must insert row first → poor batch insert performance.

---

## 7️⃣ `SEQUENCE`

```java
@GeneratedValue(strategy = GenerationType.SEQUENCE)
```

### ✔ What It Is

Uses a **database sequence object**.

### 🗄 Common DBs

- **PostgreSQL**
    
- **Oracle Database**
    
- **H2 Database**
    

### 💡 Real-Time Example

Banking system generating transaction IDs using PostgreSQL sequences.

### 🏭 Real-Time Use Case

High-performance systems needing batch inserts.

### 🚀 Advantage

Hibernate can pre-fetch IDs → faster inserts.

---

## 8️⃣ `TABLE`

```java
@GeneratedValue(strategy = GenerationType.TABLE)
```

### ✔ What It Is

Uses a table to simulate a sequence.

### 💡 Real-Time Example

Legacy systems where DB doesn’t support sequences.

### ⚠️ Problem

Slow and locking issues → rarely used now.

---

## 9️⃣ `AUTO`

```java
@GeneratedValue(strategy = GenerationType.AUTO)
```

### ✔ What It Is

Hibernate automatically picks strategy based on DB dialect.

### ⚠️ Risk

Hibernate 6 may choose TABLE strategy for MySQL → unexpected ID jumps.

### 🏭 Use Case

Quick prototyping, not recommended for production.

---

## 🔟 Code Example

```java
@Entity
public class Book {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
}
```

---

## ⚠️ Common Mistakes

❌ Using `AUTO` in MySQL and getting sequence tables  
❌ Using `SEQUENCE` in MySQL (not supported natively)  
❌ Not matching strategy with database type

---

## ✅ Best Practices

|Database|Recommended Strategy|
|---|---|
|MySQL|`IDENTITY`|
|PostgreSQL|`SEQUENCE`|
|Oracle|`SEQUENCE`|
|H2|`SEQUENCE`|

---

## 🎯 Interview-Ready Answer

> “GenerationType defines how primary keys are generated. IDENTITY relies on database auto-increment, SEQUENCE uses database sequences for better performance, TABLE simulates sequences using a table, and AUTO lets Hibernate choose based on the database dialect.”

---

## 📝 Quick Revision Notes

- Controls primary key generation
    
- `IDENTITY` = DB auto increment
    
- `SEQUENCE` = DB sequence (best for performance)
    
- `TABLE` = legacy fallback
    
- `AUTO` = Hibernate decides (not always ideal)
    

---

Next topic suggestion:  
👉 `@SequenceGenerator` and allocationSize (why IDs jump)