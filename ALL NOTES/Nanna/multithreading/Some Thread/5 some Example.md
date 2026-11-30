---
notion_page_id: 3f5db6aa-17a8-8126-a14a-db23d65998ce
---
Great, Nav — let’s go deeper into **ScheduledExecutorService** with a **real industry use case: retrying failed API calls**. This is a common pattern in microservices, payment gateways, or any system that interacts with unreliable external services.

---

## 🧩 Scenario

You have a service that calls an external API (say, a payment provider). Sometimes the API fails due to network issues. Instead of blocking or crashing, you schedule **retries** with a delay.

---

## ⚙️ Code Example: Retry Mechanism

```java
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

public class ApiRetrySystem {
    private final ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(2);

    public void callApiWithRetry(String request) {
        AtomicInteger attempt = new AtomicInteger(1);

        Runnable task = new Runnable() {
            @Override
            public void run() {
                try {
                    System.out.println("Attempt " + attempt.get() + " for request: " + request);

                    // Simulate API call
                    if (Math.random() < 0.7) { // 70% chance of failure
                        throw new RuntimeException("API call failed");
                    }

                    System.out.println("API call succeeded for request: " + request);
                } catch (Exception e) {
                    if (attempt.incrementAndGet() <= 3) {
                        System.out.println("Retrying in 5 seconds...");
                        scheduler.schedule(this, 5, TimeUnit.SECONDS);
                    } else {
                        System.out.println("Max retries reached for request: " + request);
                    }
                }
            }
        };

        scheduler.execute(task);
    }

    public static void main(String[] args) {
        ApiRetrySystem system = new ApiRetrySystem();
        system.callApiWithRetry("Payment#12345");

        // Add shutdown hook
        Runtime.getRuntime().addShutdownHook(new Thread(() -> {
            system.scheduler.shutdown();
            try {
                if (!system.scheduler.awaitTermination(5, TimeUnit.SECONDS)) {
                    system.scheduler.shutdownNow();
                }
            } catch (InterruptedException e) {
                system.scheduler.shutdownNow();
            }
        }));
    }
}
```

---

## 🧩 Flow Explanation

1. **First attempt** → API call fails.
2. **Retry scheduled** → after 5 seconds.
3. **Up to 3 attempts** → after that, stop retrying.
4. **Scheduler ensures retries happen asynchronously** without blocking the main thread.

---

## 📊 Mermaid Diagram: Retry Flow

```mermaid
sequenceDiagram
    participant Client as Client Request
    participant Scheduler as ScheduledExecutorService
    participant API as External API

    Client->>Scheduler: Submit API call task
    Scheduler->>API: Attempt 1
    API-->>Scheduler: Failure
    Scheduler->>Scheduler: Schedule retry after 5s
    Scheduler->>API: Attempt 2
    API-->>Scheduler: Failure
    Scheduler->>Scheduler: Schedule retry after 5s
    Scheduler->>API: Attempt 3
    API-->>Scheduler: Success OR Failure
    Scheduler-->>Client: Result (success or max retries reached)
```

---

## 🧠 Key Insights

- **ScheduledExecutorService** is perfect for retries, periodic jobs, and background maintenance.
- Industry systems use this for:
    - **Payment retries** (failed transactions).
    - **Message queues** (re‑processing failed messages).
    - **Monitoring** (polling external services).
- It avoids blocking and gives fine‑grained control over retry intervals.

---

Would you like me to extend this into a **production‑grade pattern** with **exponential backoff** (retry delays increasing each time: 1s → 2s → 4s → 8s), which is widely used in cloud systems like AWS and Kubernetes?