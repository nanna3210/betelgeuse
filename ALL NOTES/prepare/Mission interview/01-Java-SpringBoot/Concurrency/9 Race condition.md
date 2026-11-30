Race conditions can be handled in **multiple ways**, and **no single technique fits all cases**.  
The _right choice depends on_ **what is shared**, **how often it’s read vs written**, and **performance needs**.

Below is a **complete, ordered, practical classification** — from **basic → advanced → enterprise-grade**.

---

# 🧵 Different Ways to Handle Race Conditions in Java

 # Implicit vs Explicit Locking
 - **Implicit lock**
    
    - Comes automatically with every Java object (the _intrinsic monitor_).
        
    - Acquired when you use `synchronized` on a method or block.
        
    - You don’t write any extra code to create or manage it — the JVM handles acquisition and release.
        
    - Limitations: no timeout, no fairness, no advanced features.
        
- **Explicit lock**
    
    - Provided by classes in `java.util.concurrent.locks` (e.g., `ReentrantLock`).
        
    - You manually call `lock()` and `unlock()`.
        
    - Supports advanced features:
        
        - Timeout (`tryLock(timeout)`)
            
        - Fairness (`new ReentrantLock(true)`)
            
        - Interruptible acquisition (`lockInterruptibly()`)


## 1️⃣ Synchronization (`synchronized`) - implicit 

### 🔹 Most basic & widely used

```java
synchronized (lock) {
    balance -= amount;
}
```

### How it helps

- Ensures **mutual exclusion** (_only one thread at a time can access a critical section of code or resource_.)
    
- Only one thread enters the critical section
    

### Use when

- Simple shared state
    
- Low to moderate contention
    

### Drawbacks

- Blocking
    
-  No timeout
	- The **intrinsic monitor lock** (used by `synchronized`) is a **binary lock**: either acquired or blocked.
	- If a thread cannot acquire the lock, it **waits indefinitely** until the lock is released.
	- There is **no built-in mechanism** to specify "wait for X ms, then give up."
	- That’s why developers often use `ReentrantLock.tryLock(timeout)` when they need timeout-based acquisition.
    
- No fairness control
	- - The JVM’s intrinsic locks do **not guarantee FIFO ordering** of waiting threads.
    
	- The scheduler decides which blocked thread gets the lock next — it could be the longest-waiting thread or a newly arrived one.
    
	- This can lead to **thread starvation** if unlucky threads keep getting bypassed.
    
	- If fairness is required, developers use `ReentrantLock(true)`, which enforces a **fair queue** (FIFO)
    

---

## 2️⃣ Synchronized Methods

```java
public synchronized void withdraw(int amount) {
    balance -= amount;
}
```

Equivalent to locking on `this`.
- The keyword `synchronized` on an **instance method** means the **monitor lock** is taken on the **current object (**`this`**)**. Every Java object has **exactly one intrinsic lock** (the monitor).
    
- So if you call `account.withdraw(100)`, the JVM will acquire the **intrinsic lock** of that particular `account` object before executing the method body.

**Static synchronized method** → Lock is on the `Class` object (e.g., `BankAccount.class`).
Different instances have different locks. So `account1.withdraw()` and `account2.withdraw()` can run concurrently, since they lock different objects.

### Use when

- Entire method must be protected
    Think of a **bank vault**:

	- If everything inside the vault is sensitive, you lock the **entire vault door** (method-level).
    
	- If only one drawer is sensitive, you might lock just that drawer (block-level).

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
    
- Timeout-based locking -> `tryLock(5, TimeUnit.SECONDS)` lets a thread give up if it can’t get the lock in time.
    
- **Fairness** → `new ReentrantLock(true)` enforces FIFO order.
-  ✅ **Interruptible** → Threads can be interrupted while waiting.
    
- ✅ **Multiple conditions** → `lock.newCondition()` allows fine-grained wait/notify patterns.
    

### Use when

- You need **flexibility**
    
- Avoid infinite blocking
	- With `synchronized`, if a thread tries to enter a method/block and the monitor lock is already held, it **waits indefinitely**.
    
- There’s no built‑in way to say _“give up after 5 seconds”_ or _“skip if busy.”_
    
- This can cause **infinite blocking** if the thread holding the lock never releases it (e.g., stuck in a long computation, deadlock, or crash).

```java
if (lock.tryLock(5, TimeUnit.SECONDS)) {
    try {
        balance -= amount;
    } finally {
        lock.unlock();
    }
} else {
    // handle timeout (e.g., log, retry, fail gracefully)
}

```
    

---

## 4️⃣ ReadWriteLock

### 🔹 Optimized for **many readers, few writers**

```java
readLock.lock();   // multiple allowed
writeLock.lock();  // exclusive
```
A **ReadWriteLock** splits locking into two types:

- **readLock** → multiple threads can hold it simultaneously (as long as no writer is active).
    
- **writeLock** → only one thread can hold it, and it blocks all readers and other writers.
    

This design is ideal when:

- Reads are frequent.
    
- Writes are rare.
    
- You want to maximize concurrency for readers without sacrificing consistency.
### Use when

- Read-heavy systems (seat availability, cache)
    
- Writes are rare but critical
    

---

## 5️⃣ StampedLock (Advanced)

### 🔹 Optimistic locking

```java
StampedLock lock = new StampedLock();
private double balance;

// Optimistic read
long stamp = lock.tryOptimisticRead();
double temp = balance;
if (!lock.validate(stamp)) {
    // Fallback to read lock if a write happened
    stamp = lock.readLock();
    try {
        temp = balance;
    } finally {
        lock.unlockRead(stamp);
    }
}

// Write lock
long writeStamp = lock.writeLock();
try {
    balance += 100;
} finally {
    lock.unlockWrite(writeStamp);
}

```
- **Read lock** → multiple readers allowed, similar to `ReadWriteLock`.
    
- **Write lock** → exclusive access for writers.
    
- **Optimistic read** → a lightweight, non‑blocking read that doesn’t acquire a full lock. You later validate if a write occurred during your read.
### Use when

- Extremely high read contention
    
- Low write frequency
    - **Optimized for read‑heavy workloads** → optimistic reads avoid blocking, so readers don’t slow each other down.
    
- **Validation step** → ensures correctness if a writer sneaks in during your read.
    
- **Better throughput** → compared to `ReadWriteLock`, especially when reads dominate writes.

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