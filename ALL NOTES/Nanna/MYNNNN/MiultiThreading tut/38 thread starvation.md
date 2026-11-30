---
notion_page_id: 3f5db6aa-17a8-81b8-9ff2-c3ad09e093b8
---
**Thread starvation** in Java happens when a thread is **permanently or indefinitely denied access to resources** (like CPU time, locks, or I/O) that it needs to execute, **even though it’s technically runnable**.

It’s not that the thread is blocked forever by design — rather, the thread never gets scheduled because other “greedy” threads keep taking priority.

---

### **Causes of Thread Starvation**

1. **High-priority threads hogging CPU**
    
    - If the scheduler always runs higher-priority threads, low-priority ones may never execute.
        
2. **Unfair locking**
    
    - If a lock is acquired repeatedly by the same set of threads (e.g., no fairness policy in `ReentrantLock`), others might be starved.
        
3. **Resource hogging**
    
    - Some threads take a long time to release resources, causing others to wait indefinitely.
        
4. **Busy waiting loops**
    
    - Threads that keep checking for a resource without yielding can delay others.
        

---

### **Example**

```java
import java.util.concurrent.locks.ReentrantLock;

public class StarvationExample {
    private static ReentrantLock lock = new ReentrantLock();

    public static void main(String[] args) {
        Runnable task = () -> {
            while (true) {
                lock.lock();
                try {
                    System.out.println(Thread.currentThread().getName() + " got the lock");
                    try { Thread.sleep(100); } catch (InterruptedException ignored) {}
                } finally {
                    lock.unlock();
                }
            }
        };

        // Threads with different priorities
        Thread t1 = new Thread(task, "Low Priority");
        Thread t2 = new Thread(task, "High Priority");

        t1.setPriority(Thread.MIN_PRIORITY); // 1
        t2.setPriority(Thread.MAX_PRIORITY); // 10

        t1.start();
        t2.start();
    }
}
```

In this scenario, the **high-priority thread** keeps getting the lock, and the **low-priority thread** may rarely (or never) get a chance to run — that's starvation.

---

### **Difference from Deadlock**

- **Deadlock** → Threads are _stuck_ waiting for each other’s resources forever.
    
- **Starvation** → A thread is _ready to run_ but is _never chosen_ by the scheduler because other threads keep winning.
    

---

### **Prevention**

- Use **fair locks** (`new ReentrantLock(true)`) to ensure first-come-first-served.
    
- Avoid setting extreme thread priorities unless absolutely necessary.
    
- Use concurrency utilities (`Semaphore`, `BlockingQueue`) that handle fairness.
    
- Ensure long-running tasks release resources periodically.
    

---

If you want, I can also explain **livelock vs starvation** in one visual table so it’s easier to remember.