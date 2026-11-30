---
notion_page_id: 3f5db6aa-17a8-8103-9b49-f51467293fa0
---
Correct — in **Java’s official thread state model** (`Thread.State` enum), there is **no separate "RUNNING" state**.

Instead, Java merges **ready-to-run** and **actually-running** into a single state:

---

### **`RUNNABLE`**

- Means:
    
    - The thread is **eligible** to run.
        
    - It may actually be **running on the CPU** _right now_, or
        
    - It may be **waiting in the CPU scheduler queue** for its turn.
        
- The Java Thread API doesn’t distinguish between these two because the **OS scheduler** is in control of CPU execution, not the JVM.
    
- The OS (like Windows, Linux) _does_ have a distinct "Running" vs "Ready" state, but the JVM abstracts that away.
    

---

### Why no separate "RUNNING" in Java?

- The JVM can’t reliably tell if a thread is executing at the CPU level or just waiting in the ready queue, because that decision is made by the OS scheduler, often at the nanosecond level.
    
- So Java simply says:
    
    - If the OS has the thread _ready to run or currently running_ → **RUNNABLE**.
        

---

### Quick check:

```java
Thread t = new Thread(() -> {
    while (true) {} // busy loop
});
t.start();
Thread.sleep(50);
System.out.println(t.getState()); // RUNNABLE
```

Even though the thread is **actually running** here, Java still calls it **RUNNABLE**.

---

If you want, I can draw you a **Java thread lifecycle diagram** showing how the JVM’s six states map to the **actual OS-level thread states**, which will explain why RUNNING is hidden from you.