---
notion_page_id: 3f5db6aa-17a8-81a8-90e4-ee69e9203fab
---
You're **very close**, but let me explain it cleanly and correctly.

---

# ✅ **Why a Thread object cannot be reused**

In Java:

- Once a `Thread` finishes its `run()` method and enters the **TERMINATED** state…
    
- **It cannot be started again**, because calling `start()` on a terminated thread throws:
    

```
java.lang.IllegalThreadStateException
```

This means:

✔ A `Thread` object = **one-time use only**  
✖ You cannot recycle a thread object to run new tasks.

---

# ✅ **So why did Thread Pools come?**

Thread pools solve **exactly this problem**:

### ✔ 1. Threads are expensive to create

Creating a new OS-level thread takes time & memory.

### ✔ 2. Threads cannot be reused

You cannot restart a `Thread`, so without a pool you would create new threads for every task → very slow.

### ✔ 3. Thread pools keep threads alive

A pool creates a fixed number of worker threads:

- Threads wait in an **idle state**.
    
- Whenever a new task comes, the pool gives it to an **existing thread**.
    
- Thread finishes the task → becomes **idle again** (not dead).
    
- Same thread can run **hundreds of tasks**.
    

This is why pools greatly reduce:

- CPU overhead
    
- Context switching
    
- Memory usage
    
- Time to start a new thread
    

---

# 🧠 Summary (important)

|Feature|Normal Thread|Thread Pool|
|---|---|---|
|Reusable?|❌ No|✅ Yes|
|Creation cost|High|Low (created once)|
|When finishes|Dies|Waits for next task|
|Designed for|Simple one-off tasks|High-performance concurrent workloads|

---

# ✔ One-line explanation

### **Thread objects cannot be reused after completion → thread pools were introduced to reuse threads efficiently.**

---

If you want, I can also explain:

- **How thread pools work internally (Worker threads, Blocking Queue, Executor framework)**
    
- **What happens when the pool is full**
    
- **Difference between CachedThreadPool, FixedThreadPool, ForkJoinPool**
    
- **How CompletableFuture uses thread pools**
    

Just tell me!