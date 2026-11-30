---
notion_page_id: 3f5db6aa-17a8-8179-af51-d6869d32f772
---
Yesss 🔥 Phase 1 begins — this is where Hibernate _actually starts making sense_.

We’ll cover the **foundation that 90% of developers memorize but only 10% truly understand**.

We are talking about **Hibernate** working inside **Spring Framework / Spring Boot.

---

# 🟢 PHASE 1 — Hibernate Foundations

## 1️⃣ What is ORM (Object Relational Mapping)?

ORM is the bridge between:

|Object World|Database World|
|---|---|
|Java Class|Table|
|Object|Row|
|Field|Column|
|Reference|Foreign Key|

Hibernate automatically converts between these two worlds.

```mermaid
flowchart LR
    A[Java Object] <--> B[Hibernate ORM] <--> C[Database Table]
```

---

## 2️⃣ Hibernate Architecture (Core Components)

This is the backbone of Hibernate.

```mermaid
flowchart TD
    A[Application Code] --> B[SessionFactory]
    B --> C[Session]
    C --> D[Transaction]
    C --> E[Persistent Entity Objects]
    E --> F[Database]
```

### 🔹 SessionFactory

- Heavyweight object
    
- Created once at startup
    
- Thread-safe
    
- Holds DB configuration & mapping metadata
    

### 🔹 Session

- Lightweight
    
- Created from SessionFactory
    
- Represents a **single unit of work**
    
- Wraps JDBC connection
    

### 🔹 Transaction

- Groups DB operations
    
- Commit → Save changes
    
- Rollback → Undo changes
    

---

## 3️⃣ Hibernate Entity Lifecycle (SUPER IMPORTANT)

This is the **most asked Hibernate interview topic**.

```mermaid
flowchart LR
    A[Transient] -->|save/persist| B[Persistent]
    B -->|session close / detach| C[Detached]
    C -->|update/merge| B
    B -->|delete| D[Removed]
```

Let’s break these states 👇

---

### 🟡 1. Transient State

```java
User user = new User(); // Not saved yet
```

- Object exists only in memory
    
- No DB row
    
- No Hibernate tracking
    

---

### 🟢 2. Persistent State

```java
session.save(user);
```

- Object is associated with Session
    
- Hibernate tracks changes (Dirty Checking)
    
- Changes auto-synced to DB at commit
    

---

### 🔵 3. Detached State

```java
session.close();
```

- Object still exists
    
- Not tracked anymore
    
- Changes will NOT be saved unless reattached
    

---

### 🔴 4. Removed State

```java
session.delete(user);
```

- Marked for deletion
    
- Deleted when transaction commits
    

---

## 4️⃣ Session vs EntityManager

Hibernate uses **Session**, but Spring/JPA often uses **EntityManager**.

|Hibernate|JPA Equivalent|
|---|---|
|SessionFactory|EntityManagerFactory|
|Session|EntityManager|
|HQL|JPQL|

👉 EntityManager is just a **standardized wrapper** over Hibernate Session.

---

## 🧠 What Happens Internally When You Save?

```mermaid
sequenceDiagram
    participant App
    participant Session
    participant DB

    App->>Session: save(entity)
    Session->>Session: Mark entity as Persistent
    App->>Session: commit()
    Session->>DB: INSERT SQL generated
    DB-->>Session: Success
```

Hibernate delays SQL until **flush/commit**.

---

## 🎯 Interview-Ready Summary

> Hibernate architecture consists of SessionFactory, Session, and Transaction. SessionFactory is a heavyweight thread-safe object that creates Sessions. A Session represents a unit of work and manages entity objects. Entities go through lifecycle states: Transient, Persistent, Detached, and Removed, depending on their association with the Session.

---

# 📌 Common & Tricky Interview Questions

### ❓ What is the most important Hibernate concept?

➡️ Entity Lifecycle (Transient, Persistent, Detached, Removed)

### ❓ Difference between Session and SessionFactory?

SessionFactory is heavy and shared. Session is lightweight and per request.

### ❓ What happens if you modify a Persistent object?

Hibernate automatically updates DB (Dirty Checking).

### ❓ When does Hibernate execute SQL?

At flush time (usually during transaction commit).

### ❓ What is Detached state problem?

Changes made in detached state are NOT saved unless reattached.

---

### 🚀 Next in Phase 1

Next we go deeper into **Dirty Checking & First-Level Cache** (this is where Hibernate feels like magic).

Say **“next”** and we continue 🔥