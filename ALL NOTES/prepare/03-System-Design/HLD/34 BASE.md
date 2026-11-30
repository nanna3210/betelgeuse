---
notion_page_id: 3f5db6aa-17a8-81c3-b340-dbfb8e838c14
---
Great question 👌 — you’ve heard of **ACID** properties (for traditional relational databases), but for many **NoSQL / distributed databases**, we often talk about **BASE** properties.

---

## 📌 BASE in Databases

**BASE** is an acronym that describes the philosophy behind many **NoSQL systems**, which often relax strict consistency to achieve **high availability and scalability**.

### 🔑 BASE stands for:

1. **Basically Available**
    
    - The system guarantees availability (it will always respond).
        
    - Even if part of the system fails, it still serves responses (though maybe not the latest data).
        
    - Trade-off: Availability > Consistency.
        
2. **Soft State**
    
    - The state of the system may change over time, **even without input**.
        
    - Why? Because of **asynchronous replication** or eventual consistency.
        
    - Example: One replica updates later than another.
        
3. **Eventual Consistency**
    
    - The system guarantees that if no new updates are made, eventually **all replicas converge to the same state**.
        
    - Not immediate, but eventual.
        
    - Example: Shopping cart across multiple regions — might not sync instantly, but will become consistent over time.
        

---

## 🆚 BASE vs ACID

|Property|ACID (SQL, RDBMS)|BASE (NoSQL, Distributed)|
|---|---|---|
|**Consistency**|Strong consistency (every transaction keeps DB consistent)|Eventual consistency (data may be temporarily inconsistent)|
|**Availability**|Less focus (may block transactions to keep consistency)|Always available (responds even if some replicas outdated)|
|**State**|Hard state (stable, predictable after commit)|Soft state (temporary inconsistencies allowed)|
|**Use cases**|Banking, financial systems, transactions|Social networks, e-commerce, large-scale web apps|

---

## 📌 Example

Imagine **Amazon shopping cart**:

- If you add an item from **India**, and your friend checks from **US**, there might be a **few seconds delay** before both see the same cart.
    
- That’s **eventual consistency (BASE)**.
    
- If this was an **ACID DB**, the system might block or slow down until the cart is perfectly synced.
    

---

✅ In short:

- **ACID** → reliability & correctness > performance (traditional RDBMS).
    
- **BASE** → scalability & availability > strict consistency (NoSQL / distributed DB).
    

---

👉 Do you want me to also draw a **mermaid diagram showing the trade-off between ACID and BASE** for quick memory?