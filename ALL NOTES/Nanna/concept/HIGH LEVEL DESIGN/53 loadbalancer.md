---
notion_page_id: 3f5db6aa-17a8-8100-b6d9-f9b04221edf4
---
Great question 🚀 — let’s break down **what a load balancer is** and the **different types of load balancing**.

---

## 🔹 What is a Load Balancer?

A **load balancer** is a reverse proxy that **distributes incoming traffic across multiple backend servers**.

- Prevents any single server from being overloaded.
    
- Ensures **high availability** and **scalability**.
    
- Can also handle **failover** if one server goes down.
    

👉 Think of it like a **traffic cop** 🚦 directing cars (requests) to different lanes (servers).

---

## 🔹 Types of Load Balancers

### 1. **Based on Layer (OSI Model)**

#### a) **Layer 4 (Transport Layer) Load Balancer**

- Works on **IP address and TCP/UDP ports**.
    
- Makes routing decisions based on network info, not application content.
    
- **Fast & efficient**, but less flexible.
    

✅ Example: **Linux IPVS, AWS NLB**

---

#### b) **Layer 7 (Application Layer) Load Balancer**

- Works on **HTTP/HTTPS headers, cookies, URLs**.
    
- Can make **content-based routing decisions** (e.g., `/api` → backend1, `/images` → backend2).
    
- Supports SSL termination, caching, compression.
    

✅ Example: **Nginx, HAProxy, AWS ALB, Traefik**

---

### 2. **Based on Deployment**

#### a) **Hardware Load Balancer**

- Dedicated physical appliance.
    
- High performance but **expensive** and less flexible.
    

✅ Example: **F5 BIG-IP, Citrix ADC**

#### b) **Software Load Balancer**

- Runs on standard servers.
    
- Cheaper, scalable, flexible.
    

✅ Example: **HAProxy, Nginx, Envoy**

#### c) **Cloud/Managed Load Balancer**

- Provided by cloud vendors.
    
- Fully managed, auto-scaling, global reach.
    

✅ Example: **AWS ELB/ALB/NLB, GCP Load Balancer, Azure Front Door**

---

### 3. **Based on Load Balancing Algorithms**

- **Round Robin** → Each server gets requests in turn.
    
- **Least Connections** → Send to server with the fewest active connections.
    
- **IP Hash** → Same client always routed to the same server.
    
- **Weighted Round Robin / Weighted Least Connections** → Prioritize powerful servers.
    
- **Random** → Requests distributed randomly.
    
- **Geographic (GeoDNS / GSLB)** → Route based on client’s location.
    

---

## 🔹 Simple Diagram

```mermaid
flowchart TB
    Client1[Client 1]
    Client2[Client 2]
    Client3[Client 3]

    LB[Load Balancer]

    S1[Server 1]
    S2[Server 2]
    S3[Server 3]

    Client1 --> LB
    Client2 --> LB
    Client3 --> LB

    LB --> S1
    LB --> S2
    LB --> S3
```

---

✅ **In short:**

- **Load Balancer = traffic distributor** for reliability & performance.
    
- **Types:**
    
    - **By OSI Layer:** Layer 4 vs Layer 7
        
    - **By Deployment:** Hardware, Software, Cloud
        
    - **By Algorithm:** Round Robin, Least Connections, IP Hash, Weighted, Geo
        

---

Would you like me to also make a **table comparing Layer 4 vs Layer 7 load balancers** (that’s usually what interviewers ask)?