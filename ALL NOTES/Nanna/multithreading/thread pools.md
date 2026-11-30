---
notion_page_id: 3f5db6aa-17a8-81db-9d5f-cb2341a5123d
---
In Java, **thread pools** are managed by the **Executor framework**.  
Different kinds of thread pools exist because **different workloads need different concurrency behavior**.

I’ll explain **each type**, **when to use it**, and **what problem it solves**—step by step.

---

# 1️⃣ Fixed Thread Pool

### 📌 What it is

```java
ExecutorService pool = Executors.newFixedThreadPool(5);
```

- Fixed number of threads (e.g., 5)
    
- Threads are **reused**
    
- Extra tasks go into a **queue**
    

### 🔍 Behavior

```
Max threads = 5
Task 6 → waits in queue
```

### ✅ Best for

- Stable load
    
- CPU-bound tasks
    
- Predictable concurrency
    

### ❌ Risk

- Queue can grow very large if tasks are slow
    

### 🧠 Example

Web request handling, batch processing

---

# 2️⃣ Cached Thread Pool

### 📌 What it is

```java
ExecutorService pool = Executors.newCachedThreadPool();
```

- No fixed size
    
- Creates new threads as needed
    
- Reuses idle threads
    
- Idle threads die after 60 seconds
    

### 🔍 Behavior

```
Few tasks → few threads
Many tasks → many threads
```

### ✅ Best for

- Short-lived async tasks
    
- Burst traffic
    

### ❌ Danger ⚠️

- Can create **too many threads**
    
- Risk of OutOfMemoryError
    

### 🧠 Example

Lightweight background tasks

---

# 3️⃣ Single Thread Executor

### 📌 What it is

```java
ExecutorService pool = Executors.newSingleThreadExecutor();
```

- Exactly **one thread**
    
- Tasks execute **sequentially**
    
- Thread is reused
    

### 🔍 Behavior

```
Task1 → Task2 → Task3
```

### ✅ Best for

- Ordered execution
    
- Shared resource access
    
- Logging, file writes
    

### ❌ Limitation

- No concurrency
    

---

# 4️⃣ Scheduled Thread Pool

### 📌 What it is

```java
ScheduledExecutorService pool =
        Executors.newScheduledThreadPool(2);
```

- Runs tasks **after delay** or **periodically**
    

### 🔍 Usage

```java
pool.schedule(task, 5, TimeUnit.SECONDS);
pool.scheduleAtFixedRate(task, 1, 10, TimeUnit.SECONDS);
```

### ✅ Best for

- Cron jobs
    
- Polling
    
- Heartbeats
    

### 🧠 Replaces

❌ `Timer` (which is buggy and single-threaded)

---

# 5️⃣ Work-Stealing Pool (Java 8+)

### 📌 What it is

```java
ExecutorService pool = Executors.newWorkStealingPool();
```

- Uses **ForkJoinPool**
    
- Threads steal work from each other
    
- Uses all CPU cores
    

### 🔍 Behavior

```
Idle thread steals tasks from busy thread
```

### ✅ Best for

- CPU-intensive tasks
    
- Recursive / divide-and-conquer algorithms
    

### 🧠 Example

Parallel streams, fork/join tasks

---

# 6️⃣ Custom ThreadPoolExecutor (MOST IMPORTANT)

### 📌 What it is

```java
ExecutorService pool = new ThreadPoolExecutor(
    5,                    // core threads
    10,                   // max threads
    60, TimeUnit.SECONDS, // idle timeout
    new ArrayBlockingQueue<>(100)
);
```

### ✅ Why this is preferred

- Full control
    
- Prevents thread explosion
    
- Production-safe
    

### 🧠 Used in

Spring Boot, Tomcat, Kafka, enterprise apps

---

# 🔥 IMPORTANT WARNING (INTERVIEW POINT)

❌ Avoid using `Executors` factory methods in production  
✔ Use `ThreadPoolExecutor`

Why?

- Executors hide queue size
    
- Can cause memory leaks
    
- Hard to tune
    

---

# 📊 Summary Table (MEMORIZE THIS)

|Thread Pool|Threads|Queue|Best Use|
|---|---|---|---|
|Fixed|Fixed|Unbounded|CPU-bound|
|Cached|Dynamic|None|Short tasks|
|Single|One|Unbounded|Ordered tasks|
|Scheduled|Fixed|Delay queue|Timers|
|Work-Stealing|CPU cores|Deques|Parallelism|
|Custom|Configurable|Configurable|Production|

---

# 🧠 One-line interview answer

> **Different thread pools exist to handle different workloads—CPU-bound, IO-bound, scheduled, sequential, and parallel—while controlling resource usage and performance.**

---

If you want next:

- How to size a thread pool correctly
    
- CPU-bound vs IO-bound formula
    
- Thread pool in Spring Boot
    
- Difference between ExecutorService & ForkJoinPool
    

Just say 👍