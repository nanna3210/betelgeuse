---
notion_page_id: 3f5db6aa-17a8-810a-999a-ef9c6cd51353
---
Perfect! Let’s break down the **Distributed Synchronization Model** step by step, and I’ll also provide a **diagram** so it’s visually clear.

---

# 🌐 What is a Distributed Synchronization Model?

In a **distributed system or microservice architecture**, you have multiple instances (nodes) running independently.

**Goal:** Ensure that **critical sections** or **shared resources** are accessed **mutually exclusively** across all instances.

- **Local `synchronized`** → only works **within one JVM**.
    
- **Distributed Synchronization** → uses an **external coordination system** to manage locks across all nodes.
    

---

## 🔑 Key Components

1. **Service Instances (Nodes)**
    
    - Multiple replicas of the same service running on different machines/JVMs.
        
    - Example: Booking service pods in Kubernetes.
        
2. **Shared Resource**
    
    - Can be a row in a database, a file, or a shared memory resource.
        
    - Access needs to be synchronized.
        
3. **Distributed Lock Manager**
    
    - Ensures only **one instance** can access the critical section at a time.
        
    - Can be implemented using:
        
        - **Redis** (Redisson or SETNX)
            
        - **ZooKeeper**
            
        - **Etcd**
            
        - **Database row locks**
            

---

## 🔄 Workflow

1. Node A wants to access a resource → requests **lock** from distributed lock manager.
    
2. Lock manager grants lock → Node A executes critical section.
    
3. Node B requests the same lock → **must wait** until Node A releases it.
    
4. Node A completes → releases lock → Node B gets lock.
    

This ensures **mutual exclusion across all nodes**.

---

## 🖼 Mermaid Diagram

```mermaid
flowchart TD
    subgraph Nodes
        A[Service Instance A]
        B[Service Instance B]
        C[Service Instance C]
    end

    D[Distributed Lock Manager] 

    A -->|Request Lock| D
    B -->|Request Lock| D
    C -->|Request Lock| D

    D -->|Grant Lock| A
    D -->|Grant Lock| B
    D -->|Grant Lock| C

    A -->|Release Lock| D
    B -->|Release Lock| D
    C -->|Release Lock| D

    subgraph SharedResource
        R[Database Row / Critical Resource]
    end

    A -->|Access| R
    B -->|Access| R
    C -->|Access| R
```

---

## ⚡ Key Points

- Only **one instance at a time** can access the resource.
    
- Distributed lock ensures **mutual exclusion**, **deadlock avoidance**, and sometimes **timeouts**.
    
- Without this, multiple instances can **overwrite each other**, causing race conditions.
    

---

### Example in Spring Boot

Using **Redis + Redisson**:

```java
RLock lock = redisson.getLock("resourceLock");
lock.lock(); // distributed lock
try {
    // critical section: modify shared resource
} finally {
    lock.unlock();
}
```

- Node A locks → Node B must wait.
    
- Works across multiple service instances.
    

---

If you want, I can also draw a **step-by-step sequence diagram** showing **how Node A and Node B compete for the lock and access the resource**, which makes it super clear in microservices context.

Do you want me to do that next?