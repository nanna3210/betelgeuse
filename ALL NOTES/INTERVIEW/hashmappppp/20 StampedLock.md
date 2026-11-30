---
notion_page_id: 3f5db6aa-17a8-8140-8ec0-d4318f0638b8
---
Great choice, Nav — let’s explore **`StampedLock`**, which is a more modern and flexible alternative to `ReadWriteLock` introduced in Java 8.

---

## 🧩 What is `StampedLock`?

- A **lock mechanism** that supports:
    
    1. **Read Lock** (shared, like `ReadWriteLock`).
    2. **Write Lock** (exclusive).
    3. **Optimistic Read** (non‑blocking, lock‑free read with validation).
- Instead of returning a `Lock` object, it returns a **stamp (long value)** that represents the lock state.
    
- You must use this stamp to unlock or validate operations.
    

---

## ⚙️ Key Features

1. **Optimistic Read**
    
    - Allows reading without blocking writers.
    - After reading, you validate the stamp to check if a write occurred during the read.
    - If validation fails, you retry with a proper read lock.
2. **Explicit Unlocking**
    
    - You must call `unlockRead(stamp)` or `unlockWrite(stamp)` with the correct stamp.
    - Forgetting to unlock can cause deadlocks.
3. **Better Performance**
    
    - Especially useful in **read‑dominant workloads**.
    - Optimistic reads reduce contention compared to `ReadWriteLock`.

---

## 📊 Example: Using `StampedLock`

```java
import java.util.concurrent.locks.StampedLock;

public class StampedLockDemo {
    private final StampedLock lock = new StampedLock();
    private int value = 0;

    // Writer
    public void write(int newValue) {
        long stamp = lock.writeLock();
        try {
            value = newValue;
            System.out.println("Written: " + newValue);
        } finally {
            lock.unlockWrite(stamp);
        }
    }

    // Reader (optimistic)
    public void read() {
        long stamp = lock.tryOptimisticRead();
        int current = value; // read without blocking
        if (!lock.validate(stamp)) {
            // Fallback to read lock if a write occurred
            stamp = lock.readLock();
            try {
                current = value;
            } finally {
                lock.unlockRead(stamp);
            }
        }
        System.out.println("Read: " + current);
    }

    public static void main(String[] args) {
        StampedLockDemo demo = new StampedLockDemo();

        new Thread(() -> demo.write(42)).start();
        new Thread(demo::read).start();
        new Thread(demo::read).start();
    }
}
```

---

## 🧩 Mermaid Diagram: Optimistic Read Flow

```mermaid
flowchart TD
    R1["Thread A: tryOptimisticRead() → stamp"]
    V["Validate(stamp)"]
    RL["Fallback: readLock()"]
    W["Thread B: writeLock()"]

    R1 -->|"Read value without blocking"| V
    V -->|"Valid → no write occurred"| Done["Use value"]
    V -->|"Invalid → write detected"| RL
    RL -->|"Acquire read lock"| Done
    W -->|"Exclusive write"| Value["Shared Resource"]
```

---

## ✅ Key Insights

- **StampedLock** is more advanced than `ReadWriteLock`.
- Optimistic reads allow non‑blocking access, validated afterward.
- Writers still get exclusive access.
- Best for **highly concurrent, read‑heavy systems** (like caches, analytics).

---

Would you like me to extend this into a **timeline diagram** showing how an optimistic read can succeed if no writer intervenes, but falls back to a read lock if a writer modifies the data mid‑read? That would make the flow crystal clear.