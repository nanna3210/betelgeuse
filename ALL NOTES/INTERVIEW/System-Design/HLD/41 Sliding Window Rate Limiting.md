---
notion_page_id: 3f5db6aa-17a8-81f1-9688-f0beb2ce7243
---
Great! Let’s dive into **Sliding Window Rate Limiting** 🚦

---

# **🔹 Sliding Window Algorithm**

Sliding Window is an improvement over **Fixed Window** that solves the **burstiness problem at window boundaries**.  
It comes in two common flavors:

1. **Sliding Window Log**
    
2. **Sliding Window Counter**
    

---

## **1. Sliding Window Log**

- Keep a **log (timestamp list)** of all request arrival times for each user.
    
- For every new request:
    
    - Remove timestamps older than the window size.
        
    - Count how many requests remain.
        
    - If count < limit → allow.
        
    - Else → reject.
        

✅ Very accurate, but requires storing timestamps (can be memory heavy).

---

### Example:

- Window size = **1 minute**, Limit = **10 requests**
    
- Requests at times:
    
    - 12:00:05 ✅
        
    - 12:00:20 ✅
        
    - 12:00:45 ✅ (3 requests in last 60 sec)
        
    - 12:01:00 ✅ (old ones before 12:00:00 are dropped, count resets gradually)
        

---

## **2. Sliding Window Counter**

- Each request is checked against a **weighted average** of two windows.
    
- Instead of resetting at fixed boundaries, it considers the **previous window + current window proportionally**.
    

✅ Less memory, approximate but smooth.

---

### Example:

- Limit = 100 requests/minute.
    
- At `12:00:45` → you check:
    
    - Requests in current window (12:00–12:01).
        
    - Requests in previous window (11:59–12:00).
        
    - Apply a weight based on how far into the current window we are.
        
    - If combined weighted count < 100 → allow, else reject.
        

---

## **Diagram (Mermaid)**

```mermaid
flowchart TD
    A[Incoming Request] --> B[Check Window]
    B --> C{Requests < Limit?}
    C -->|Yes| D[Allow Request]
    C -->|No| E[Reject Request]
    F[Remove Old Requests] --> B

```

---

## **Comparison**

|Algorithm|Pros ✅|Cons ❌|
|---|---|---|
|**Fixed Window**|Simple, fast|Burstiness at edges|
|**Sliding Window Log**|Accurate, prevents bursts|High memory usage|
|**Sliding Window Counter**|Less memory, smoother than Fixed|Approximation, not exact|

---

👉 In short:

- **Sliding Window** makes request limiting **fairer and smoother**.
    
- Useful in **APIs, CDN rate limiting, login attempts throttling**, etc.
    

---

Would you like me to **combine Fixed Window, Sliding Window, Token Bucket, Leaky Bucket in one comparison diagram** so you can visually map them all?