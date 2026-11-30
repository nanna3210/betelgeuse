---
notion_page_id: 3f5db6aa-17a8-8126-937a-dfbd1394311a
---
# ThreadPoolExecutor Internals — The Engine Behind ExecutorService

Most developers use:

```java
ExecutorService executor =
    Executors.newFixedThreadPool(5);
```

But what actually happens internally?

The real class doing the work is:

ThreadPoolExecutor

---

# Big Picture

When you submit a task:

```java
executor.submit(task);
```

Java must decide:

1. Create new thread?
    
2. Put task in queue?
    
3. Reject task?
    
4. Reuse existing thread?
    

That's exactly what `ThreadPoolExecutor` does.

---

# Internal Architecture

```mermaid
flowchart TD

Task --> ThreadPoolExecutor

ThreadPoolExecutor --> WorkerThreads

ThreadPoolExecutor --> WorkQueue

ThreadPoolExecutor --> RejectionPolicy
```

---

# Core Components

```java
ThreadPoolExecutor(
    corePoolSize,
    maximumPoolSize,
    keepAliveTime,
    unit,
    workQueue,
    threadFactory,
    handler
)
```

---

# Component 1: corePoolSize

Minimum worker threads to keep alive.

Example:

```java
new ThreadPoolExecutor(
    2,
    5,
    60,
    TimeUnit.SECONDS,
    new LinkedBlockingQueue<>()
);
```

```text
corePoolSize = 2
```

Pool keeps:

```text
2 worker threads
```

alive even if idle.

---

# Component 2: maximumPoolSize

Maximum threads allowed.

```text
maxPoolSize = 5
```

Meaning:

```text
Never create more than 5 threads.
```

---

# Component 3: Work Queue

Stores waiting tasks.

Common implementations:

- LinkedBlockingQueue
    
- ArrayBlockingQueue
    
- SynchronousQueue
    

---

# Task Submission Flow

Suppose:

```text
core = 2
max  = 4
queue size = 2
```

---

## Task 1

Pool:

```text
0 threads
```

Create:

```text
Worker-1
```

---

## Task 2

Create:

```text
Worker-2
```

---

Diagram

```mermaid
flowchart LR

Task1 --> Worker1

Task2 --> Worker2
```

---

## Task 3

Core threads already busy.

Put into queue.

```text
Queue:
Task3
```

---

## Task 4

```text
Queue:
Task3
Task4
```

Queue now full.

---

## Task 5

Queue full.

Can still create thread because:

```text
current = 2
max = 4
```

Create:

```text
Worker-3
```

---

## Task 6

Create:

```text
Worker-4
```

---

Diagram

```mermaid
flowchart TD

Queue --> Worker1
Queue --> Worker2
Queue --> Worker3
Queue --> Worker4
```

---

## Task 7

Now:

```text
threads = 4
queue full
```

No place available.

Task rejected.

---

# Full Decision Tree

```mermaid
flowchart TD

Task --> CoreAvailable?

CoreAvailable? -->|Yes| CreateCoreThread

CoreAvailable? -->|No| QueueTask

QueueTask --> QueueFull?

QueueFull? -->|No| StoreInQueue

QueueFull? -->|Yes| MaxReached?

MaxReached? -->|No| CreateExtraThread

MaxReached? -->|Yes| RejectTask
```

---

# Worker Thread

Internally each worker looks like:

```java
while(task != null ||
      (task = getTask()) != null) {

    task.run();
}
```

Meaning:

```text
Take task
Execute
Take next task
Execute
Reuse same thread
```

---

# Why Reuse Threads?

Creating thread:

```text
Expensive
```

Reusing:

```text
Cheap
```

---

## Bad

```java
for(int i=0;i<10000;i++) {
    new Thread(task).start();
}
```

Creates:

```text
10000 threads
```

---

## Good

```java
Executors.newFixedThreadPool(10)
```

Creates:

```text
10 reusable threads
```

---

# Keep Alive Time

Suppose:

```java
maxPoolSize = 10
corePoolSize = 2
```

Pool temporarily creates:

```text
8 extra threads
```

---

After becoming idle:

```java
keepAliveTime = 60 seconds
```

Extra threads die.

Core threads remain.

---

Diagram

```text
10 Threads
     ↓
Idle 60 sec
     ↓
2 Threads
```

---

# Rejection Policies

Interview favorite.

When:

```text
Queue Full
AND
Max Threads Reached
```

Pool must reject task.

---

## AbortPolicy (Default)

```java
new ThreadPoolExecutor.AbortPolicy()
```

Throws:

```java
RejectedExecutionException
```

---

## CallerRunsPolicy

```java
new ThreadPoolExecutor.CallerRunsPolicy()
```

Caller thread executes task.

---

Example:

```text
Main Thread
      ↓
Runs Task Itself
```

---

## DiscardPolicy

```java
new ThreadPoolExecutor.DiscardPolicy()
```

Silently drops task.

---

## DiscardOldestPolicy

```java
new ThreadPoolExecutor.DiscardOldestPolicy()
```

Remove oldest queued task.

Insert new one.

---

# Internal State Machine

ThreadPoolExecutor maintains state.

```text
RUNNING
SHUTDOWN
STOP
TIDYING
TERMINATED
```

---

Diagram

```mermaid
flowchart LR

RUNNING --> SHUTDOWN

SHUTDOWN --> TIDYING

STOP --> TIDYING

TIDYING --> TERMINATED
```

---

# shutdown()

```java
executor.shutdown();
```

Meaning:

```text
No new tasks

Existing tasks finish
```

---

Diagram

```text
New Task
   ↓
Rejected

Old Tasks
   ↓
Continue
```

---

# shutdownNow()

```java
executor.shutdownNow();
```

Meaning:

```text
Interrupt workers immediately
```

Attempts to stop everything.

---

# How Executors.newFixedThreadPool() Works

Most developers write:

```java
Executors.newFixedThreadPool(5);
```

Internally almost equivalent to:

```java
new ThreadPoolExecutor(
        5,
        5,
        0L,
        TimeUnit.MILLISECONDS,
        new LinkedBlockingQueue<>()
);
```

---

# How Cached Thread Pool Works

```java
Executors.newCachedThreadPool()
```

Internally similar to:

```java
new ThreadPoolExecutor(
        0,
        Integer.MAX_VALUE,
        60L,
        TimeUnit.SECONDS,
        new SynchronousQueue<>()
);
```

Can create many threads.

Interviewers often ask:

> Why can CachedThreadPool be dangerous?

Answer:

```text
Unlimited thread growth
```

leading to memory issues.

---

# Real Microservice Example

Suppose:

```text
Order Service
```

receives:

```text
5000 requests/sec
```

Creating thread per request:

```text
System crash
```

---

Using:

```java
ThreadPoolExecutor
```

```text
50 worker threads
Queue requests
Process efficiently
```

---

# Interview-Ready Answer

**ThreadPoolExecutor is the core implementation behind ExecutorService. It manages a pool of reusable worker threads, a task queue, and rejection policies. When a task is submitted, it decides whether to create a new thread, enqueue the task, create an extra thread up to maximumPoolSize, or reject the task. It improves performance by avoiding expensive thread creation and controlling resource usage.**

---

# Common & Tricky Interview Questions

### What happens when submit() is called?

1. Create core thread if needed.
    
2. Else enqueue task.
    
3. If queue full, create extra thread up to maxPoolSize.
    
4. If max reached, reject task.
    

---

### Difference between corePoolSize and maximumPoolSize?

|corePoolSize|maximumPoolSize|
|---|---|
|Minimum worker count|Maximum worker count|
|Usually always alive|Extra threads created under load|

---

### Why not use Executors.newFixedThreadPool() in production?

Because it uses an **unbounded queue** (`LinkedBlockingQueue`) which can grow indefinitely under heavy load.

Many production systems prefer:

```java
new ThreadPoolExecutor(
    core,
    max,
    keepAlive,
    unit,
    new ArrayBlockingQueue<>(capacity)
);
```

to have explicit limits.

---

### Which class actually executes tasks?

ThreadPoolExecutor

`ExecutorService` is only the interface.

---

# Next High-Value Topic

Now that thread pools are clear, the next major interview topic is:

```text
BlockingQueue
       ↓
Producer Consumer Pattern
       ↓
ArrayBlockingQueue
       ↓
LinkedBlockingQueue
       ↓
How ThreadPoolExecutor uses BlockingQueue
```

This connects everything you've learned so far:  
`Lock → Condition → AQS → ThreadPoolExecutor → BlockingQueue`.