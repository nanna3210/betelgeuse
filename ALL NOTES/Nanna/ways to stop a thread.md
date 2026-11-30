---
notion_page_id: 3f5db6aa-17a8-81de-bef2-c7950fde3edd
---
Alright, Nav — let’s break down the **ways to stop a thread in Java**. This is a classic concurrency topic, and it’s important to understand both the _old_ approaches and the _modern, safe_ ones.

---

## 🧩 Historical (❌ Unsafe) Ways

1. **`Thread.stop()`**
    
    - Immediately kills the thread.
    - ❌ Deprecated because it can leave shared data in an inconsistent state (no cleanup, no finally blocks executed).
2. **`Thread.suspend()` / `Thread.resume()`**
    
    - ❌ Deprecated because they can cause deadlocks (suspending a thread while holding a lock).

---

## ✅ Modern, Safe Ways

### 1. Cooperative Interruption

- Use `Thread.interrupt()` to signal a thread it should stop.
- The thread must **check its interrupted status** and exit gracefully.

```java
class Worker extends Thread {
    public void run() {
        while (!Thread.currentThread().isInterrupted()) {
            // do work
            try {
                Thread.sleep(1000); // may throw InterruptedException
            } catch (InterruptedException e) {
                // reset interrupt flag and exit
                Thread.currentThread().interrupt();
                break;
            }
        }
        System.out.println("Thread stopped safely");
    }
}

public class Demo {
    public static void main(String[] args) throws InterruptedException {
        Worker w = new Worker();
        w.start();
        Thread.sleep(3000);
        w.interrupt(); // signal stop
    }
}
```

---

### 2. Using a Volatile Flag

- Thread checks a shared `volatile boolean` flag to decide when to stop.

```java
class Worker extends Thread {
    private volatile boolean running = true;

    public void run() {
        while (running) {
            // do work
        }
        System.out.println("Thread stopped safely");
    }

    public void stopThread() {
        running = false;
    }
}
```

---

### 3. ExecutorService Shutdown

- Preferred for managing thread pools.
- `shutdown()` → allows tasks to finish.
- `shutdownNow()` → attempts to interrupt running tasks.

```java
ExecutorService executor = Executors.newFixedThreadPool(2);
executor.submit(() -> {
    while (!Thread.currentThread().isInterrupted()) {
        // work
    }
});
executor.shutdownNow(); // interrupts tasks
```

---

## 🧠 Key Insights

- **Never use `Thread.stop()`** → unsafe.
- **Best practice** → cooperative stopping via `interrupt()` or a `volatile` flag.
- **Thread pools** → use `ExecutorService.shutdown()` for controlled termination.

---

## 🧩 Mermaid Diagram: Cooperative Stop

```mermaid
sequenceDiagram
    participant Main as Main Thread
    participant Worker as Worker Thread

    Main->>Worker: start()
    Worker->>Worker: loop while !interrupted
    Main->>Worker: interrupt()
    Worker->>Worker: InterruptedException thrown
    Worker->>Worker: exit loop gracefully
    Worker-->>Main: Thread stopped safely
```

---

So, stopping a thread in modern Java is all about **cooperation**: you _signal_ the thread, and it _chooses_ to stop cleanly.

Would you like me to expand this into a **comparison table** (stop vs interrupt vs flag vs executor) so you can see pros/cons side by side?