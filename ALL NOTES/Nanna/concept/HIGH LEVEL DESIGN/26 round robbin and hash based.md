---
notion_page_id: 3f5db6aa-17a8-8100-9389-e409988a498b
---
Ah 👌 good catch! Let’s clear the confusion:

---

# 🔹 Round Robin vs Hashing in Load Balancers

Both are **load balancing strategies**, but they work differently.

---

## 1. **Round Robin** 🌀

- Requests are distributed **sequentially** among servers.
    
- Example with 3 servers:
    
    ```
    Request 1 → Server A  
    Request 2 → Server B  
    Request 3 → Server C  
    Request 4 → Server A  
    ```
    
- Every server gets roughly equal requests, regardless of the client.
    
- Simple and **stateless**.
    

👉 Problem: Not sticky. A client may hit **different servers** on each request. If your app requires **session stickiness** (like login sessions stored in memory), round robin alone doesn’t work.

---

## 2. **Hash-Based (IP Hash / Mod Hashing)** 🔑

- Request routing depends on **hash of a key** (IP, session ID, user ID).
    
- Example with `mod hashing`:
    
    ```
    hash(clientIP) % number_of_servers = server_id
    ```
    
- Ensures **stickiness** → the same client always hits the same server.
    
- Not sequential, but deterministic.
    

---

## Why they are called **Round Robin**?

Because in **round robin**, the load balancer goes around the list of servers like a **wheel turning in a circle** → one by one, round after round.

So:

- **Round Robin** → _rotate through servers fairly_.
    
- **Hashing** → _calculate where to send based on a formula_.
    

---

## 3. Combined Approaches

Many load balancers let you choose strategies:

- **Pure Round Robin** → for stateless apps (e.g., static file servers).
    
- **IP Hash (or consistent hashing)** → for sticky sessions.
    
- **Weighted Round Robin** → if some servers are stronger (e.g., A=2x capacity, B=1x).
    

---

👉 Would you like me to **draw a side-by-side Mermaid diagram** showing how **Round Robin vs Hashing** distributes requests across servers, so it’s crystal clear?