---
notion_page_id: 3f5db6aa-17a8-819a-9c4a-fbaa8d147de1
---
In Java, a thread can be in **one of six states** (defined by the `Thread.State` enum).  
You can check a thread’s state using:

```java
thread.getState()
```

Here’s the full list with meanings:

---

## **1. NEW**

- **Meaning:** The thread object has been created (`new Thread(...)`), but `start()` has **not** been called yet.
    
- **Key point:** The thread is _not_ running and not scheduled yet.
    
- **Example:**
    
    ```java
    Thread t = new Thread(() -> {});
    System.out.println(t.getState()); // NEW
    ```
    

---

## **2. RUNNABLE**

- **Meaning:** The thread is **ready to run** or **actually running** on the CPU.
    
- In Java, RUNNABLE covers:
    
    - **Ready state** (waiting for CPU time)
        
    - **Running state** (currently executing)
        
- **Example:**
    
    ```java
    Thread t = new Thread(() -> {
        while (true) {}
    });
    t.start();
    System.out.println(t.getState()); // RUNNABLE (likely)
    ```
    

---

## **3. BLOCKED**

- **Meaning:** The thread is waiting to acquire a **monitor lock** (synchronized block/method) that another thread is holding.
    
- Happens when:
    
    - You try to enter a `synchronized` block, but the lock is already held.
        
- **Example:**
    
    ```java
    Object lock = new Object();
    
    Thread t1 = new Thread(() -> {
        synchronized (lock) {
            try { Thread.sleep(5000); } catch (InterruptedException ignored) {}
        }
    });
    
    Thread t2 = new Thread(() -> {
        synchronized (lock) {} // Will block until t1 releases the lock
    });
    
    t1.start();
    Thread.sleep(100); // ensure t1 starts first
    t2.start();
    
    Thread.sleep(100);
    System.out.println(t2.getState()); // BLOCKED
    ```
    

---

## **4. WAITING**

- **Meaning:** The thread is waiting **indefinitely** for another thread to signal it.
    
- Happens when:
    
    - You call `Object.wait()` **without** a timeout.
        
    - You call `Thread.join()` **without** a timeout.
        
    - You call `LockSupport.park()` without a timeout.
        
- Needs another thread to call:
    
    - `notify()` / `notifyAll()` on the same object
        
    - Or `interrupt()` on the waiting thread.
        
- **Example:**
    
    ```java
    Object lock = new Object();
    Thread t = new Thread(() -> {
        synchronized (lock) {
            try { lock.wait(); } catch (InterruptedException ignored) {}
        }
    });
    t.start();
    Thread.sleep(100);
    System.out.println(t.getState()); // WAITING
    ```
    

---

## **5. TIMED_WAITING**

- **Meaning:** The thread is waiting for another thread to signal it, **but with a time limit**.
    
- Happens when:
    
    - `sleep(ms)`
        
    - `wait(ms)`
        
    - `join(ms)`
        
    - `LockSupport.parkNanos()` or `parkUntil()`
        
- **Example:**
    
    ```java
    Thread t = new Thread(() -> {
        try { Thread.sleep(5000); } catch (InterruptedException ignored) {}
    });
    t.start();
    Thread.sleep(100);
    System.out.println(t.getState()); // TIMED_WAITING
    ```
    

---

## **6. TERMINATED**

- **Meaning:** The thread has **finished execution** and will never run again.
    
- Once TERMINATED, you cannot restart the thread (calling `start()` again throws `IllegalThreadStateException`).
    
- **Example:**
    
    ```java
    Thread t = new Thread(() -> System.out.println("done"));
    t.start();
    t.join();
    System.out.println(t.getState()); // TERMINATED
    ```
    

---

### **Summary Table**

|State|Meaning|How it happens|
|---|---|---|
|**NEW**|Thread created but not started|`new Thread(...)`|
|**RUNNABLE**|Ready to run or running|`start()` called, scheduled by JVM|
|**BLOCKED**|Waiting for a monitor lock|Entering `synchronized` but another thread holds the lock|
|**WAITING**|Waiting indefinitely for a signal|`wait()`, `join()`, `park()` without timeout|
|**TIMED_WAITING**|Waiting for a signal or timeout|`sleep(ms)`, `wait(ms)`, `join(ms)`|
|**TERMINATED**|Finished execution|`run()` method completed|

---

If you want, I can also make a **diagram showing all transitions between these states** so you can visualize exactly how threads move between them — that’s super useful for debugging multithreading code.