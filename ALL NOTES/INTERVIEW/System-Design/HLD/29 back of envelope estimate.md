---
notion_page_id: 3f5db6aa-17a8-8157-9a87-dd9924197cb3
---
Got it 👍 You want me to take all the above system design sizing Q&A (Facebook estimation, cache sizing, app servers, CDN, LB, replication, sharding, etc.) and compile them into a **back-of-the-envelope estimation document** (data + rough architecture).

Here’s a clean **draft doc** you could use:

---

# Back-of-the-Envelope Estimation Document

_(System Design: Social Media / Large-Scale Web App)_

---

## 1. Users & Storage

- **Users**: 5M
    
- **Avg data per user/day**: ~2 KB
    
- **Total storage**:
    
    ```
    5,000,000 users × 2 KB = 10 GB/day
    ```
    
- **Monthly storage**:
    
    ```
    10 GB × 30 ≈ 300 GB/month
    ```
    

---

## 2. Post Data Caching

- **Post size**: 500 bytes
    
- **Recent 5 posts fetched from cache**:
    
    ```
    5 × 500 B = 2.5 KB per user
    ```
    
- **Daily active users (DAU)**: 250M
    
- **Total cache requirement**:
    
    ```
    250,000,000 × 2.5 KB = 625 GB
    ```
    
- **RAM requirement**: ~625 GB distributed across caching nodes (e.g., Redis/Memcached cluster).
    

---

## 3. Application Server Sizing

- **Traffic load**: 18,000 requests/sec
    
- **Server capacity assumption**: ~500 req/s per server
    
- **Raw servers required**:
    
    ```
    18,000 ÷ 500 = 36 servers
    ```
    
- **Add 50% headroom (fault tolerance, failover, spikes)**:
    
    ```
    36 × 1.5 = 54 servers
    ```
    
- **Deployment strategy**:
    
    - Spread across **3 Availability Zones**
        
    - ~18 servers per AZ
        
    - Use autoscaling: min=40, desired=54, max=80.
        

---

## 4. CDN Usage

- **Problem solved**:
    
    - Data takes time to cross continents due to **latency (speed of light, routing delays)**.
        
    - CDN caches static content (images, CSS, JS, videos) near the users.
        
- **Benefits**:
    
    - Reduces **latency** (faster content delivery).
        
    - Reduces **load** on origin servers.
        
    - Provides **DDoS protection** and hides origin IPs (security).
        

---

## 5. Load Balancing & Multi-DC

- **Local Load Balancer**: distributes traffic across servers in one data center.
    
- **Global Load Balancer (GeoDNS / Anycast)**: routes requests to nearest data center.
    
- **Replication**:
    
    - **Synchronous replication** for critical data (e.g., financial/payment).
        
    - **Asynchronous replication** for social feeds (eventual consistency acceptable).
        
- **Failover**: health checks on app/db servers, reroute traffic if one AZ/region fails.
    

---

## 6. Database Scaling

- **Vertical scaling** (scale-up) has limits → move to **horizontal scaling**.
    
- **Horizontal scaling of DBs** = **Sharding** (partition data by user_id, region, etc.).
    
- **Replication**:
    
    - Master–slave (read replicas).
        
    - Multi-master in global setups (careful with conflicts).
        

---

## 7. Reliability & Latency

- **Latency** = time taken for request → server → response.
    
    - Physical latency: ~150 ms between continents.
        
    - Optimizations: CDN, caching, local DCs.
        
- **Partition Tolerance**: always required in distributed systems (CAP theorem).
    
- **Consistency vs Availability** trade-off depends on business requirements.
    

---

## 8. Transactions

- **ACID properties** (Atomicity, Consistency, Isolation, Durability).
    
- **Distributed Transactions** needed when multiple services/databases involved.
    
- **2PC (Two-Phase Commit)**:
    
    - _Phase 1 (Prepare)_: Coordinator asks participants if they can commit.
        
    - _Phase 2 (Commit/Rollback)_: If all vote “yes”, commit; else rollback.
        
- **Use case**: OrderService + PaymentService.
    
- **In Monolith**: usually not required (single DB).
    
- **In Microservices**: used but heavy; often replaced by **Sagas** (async compensation).
    

---

## 9. Architecture Diagram (Mermaid)

```mermaid
graph TD
    subgraph Users
        U1[User Requests]
    end

    subgraph CDN
        C1[CDN Edge Cache]
    end

    subgraph GlobalLB
        G1[Global Load Balancer]
    end

    subgraph DC1[Data Center 1]
        L1[Local LB]
        A1[App Servers]
        DB1[(DB Shard + Replicas)]
        Cache1[(Cache Cluster)]
    end

    subgraph DC2[Data Center 2]
        L2[Local LB]
        A2[App Servers]
        DB2[(DB Shard + Replicas)]
        Cache2[(Cache Cluster)]
    end

    U1 --> C1 --> G1
    G1 --> L1 --> A1 --> DB1
    G1 --> L2 --> A2 --> DB2
    A1 --> Cache1
    A2 --> Cache2
```

---

## 10. Summary

- **Users**: 5M (10 GB/day, 300 GB/month storage).
    
- **Cache**: 625 GB RAM for 250M DAU fetching last 5 posts.
    
- **App Servers**: ~54 servers (500 req/s each, 50% headroom).
    
- **Scaling**: Use autoscaling, 3 AZ distribution.
    
- **DB**: Sharding + Replication.
    
- **CDN**: Reduce latency, improve security, offload static content.
    
- **Transactions**: ACID in single DB, 2PC for distributed, Saga for microservices.
    
- **Resilience**: Health checks, failover, async replication across DCs.
    

---

👉 This is the **back-of-the-envelope estimate doc** you can refine further with real benchmarks (req/s per server, cache hit ratio, traffic pattern).

Would you like me to **expand it into a structured PDF-style doc** (with sections like Overview, Assumptions, Estimations, Architecture, Tradeoffs) so you can use it as a design doc template?