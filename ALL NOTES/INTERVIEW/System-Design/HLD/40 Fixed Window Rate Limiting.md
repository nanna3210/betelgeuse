---
notion_page_id: 3f5db6aa-17a8-81d0-8344-dff4fe8c9ff9
---
Perfect 👍 Let’s now cover **Fixed Window Rate Limiting** — one of the simpler rate-limiting algorithms.

---

# **🔹 Fixed Window Algorithm**

### 1. **Concept**

- Time is divided into **fixed windows** (like boxes of time).
    
- Each window has a **maximum allowed number of requests**.
    
- If the number of requests in the current window **exceeds the limit**, further requests are **rejected (429 Too Many Requests)** until the next window starts.
    

---

### 2. **Key Parameters**

1. **Window size (W)** → Duration of the time window (e.g., 1 second, 1 minute).
    
2. **Request limit (N)** → Maximum number of requests allowed in each window.
    

---

### 3. **How It Works**

- Suppose the limit = **5 requests per second**.
    
- Window = `00:00:00 → 00:00:01`
    
    - If 5 requests come, all allowed.
        
    - If 6th request comes before `00:00:01`, it is **rejected**.
        
- At `00:00:01 → 00:00:02`, a **new window starts**, counter resets to 0.
    

---

### 4. **Example**

Limit = **10 requests per minute**

- Between `12:00:00 – 12:00:59` → you can send 10 requests.
    
- If you send the 11th request at `12:00:45`, it is **blocked**.
    
- At `12:01:00`, new window → limit resets, you can send 10 more.
    

---

### 5. **Problem**

- **Burstiness at window boundaries**:  
    Suppose limit = **10 requests per minute**.
    
    - At `12:00:59` you send 10 requests (last second of old window).
        
    - At `12:01:00` you send another 10 requests (first second of new window).
        
    - Effectively 20 requests in **2 seconds** → not smooth.
        

👉 That’s why **Sliding Window** or **Token Bucket** is often preferred.

---

### 6. **Diagram (Mermaid)**

```mermaid
flowchart TD
    A[Incoming Requests] --> B[Window Counter]
    B -->|Within Limit| C[Request Allowed]
    B -->|Exceeds Limit| D[Request Rejected]
    E[Time Window Reset] --> B
```

---

✅ In short:

- **Fixed Window** → simple, easy to implement.
    
- **But** → can cause burst traffic at boundaries.
    

---

Do you want me to next explain **Sliding Window** (time-based counter & log) which solves this boundary burst problem?