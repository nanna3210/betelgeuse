---
notion_page_id: 3f5db6aa-17a8-818d-ba79-ebbbf101fe75
---
Great question 👌 Let’s go step by step and make it crystal clear.

---

# 🌍 How CDN Caching Works

## 1. **What is Cached?**

CDN doesn’t store _everything_. It mainly caches **static or semi-static content**:

- Images, videos, CSS, JavaScript
    
- HTML pages (if allowed)
    
- API responses (sometimes, if they’re cacheable)
    

👉 Dynamic content (like your shopping cart) usually **isn’t cached**, but the request might still go through the CDN for routing & optimization.

---

## 2. **Where is it Cached?**

CDN has **nodes (servers)** called **PoPs (Points of Presence)**.

- Distributed geographically around the world.
    
- Each PoP has multiple caching servers.
    
- When a user requests something → CDN routes them to the **nearest PoP**.
    

---

## 3. **How Does Caching Actually Happen?**

Imagine you request an image (`logo.png`):

1. **First request**:
    
    - User in India asks for `logo.png`.
        
    - Mumbai PoP doesn’t have it yet.
        
    - It fetches from **origin server** (say, US).
        
    - Stores (caches) it in Mumbai.
        
    - Sends it back to user.
        
2. **Next requests**:
    
    - Another user in India asks for `logo.png`.
        
    - Mumbai PoP already has it cached.
        
    - Serves immediately without going to the US.
        

---

## 4. **How Are Nodes Distributed?**

- Based on **traffic demand** and **population density**.
    
- Example: Cloudflare has **300+ PoPs** across continents.
    
- Big cities (Mumbai, London, Singapore) → multiple PoPs.
    
- Smaller cities → fewer PoPs, but they still connect to nearest big PoP.
    

👉 Distribution ensures most users are **<50 ms away** from a CDN node.

---

## 5. **How This Helps – Real Example**

### Without CDN:

- User in India → Request goes to New York server.
    
- Travel ~13,000 km one way.
    
- Latency: ~200–300 ms.
    
- If 1,000 users from India request → server in US overloaded.
    

### With CDN:

- User in India → Request goes to Mumbai CDN node.
    
- Latency: ~20–30 ms.
    
- 1,000 users served directly from Mumbai cache.
    
- US origin server hit only once (first time).
    

✅ Faster website, less load on origin, lower bandwidth costs.

---

## 6. **Extra Benefits**

- **Load Balancing** → If one node is overloaded, users are routed to nearby nodes.
    
- **Failover** → If origin is down, cached content can still be served (stale content).
    
- **DDoS Protection** → CDN absorbs attack traffic across global nodes.
    

---

## 7. 🔑 Real-Life Example: Netflix

- Netflix stores movies in **regional CDN servers** (called Open Connect).
    
- If you watch _Money Heist_ in India → it’s served from a server in your ISP’s datacenter, not from the US.
    
- That’s why video streaming is smooth even across continents.
    

---

👉 In short:  
**CDN caching = content stored in nearest servers → reduces distance, latency, server load, and cost.**

---

Would you like me to also explain the **types of caching strategies CDNs use** (like **cache-aside, write-through, write-back**) and how they decide when to refresh/remove cached content?