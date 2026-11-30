---
notion_page_id: 3f5db6aa-17a8-8103-9f03-ce274617c473
---
Let’s build a **tutorial-style walkthrough of `ReentrantLock`** in Java. Unlike `synchronized`, `ReentrantLock` gives you more control: you can try to acquire a lock with timeout, check if it’s held, and unlock explicitly.

Here’s a structured guide with code examples:

---

## 📊 Code Examples

### 1. Basic Usage

```java
ReentrantLock lock = new ReentrantLock();

try {
    lock.lock(); // acquire
    // critical section
} finally {
    lock.unlock(); // release
}
```

### 2. Try Lock with Timeout

```java
if (lock.tryLock(2, TimeUnit.SECONDS)) {
    try {
        // critical section
    } finally {
        lock.unlock();
    }
} else {
    System.out.println("Could not acquire lock in time");
}
```

### 3. Fair Lock

```java
ReentrantLock fairLock = new ReentrantLock(true); // fairness enabled
```

### 4. Condition Variables

```java
Condition condition = lock.newCondition();

lock.lock();
try {
    while (!ready) {
        condition.await(); // wait
    }
    // proceed when signaled
} finally {
    lock.unlock();
}
```

---

## 🧠 Key Insight

- `ReentrantLock` is more flexible than `synchronized`.
- It allows **timeouts**, **fairness policies**, and **condition variables**.
- Always release locks in a `finally` block to avoid deadlocks.

---

Would you like me to extend this tutorial with a **Mermaid diagram showing two threads competing for a `ReentrantLock` (one succeeds, one times out)** so you can visualize the difference from `synchronized`?