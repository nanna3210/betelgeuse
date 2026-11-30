---
notion_page_id: 3f5db6aa-17a8-813d-a04b-d075e1ac497d
---

Perfect 👍 Since you want **local load balancers, multiple app servers, DB servers, health checks, failover, and replication**, let’s represent it all in **Mermaid** (so it’s clean and structured).

Here’s the detailed diagram:

```mermaid
flowchart TD
    %% Users
    U1[User India] --> GDNS[GeoDNS / Global Load Balancer]
    U2[User UK] --> GDNS
    U3[User US] --> GDNS

    %% Data Centers
    GDNS --> SGDC[Singapore DC]
    GDNS --> FRDC[Frankfurt DC]
    GDNS --> NYDC[New York DC]

    %% Local Load Balancers
    SGDC --> SGLB[Local LB - Singapore]
    FRDC --> FRLB[Local LB - Frankfurt]
    NYDC --> NYLB[Local LB - New York]

    %% Application Servers in each DC
    SGLB --> SGApp1[App Server 1 - SG]
    SGLB --> SGApp2[App Server 2 - SG]

    FRLB --> FRApp1[App Server 1 - FR]
    FRLB --> FRApp2[App Server 2 - FR]

    NYLB --> NYApp1[App Server 1 - NY]
    NYLB --> NYApp2[App Server 2 - NY]

    %% Database Servers in each DC
    SGApp1 --> SGDB1[(DB Server 1 - SG)]
    SGApp2 --> SGDB2[(DB Server 2 - SG)]

    FRApp1 --> FRDB1[(DB Server 1 - FR)]
    FRApp2 --> FRDB2[(DB Server 2 - FR)]

    NYApp1 --> NYDB1[(DB Server 1 - NY)]
    NYApp2 --> NYDB2[(DB Server 2 - NY)]

    %% Replication Arrows
    SGDB1 <-->|Sync/Async| FRDB1
    SGDB1 <-->|Sync/Async| NYDB1
    FRDB1 <-->|Sync/Async| NYDB1

    %% Failover & Health Checks
    subgraph HealthChecks [Health Checks & Failover]
      direction LR
      SGLB --> HC1[Checks App & DB health in SG]
      FRLB --> HC2[Checks App & DB health in FR]
      NYLB --> HC3[Checks App & DB health in NY]
    end

    %% Failover Redirection
    HC1 -.Failover.-> FRDC
    HC2 -.Failover.-> NYDC
    HC3 -.Failover.-> SGDC
```

---

# 📝 Explanation of the Diagram

1. **GeoDNS / Global LB**
    
    - Routes requests to the nearest data center (Singapore, Frankfurt, New York).
        
2. **Local Load Balancer in each DC**
    
    - Balances traffic across multiple **application servers**.
        
    - Each app server talks to its **local DB cluster**.
        
3. **Replication**
    
    - DBs in different DCs replicate with each other.
        
    - Mode can be **Synchronous (strong consistency)** or **Asynchronous (eventual consistency)**.
        
4. **Health Checks & Failover**
    
    - Each local LB constantly checks the health of app servers and DBs.
        
    - If a server fails → LB removes it from the pool.
        
    - If a whole DC fails → Global LB reroutes traffic to another DC.
        

---

✅ With this setup:

- Users always get low latency (nearest DC).
    
- Local LBs balance load & isolate failures.
    
- Replication keeps data consistent across continents.
    
- Health checks & failover ensure **high availability**.
    

---

Do you want me to **extend this into an active-active vs active-passive replication scenario** (to show how failover differs between those setups)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

