---
notion_page_id: 3f5db6aa-17a8-8112-9c65-fcde55385ce5
---
Excellent pivot, Nav — let’s dive into **`ReadWriteLock`** in Java.

---

## 🧩 What is `ReadWriteLock`?

- A **lock interface** that maintains two kinds of locks:
    1. **Read Lock** → multiple threads can hold it simultaneously (as long as no thread holds the write lock).
    2. **Write Lock** → exclusive; only one thread can hold it, and no readers are allowed during a write.

This design improves concurrency for **read‑heavy workloads**: many readers can proceed in parallel, but writers still get exclusive access.

---

## ⚙️ Implementation: `ReentrantReadWriteLock`

Java provides `ReentrantReadWriteLock` as the standard implementation.

### Example: Basic Usage

```java
import java.util.concurrent.locks.*;

public class ReadWriteLockDemo {
    private final ReadWriteLock rwLock = new ReentrantReadWriteLock();
    private final Lock readLock = rwLock.readLock();
    private final Lock writeLock = rwLock.writeLock();
    private int value = 0;

    public void write(int newValue) {
        writeLock.lock();
        try {
            value = newValue;
            System.out.println("Written: " + newValue);
        } finally {
            writeLock.unlock();
        }
    }

    public void read() {
        readLock.lock();
        try {
            System.out.println("Read: " + value);
        } finally {
            readLock.unlock();
        }
    }

    public static void main(String[] args) {
        ReadWriteLockDemo demo = new ReadWriteLockDemo();

        // Writer thread
        new Thread(() -> demo.write(42)).start();

        // Reader threads
        new Thread(demo::read).start();
        new Thread(demo::read).start();
    }
}
```

---

## 🧩 Mermaid Diagram: Read vs Write Lock

```mermaid
flowchart TD
    subgraph Readers["Reader Threads"]
        R1["Thread A: readLock.lock()"]
        R2["Thread B: readLock.lock()"]
    end

    subgraph Writer["Writer Thread"]
        W1["Thread C: writeLock.lock()"]
    end

    R1 -->|"Allowed (shared read)"| Value["Shared Resource"]
    R2 -->|"Allowed (shared read)"| Value
    W1 -. "Blocked until readers release" .-> Value
```

---

## ✅ Key Insights

- **Read Lock** → multiple threads can read concurrently.
- **Write Lock** → exclusive, blocks all readers and other writers.
- **Use Case** → ideal when reads dominate writes (e.g., caches, lookup tables).
- **Fairness** → `ReentrantReadWriteLock` can be constructed with fairness policy to avoid writer starvation.

---

So, `ReadWriteLock` is essentially a smarter synchronization tool: it maximizes concurrency for reads while still protecting writes.

Would you like me to extend this with a **timeline diagram** showing how multiple readers proceed in parallel, but a writer waits until all readers finish before acquiring the lock?Excellent pivot, Nav — let’s dive into **`ReadWriteLock`** in Java.

---

## 🧩 What is `ReadWriteLock`?

- A **lock interface** that maintains two kinds of locks:
    1. **Read Lock** → multiple threads can hold it simultaneously (as long as no thread holds the write lock).
    2. **Write Lock** → exclusive; only one thread can hold it, and no readers are allowed during a write.

This design improves concurrency for **read‑heavy workloads**: many readers can proceed in parallel, but writers still get exclusive access.

---

## ⚙️ Implementation: `ReentrantReadWriteLock`

Java provides `ReentrantReadWriteLock` as the standard implementation.

### Example: Basic Usage

```java
import java.util.concurrent.locks.*;

public class ReadWriteLockDemo {
    private final ReadWriteLock rwLock = new ReentrantReadWriteLock();
    private final Lock readLock = rwLock.readLock();
    private final Lock writeLock = rwLock.writeLock();
    private int value = 0;

    public void write(int newValue) {
        writeLock.lock();
        try {
            value = newValue;
            System.out.println("Written: " + newValue);
        } finally {
            writeLock.unlock();
        }
    }

    public void read() {
        readLock.lock();
        try {
            System.out.println("Read: " + value);
        } finally {
            readLock.unlock();
        }
    }

    public static void main(String[] args) {
        ReadWriteLockDemo demo = new ReadWriteLockDemo();

        // Writer thread
        new Thread(() -> demo.write(42)).start();

        // Reader threads
        new Thread(demo::read).start();
        new Thread(demo::read).start();
    }
}
```

---

## 🧩 Mermaid Diagram: Read vs Write Lock

```mermaid
flowchart TD
    subgraph Readers["Reader Threads"]
        R1["Thread A: readLock.lock()"]
        R2["Thread B: readLock.lock()"]
    end

    subgraph Writer["Writer Thread"]
        W1["Thread C: writeLock.lock()"]
    end

    R1 -->|"Allowed (shared read)"| Value["Shared Resource"]
    R2 -->|"Allowed (shared read)"| Value
    W1 -. "Blocked until readers release" .-> Value
```

---

## ✅ Key Insights

- **Read Lock** → multiple threads can read concurrently.
- **Write Lock** → exclusive, blocks all readers and other writers.
- **Use Case** → ideal when reads dominate writes (e.g., caches, lookup tables).
- **Fairness** → `ReentrantReadWriteLock` can be constructed with fairness policy to avoid writer starvation.

---

So, `ReadWriteLock` is essentially a smarter synchronization tool: it maximizes concurrency for reads while still protecting writes.

Would you like me to extend this with a **timeline diagram** showing how multiple readers proceed in parallel, but a writer waits until all readers finish before acquiring the lock?