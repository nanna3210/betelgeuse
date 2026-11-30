---
notion_page_id: 3f5db6aa-17a8-8157-96e9-c15e2df3984b
---
Ah, perfect — this is actually a **very common confusion** in microservices. Let’s break it down carefully.

---

# 🌐 Why `synchronized` **does not work in distributed microservices**

### 1️⃣ What `synchronized` does

- In Java, `synchronized` **locks on an object or method** **within a single JVM**.
    
- Example:
    

```java
public synchronized void increment() {
    counter++;
}
```

- Guarantees that **only one thread in that JVM** can execute the method at a time.
    

✅ Works perfectly for **single-instance applications** or multi-threaded apps inside one JVM.

---

### 2️⃣ Why it fails in distributed microservices

- Microservices usually run:
    
    - Multiple instances of the same service (e.g., in Kubernetes pods).
        
    - Each instance has **its own JVM and memory space**.
        
- `synchronized` only locks **inside the JVM**:
    
    - Thread A in **Service Instance 1** acquires the lock.
        
    - Thread B in **Service Instance 2** can run the same method **at the same time** because it has a different JVM.
        

⚠️ So in distributed setup, `synchronized` **does not prevent race conditions across services**.

---

### 3️⃣ Example Scenario

Suppose you have a **booking service**:

```java
public synchronized void bookSeat(int seatNo) {
    if (!bookedSeats.contains(seatNo)) {
        bookedSeats.add(seatNo);
    }
}
```

- Instance 1 of service checks seat 5 → not booked.
    
- Instance 2 simultaneously checks seat 5 → also not booked.
    
- Both add seat 5 → **double booking occurs**.
    

`synchronized` did nothing because the **lock is local to JVM**.

---

### 4️⃣ Correct Approaches in Distributed Systems

To **safely synchronize across multiple service instances**, you need a **distributed lock**. Some options:

|Mechanism|Description|Examples|
|---|---|---|
|**Database row locking**|Lock a row in DB during update|`SELECT ... FOR UPDATE` in MySQL/Postgres|
|**Redis-based distributed lock**|Use Redis SETNX or Redisson|Redisson `RLock`|
|**ZooKeeper**|Leader election / distributed locks|Curator framework|
|**Etcd / Consul**|Distributed key-value store locks|Etcd locks API|
|**Message queues**|Serialize updates via queue|Kafka, RabbitMQ|

---

### 5️⃣ Simple Redis Example (Spring Boot + Redisson)

```java
import org.redisson.api.RLock;
import org.redisson.api.RedissonClient;
import org.springframework.stereotype.Service;

@Service
public class BookingService {

    private final RedissonClient redisson;

    public BookingService(RedissonClient redisson) {
        this.redisson = redisson;
    }

    public void bookSeat(int seatNo) {
        RLock lock = redisson.getLock("seatLock:" + seatNo);
        lock.lock();  // distributed lock
        try {
            // critical section
            if (!bookedSeats.contains(seatNo)) {
                bookedSeats.add(seatNo);
            }
        } finally {
            lock.unlock();
        }
    }
}
```

- Lock is now **global across all instances**, preventing double booking.
    

---

### ✅ Key Takeaways

1. `synchronized` = **local JVM only**, useless in distributed microservices.
    
2. In distributed systems, always use **distributed locks** if you need **mutual exclusion**.
    
3. Alternatives like **DB locks, Redis, Zookeeper** are widely used.
    
4. Avoid `synchronized` in microservices — it gives **false sense of safety**.
    

---

If you want, I can draw a **diagram showing why synchronized fails in distributed microservices vs Redis-based lock** — that makes it super clear visually.

Do you want me to do that?