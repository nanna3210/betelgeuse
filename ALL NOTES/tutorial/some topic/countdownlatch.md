---
notion_page_id: 3f5db6aa-17a8-81f8-b84a-e62cd59b1705
---
`CountDownLatch` is a **synchronization aid** in Java’s `java.util.concurrent` package. It lets one or more threads **wait until a set of operations being performed in other threads completes**.

---

## 🔑 What Problem It Solves

Imagine you have:

- A **main thread** that must wait until several **worker threads** finish their tasks.
- Without coordination, the main thread might continue too early.
- `CountDownLatch` solves this by acting like a **gate**:
    - Workers **count down** when they finish.
    - The main thread **awaits** until the count reaches zero.

---

## ⚙️ Example Code

```java
import java.util.concurrent.CountDownLatch;

public class CountDownLatchExample {
    public static void main(String[] args) throws InterruptedException {
        int workers = 3;
        CountDownLatch latch = new CountDownLatch(workers);

        for (int i = 1; i <= workers; i++) {
            new Thread(() -> {
                try {
                    System.out.println(Thread.currentThread().getName() + " working...");
                    Thread.sleep(1000); // simulate work
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                } finally {
                    latch.countDown(); // signal completion
                    System.out.println(Thread.currentThread().getName() + " finished.");
                }
            }, "Worker-" + i).start();
        }

        System.out.println("Main thread waiting for workers...");
        latch.await(); // blocks until count reaches 0
        System.out.println("All workers finished. Main thread continues.");
    }
}
```

---

## 📊 Output Flow

```
Main thread waiting for workers...
Worker-1 working...
Worker-2 working...
Worker-3 working...
Worker-1 finished.
Worker-2 finished.
Worker-3 finished.
All workers finished. Main thread continues.
```

---

## 📊 Diagram

```mermaid
flowchart TD
    MainThread --> Latch
    Worker1 --> Latch
    Worker2 --> Latch
    Worker3 --> Latch
    Latch --> MainThreadResumes

```

---

## ✅ Summary

- **CountDownLatch** coordinates multiple threads.
- It ensures the **main thread waits** until all workers finish.
- Common use cases:
    - Waiting for services to start before accepting requests.
    - Running parallel tasks and waiting for all to complete.
    - Testing concurrent code by synchronizing thread start/finish.

---

Nav, since you’re exploring concurrency deeply, would you like me to also show you how `CountDownLatch` compares with **CyclicBarrier** and **Phaser** (both are similar but solve slightly different coordination problems)? That contrast makes the design choices clearer.
Here’s a **Mermaid diagram** that shows how `CountDownLatch` coordinates multiple worker threads with a main thread:

```mermaid
flowchart TD
    MainThread --> Latch
    Latch --> MainThreadResumes
    Worker1 --> Latch
    Worker2 --> Latch
    Worker3 --> Latch

```

---

## 🔑 Explanation

- The **Main Thread** calls `await()` → it blocks until the latch count reaches 0.
- Each **Worker Thread** does its work and then calls `countDown()`.
- Once all workers have called `countDown()` (count goes from 3 → 0), the latch releases the main thread.
- This ensures the main thread only continues after all workers finish.

---

Would you like me to also show you a **sequence diagram version** (timeline style) so you can see the order of events — workers finishing one by one, latch count decreasing, and then the main thread resuming?