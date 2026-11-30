---
notion_page_id: 3f5db6aa-17a8-81d8-a848-cb0118f8a949
---
Great follow-up!

---

## 🔦 **What is a Semaphore?**

A **Semaphore** is a **synchronization tool** that controls how many threads can access a **shared resource** **at the same time**.

- It maintains **permits** (a counter).
    
- Threads **acquire** a permit before entering.
    
- Threads **release** a permit after finishing.
    

👉 If no permits are available, the thread **waits** until another thread releases one.

---

### 📌 **Types of Semaphore**

1️⃣ **Binary Semaphore** (count = 1)

- Works like a **mutex** → only **one** thread can access the resource.
    

2️⃣ **Counting Semaphore** (count > 1)

- Allows **multiple threads** to access a resource **up to N** threads at a time.
    

---

### ✅ **Java Example**

```java
import java.util.concurrent.Semaphore;

class SharedResource {
    private final Semaphore semaphore = new Semaphore(2); // 2 permits

    public void accessResource(String threadName) {
        try {
            System.out.println(threadName + " trying to acquire permit...");
            semaphore.acquire(); // take a permit
            System.out.println(threadName + " got permit and is using resource");
            Thread.sleep(2000); // simulate work
            System.out.println(threadName + " releasing permit");
        } catch (InterruptedException e) {
            e.printStackTrace();
        } finally {
            semaphore.release(); // give permit back
        }
    }
}

public class SemaphoreExample {
    public static void main(String[] args) {
        SharedResource resource = new SharedResource();

        Runnable task = () -> resource.accessResource(Thread.currentThread().getName());

        // start 5 threads
        for (int i = 1; i <= 5; i++) {
            new Thread(task, "Thread-" + i).start();
        }
    }
}
```

---

### 🔄 **What happens here?**

- Semaphore has **2 permits** → only **2 threads** can access `accessResource()` at the same time.
    
- Other threads **wait** until a permit is released.
    

---

### 📊 **Key Differences: Mutex vs Semaphore**

|Feature|Mutex|Semaphore|
|---|---|---|
|Count|Always **1**|Can be **1 or more**|
|Purpose|Only **one thread** at a time|Allow **multiple threads** (if permits > 1)|
|Ownership|Thread **owns** mutex when acquired|No ownership; any thread can release|
|Usage|Locking a single resource|Controlling access to a pool of resources|

---

👉 **Quick analogy**:

- **Mutex** = 🔑 1 room key → one person at a time.
    
- **Semaphore(3)** = 🎟 3 parking tickets → up to 3 cars can park at once.
    

---

Would you like me to:  
✅ **modify the producer-consumer example** to use **Semaphore** instead of `wait()`/`notify()` or `Lock`?