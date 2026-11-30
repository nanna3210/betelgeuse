---
notion_page_id: 3f5db6aa-17a8-81c8-a39d-fe1762ada8f6
---

Great set of concepts you’re digging into! Let’s break them down clearly:

---

### 🔓 1. `tryLock()` (Avoid Deadlock)

- **What it is**: A method in `java.util.concurrent.locks.Lock` (like `ReentrantLock`) that tries to acquire the lock but **doesn’t block indefinitely**.
- **Behavior**:
    - If the lock is free → it acquires immediately.
    - If the lock is held → it returns `false` instead of waiting.
- **Why it helps**: Prevents deadlocks because threads don’t sit forever waiting for a lock. You can decide alternative actions if the lock isn’t available.

```java
ReentrantLock lock = new ReentrantLock();
if (lock.tryLock()) {
    try {
        // critical section
    } finally {
        lock.unlock();
    }
} else {
    // do something else instead of waiting
}
```

---

### ⏱️ 2. Timeout-based Locking

- **What it is**: A variant of `tryLock(long time, TimeUnit unit)` that waits for a specified time before giving up.
- **Behavior**:
    - Thread waits up to the timeout for the lock.
    - If lock becomes available → acquires it.
    - If not → returns `false`.
- **Why it helps**: Useful when you want to avoid indefinite blocking but still give the lock a chance to be acquired.

```java
if (lock.tryLock(500, TimeUnit.MILLISECONDS)) {
    try {
        // critical section
    } finally {
        lock.unlock();
    }
} else {
    // handle timeout scenario
}
```

---

### ⚖️ 3. Fair Locks

- **What it is**: A lock that grants access in the order threads requested it (FIFO).
- **How to create**: `new ReentrantLock(true)` → the `true` enables fairness.
- **Behavior**:
    - Threads acquire the lock in queue order.
    - Prevents starvation (where one thread keeps getting skipped).
- **Trade-off**: Fair locks reduce throughput because they enforce strict ordering, but they guarantee fairness.

```java
ReentrantLock fairLock = new ReentrantLock(true);
```

---

### 🧩 Real-world analogy

- **`tryLock()`** → Like knocking on a door; if it’s locked, you walk away instead of waiting.
- **Timeout-based lock** → You knock and wait for a few seconds; if no one opens, you leave.
- **Fair lock** → Everyone queues up at the door; whoever knocked first gets in first.

---

👉 Nav, since you’re exploring concurrency deeply, do you want me to sketch a **diagram showing how multiple threads interact with a fair vs. non-fair lock**? That would give you a visual, Obsidian-friendly way to see the difference.