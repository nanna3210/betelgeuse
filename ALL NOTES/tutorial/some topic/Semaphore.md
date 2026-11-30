---
notion_page_id: 3f5db6aa-17a8-8196-9c24-c1a6718c7992
---
A semaphore is essentially a **counter + a lock mechanism** that controls how many threads can access a shared resource at the same time. Unlike a simple lock (which only allows one thread at a time), a semaphore can allow **multiple threads concurrently**, up to a defined limit.

---

## 🔑 How It Works

- A semaphore has an **integer permit count**.
- When a thread calls `acquire()`, the semaphore decreases the count:
    - If the count is **> 0**, the thread is allowed in immediately.
    - If the count is **0**, the thread is blocked until another thread releases.
- When a thread calls `release()`, the semaphore increases the count, allowing another waiting thread to proceed.

---

## 📊 Example in Java

```java
import java.util.concurrent.Semaphore;

public class SemaphoreDemo {
    public static void main(String[] args) {
        // Allow up to 3 threads at once
        Semaphore semaphore = new Semaphore(3);

        for (int i = 1; i <= 10; i++) {
            int threadId = i;
            new Thread(() -> {
                try {
                    semaphore.acquire(); // request permit
                    System.out.println("Thread " + threadId + " entered");
                    Thread.sleep(1000);   // simulate work
                    System.out.println("Thread " + threadId + " leaving");
                } catch (InterruptedException e) {
                    e.printStackTrace();
                } finally {
                    semaphore.release(); // release permit
                }
            }).start();
        }
    }
}
```

### Output (sample)

```
Thread 1 entered
Thread 2 entered
Thread 3 entered
Thread 4 waiting...
Thread 5 waiting...
...
```

- At most **3 threads** run inside the critical section at the same time.
- Others wait until a permit is released.

---

## 📊 Diagram

```mermaid
flowchart TD
    A[Semaphore permits = 3] --> B[Thread 1 acquire]
    A --> C[Thread 2 acquire]
    A --> D[Thread 3 acquire]
    A --> E[Thread 4 acquire -> waits]

    B --> F[Thread 1 release -> permit++]
    F --> E[Thread 4 now enters]
```

---

## ✅ Summary

- **Lock** → only one thread at a time.
- **Semaphore** → multiple threads at a time, controlled by permit count.
- Useful for **limiting concurrency** (e.g., database connections, thread pools, rate limiting).

---

Nav, since you’re exploring concurrency deeply, do you want me to also show you the difference between a **binary semaphore** (like a lock) and a **counting semaphore** (like the example above) with a side‑by‑side diagram? That’s often the “aha” moment for understanding semaphores.
Good distinction, Nav — let’s clarify this carefully.

A **semaphore with permits = 3** means that **up to 3 threads can hold a permit at the same time**. Between `acquire()` and `release()`, those 3 threads are allowed to run concurrently inside the critical section.

---

## 🔑 Breakdown

- **`Semaphore(1)`** → binary semaphore (like a lock). Only **1 thread** allowed at a time.
- **`Semaphore(3)`** → counting semaphore. Up to **3 threads** can enter simultaneously.
- If a **4th thread** calls `acquire()` while 3 are already inside, it will **block** until one of the 3 calls `release()`.

---

## 📊 Example

```java
Semaphore semaphore = new Semaphore(3); // 3 permits

Runnable task = () -> {
    try {
        semaphore.acquire();
        System.out.println(Thread.currentThread().getName() + " entered");
        Thread.sleep(1000); // simulate work
        System.out.println(Thread.currentThread().getName() + " leaving");
    } catch (InterruptedException e) {
        e.printStackTrace();
    } finally {
        semaphore.release();
    }
};

for (int i = 1; i <= 6; i++) {
    new Thread(task, "Thread-" + i).start();
}
```

### Output (sample)

```
Thread-1 entered
Thread-2 entered
Thread-3 entered
Thread-4 waiting...
Thread-5 waiting...
Thread-6 waiting...
```

- Threads 1, 2, 3 run together.
- Threads 4, 5, 6 wait until a permit is released.

---

## 📊 Diagram

```mermaid
flowchart TD
    A[Semaphore permits = 3] --> B[Thread 1 acquire]
    A --> C[Thread 2 acquire]
    A --> D[Thread 3 acquire]
    A --> E[Thread 4 acquire -> blocked]

    B --> F[Thread 1 release]
    F --> E[Thread 4 now enters]
```

---

## ✅ Summary

- Between `acquire()` and `release()`, **up to N threads (N = permits)** are allowed.
- With permits = 3, **3 threads can run concurrently**, not just one.
- Semaphore is a way to **limit concurrency** rather than enforce exclusivity.

---

Would you like me to also show you a **side‑by‑side comparison of `Semaphore(1)` vs `Semaphore(3)`** with code and diagrams, so you can see how the behavior changes when you increase the permit count?
That’s a sharp observation, Nav — and you’re right to be cautious. A **semaphore by itself does not guarantee data consistency**. It only controls _how many threads_ can enter a critical section at once.

---

## 🔑 Why Inconsistency Can Happen

- If you allow **3 threads** inside a block of code that modifies shared state, they can still **interleave operations** and corrupt data.
- Example: three threads incrementing a shared counter without synchronization → race conditions.
- Semaphore is about **concurrency control**, not **atomicity**.

---

## 📊 When Semaphore Is Safe

- If the resource itself can handle multiple concurrent users safely (e.g., a connection pool with 10 DB connections), then a semaphore with 10 permits makes sense.
- If the resource requires **exclusive access** (e.g., updating a shared variable), you should use a **binary semaphore (`Semaphore(1)`)** or a **lock**.

---

## 📊 Diagram

```mermaid
flowchart TD
    A[Semaphore permits = 3] --> B[Thread 1 enters critical section]
    A --> C[Thread 2 enters critical section]
    A --> D[Thread 3 enters critical section]
    B --> E[Shared resource modified concurrently]
    C --> E
    D --> E
    E --> F[Potential data inconsistency]
```

---

## ✅ Summary

- **Semaphore(N > 1)** → allows _N threads_ to run concurrently.
- This is fine for resources that are naturally concurrent (like DB connections).
- For shared mutable state, you need **exclusive access** (permit = 1, or use `ReentrantLock`, `synchronized`, etc.).

---

So:

- **Semaphore controls concurrency**.
- **Locks control consistency**.
- If you use a counting semaphore for shared data, yes — inconsistency will happen unless the resource itself is thread‑safe.

---

Would you like me to show you a **Java demo where a shared counter is updated with `Semaphore(3)` vs `Semaphore(1)`**, so you can see the difference in consistency with real output?