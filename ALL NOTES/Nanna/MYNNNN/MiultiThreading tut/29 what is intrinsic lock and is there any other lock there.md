---
notion_page_id: 3f5db6aa-17a8-81fc-8721-eae2c883beaa
---
An **intrinsic lock** (also called a **monitor lock**) is the _built-in_ locking mechanism that every Java object automatically has.

---

## **1. Intrinsic Lock Basics**

- **Where it comes from:**  
    Every Java object has an associated monitor (lock) that is acquired when you enter a `synchronized` method or block.
    
- **How it works:**
    
    - Only one thread can hold the lock at a time.
        
    - If another thread tries to enter a synchronized section protected by that lock, it must wait.
        
    - The lock is automatically released when the thread exits the synchronized method/block — even if due to an exception.
        
- **Example:**
    
    ```java
    public class Counter {
        private int count = 0;
    
        public synchronized void increment() {
            count++;
        } // intrinsic lock on 'this'
    }
    ```
    
    Here:
    
    - The **intrinsic lock** is on the `this` object.
        
    - If multiple threads call `increment()`, only one can be inside at a time.
        

---

## **2. Limitations of Intrinsic Locks**

- **Single condition queue:** You can only have one `wait()` / `notify()` set per lock.
    
- **Non-fair:** No guarantee that the longest-waiting thread gets the lock first.
    
- **No try-lock with timeout**: You can't attempt to acquire a lock with a timeout or without blocking.
    
- **No lock reentrancy control** beyond what `synchronized` inherently allows (though intrinsic locks _are_ reentrant).
    
- **No interruptible lock acquisition**: You can’t break out of waiting for the lock if interrupted.
    

---

## **3. Other Locks in Java**

Java’s `java.util.concurrent.locks` package provides **explicit locks** with more features:

|Lock Type|Where it comes from|Key Features|
|---|---|---|
|**`ReentrantLock`**|`java.util.concurrent.locks`|Same semantics as intrinsic lock but with:• Try-lock (`tryLock()`) with timeout• Interruptible lock acquisition• Optional fairness|
|**`ReentrantReadWriteLock`**|`java.util.concurrent.locks`|Allows multiple readers or one writer at a time|
|**`StampedLock`**|Java 8+|Optimistic reads, write locks, better performance in some read-heavy scenarios|
|**`Semaphore`**|`java.util.concurrent`|Limits concurrent access to a fixed number of permits (not strictly a lock but used for controlling access)|
|**`CountDownLatch` / `CyclicBarrier` / `Phaser`**|`java.util.concurrent`|Coordination tools rather than mutual exclusion|
|**`LockSupport`**|Low-level park/unpark thread control||

---

## **4. Key Difference: Intrinsic vs Explicit Locks**

|Feature|Intrinsic Lock (`synchronized`)|Explicit Lock (`ReentrantLock`)|
|---|---|---|
|Lock acquisition|Automatic when entering `synchronized`|Manual via `lock()`|
|Lock release|Automatic on exit|Must call `unlock()` in `finally`|
|Try-lock|❌|✅|
|Timeout|❌|✅|
|Interruptible wait|❌|✅|
|Fair ordering|❌|✅ (optional)|
|Multiple condition variables|❌ (only one)|✅|

---

If you want, I can **draw you a diagram** showing how an intrinsic lock works internally and how it compares to `ReentrantLock`.  
Would you like me to prepare that?