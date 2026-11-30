---
notion_page_id: 3f5db6aa-17a8-819a-a8fe-c88afc1ddeb4
---
Perfect, let’s go deeper into **Token Bucket**, because it’s one of the most widely used rate limiting algorithms in APIs, load balancers, and network traffic shaping 🚀.

---

# **🔹 Token Bucket Algorithm**

### 1. **Concept**

- Imagine a **bucket** that holds **tokens**.
    
- **Tokens are added** to the bucket at a fixed rate (say 10 tokens/sec).
    
- Each **request consumes 1 token**.
    
- If **bucket has tokens → request allowed**.
    
- If **bucket empty → request rejected (or delayed)**.
    
- The bucket has a **maximum size**, so extra tokens don’t overflow; they are discarded.
    

---

### 2. **Key Parameters**

1. **Bucket capacity (B)**
    
    - Max number of tokens the bucket can hold.
        
    - Defines how many requests can be allowed in a sudden burst.
        
2. **Token refill rate (R)**
    
    - How many tokens are added per second.
        
    - Defines the long-term request rate allowed.
        
3. **Token consumption**
    
    - Each incoming request takes 1 token (or more if the operation is “heavier”).
        

---

### 3. **Example**

- Bucket capacity (**B**) = 20 tokens.
    
- Refill rate (**R**) = 5 tokens per second.
    
- Incoming requests:
    
    - If 15 requests come in **all at once** → allowed (15 tokens consumed).
        
    - Bucket left with 5 tokens.
        
    - If 10 more requests immediately arrive → only 5 are allowed, 5 are rejected.
        
    - After 1 second, 5 tokens are refilled, so more requests can pass.
        

✅ **This allows small bursts but keeps the long-term average under control.**

---

### 4. **Why Token Bucket is Popular**

- **Allows bursts** (unlike strict counters).
    
- **Controls average rate** over time.
    
- **Simple to implement**.
    
- Used in:
    
    - API Gateways (e.g., AWS API Gateway, NGINX, Envoy).
        
    - Network routers to control bandwidth.
        
    - Distributed systems to avoid overload.
        

---

### 5. **Diagram (Mermaid)**

Here’s a visual:

```mermaid
flowchart LR
    A[Incoming Request] -->|Consumes 1 Token| B{Token Bucket}
    B -->|Token Available| C[Request Allowed]
    B -->|No Token| D[Request Rejected/Throttled]
    E[Token Refill Rate R/sec] --> B
```

---

👉 In short:

- **Bucket size = burst capacity**
    
- **Refill rate = sustained rate**
    
- **Tokens = permission to proceed**
    

---

Do you want me to also compare **Token Bucket vs Leaky Bucket with a side-by-side diagram** so you can see the difference clearly?