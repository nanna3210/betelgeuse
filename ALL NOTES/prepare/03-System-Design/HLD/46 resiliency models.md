---
notion_page_id: 3f5db6aa-17a8-8119-9486-c02d802f3ec7
---


Perfect question 👍 — let’s go step by step into **resiliency models** (how systems keep running even if something fails).

---

# 🔹 Resiliency in Distributed Systems

Resiliency = **ability of a system to recover quickly and continue working despite failures**.  
Failures can be:

- Hardware crash (server down).
    
- Network partition.
    
- Disk/DB corruption.
    
- Power outage.
    

We use **replication + failover strategies** to handle this.

---

## 1️⃣ **Single Node (No Resiliency)**

- Only **one server** handles everything (DB + Application).
    
- If it fails → **entire system is down**.
    
- Cheap but risky.
    

**Use case:** small apps, testing, hobby projects.

---

## 2️⃣ **Active-Passive (Primary-Standby)**

- Two nodes: **Primary (active)** and **Secondary (passive/standby)**.
    
- Only **Primary** serves traffic.
    
- **Passive node is kept in sync** (via replication or periodic sync).
    
- If Primary fails → Passive is promoted to Active (via **failover mechanism**).
    

✅ Pros: Simple to manage, avoids split-brain.  
❌ Cons: Passive node is **underutilized** most of the time.

**Use case:** Databases (PostgreSQL streaming replication, MySQL master-slave).

---

## 3️⃣ **Active-Active (Multi-Primary)**

- Multiple nodes are **active simultaneously**.
    
- All handle traffic at the same time.
    
- Usually requires:
    
    - **Load balancer** (to distribute requests).
        
    - **Conflict resolution** (in case of DB writes).
        

✅ Pros: High availability + **better performance** (load shared).  
❌ Cons: Complexity — risk of **conflicting writes**, network partitions, data consistency issues.

**Use case:**

- Web servers behind load balancer.
    
- Some databases with multi-master (e.g., Cassandra, CockroachDB).
    

---

# 🔹 Diagram (Resiliency Modes)

```mermaid
flowchart TD
  %% Single Node
  subgraph Single_Node["Single Node"]
    U1[Users] --> SN[Server Node]
    SN --> Down[System Down]
  end

  %% Active-Passive (Primary / Standby)
  subgraph Active_Passive["Active-Passive Primary-Standby"]
    U2[Users] --> Monitor[Monitor or Failover Controller]
    Monitor --> Primary[Primary Active]
    Primary --> DB1[(Database)]
    Primary -.replication.-> Secondary[Secondary Passive]
    Secondary --> DB1
    Monitor -.on failure.-> Secondary
  end

  %% Active-Active (Load Balanced)
  subgraph Active_Active["Active-Active Load Balanced"]
    U3[Users] --> LB[Load Balancer]
    LB --> AN1[Active Node 1]
    LB --> AN2[Active Node 2]
    AN1 --> RepDB[(Replicated DB)]
    AN2 --> RepDB
  end



```

---

# 🔹 Summary Table

|Model|Traffic Served By|Failover Needed?|Utilization|Complexity|Example|
|---|---|---|---|---|---|
|Single Node|1 node|❌ (no backup)|100%|Low|Small apps|
|Active-Passive|Only Active node|✅ Yes|~50%|Medium|MySQL Master-Slave|
|Active-Active|All nodes|❌ (already HA)|100%|High|Cassandra, Web servers|

---

👉 **In practice:**

- **Apps** → Active-Active (stateless web servers behind LB).
    
- **Databases** → Active-Passive (master-slave / leader-follower) OR Active-Active with CRDTs.
    

---

Would you like me to also add a **real-world example with numbers** (e.g., how Facebook or Netflix use Active-Active across data centers)?