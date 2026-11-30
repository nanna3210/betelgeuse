---
notion_page_id: 3f5db6aa-17a8-81ed-b6d2-c803b8beea79
---
Great question 🙌  
**Idempotency** is a concept that comes up a lot in APIs, databases, and distributed systems.

---

## 🔹 **Definition**

An operation is **idempotent** if performing it **once or multiple times has the same effect** on the system.

👉 In other words:

- **1 call = 100 calls → same final result**
    

---

## 🔹 **Examples**

### ✅ Idempotent operations

- `GET /user/123` → No matter how many times you call it, you always just fetch the same user data.
    
- `DELETE /user/123` → Deleting once or multiple times → user is gone, no extra side effects.
    
- `PUT /user/123 { "email": "abc@test.com" }` → Updating with the same data again and again keeps the result the same.
    

### ❌ Non-idempotent operations

- `POST /order` → Every call creates a **new order** (multiple calls = multiple rows in DB).
    
- `POST /payment` → Multiple retries may **charge multiple times**.
    

---

## 🔹 **Why is it Important?**

- In **distributed systems**, network failures and retries are common.
    
- If an operation is **not idempotent**, retries can cause duplicate charges, extra records, etc.
    
- That’s why critical APIs (like payment or order APIs) often use **idempotency keys**.
    

---

## 🔹 **Idempotency Key Example**

Imagine a `POST /payment` API:

- Client sends:
    
    ```json
    { "amount": 100, "to": "Alice", "idempotencyKey": "txn-123" }
    ```
    
- Server checks if `"txn-123"` was already processed.
    
    - If yes → return the same result again.
        
    - If no → process payment and store the key.
        

✅ This ensures retries don’t cause duplicate charges.

---

## 🔹 Quick Analogy

Think of a **light switch**:

- If it’s "ON", pressing the switch to "ON" again doesn’t change the result.
    
- That’s **idempotent**.
    

But if pressing the button always **increases brightness**, then multiple presses → different effects.  
That’s **non-idempotent**.

---

Would you like me to also show you **idempotent vs non-idempotent HTTP methods (GET, POST, PUT, DELETE, PATCH)** in a neat table?