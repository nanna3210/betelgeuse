---
notion_page_id: 3f5db6aa-17a8-81e9-854a-cc81ff343ad6
---
Perfect, Nav — let’s walk through how to **create and manage threads using the Executor Framework** with a **real‑time example**.

---

## 🧩 Why Executor Framework?

- Instead of manually creating threads (`new Thread()`), the **Executor Framework** provides:
    - Thread pooling (reuse threads, avoid overhead).
    - Task submission (`Runnable` or `Callable`).
    - Graceful shutdown (`shutdown`, `shutdownNow`).
    - Better control and scalability.

---

## ⚙️ Real‑Time Example: Processing User Requests

Imagine you’re building a **web server** that needs to handle multiple user requests concurrently. Each request is processed as a task.

### Code Example

```java
import java.util.concurrent.*;

public class ExecutorDemo {
    public static void main(String[] args) {
        // Create a fixed thread pool with 3 threads
        ExecutorService executor = Executors.newFixedThreadPool(3);

        // Simulate 5 user requests
        for (int i = 1; i <= 5; i++) {
            int requestId = i;
            executor.submit(() -> {
                System.out.println("Processing request " + requestId +
                                   " by " + Thread.currentThread().getName());
                try {
                    Thread.sleep(2000); // simulate work
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
                System.out.println("Completed request " + requestId);
            });
        }

        // Shutdown gracefully after tasks finish
        executor.shutdown();
    }
}
```

---

## 🧩 Output (Sample)

```
Processing request 1 by pool-1-thread-1
Processing request 2 by pool-1-thread-2
Processing request 3 by pool-1-thread-3
Completed request 1
Processing request 4 by pool-1-thread-1
Completed request 2
Processing request 5 by pool-1-thread-2
Completed request 3
Completed request 4
Completed request 5
```

---

## 🧠 Key Insights

- **Thread Pool** → limits number of active threads (here 3).
- **submit()** → schedules tasks for execution.
- **shutdown()** → waits for tasks to finish before closing.
- **Scalability** → ideal for servers, background jobs, or batch processing.

---

## 🧩 Mermaid Diagram: Executor Flow

```mermaid
flowchart TD
    Client1["Request 1"] --> Executor
    Client2["Request 2"] --> Executor
    Client3["Request 3"] --> Executor
    Client4["Request 4"] --> Executor
    Client5["Request 5"] --> Executor

    subgraph Executor["ExecutorService (Thread Pool size=3)"]
        T1["Thread-1"]
        T2["Thread-2"]
        T3["Thread-3"]
    end

    Executor --> T1
    Executor --> T2
    Executor --> T3

    T1 -->|"Processes Request 1, then Request 4"| Done1["Completed"]
    T2 -->|"Processes Request 2, then Request 5"| Done2["Completed"]
    T3 -->|"Processes Request 3"| Done3["Completed"]
```

---

✅ This is how you use the **Executor Framework** to manage threads efficiently in real‑time applications.

Would you like me to extend this with a **Callable + Future example** (where tasks return results, like computing values or fetching data), so you can see how to collect outputs from threads as well?