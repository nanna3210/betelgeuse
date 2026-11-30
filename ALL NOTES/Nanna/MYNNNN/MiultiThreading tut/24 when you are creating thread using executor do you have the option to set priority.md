---
notion_page_id: 3f5db6aa-17a8-81a0-9417-efb34f322b07
---
No — when you create a thread via an `Executor` (like `ExecutorService`, `ForkJoinPool`, etc.) in Java, you **don’t** directly set the thread’s priority in the `submit()` or `execute()` call.

That’s because:

- Executors manage **thread pooling** internally.
    
- The threads they use are created by a **`ThreadFactory`** (either default or custom).
    
- The default factory (`Executors.defaultThreadFactory()`) creates threads with **`Thread.NORM_PRIORITY`** (value `5`), regardless of what you want.
    

If you want to control **thread priority** when using executors, you need to provide your own `ThreadFactory` that sets it before returning the thread.

---

### Example: Setting Thread Priority in Executor

```java
import java.util.concurrent.*;

public class ThreadPriorityExample {
    public static void main(String[] args) {
        ThreadFactory customFactory = r -> {
            Thread t = new Thread(r);
            t.setPriority(Thread.MAX_PRIORITY); // Priority 10
            return t;
        };

        ExecutorService executor = Executors.newFixedThreadPool(2, customFactory);

        executor.submit(() -> {
            System.out.println("Running in thread: " + Thread.currentThread().getName() +
                               " with priority: " + Thread.currentThread().getPriority());
        });

        executor.shutdown();
    }
}
```

**Output example:**

```
Running in thread: pool-1-thread-1 with priority: 10
```

---

💡 **Key points**

- **Default priority** for executor threads = `Thread.NORM_PRIORITY (5)`.
    
- You **must** use a custom `ThreadFactory` to change it.
    
- Thread priority is just a **hint** to the OS scheduler — it may not actually change execution order depending on the OS and JVM.
    

If you want, I can also show you how to make different tasks inside the same executor **have different priorities**, which is trickier since executors reuse the same threads. That requires a **priority queue–based executor**.