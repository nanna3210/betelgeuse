---
notion_page_id: 3f5db6aa-17a8-817f-bf8c-ed60bb6960b6
---
Great question 👍 — **`javax`** is something you’ll see everywhere in older Java and Jakarta EE projects.

---

## 🔹 Meaning of `javax`

- `javax` is a **Java package namespace** that was originally meant for **extensions** to the standard Java SE API.
    
- Historically:
    
    - `java.*` → Core Java APIs (part of the JDK: `java.lang`, `java.util`, `java.io`, etc.).
        
    - `javax.*` → **Standard extensions** (not core JDK, but standardized libraries like Servlets, JSP, JPA, JMS, etc.).
        

Over time, many `javax` packages became just as “standard” as `java`.

---

## 🔹 Common Examples of `javax`

Some well-known packages:

- `javax.servlet.*` → Servlets and JSP APIs (web apps)
    
- `javax.persistence.*` → JPA (Entity, Table, Id, etc.)
    
- `javax.transaction.*` → Transactions
    
- `javax.jms.*` → Java Messaging Service
    
- `javax.validation.*` → Bean Validation (JSR 303)
    
- `javax.sql.*` → JDBC extensions (like `DataSource`)
    

---

## 🔹 Why not just `java`?

Originally Sun Microsystems wanted to separate:

- **`java.*`** = core platform APIs
    
- **`javax.*`** = optional, pluggable extensions
    

But as Java EE (Enterprise Edition) evolved, those extensions became **must-haves** (e.g., JPA, Servlets).  
Still, the namespace stayed `javax`.

---

## 🔹 Transition to `jakarta.*`

After Oracle handed over Java EE to the **Eclipse Foundation**, there were **trademark issues**:

- Oracle kept the right to the **`javax`** namespace.
    
- So, from **Jakarta EE 9 onward (2020)**, all enterprise APIs moved to **`jakarta.*`**.
    

For example:

- Old: `javax.persistence.Entity`
    
- New: `jakarta.persistence.Entity`
    

Spring Boot 3+ and Hibernate 6+ now use the **`jakarta.*`** namespace.

---

## ✅ Summary

- `javax` = Java Extension, standard APIs for enterprise features.
    
- Used in Java EE (Servlets, JPA, JMS, etc.).
    
- Now replaced by `jakarta.*` in Jakarta EE (after 2020).
    
- In **modern projects (Spring Boot 3, Hibernate 6)** you’ll see `jakarta.*` instead of `javax.*`.
    

---

👉 Do you want me to give you a **mapping table** (`javax` → `jakarta`) for the most common packages like JPA, Servlets, Validation, etc., so you can quickly upgrade code mentally?