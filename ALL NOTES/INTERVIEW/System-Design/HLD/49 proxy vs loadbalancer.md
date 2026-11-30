---
notion_page_id: 3f5db6aa-17a8-81de-82b9-f7cd5d1e2295
---
Nice one 🙌 — you’re asking about **Proxy vs Load Balancer**. They sound similar because both sit **in the middle of client and server**, but their **purpose and behavior** are different.

---

## 🔹 Proxy (Forward or Reverse)

- A **proxy** is a middleman that forwards client requests to servers.
    
- **Forward Proxy:** Hides the client (used for anonymity, caching, filtering).
    
- **Reverse Proxy:** Hides backend servers, adds security, caching, and SSL termination.
    
- **Focus:** Privacy, security, and request forwarding.
    
- **Examples:** Squid (forward proxy), Nginx/Apache (reverse proxy).
    

---

## 🔹 Load Balancer

- A **load balancer** is a specialized reverse proxy that distributes requests across multiple backend servers.
    
- Ensures **no single server is overloaded**.
    
- **Focus:** Scalability and high availability.
    
- Can use different algorithms:
    
    - **Round Robin** (each server in turn)
        
    - **Least Connections** (send to server with fewest active requests)
        
    - **IP Hash** (same client always goes to same server)
        
- **Examples:** HAProxy, Nginx (in LB mode), AWS ELB, F5.
    

---

## 🔹 Key Differences (Proxy vs Load Balancer)

|Feature|Proxy 🖥️|Load Balancer ⚖️|
|---|---|---|
|**Main Role**|Hide/forward requests|Distribute traffic|
|**Type**|Forward proxy, Reverse proxy|Reverse proxy|
|**Scalability**|❌ Not main goal|✅ Yes|
|**High Availability**|❌ Limited|✅ Ensures failover|
|**Caching**|✅ Often (e.g., reverse proxy cache)|❌ Usually not|
|**Algorithms**|❌ No traffic balancing logic|✅ Round Robin, Least Connections, etc.|
|**Examples**|Squid, Nginx (reverse)|HAProxy, Nginx, AWS ELB|

---

## 🔹 Simple Diagram

```
Proxy (Reverse):
Client → Reverse Proxy → One Backend Server

Load Balancer:
Client → Load Balancer → Server A / Server B / Server C
```

---

✅ **In short:**

- A **reverse proxy** is like a “gatekeeper” in front of servers.
    
- A **load balancer** is a type of reverse proxy that **splits traffic across multiple servers** to improve performance and reliability.
    

---

👉 Do you want me to also show you **how to configure Nginx as a reverse proxy vs as a load balancer** so you can see the difference in practice?