---
notion_page_id: 3f5db6aa-17a8-8103-a2e6-d9fca9e8d10d
---
Great question 🚀 This goes deep into **multi–data center architecture**, **load balancing**, **geo-routing**, and **replication**. Let’s break it down step by step.

---

# 🌍 Multi Data Center Setup

Imagine you have 3 data centers:

- **US (New York)**
    
- **Europe (Frankfurt)**
    
- **Asia (Singapore)**
    

Your users are spread globally. To serve them fast and reliably, you need:

1. **Load Balancing** (distributing requests)
    
2. **Geo-based Routing** (send user to nearest DC)
    
3. **Replication** (keep data consistent across DCs)
    

---

# ⚖️ 1. Load Balancer

### a) Local Load Balancer (inside a DC)

- Distributes requests **within a single data center**.
    
- Example: User hits Frankfurt DC → Load balancer splits traffic across servers A, B, C.
    
- Algorithms: **Round Robin, Least Connections, IP Hash, Weighted**.
    

### b) Global Load Balancer (across DCs)

- Distributes requests **across multiple regions**.
    
- Example: DNS-based load balancing:
    
    - User in India → Singapore DC.
        
    - User in UK → Frankfurt DC.
        
    - User in US → New York DC.
        

👉 Services like **AWS Route53, Google Cloud Load Balancer, Akamai GSLB** do this.

---

# 📍 2. Geo-based Request Routing (GSLB – Global Server Load Balancing)

- Uses **GeoDNS** → Maps user’s IP → Nearest data center.
    
- Example:
    
    - A user in Delhi resolves `example.com` → IP of Singapore DC.
        
    - A user in London resolves `example.com` → IP of Frankfurt DC.
        

✅ Reduces latency by bringing the user close to data.

---

# 🔄 3. Replication Between Data Centers

Now the tricky part: **keeping data consistent** across multiple DCs.

### a) Synchronous Replication

- Every write is committed to all DCs **before returning success**.
    
- ✅ Strong consistency.
    
- ❌ High latency (slow if DCs are far apart).
    
- Used in **banking/financial systems**.
    

### b) Asynchronous Replication

- Write goes to nearest DC → Then later replicated to others.
    
- ✅ Fast.
    
- ❌ Eventual consistency (some lag).
    
- Used in **social media, shopping carts**.
    

### c) Quorum-based Replication (like Cassandra, DynamoDB)

- Write acknowledged when majority (quorum) of nodes confirm.
    
- Balance between speed and consistency (CAP theorem tradeoff).
    

---

# 🗂️ 4. Example Flow

### User from India buys an item:

1. Request → **GeoDNS** → Singapore DC.
    
2. Singapore DB updates "Item purchased".
    
3. Replication:
    
    - If synchronous → Update also sent to Frankfurt + New York before success.
        
    - If async → Singapore accepts → Later pushes changes to Frankfurt & New York.
        

---

# 🔐 5. Failover & Redundancy

- If **Singapore DC goes down**:
    
    - GeoDNS reroutes Indian users → Frankfurt.
        
    - Cached data may serve temporarily until sync is restored.
        
- CDNs + Load balancers ensure user doesn’t feel downtime.
    

---

# ✅ Real-Life Example

**Netflix**

- Runs multiple regional DCs.
    
- Uses CDN (Open Connect) for static video content.
    
- Uses **asynchronous replication** for viewing history.
    
- Uses **quorum-based replication** for account & billing data.
    

---

# 🔑 Summary

- **Local LB** → balances traffic inside one DC.
    
- **Global LB (GeoDNS)** → sends users to nearest DC.
    
- **Replication** → sync, async, or quorum, depending on app need.
    
- **Goal** → High availability, low latency, fault tolerance.
    

---

⚡ Nanna, would you like me to **draw a full architecture diagram** (Users → GeoDNS → Global LB → Data Centers → Replication) so you can visualize this flow?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

