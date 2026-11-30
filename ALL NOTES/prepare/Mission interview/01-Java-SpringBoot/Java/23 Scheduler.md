---
notion_page_id: 3f5db6aa-17a8-815b-952a-f7c861328ffb
---
A **scheduler** in Java is the thing that **decides when and how your tasks (threads) run** — it’s part of the JVM + operating system cooperation.

It’s not something you can directly control (the JVM and OS kernel do it), but you can **influence** it and **observe** how scheduling works using thread priorities, delays, or thread pool schedulers.

---

## **1️⃣ What is a Scheduler?**

- In **OS terms**: The scheduler is the kernel component that selects which thread/process to run next on the CPU.
    
- In **Java terms**: The JVM asks the OS scheduler to run Java threads.  
    Java just _requests_ (via priorities, sleeping, yielding), but the OS actually decides.
    
- Types in OS theory:
    
    - **Preemptive** — OS can stop a running thread and give CPU to another one.
        
    - **Time slicing** — Each runnable thread gets a small slice of CPU time.
        
    - **Priority-based** — Higher priority threads may get more CPU time.
        

---

## **2️⃣ How to See It Practically in Java**

### **Example 1 — Thread priorities & scheduling**

This shows that the OS decides the order (results vary on each run).

```java
public class SchedulerDemo {
    public static void main(String[] args) {
        Runnable task = () -> {
            for (int i = 0; i < 5; i++) {
                System.out.println(Thread.currentThread().getName() + " - " + i);
            }
        };

        Thread t1 = new Thread(task, "Low Priority");
        Thread t2 = new Thread(task, "High Priority");

        t1.setPriority(Thread.MIN_PRIORITY); // 1
        t2.setPriority(Thread.MAX_PRIORITY); // 10

        t1.start();
        t2.start();
    }
}
```

📌 Sometimes `High Priority` finishes first, sometimes not — depends on OS scheduler.

---

### **Example 2 — ScheduledExecutorService**

Java has its own **task scheduler** in the `java.util.concurrent` package.

```java
import java.util.concurrent.*;

public class ScheduledTaskExample {
    public static void main(String[] args) throws InterruptedException {
        ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(1);

        Runnable task = () -> System.out.println("Task executed at " + System.currentTimeMillis());

        scheduler.scheduleAtFixedRate(task, 0, 2, TimeUnit.SECONDS);

        Thread.sleep(7000); // Let it run for a while
        scheduler.shutdown();
    }
}
```

📌 Output:

```
Task executed at 1691480000000
Task executed at 1691480002000
Task executed at 1691480004000
```

Here, the **Java scheduler** calls your task every 2 seconds.

---

### **Example 3 — Seeing time slicing**

You can see threads taking turns with `Thread.yield()`:

```java
public class TimeSliceDemo {
    public static void main(String[] args) {
        Runnable task = () -> {
            for (int i = 0; i < 10; i++) {
                System.out.println(Thread.currentThread().getName() + " - " + i);
                Thread.yield(); // Hint to scheduler: let others run
            }
        };

        Thread t1 = new Thread(task, "Thread-A");
        Thread t2 = new Thread(task, "Thread-B");

        t1.start();
        t2.start();
    }
}
```

📌 Output alternates between threads because of scheduling.

---

## **3️⃣ Observing Scheduling in Real Time**

You can:

- Run these examples multiple times — see how order changes.
    
- Use `jconsole` or `VisualVM` to watch thread states (RUNNABLE, WAITING, TIMED_WAITING).
    
- Use `top -H -p <pid>` in Linux to see Java thread CPU usage.
    

---

If you want, I can make a **short interactive demo** where you can see multiple threads being _scheduled_ live in the console like a CPU monitor. That’s the most fun way to “see” the scheduler in action.