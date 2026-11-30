---
notion_page_id: 3f5db6aa-17a8-81ea-a502-fa719b593e76
---
Great topic 👍 Let’s go step by step:

---

# 🔹 Hashing in Load Balancers

Load balancers decide **which server a request should go to**. One strategy is **hash-based load balancing**, where the balancer uses a **hash function** to map a request → server.

---

## 1. **Modulo Hashing (Mod Hashing)**

The simplest form.

- Take a key (e.g., `client IP`, `session ID`, or `user ID`).
    
- Apply a hash function → get a number.
    
- Use **modulus** (`%`) with number of servers.
    
- That tells which server to send the request to.
    

👉 Example:

```text
hash("user123") = 17
number of servers = 5
17 % 5 = 2 → send request to Server #2
```

- Requests from the same client always go to the same server (good for **sticky sessions**).
    

⚠️ Problem: If the number of servers changes (e.g., you add/remove a server), all the modulo mappings change → massive remapping of users to new servers.

---

## 2. **Consistent Hashing (Improvement over mod hashing)**

To avoid remapping chaos when servers change, **consistent hashing** is used:

- Represent the hash space as a **ring** (0 → 2³²−1).
    
- Place both **servers** and **keys (clients/users)** on the ring.
    
- Each key is served by the **next server clockwise**.
    
- When you add/remove servers, only a **small portion of keys remap**, not all.
    

👉 Used in:

- Distributed caches (Memcached, Redis Cluster)
    
- Databases (Cassandra, DynamoDB)
    
- CDNs and load balancers
    

---

## 3. **Hashing in Load Balancers**

Many load balancers (NGINX, HAProxy, Envoy, etc.) support hashing strategies.

- **Source IP Hashing** → client IP determines the backend server.
    
- **URL Hashing** → hash of request path decides server.
    
- **User ID / Session ID Hashing** → ensures a user always sticks to the same server.
    

👉 Example in **NGINX**:

```nginx
upstream backend {
    hash $remote_addr consistent;
    server server1.example.com;
    server server2.example.com;
    server server3.example.com;
}
```

- `hash $remote_addr consistent;` → uses client IP with **consistent hashing**.
    

---

## 🔹 Why Hashing in Load Balancers?

✅ Ensures **request stickiness** (same client → same server).  
✅ Reduces need for shared session storage (in sticky mode).  
✅ Consistent hashing avoids chaos during scaling.

⚠️ But:

- Can cause **uneven load** if some keys hash more frequently.
    
- Requires careful monitoring and rebalancing.
    

---

👉 Do you want me to **draw a Mermaid diagram** showing **modulo hashing vs consistent hashing in load balancing**, so you can visualize how requests get distributed?