---
notion_page_id: 3f5db6aa-17a8-81ca-b079-e7209333ce0b
---

In Java, if you want to create a **lock mechanism without using the `synchronized` keyword**, you have several other options — some are low-level and some are high-level from `java.util.concurrent`.

Here’s the breakdown:

---

## **1. `ReentrantLock` (from `java.util.concurrent.locks`)**

- Explicit locking mechanism.
    
- Allows you to try locking with timeout, check if the lock is available, or have fairness policies.
    
- Must **manually unlock** in `finally` to avoid deadlocks.
    

```java
import java.util.concurrent.locks.ReentrantLock;

public class LockExample {
    private final ReentrantLock lock = new ReentrantLock();

    public void doSomething() {
        lock.lock();
        try {
            System.out.println(Thread.currentThread().getName() + " is working");
        } finally {
            lock.unlock();
        }
    }
}
```

---

## **2. `ReadWriteLock`**

- Two types of locks:
    
    - **Read lock** (multiple readers can access at the same time)
        
    - **Write lock** (exclusive access for writers)
        
- Good for scenarios where reads happen much more often than writes.
    

```java
import java.util.concurrent.locks.*;

public class RWLockExample {
    private final ReadWriteLock rwLock = new ReentrantReadWriteLock();

    public void readData() {
        rwLock.readLock().lock();
        try {
            System.out.println("Reading...");
        } finally {
            rwLock.readLock().unlock();
        }
    }

    public void writeData() {
        rwLock.writeLock().lock();
        try {
            System.out.println("Writing...");
        } finally {
            rwLock.writeLock().unlock();
        }
    }
}
```

---

## **3. `StampedLock` (Java 8+)**

- Faster than `ReadWriteLock` in some cases.
    
- Supports **optimistic locking** for reads (no blocking if no write occurs during read).
    
- More complex API.
    

```java
import java.util.concurrent.locks.StampedLock;

public class StampedLockExample {
    private final StampedLock lock = new StampedLock();

    public void read() {
        long stamp = lock.tryOptimisticRead();
        try {
            if (!lock.validate(stamp)) { // fall back to read lock
                stamp = lock.readLock();
            }
            System.out.println("Reading safely...");
        } finally {
            lock.unlockRead(stamp);
        }
    }
}
```

---

## **4. `Semaphore`**

- Not just for mutual exclusion — can control **how many threads** can access a resource at the same time.
    
- If you want exclusive locking, use a semaphore with 1 permit.
    

```java
import java.util.concurrent.Semaphore;

public class SemaphoreExample {
    private final Semaphore semaphore = new Semaphore(1);

    public void work() {
        try {
            semaphore.acquire();
            System.out.println(Thread.currentThread().getName() + " acquired lock");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            semaphore.release();
        }
    }
}
```

---

## **5. `Atomic` classes (`AtomicInteger`, `AtomicBoolean`, etc.)**

- Lock-free thread-safe operations.
    
- Great for counters, flags, or single-variable state changes.
    
- Uses **CAS (Compare-And-Swap)** internally instead of blocking.
    

```java
import java.util.concurrent.atomic.AtomicInteger;

public class AtomicExample {
    private final AtomicInteger counter = new AtomicInteger(0);

    public void increment() {
        int value = counter.incrementAndGet();
        System.out.println("Counter: " + value);
    }
}
```

---

## **6. `CountDownLatch` / `CyclicBarrier`**

- Not strictly “locks,” but they synchronize thread execution order.
    
- Useful for waiting until certain operations complete.
    

---

## **7. `ThreadLocal`**

- Doesn’t lock threads together — instead, it **avoids sharing** by giving each thread its own copy of the variable.
    
- Eliminates the need for synchronization in some cases.
    

---

✅ **Rule of Thumb**

- For fine-grained control → **`ReentrantLock`**
    
- For high read-to-write ratio → **`ReadWriteLock` / `StampedLock`**
    
- For simple counters or flags → **`Atomic` classes**
    
- For one-permit control → **`Semaphore`**
    
- To avoid sharing → **`ThreadLocal`**
    

---

If you want, I can make you a **side-by-side table comparing these lock alternatives to `synchronized`** so you’ll know exactly when to use which. That’ll make picking one super easy.