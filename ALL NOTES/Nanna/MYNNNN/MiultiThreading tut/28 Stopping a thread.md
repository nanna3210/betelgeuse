---
notion_page_id: 3f5db6aa-17a8-81e3-9b20-cc96c9b2e60f
---
In Java, stopping a thread **the “right way”** is not about forcefully killing it — it’s about **politely asking it to stop** and letting it clean up its work before exiting.

Java actually _removed_ the dangerous `Thread.stop()` method (it’s deprecated since Java 1.2) because it could leave your application in an inconsistent state.

---

## **Proper Ways to Stop a Thread**

### **1. Using a `volatile` flag (Recommended)**

You create a shared boolean flag that the thread checks periodically.

```java
public class StopThreadExample {
    private volatile boolean running = true; // Shared flag

    public void start() {
        Thread worker = new Thread(() -> {
            while (running) {
                System.out.println("Thread is running...");
                try {
                    Thread.sleep(500);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt(); // Preserve interrupt status
                }
            }
            System.out.println("Thread stopped gracefully.");
        });

        worker.start();

        try {
            Thread.sleep(2000); // Let it run
        } catch (InterruptedException e) {
            e.printStackTrace();
        }

        running = false; // Ask thread to stop
    }

    public static void main(String[] args) {
        new StopThreadExample().start();
    }
}
```

**How it works:**

- The `volatile` keyword ensures visibility across threads.
    
- The loop stops when `running` becomes `false`.
    

---

### **2. Using `Thread.interrupt()`**

This is useful when the thread is blocked in a wait or sleep.

```java
public class InterruptExample {
    public static void main(String[] args) throws InterruptedException {
        Thread t = new Thread(() -> {
            try {
                while (!Thread.currentThread().isInterrupted()) {
                    System.out.println("Working...");
                    Thread.sleep(500);
                }
            } catch (InterruptedException e) {
                System.out.println("Thread interrupted during sleep.");
                Thread.currentThread().interrupt(); // Restore interrupt status
            }
            System.out.println("Thread exiting...");
        });

        t.start();
        Thread.sleep(2000);
        t.interrupt(); // Politely ask to stop
    }
}
```

**Key points:**

- Call `interrupt()` to signal the thread.
    
- Check `isInterrupted()` or handle `InterruptedException`.
    

---

### **3. Stopping ExecutorService Threads**

If you are using thread pools:

```java
ExecutorService executor = Executors.newFixedThreadPool(2);

Runnable task = () -> {
    while (!Thread.currentThread().isInterrupted()) {
        System.out.println("Working...");
    }
};

executor.submit(task);
Thread.sleep(1000);

// Ask all threads to stop
executor.shutdownNow();
```

- `shutdown()` → Waits for tasks to finish.
    
- `shutdownNow()` → Attempts to interrupt running tasks.
    

---

## ❌ **Never use**

- `Thread.stop()` → Unsafe, can leave locks in inconsistent state.
    
- `Thread.suspend()` & `Thread.resume()` → Deprecated due to deadlock risk.
    

---

If you want, I can also **explain what happens inside the JVM when a thread is interrupted vs when a flag is used**, so you’ll know which is better for your case. That would give you a very deep understanding.