---
notion_page_id: 3f5db6aa-17a8-812b-858e-ff7b11d4212a
---
Great! Let’s break down **Leaky Bucket**, because it is very often mentioned alongside **Token Bucket** but works differently. 🚰

---

# **🔹 Leaky Bucket Algorithm**

### 1. **Concept**

- Imagine a **bucket with a small hole at the bottom**.
    
- Water (requests) is poured into the bucket.
    
- Water leaks out **at a fixed constant rate**.
    
- If too much water comes in at once and the bucket is **full**, the extra water **spills out (requests dropped)**.
    

So, it smooths traffic into a steady stream — like a regulator.

---

### 2. **Key Parameters**

1. **Bucket capacity (B)**
    
    - Max number of requests that can be waiting inside the bucket (queue size).
        
2. **Outflow rate (R)**
    
    - Fixed rate at which requests are processed (e.g., 5 requests/sec).
        

---

### 3. **How It Works**

- Incoming requests are put into the bucket.
    
- Requests **leave the bucket at a constant rate**.
    
- If requests arrive faster than they leave, the bucket fills up.
    
- Once the bucket is full → new incoming requests are **dropped (throttled)**.
    

---

### 4. **Example**

- Bucket capacity (**B**) = 10 requests.
    
- Leak rate (**R**) = 2 requests/sec.
    

Scenario:

- If 5 requests arrive at once → they enter the bucket and leak out at 2/sec.
    
- If 20 requests arrive suddenly → bucket holds only 10, remaining 10 are dropped.
    
- Outgoing traffic is always smooth = 2/sec.
    

✅ This prevents burstiness and ensures **constant flow**.

---

### 5. **Difference from Token Bucket**

|Feature|**Token Bucket**|**Leaky Bucket**|
|---|---|---|
|Output rate|Can be bursty (depends on available tokens)|Always constant|
|Burst handling|Allows bursts (if tokens exist)|Does NOT allow bursts|
|Used for|Rate limiting + allowing bursts|Traffic shaping (smoothing)|

---

### 6. **Diagram (Mermaid)**

```mermaid
flowchart TD
    A[Incoming Requests] --> B[Leaky Bucket Queue]
    B -->|Fixed Rate R| C[Processed Requests]
    B -->|Bucket Full| D[Requests Dropped]
```

---

👉 In short:

- **Leaky Bucket = smooth, constant flow**
    
- **Token Bucket = controlled bursts allowed**
    

---

Would you like me to make a **combined diagram of Token Bucket vs Leaky Bucket** so you can visually see the difference side by side?