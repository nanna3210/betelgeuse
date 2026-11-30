---
notion_page_id: 3f5db6aa-17a8-81f6-8c69-e1553779adb9
---
Great point 🚀 You’re asking how **idempotency works with sequential vs parallel `POST` requests**.  
This is super important in payment systems, order creation, etc.

---

# 🔹 **Case 1: Sequential Requests**

- Requests arrive **one after another**.
    
- If retries happen due to **timeout/network failure**, the **idempotency key** ensures the server doesn’t reprocess them.
    
- The **first request** creates the resource, subsequent retries return the **same result**.
    

✅ Easy to handle: just store `(idempotencyKey → result)` mapping in DB/cache.

---

# 🔹 **Case 2: Parallel Requests**

- Multiple **concurrent `POST` requests** may arrive **with the same idempotency key**.
    
- Without protection, both could pass the “not found” check and **create duplicates** (race condition).
    

👉 Solution:

- Use **atomic locking** or **transactions** to ensure only **one request wins**, others wait or reuse the same response.
    
- Example approaches:
    
    - **DB unique constraint** on `idempotencyKey`.
        
    - **Distributed lock** (like Redis SETNX).
        
    - **Serializable isolation level** in DB.
        

---

# 🔹 **Flow Diagram (Obsidian-friendly Mermaid)**

```mermaid
flowchart TD
    A[Client Sends POST with Idempotency Key] --> B{Sequential or Parallel?}

    B -->|Sequential| C[Server Checks Key]
    C -->|Not Found| D[Process Request & Store Result]
    C -->|Found| E[Return Stored Result]

    B -->|Parallel| F[Server Checks Key]
    F -->|Not Found| G[Lock on Key]
    G --> H[Process Request Once & Store Result]
    F -->|Found| I[Return Stored Result]
    G --> J[Release Lock]
```

---

# 🔹 **Summary**

- **Sequential requests** → just check and reuse stored result.
    
- **Parallel requests** → need **locking/unique constraint** to avoid duplicates.
    

---

👉 Would you like me to also give a **real Spring Boot + JPA code example** showing how to implement idempotency with an `idempotencyKey` column (with unique constraint) for payments/orders?