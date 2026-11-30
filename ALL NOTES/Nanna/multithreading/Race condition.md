---
notion_page_id: 3f5db6aa-17a8-81a6-a001-dc7e53ec86cf
---
Race conditions can be handled in **multiple ways**, and **no single technique fits all cases**.  
The _right choice depends on_ **what is shared**, **how often it’s read vs written**, and **performance needs**.

Below is a **complete, ordered, practical classification** — from **basic → advanced → enterprise-grade**.

---

# 🧵 Different Ways to Handle Race Conditions in Java

---

## 1️⃣ Synchronization (`synchronized`)

### 🔹 Most basic & widely used

```java
synchronized (lock) {
    balance -= amount;
}
```

### How it helps

- Ensures **mutual exclusion**
    
- Only one thread enters the critical section
    

### Use when

- Simple shared state
    
- Low to moderate contention
    

### Drawbacks

- Blocking
    
- No timeout
    
- No fairness control
    

---

## 2️⃣ Synchronized Methods

```java
public synchronized void withdraw(int amount) {
    balance -= amount;
}
```

Equivalent to locking on `this`.

### Use when

- Entire method must be protected
    

---

## 3️⃣ Explicit Locks (`ReentrantLock`)

### 🔹 More control than `synchronized`

```java
lock.lock();
try {
    balance -= amount;
} finally {
    lock.unlock();
}
```

### Advantages

- `tryLock()` (avoid deadlock)
    
- Timeout-based locking
    
- Fair locks
    

### Use when

- You need **flexibility**
    
- Avoid infinite blocking
    

---

## 4️⃣ ReadWriteLock

### 🔹 Optimized for **many readers, few writers**

```java
readLock.lock();   // multiple allowed
writeLock.lock();  // exclusive
```

### Use when

- Read-heavy systems (seat availability, cache)
    
- Writes are rare but critical
    

---

## 5️⃣ StampedLock (Advanced)

### 🔹 Optimistic locking

```java
long stamp = lock.tryOptimisticRead();
if (!lock.validate(stamp)) {
    // fallback to real lock
}
```

### Use when

- Extremely high read contention
    
- Low write frequency
    

⚠️ Not reentrant  
⚠️ Complex — easy to misuse

---

## 6️⃣ Atomic Variables (Lock-Free)

### 🔹 CAS-based (Compare-And-Swap)

```java
AtomicInteger balance = new AtomicInteger(1000);
balance.addAndGet(-amount);
```

### Use when

- Single-variable updates
    
- Counters, flags, stats
    

### Advantages

- Non-blocking
    
- High performance
    

---

	## 7️⃣ LongAdder / LongAccumulator

### 🔹 Better than Atomic under high contention

```java
LongAdder counter = new LongAdder();
counter.increment();
```

### Use when

- Heavy concurrent increments
    
- Metrics, analytics
    

---

## 8️⃣ Volatile (Visibility, NOT atomicity)

```java
volatile boolean paymentCompleted;
```

### What it fixes

- Visibility issues
    
- Instruction reordering
    

### What it DOES NOT fix

❌ Compound operations  
❌ Race conditions involving multiple steps

✔ Often combined with other techniques

---

## 9️⃣ Thread Confinement

### 🔹 Avoid sharing altogether

```java
ThreadLocal<SimpleDateFormat> formatter =
    ThreadLocal.withInitial(() -> new SimpleDateFormat());
```

### Use when

- Each thread needs its own copy
    
- Request-scoped data
    

---

## 🔟 Immutable Objects

### 🔹 Strongest and safest solution

```java
final class Account {
    private final int balance;
}
```

### Why it works

- State never changes
    
- No synchronization needed
    

### Use when

- Configuration
    
- Value objects
    

---

## 1️⃣1️⃣ Concurrent Collections

### 🔹 Thread-safe data structures

```java
ConcurrentHashMap<String, Seat> seats;
BlockingQueue<Order> queue;
```

### Use when

- Shared collections
    
- Producer–consumer patterns
    

---

## 1️⃣2️⃣ Higher-Level Concurrency Utilities

### 🔹 Coordination instead of locking

- `Semaphore`
    
- `CountDownLatch`
    
- `CyclicBarrier`
    
- `Phaser`
    

### Use when

- Threads need to **coordinate**, not just protect data
    

---

## 1️⃣3️⃣ Executor Framework

### 🔹 Control _where_ and _how_ concurrency happens

```java
ExecutorService executor = Executors.newFixedThreadPool(10);
```

### How it helps race conditions

- Limits thread count
    
- Prevents thread explosion
    
- Centralizes concurrency control
    

---

## 1️⃣4️⃣ Database-Level Locking (Very Important)

### 🔹 When data lives in DB

- Optimistic locking (`@Version`)
    
- Pessimistic locking
    
- Transaction isolation levels
    

✔ Prevents **cross-JVM race conditions**

---

## 1️⃣5️⃣ Distributed Locks (Advanced Systems)

### 🔹 For multi-node systems

- Redis locks
    
- Zookeeper
    
- Kafka ordering
    

Used when:

- Multiple JVMs
    
- Microservices
    
- Clustered systems
    

---

# 🧠 Comparison Summary Table

|Technique|Solves Race Condition|Blocking|Scope|
|---|---|---|---|
|synchronized|✅|Yes|JVM|
|ReentrantLock|✅|Yes|JVM|
|ReadWriteLock|✅|Partial|JVM|
|Atomic variables|✅|No|Variable|
|Volatile|❌ (only visibility)|No|Variable|
|Immutability|✅|No|Object|
|Concurrent collections|✅|Internal|Collection|
|DB locking|✅|Yes|Distributed|
|Distributed locks|✅|Yes|Cluster|

---

## 🎯 Golden Rules (MEMORIZE)

1️⃣ **Best lock is no lock** (immutability, confinement)  
2️⃣ **Prefer atomic variables for simple state**  
3️⃣ **Prefer higher-level abstractions**  
4️⃣ **Use `synchronized` only for small critical sections**  
5️⃣ **Never mix multiple locking strategies blindly**

---

## 🔥 Interview One-Liner

> “Race conditions can be handled using synchronization, explicit locks, atomic variables, immutability, concurrent collections, or by avoiding shared mutable state altogether.”

---

If you want next:

- Race condition demo + fix
    
- Compare synchronized vs atomic performance
    
- When NOT to use locks
    
- Real banking / ticket booking race condition design
    

Just say 👍