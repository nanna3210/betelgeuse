---
notion_page_id: 3f5db6aa-17a8-8184-b1c4-dc8a8d186083
---
A **race condition** in Java (and in programming in general) happens when:

- Two or more **threads** access **shared data** at the same time.
    
- At least one thread **modifies** the shared data.
    
- The **final outcome** of the program depends on the **timing** of how the threads execute.
    

Because thread scheduling is non-deterministic, race conditions often lead to **unpredictable and incorrect results**, and they can be very hard to reproduce consistently.

---

### **Example of a Race Condition**

```java
class Counter {
    private int count = 0;

    public void increment() {
        count++; // Not atomic: read → modify → write
    }

    public int getCount() {
        return count;
    }
}

public class RaceConditionExample {
    public static void main(String[] args) throws InterruptedException {
        Counter counter = new Counter();

        Thread t1 = new Thread(() -> {
            for (int i = 0; i < 1000; i++) {
                counter.increment();
            }
        });

        Thread t2 = new Thread(() -> {
            for (int i = 0; i < 1000; i++) {
                counter.increment();
            }
        });

        t1.start();
        t2.start();

        t1.join();
        t2.join();

        // Ideally, result should be 2000, but due to race condition, it's less
        System.out.println("Final count: " + counter.getCount());
    }
}
```

**Why it happens here**:

- `count++` is **not** an atomic operation.
    
- It involves:
    
    1. Reading `count`
        
    2. Adding 1
        
    3. Writing it back
        
- If two threads do this simultaneously, one update can **overwrite** the other.
    

---

### **Preventing Race Conditions**

1. **Synchronization**:
    
    ```java
    public synchronized void increment() {
        count++;
    }
    ```
    
2. **Using Atomic classes** (`AtomicInteger`, `AtomicLong`, etc.):
    
    ```java
    private AtomicInteger count = new AtomicInteger(0);
    count.incrementAndGet();
    ```
    
3. **Using Locks** (`ReentrantLock`, `ReadWriteLock`).
    
4. **Avoiding shared mutable state** (use immutability, thread-local variables).
    

---

If you want, I can also show you **how race conditions differ from deadlocks and livelocks**, because many people mix them up. Would you like me to explain that?