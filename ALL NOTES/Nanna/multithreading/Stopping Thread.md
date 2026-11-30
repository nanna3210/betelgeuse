---
notion_page_id: 3f5db6aa-17a8-8120-88db-f5b93d7de5d1
---
This is a **fundamental and interview-critical topic** 👍  
Stopping threads **incorrectly is dangerous**, and Java’s design around this is very intentional.

I’ll explain **everything end-to-end**:

---

# 🧵 How Can We Stop a Thread in Java?

## ❌ The WRONG Way (Historical)

- `Thread.stop()` ❌ (deprecated)
    
- `Thread.suspend()` ❌
    
- `Thread.resume()` ❌
    

## ✅ The RIGHT Way (Modern Java)

- **Cooperative cancellation**
    
- `interrupt()`
    
- Volatile flags
    
- Executor cancellation
    

---

# 1️⃣ Why Stopping a Thread Is HARD

> A thread may be:

- holding locks
    
- updating shared data
    
- writing files
    
- in the middle of a transaction
    

💥 Killing it abruptly can **corrupt application state**.

---

# 2️⃣ `Thread.stop()` — WHY It Is Deprecated ❌

### Old API

```java
thread.stop();
```

### What it does

- Immediately kills the thread
    
- Releases all locks **without cleanup**
    
- Leaves shared objects in **inconsistent state**
    

---

## 🚨 Dangerous Example (`stop()` problem)

```java
class Account {
    int balance = 1000;

    synchronized void withdraw(int amount) {
        balance -= amount;
        // thread killed here → corrupted state
    }
}
```

```java
Thread t = new Thread(() -> account.withdraw(500));
t.start();
t.stop(); // ❌ dangerous
```

### Result

- Lock released abruptly
    
- `balance` may be half-updated
    
- Other threads see **broken data**
    

👉 This violates **atomicity + consistency**

---

### 💀 That’s why `stop()` is deprecated

> **It breaks invariants and causes data corruption**

---

# 3️⃣ Correct Way: Cooperative Thread Stopping ✅

Java uses **cooperative cancellation**:

> The thread is **asked** to stop  
> The thread decides **when** it is safe

---

# 4️⃣ `interrupt()` — The RIGHT Way 🧠

## What `interrupt()` REALLY does

```java
thread.interrupt();
```

✔ Does NOT stop the thread  
✔ Sets an **interrupt flag**  
✔ JVM checks this flag in blocking calls

---

## How Interrupt Works Internally

Each thread has:

```text
interrupt flag = false
```

Calling:

```java
interrupt()
```

Changes it to:

```text
interrupt flag = true
```

---

# 5️⃣ How Threads Respond to Interrupts

### Case 1: Thread is sleeping / waiting / blocked

```java
Thread.sleep(5000);
```

👉 Throws `InterruptedException`  
👉 Interrupt flag is cleared automatically

---

### Case 2: Thread is running normally

```java
while (true) {
    if (Thread.currentThread().isInterrupted()) {
        break; // graceful exit
    }
}
```

---

# 6️⃣ Correct Interrupt Example (BEST PRACTICE)

```java
class Worker implements Runnable {

    public void run() {
        try {
            while (!Thread.currentThread().isInterrupted()) {
                System.out.println("Working...");
                Thread.sleep(1000);
            }
        } catch (InterruptedException e) {
            System.out.println("Interrupted during sleep");
            Thread.currentThread().interrupt(); // restore flag
        }
        System.out.println("Cleanup and exit");
    }
}
```

```java
Thread t = new Thread(new Worker());
t.start();

Thread.sleep(3000);
t.interrupt(); // ✅ safe stop
```

---

# 7️⃣ Why Restore Interrupt Flag?

```java
catch (InterruptedException e) {
    Thread.currentThread().interrupt();
}
```

Because:

- `InterruptedException` **clears** the flag
    
- Higher layers may rely on it
    

---

# 8️⃣ Stopping Thread Using a Volatile Flag

### Example

```java
class Task implements Runnable {

    private volatile boolean running = true;

    public void stop() {
        running = false;
    }

    public void run() {
        while (running) {
            // do work
        }
    }
}
```

✔ Safe  
✔ Simple  
❌ Cannot interrupt blocking calls

👉 Often combined with `interrupt()`

---

# 9️⃣ ExecutorService Way (REAL PROJECTS)

```java
Future<?> future = executor.submit(task);
future.cancel(true); // internally calls interrupt()
```

✔ Preferred in enterprise apps  
✔ Integrates with thread pools

---

# 🔟 Comparison Table

|Method|Safe|Immediate|Deprecated|
|---|---|---|---|
|stop()|❌|Yes|✅|
|interrupt()|✅|No|❌|
|volatile flag|✅|No|❌|
|Future.cancel|✅|No|❌|

---

# 🔥 Interview Question:

**Q: Why doesn’t Java provide a safe `stop()`?**

**Answer:**

> Because stopping a thread abruptly can leave shared data and locks in an inconsistent state, breaking program correctness.

---

# 🧠 Mental Model (MEMORIZE)

> **Threads are stopped by cooperation, not force.  
> Interrupt is a signal, not a kill switch.**

---

# 🧾 Final Summary

- ❌ `stop()` is dangerous → deprecated
    
- ✅ `interrupt()` is safe → recommended
    
- ✅ Threads must check interrupt flag
    
- ✅ Always clean up before exiting
    
- ✅ ExecutorService manages cancellation best
    

---

If you want next:

- Interrupt vs volatile flag (when to use which)
    
- How interrupt works with locks
    
- Why interrupt doesn’t stop CPU-bound loops
    
- How Spring handles graceful shutdown
    

Just say 👍