---
notion_page_id: 3f5db6aa-17a8-8103-a8cc-d460aee8b527
---
Great question, Nav — let’s unpack why **synchronized** in Java has those ❌ cons: _No control, No timeout, Can cause blocking._

---

## 🧩 What `synchronized` Does

- When you mark a method or block as `synchronized`, a thread must **acquire the intrinsic lock (monitor)** of the object before entering.
- Only one thread can hold that lock at a time.
- Other threads trying to enter must **wait (block)** until the lock is released.

---

## ⚠️ The Cons

1. **No Control**
    
    - You can’t choose _which thread_ gets the lock next.
    - The JVM decides scheduling, so you have no fine‑grained control over lock acquisition order.
    - This can lead to unfairness (one thread hogs the lock, others starve).
2. **No Timeout**
    
    - If a thread is waiting for a lock, it waits indefinitely.
    - There’s no built‑in way to say “wait for 5 seconds, then give up.”
    - This makes it hard to implement responsive or fail‑fast systems.
3. **Can Cause Blocking**
    
    - If one thread holds the lock for a long time, all other threads trying to enter the synchronized block are blocked.
    - This can reduce concurrency and throughput.
    - In worst cases, if a thread never releases the lock (e.g., deadlock), others are stuck forever.

---

## ✅ Comparison with Modern Alternatives

- **`ReentrantLock`** (from `java.util.concurrent.locks`) solves these issues:
    - Provides **tryLock()** with timeout → you can attempt to acquire a lock and give up if unavailable.
    - Supports **fairness policies** → you can control lock acquisition order.
    - Offers more advanced features like condition variables.

---

## 🧩 Mermaid Diagram: Why Synchronized Blocks

```mermaid
sequenceDiagram
    participant T1 as Thread 1
    participant T2 as Thread 2
    participant Monitor as Object Monitor (Lock)

    T1->>Monitor: Acquire lock
    Note over T1: Enters synchronized block
    T2->>Monitor: Try to acquire lock
    Note over T2: Blocked (no timeout, no control)
    T1->>Monitor: Release lock
    Monitor-->>T2: Lock granted
    Note over T2: Finally enters synchronized block
```

---

## 🧠 Key Insight

- `synchronized` is simple and safe, but rigid.
- It guarantees mutual exclusion but at the cost of flexibility.
- That’s why modern concurrent utilities (`ReentrantLock`, `ConcurrentHashMap`, `Semaphore`) are often preferred in high‑performance or multi‑threaded systems.

---

Would you like me to show a **side‑by‑side diagram comparing `synchronized` vs `ReentrantLock`** — highlighting how `ReentrantLock` adds timeout and fairness control while synchronized doesn’t?