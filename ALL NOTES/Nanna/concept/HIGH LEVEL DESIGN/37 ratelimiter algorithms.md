---
notion_page_id: 3f5db6aa-17a8-81be-89a3-f81108cf0400
---
Great question 👍.  
A **Rate Limiter** controls how many requests a user/service can make in a given time window. It helps protect APIs, servers, and resources.

Here are the **main rate limiting algorithms**:

---

## 1. **Fixed Window Counter**

- **How it works**:
    
    - Divide time into fixed intervals (e.g., 1 minute).
        
    - Maintain a counter for requests per user/IP in that window.
        
    - If the counter exceeds the limit → block requests until next window.
        
- ✅ **Pros**: Simple, low memory.
    
- ❌ **Cons**: Burst allowed at window boundaries (e.g., 100 reqs at end of one window + 100 at start of next = 200 back-to-back).
    

---

## 2. **Sliding Window Log**

- **How it works**:
    
    - Keep a timestamp log of each request.
        
    - For each new request, remove entries older than the time window and check the log size.
        
    - If within limit → allow, else reject.
        
- ✅ **Pros**: Accurate, avoids bursts.
    
- ❌ **Cons**: High memory (store all timestamps), expensive cleanup.
    

---

## 3. **Sliding Window Counter**

- **How it works**:
    
    - Combines Fixed Window + Log.
        
    - Keep counters for the current and previous windows.
        
    - Weight the counters proportionally (based on how far into the current window we are).
        
- ✅ **Pros**: Smoother than fixed window, less memory than log.
    
- ❌ **Cons**: Slightly complex.
    

---

## 4. **Token Bucket**

- **How it works**:
    
    - Imagine a bucket with tokens added at a fixed rate.
        
    - Each request consumes 1 token.
        
    - If tokens available → allow. If bucket empty → reject/throttle.
        
- ✅ **Pros**: Allows bursts, smooth long-term rate.
    
- ❌ **Cons**: Needs careful tuning of bucket size & refill rate.
    

---

## 5. **Leaky Bucket**

- **How it works**:
    
    - Bucket leaks at a constant rate (like a queue).
        
    - Requests are added to bucket (queue).
        
    - If bucket overflows → drop requests.
        
- ✅ **Pros**: Smooth traffic shaping, ensures constant outflow.
    
- ❌ **Cons**: Bursts beyond bucket size are lost.
    

---

### 🔑 Summary Table

|Algorithm|Allows Burst?|Memory Use|Complexity|Accuracy|
|---|---|---|---|---|
|Fixed Window Counter|Yes (at edges)|Low|Easy|Low|
|Sliding Window Log|No|High|Moderate|High|
|Sliding Window Counter|Limited|Medium|Moderate|Medium|
|Token Bucket|Yes|Medium|Easy|High|
|Leaky Bucket|Limited|Medium|Moderate|High|

---

👉 Token Bucket and Leaky Bucket are most widely used in real systems (like API gateways, networking, cloud services).

Would you like me to **draw a Mermaid diagram** showing these algorithms visually (like flow of tokens/buckets/counters)?