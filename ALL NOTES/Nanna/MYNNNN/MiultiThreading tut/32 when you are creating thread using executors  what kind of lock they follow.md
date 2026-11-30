---
notion_page_id: 3f5db6aa-17a8-81ed-ab2f-e62dfb8e80ad
---

When you create threads using **`Executors`** in Java, they don’t all use a single “one-size-fits-all” lock — the locking behavior depends on **which type of executor** you’re using and how its internal thread pool works.

Let me break it down clearly:

---

## **1. Core Idea**

The `Executors` factory methods (`newFixedThreadPool`, `newCachedThreadPool`, `newSingleThreadExecutor`, etc.) return an instance of **`ThreadPoolExecutor`** (or a subclass like `ScheduledThreadPoolExecutor`).  
Internally, `ThreadPoolExecutor` uses **two main kinds of locks**:

1. **`ReentrantLock`** — to guard access to the **task queue** (`BlockingQueue`).
    
2. **Monitor locks (`synchronized`)** — in some lifecycle control areas.
    

---

## **2. Where Locks Are Used**

### **a. Task Queue Lock**

- The executor’s **work queue** is often a `LinkedBlockingQueue` or `ArrayBlockingQueue`.
    
- These queues internally use a **`ReentrantLock`** to protect enqueue/dequeue operations.
    
- This ensures that adding and removing tasks is thread-safe.
    

**Example:**

```java
final ReentrantLock lock = this.lock; 
lock.lock();
try {
    // add task to queue
} finally {
    lock.unlock();
}
```

---

### **b. Worker Thread Management Lock**

- `ThreadPoolExecutor` maintains a **`mainLock`** (also a `ReentrantLock`) to:
    
    - Add new worker threads
        
    - Remove workers
        
    - Shut down the executor
        
- This prevents race conditions when the pool is resized or shutdown.
    

---

### **c. Lifecycle State Control**

- In a few places, `synchronized` blocks are used (e.g., in `AbstractExecutorService.awaitTermination`) to coordinate shutdown state.
    

---

## **3. So, What Kind of Lock Do They Use?**

- **Mainly `ReentrantLock` (non-fair)** — for performance.
    
- The fairness parameter is usually **false** because:
    
    - Fair locks are slower (FIFO order guarantee)
        
    - Thread pools prioritize throughput over strict ordering.
        
- `Condition` objects (from `ReentrantLock`) are used for signaling (e.g., when tasks become available).
    

---

## **4. Why Not `synchronized` Everywhere?**

- `ReentrantLock` allows more advanced features than `synchronized`, such as:
    
    - Try-lock with timeout
        
    - Multiple condition variables
        
    - Explicit lock and unlock control
        
- In high-throughput executors, avoiding implicit monitor contention helps performance.
    

---

✅ **Final Answer:**  
Executors created by `Executors` typically use **non-fair `ReentrantLock`** internally (in `ThreadPoolExecutor` and the task queue like `LinkedBlockingQueue`) for managing worker threads and queue operations, plus occasional `synchronized` for lifecycle coordination.

---

If you want, I can **draw you an internal lock flow diagram** of how an `ExecutorService` works when you submit a task — it makes this much clearer.