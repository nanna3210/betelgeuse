---
notion_page_id: 3f5db6aa-17a8-81ef-a620-da169306d614
---
# ExecutorService → Future → CompletableFuture

Up to now we've learned:

```text
Thread
   ↓
synchronized
   ↓
Lock
   ↓
AQS
   ↓
Thread Safety
```

Now let's answer a bigger question:

> How do real production systems manage thousands of tasks without creating thousands of threads?

The answer is:

```text
Thread Pool
      ↓
ExecutorService
      ↓
Future
      ↓
CompletableFuture
```

---

# The Problem With Creating Threads Directly

Suppose:

```java
for(int i=0;i<10000;i++) {
    new Thread(() -> processOrder()).start();
}
```

Problems:

❌ Thread creation is expensive

❌ Memory overhead

❌ Context switching

❌ CPU thrashing

---

## Real-Life Example

Imagine a restaurant.

### Bad Approach

```text
New customer arrives
      ↓
Hire new waiter
```

1000 customers:

```text
1000 waiters
```

Chaos.

---

### Better Approach

```text
10 waiters available

Customer arrives
      ↓
Assign free waiter
```

That's a Thread Pool.

---

# What is a Thread Pool?

A pool of reusable worker threads.

```mermaid
flowchart LR

Task1 --> Queue
Task2 --> Queue
Task3 --> Queue
Task4 --> Queue

Queue --> Worker1
Queue --> Worker2
Queue --> Worker3
```

---

# Executor Framework

Introduced in Java 5.

Main interface:

```java
Executor
```

---

Most used implementation:

```java
ExecutorService
```

---

# Executor Hierarchy

```mermaid
classDiagram

Executor <|-- ExecutorService
ExecutorService <|-- ScheduledExecutorService

ExecutorService <|-- ThreadPoolExecutor
```

---

# First Example

Instead of:

```java
new Thread(() -> {
    System.out.println("Task");
}).start();
```

Use:

```java
ExecutorService executor =
        Executors.newFixedThreadPool(3);

executor.submit(() ->
        System.out.println("Task"));
```

---

# Execution Flow

```mermaid
sequenceDiagram

participant Main
participant Pool
participant Worker

Main->>Pool: submit(task)

Pool->>Worker: execute

Worker->>Worker: run task
```

---

# Fixed Thread Pool

```java
ExecutorService executor =
        Executors.newFixedThreadPool(3);
```

Creates:

```text
3 worker threads
```

maximum.

---

Example:

```java
for(int i=1;i<=10;i++) {

    int task=i;

    executor.submit(() -> {

        System.out.println(
            "Task "+task+
            " Thread "+
            Thread.currentThread().getName()
        );

    });
}
```

---

Output

```text
pool-1-thread-1
pool-1-thread-2
pool-1-thread-3
```

Only 3 workers reused.

---

Diagram

```mermaid
flowchart TD

Tasks --> Queue

Queue --> T1
Queue --> T2
Queue --> T3
```

---

# Common Thread Pools

## Fixed

```java
Executors.newFixedThreadPool(5)
```

Fixed number.

---

## Single

```java
Executors.newSingleThreadExecutor()
```

One worker.

Tasks execute sequentially.

---

## Cached

```java
Executors.newCachedThreadPool()
```

Creates threads as needed.

Can grow large.

---

## Scheduled

```java
Executors.newScheduledThreadPool(2)
```

Runs tasks later or periodically.

---

# Why Shutdown is Important

Wrong:

```java
executor.submit(...);
```

Program may never terminate.

---

Correct:

```java
executor.shutdown();
```

---

Always remember:

```java
shutdown()
```

in interviews.

---

# Callable vs Runnable

Runnable:

```java
Runnable r = () -> {

};
```

Returns:

```text
Nothing
```

---

Callable:

```java
Callable<Integer> c =
        () -> 100;
```

Returns:

```text
Value
```

and may throw exception.

---

# Future

Suppose task takes:

```text
5 seconds
```

How do we get result later?

Use:

```java
Future
```

---

Example

```java
Future<Integer> future =
    executor.submit(() -> {

        Thread.sleep(5000);

        return 100;
    });
```

---

Later:

```java
Integer result =
        future.get();
```

Result:

```text
100
```

---

Diagram

```mermaid
sequenceDiagram

participant Main
participant Pool

Main->>Pool: submit()

Pool-->>Main: Future

Pool->>Pool: execute

Main->>Pool: get()

Pool-->>Main: Result
```

---

# Future Problem

Suppose:

```java
future.get();
```

Task not finished.

Main thread:

```text
BLOCKED
```

---

Diagram

```text
Main Thread
      ↓
future.get()
      ↓
WAIT
```

---

# Why CompletableFuture Was Introduced

Future is too limited.

You cannot:

❌ Chain tasks

❌ Combine tasks

❌ Handle async flows elegantly

---

Java 8 introduced:

```java
CompletableFuture
```

---

# First CompletableFuture

```java
CompletableFuture<String> future =
    CompletableFuture.supplyAsync(() -> {

        return "Hello";
    });
```

---

Get result:

```java
System.out.println(
        future.join());
```

Output:

```text
Hello
```

---

# supplyAsync()

Used when returning value.

```java
CompletableFuture<Integer> future =
    CompletableFuture.supplyAsync(
        () -> 100
    );
```

---

# runAsync()

No return value.

```java
CompletableFuture.runAsync(
    () -> System.out.println("Task")
);
```

---

# Chaining

Suppose:

```java
Fetch User
     ↓
Get Orders
     ↓
Send Email
```

---

Future cannot do this nicely.

CompletableFuture can.

---

Example

```java
CompletableFuture
    .supplyAsync(() -> "Nanna")

    .thenApply(name ->
            name.toUpperCase())

    .thenApply(name ->
            "Hello " + name)

    .thenAccept(System.out::println);
```

---

Execution

```mermaid
flowchart LR

Fetch --> UpperCase

UpperCase --> Greeting

Greeting --> Print
```

---

Output

```text
Hello NANNA
```

---

# thenApply()

Transforms result.

```java
.thenApply(x -> x * 2)
```

---

Example

```java
CompletableFuture<Integer> future =

    CompletableFuture
        .supplyAsync(() -> 10)

        .thenApply(x -> x * 2);
```

Result:

```text
20
```

---

# thenAccept()

Consumes result.

```java
.thenAccept(System.out::println)
```

No return value.

---

# thenRun()

Runs next task.

```java
.thenRun(() ->
        System.out.println("Done"))
```

No input.

No output.

---

# Combining Futures

Suppose:

```text
Fetch User
Fetch Orders
```

at same time.

---

```java
CompletableFuture<String> user =
        CompletableFuture
                .supplyAsync(() -> "Nanna");

CompletableFuture<String> order =
        CompletableFuture
                .supplyAsync(() -> "Laptop");
```

Combine:

```java
user.thenCombine(
        order,
        (u,o) -> u + " bought " + o
);
```

Result:

```text
Nanna bought Laptop
```

---

Diagram

```mermaid
flowchart LR

User --> Combine

Order --> Combine

Combine --> Result
```

---

# Exception Handling

```java
CompletableFuture
        .supplyAsync(() -> {

            int x = 10 / 0;

            return x;
        })

        .exceptionally(ex -> {

            return -1;
        });
```

Result:

```text
-1
```

---

# Real Microservice Example

Suppose an e-commerce system.

Need:

```text
User Service
Product Service
Payment Service
```

---

Without CompletableFuture

```text
Call User
Wait

Call Product
Wait

Call Payment
Wait
```

Total:

```text
3 seconds
```

---

With CompletableFuture

```java
userFuture
productFuture
paymentFuture
```

run in parallel.

Total:

```text
1 second
```

---

Diagram

```mermaid
flowchart LR

User --> Merge

Product --> Merge

Payment --> Merge
```

---

# Interview Answer

### What is ExecutorService?

An interface for managing and executing tasks using a thread pool.

---

### What is Future?

A placeholder for a result that will become available later.

---

### What is CompletableFuture?

An advanced Future implementation that supports asynchronous programming, chaining, combining tasks, and exception handling.

---

# Common & Tricky Interview Questions

### Difference between submit() and execute()?

|execute()|submit()|
|---|---|
|No Future|Returns Future|
|Runnable only|Runnable/Callable|

---

### Difference between Runnable and Callable?

|Runnable|Callable|
|---|---|
|No result|Returns result|
|No checked exception|Can throw exception|

---

### join() vs get()

|join()|get()|
|---|---|
|Unchecked exception|Checked exception|
|Cleaner API|Older API|

---

### Why CompletableFuture over Future?

Because Future only allows waiting for results, while CompletableFuture supports complete asynchronous workflows, chaining, composition, and error handling.

---

# Concurrency Roadmap Completed (Core)

```text
Thread
   ↓
Thread Lifecycle
   ↓
synchronized
   ↓
volatile
   ↓
CAS
   ↓
Atomic Classes
   ↓
AQS
   ↓
LockSupport
   ↓
ReentrantLock
   ↓
ReadWriteLock
   ↓
StampedLock
   ↓
ExecutorService
   ↓
Future
   ↓
CompletableFuture
```

The next advanced section would be:

```text
ConcurrentHashMap Internals
BlockingQueue
Producer-Consumer
ThreadPoolExecutor Internals
ForkJoinPool
Virtual Threads (Java 21)
```

These are very common senior Java interview topics.