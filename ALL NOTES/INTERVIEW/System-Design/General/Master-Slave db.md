---
notion_page_id: 3f5db6aa-17a8-8109-a564-f2ec3a19c447
---
Good question — this is a classic **interview + real-world system design** scenario.

Let’s break it clearly 👇

---

# 🔴 What happens if the **master fails**?

In a typical **Master-Slave (Primary-Replica)** setup:

- **Master (Primary)** → handles **writes**
    
- **Slaves (Replicas)** → handle **reads**
    

---

## ❌ Immediate Impact

If the **master crashes**:

### 1. 🚫 Writes stop completely

- Applications **cannot write data**
    
- Any `INSERT / UPDATE / DELETE` fails
    

### 2. 📖 Reads may still work (temporarily)

- Slaves are still running → can serve **read queries**
    
- BUT data may be:
    
    - **stale (replication lag)**
        
    - **inconsistent**
        

---

## ⚠️ Core Problem

Slaves are **read-only**

So even though they have data:

- They **cannot accept writes**
    
- System becomes **read-only mode**
    

---

# 🧠 What are the possible solutions?

## 1. 🔁 Manual Failover

- DBA manually promotes a slave to master
    

### Steps:

1. Detect master is down
    
2. Pick a slave
    
3. Promote it to master
    
4. Redirect traffic
    

### Problem:

- Slow
    
- Downtime exists
    

---

## 2. ⚡ Automatic Failover (Recommended)

Use tools like:

- MySQL MHA
    
- Orchestrator
    
- Patroni
    

### What happens:

1. System detects master failure
    
2. Chooses best slave (most up-to-date)
    
3. Promotes it to master
    
4. Other slaves reattach
    
5. App reconnects automatically
    

👉 Downtime = minimal

---

## 3. 🔄 Semi-sync / Sync Replication (to reduce data loss)

Problem during failover:

- Some data might be **lost** if not replicated yet
    

Solution:

- **Synchronous replication** ensures:
    
    - Write is confirmed only after slave receives it
        

Tradeoff:

- Slower writes
    

---

## 4. 🧠 Use Distributed Systems (Better approach)

Instead of Master-Slave:

Use:

- MySQL Group Replication
    
- Amazon Aurora
    
- Google Cloud Spanner
    

These provide:

- Auto failover
    
- Multi-writer (sometimes)
    
- High availability
    

---

# 🔥 Real-world Example

Your Spring Boot app:

```text
App → Master DB (writes)
App → Slaves (reads)
```

If master dies:

- ❌ Booking/payment APIs fail (write operations)
    
- ✅ Dashboard APIs may still work (reads)
    

Until:  
👉 New master is elected

---

# 🧠 Interview-Ready Answer

> In a master-slave replication setup, if the master fails, write operations stop because only the master accepts writes, while slaves can still serve read requests but may return stale data. To recover, a slave must be promoted to master either manually or automatically using failover tools. Modern systems use automated failover and distributed databases to minimize downtime and data loss.

---

# ⚠️ Key Concepts Interviewers Expect

- Replication lag
    
- Failover (manual vs automatic)
    
- Data loss possibility
    
- Read-only mode during failure
    
- Leader election
    

---

If you want, I can next explain:

👉 **How failover actually works step-by-step (with diagrams + Spring Boot config)**  
👉 OR **How to implement read/write splitting in your microservices setup**