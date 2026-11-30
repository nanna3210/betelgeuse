---
notion_page_id: 3f5db6aa-17a8-814a-b4ca-c9537332eae3
---
Got it 👍 Let’s go step by step and build a **mini tutorial on Lock Contention in Java** with **examples, analysis, and fixes**.

---

# 🔒 Lock Contention in Java

## 1. What is Lock Contention?

Lock contention happens when **multiple threads try to acquire the same lock** at the same time.  
Since only one thread can hold a lock, others are **blocked or waiting**, reducing performance.

---

## 2. Example of Lock Contention

Let’s simulate a **shared counter** where multiple threads increment the value:

```java
public class LockContentionExample {
    private int counter = 0;

    // synchronized creates a lock on the instance
    public synchronized void increment() {
        counter++;
    }

    public int getCounter() {
        return counter;
    }

    public static void main(String[] args) throws InterruptedException {
        LockContentionExample example = new LockContentionExample();

        Runnable task = () -> {
            for (int i = 0; i < 1000000; i++) {
                example.increment();
            }
        };

        // Create 10 threads
        Thread[] threads = new Thread[10];
        for (int i = 0; i < 10; i++) {
            threads[i] = new Thread(task);
            threads[i].start();
        }

        // Wait for threads to finish
        for (Thread t : threads) {
            t.join();
        }

        System.out.println("Final counter: " + example.getCounter());
    }
}
```

### 🔎 What happens here?

- Each thread calls `increment()` **1 million times**.
    
- `synchronized` ensures correctness, but creates **lock contention**.
    
- At any given time, **only one thread can update the counter** → other 9 threads are blocked.
    

---

## 3. Detecting Lock Contention

You can detect contention using tools:

- **jconsole / JVisualVM** → monitor thread states (`BLOCKED`, `WAITING`).
    
- **jstack (thread dump)** → shows which threads are waiting for locks.
    
- **Java Flight Recorder (JFR)** → measures lock contention events.
    

In thread dumps, you’ll see something like:

```
"Thread-2" #14 prio=5 os_prio=0 tid=0x0000000021d7d800 waiting for monitor entry
   at LockContentionExample.increment(LockContentionExample.java:8)
   - waiting to lock <0x00000006d6e99f28> (a LockContentionExample)
```

---

## 4. Reducing Lock Contention

### ✅ Option 1: Use `ReentrantLock`

Allows more flexible locking with `tryLock()` and fairness policies.

```java
import java.util.concurrent.locks.ReentrantLock;

public class LockContentionReduced {
    private int counter = 0;
    private final ReentrantLock lock = new ReentrantLock();

    public void increment() {
        lock.lock();
        try {
            counter++;
        } finally {
            lock.unlock();
        }
    }

    public int getCounter() {
        return counter;
    }
}
```

---

### ✅ Option 2: Use `AtomicInteger`

Avoids explicit locks, reduces contention for simple counters.

```java
import java.util.concurrent.atomic.AtomicInteger;

public class AtomicExample {
    private final AtomicInteger counter = new AtomicInteger(0);

    public void increment() {
        counter.incrementAndGet();
    }

    public int getCounter() {
        return counter.get();
    }
}
```

---

### ✅ Option 3: Use `LongAdder` (best for high contention counters)

`LongAdder` spreads updates across multiple variables internally, reducing contention.

```java
import java.util.concurrent.atomic.LongAdder;

public class LongAdderExample {
    private final LongAdder counter = new LongAdder();

    public void increment() {
        counter.increment();
    }

    public long getCounter() {
        return counter.sum();
    }
}
```

---

## 5. When to Worry About Contention?

- If **latency increases** while adding threads.
    
- If CPU usage is **low but threads are blocked**.
    
- If profiling shows a lot of **time spent in synchronized methods**.
    

---

✅ **Key takeaway:**  
Lock contention slows your app because threads waste time waiting. Use **atomic variables**, **LongAdder**, or redesign concurrency to reduce lock usage.

---

Do you want me to also create a **diagram of thread contention vs reduced contention** (like a timeline of threads competing for a lock) so you can **visualize the difference**?