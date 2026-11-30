---
notion_page_id: 3f5db6aa-17a8-8182-9123-e8abc3056cbb
---
# Virtual Threads (Java 21) — The Biggest Change in Java Concurrency

If ForkJoinPool improved **CPU-bound work**, Virtual Threads solve **I/O-bound work**.

This is part of:

Project Loom

and became a standard feature in:

Java 21

---

# The Problem With Traditional Threads

When you create:

```java
Thread t = new Thread(() -> {
    callDatabase();
});
```

Java creates:

```text
Java Thread
     ↓
OS Thread
```

---

Diagram

```mermaid
flowchart TD

JavaThread --> OSThread
```

---

# Why Is That Bad?

OS Threads are expensive.

Each thread needs:

```text
Stack Memory
Scheduling
Context Switching
Kernel Resources
```

---

Typical limits:

```text
1,000 Threads  -> Fine

10,000 Threads -> Problem

100,000 Threads -> Usually impossible
```

---

# Real Microservice Problem

Imagine:

```text
10,000 HTTP Requests
```

Each request:

```text
Read Request
Call Database
Wait
Return Response
```

---

During DB call:

```text
Thread does NOTHING
```

but still occupies:

```text
OS Thread
Memory
Scheduler Slot
```

Wasteful.

---

# Traditional Server

```mermaid
flowchart LR

Request1 --> Thread1

Request2 --> Thread2

Request3 --> Thread3

Request4 --> Thread4
```

10,000 requests:

```text
10,000 OS Threads
```

Disaster.

---

# Old Solution

Developers started using:

```java
CompletableFuture
Reactive Programming
WebFlux
RxJava
```

to avoid blocking.

Example:

```java
userService()
    .thenCompose(orderService)
    .thenCompose(paymentService);
```

Powerful.

But difficult.

---

# Virtual Thread Idea

Instead of:

```text
1 Java Thread
      ↓
1 OS Thread
```

Use:

```text
100,000 Java Threads
        ↓
Few OS Threads
```

---

Diagram

```mermaid
flowchart TD

VT1 --> Carrier

VT2 --> Carrier

VT3 --> Carrier

VT4 --> Carrier

VT100000 --> Carrier

Carrier --> OSThread
```

---

# New Mapping

Old:

```text
1:1
```

```text
Java Thread
      ↓
OS Thread
```

---

Virtual:

```text
M:N
```

```text
Many Virtual Threads
        ↓
Few OS Threads
```

---

# Creating Virtual Threads

Traditional:

```java
Thread thread =
        new Thread(task);

thread.start();
```

---

Virtual Thread:

```java
Thread.startVirtualThread(() -> {

    System.out.println(
            "Hello");
});
```

Done.

---

# Executor for Virtual Threads

```java
ExecutorService executor =
    Executors.newVirtualThreadPerTaskExecutor();
```

---

Example

```java
try(var executor =
        Executors
            .newVirtualThreadPerTaskExecutor()) {

    for(int i=0;i<100000;i++) {

        executor.submit(() -> {

            Thread.sleep(1000);

            return null;
        });
    }
}
```

This is realistic.

With platform threads:

```text
Impossible
```

---

With virtual threads:

```text
Totally normal
```

---

# How Virtual Threads Work

Suppose:

```java
Thread.sleep(5000);
```

Traditional thread:

```text
OS Thread blocked
```

for 5 seconds.

---

Diagram

```mermaid
flowchart LR

OSThread --> Sleep

Sleep --> Waiting
```

---

Virtual Thread:

```text
Virtual Thread sleeps
```

JVM does:

```text
Unmount Virtual Thread
```

and releases OS thread.

---

Diagram

```mermaid
flowchart TD

VirtualThread

VirtualThread --> Unmount

Unmount --> OSThreadFree

OSThreadFree --> AnotherTask
```

---

# Important Terms

## Virtual Thread

Lightweight thread.

```text
Created by JVM
```

---

## Carrier Thread

Actual OS thread executing virtual threads.

---

Diagram

```text
Virtual Thread
Virtual Thread
Virtual Thread
Virtual Thread
        ↓
Carrier Thread
        ↓
OS Thread
```

---

# Mounting & Unmounting

Interview favorite.

---

When virtual thread runs:

```text
Mounted
```

onto carrier thread.

---

Diagram

```text
Virtual Thread
      ↓
Carrier Thread
```

---

When blocking operation occurs:

```java
Thread.sleep()
```

or

```java
Socket Read
```

JVM:

```text
Unmounts
```

the virtual thread.

---

Carrier becomes free.

---

Diagram

```mermaid
flowchart LR

VirtualThread --> Carrier

Carrier --> Block

Block --> Unmount

Unmount --> CarrierFree
```

---

# Why Is This Huge?

Traditional:

```text
10,000 Requests
      ↓
10,000 Threads
```

---

Virtual:

```text
10,000 Requests
      ↓
10,000 Virtual Threads
      ↓
20 OS Threads
```

Huge memory savings.

---

# Example

Traditional:

```java
ExecutorService executor =
        Executors.newFixedThreadPool(
                200);
```

---

Virtual:

```java
ExecutorService executor =
        Executors
          .newVirtualThreadPerTaskExecutor();
```

No need to carefully tune pool sizes.

---

# CPU-Bound vs I/O-Bound

Important interview question.

---

## CPU Intensive

Example:

```text
Image Processing
Encryption
Matrix Multiplication
```

Use:

```text
ForkJoinPool
```

---

## I/O Intensive

Example:

```text
Database Calls
REST Calls
Kafka
File Reads
```

Use:

```text
Virtual Threads
```

---

Diagram

```mermaid
flowchart LR

CPU --> ForkJoinPool

IO --> VirtualThreads
```

---

# Pinning Problem

Interview favorite.

Virtual Threads are amazing but have one enemy:

```java
synchronized
```

---

Example

```java
synchronized(lock) {

    Thread.sleep(5000);
}
```

---

What happens?

```text
Virtual Thread
cannot unmount
```

Carrier thread gets stuck.

This is called:

```text
PINNING
```

---

Diagram

```mermaid
flowchart TD

VirtualThread

VirtualThread --> synchronized

synchronized --> CarrierBlocked
```

---

# Better Approach

Prefer:

```java
ReentrantLock
```

instead of long-running synchronized blocks.

---

# ThreadLocal and Virtual Threads

Works.

```java
ThreadLocal<String> user =
        new ThreadLocal<>();
```

But remember:

```text
Millions of Virtual Threads
```

means:

```text
Millions of ThreadLocal values
```

Can become expensive.

---

# Virtual Threads vs Reactive Programming

Before Loom:

```text
WebFlux
RxJava
Project Reactor
```

used to solve scalability.

---

Now:

```java
String user =
    userService.get();

Order order =
    orderService.get();
```

Simple blocking code.

But underneath:

```text
Virtual Threads
```

provide scalability.

---

# Performance Comparison

### Platform Threads

```text
10,000 Requests
10,000 Threads
High Memory
```

---

### Virtual Threads

```text
10,000 Requests
10,000 Virtual Threads
~Few Carrier Threads
Low Memory
```

---

# Real Spring Boot Impact

Modern Spring Boot versions support Virtual Threads.

Example:

```properties
spring.threads.virtual.enabled=true
```

Now every request can run on a virtual thread.

Huge scalability improvement for I/O-heavy applications.

---

# Interview-Ready Answer

**Virtual Threads are lightweight JVM-managed threads introduced through Project Loom and standardized in Java 21. Unlike platform threads, which map 1:1 to OS threads, virtual threads are multiplexed onto a small number of carrier threads. When a virtual thread blocks on supported operations, the JVM unmounts it from the carrier thread, allowing the carrier to execute other virtual threads. This enables applications to handle hundreds of thousands or even millions of concurrent tasks with significantly lower resource consumption.**

---

# Common & Tricky Interview Questions

### Are virtual threads faster?

❌ Not for CPU work.

They improve:

```text
Scalability
Concurrency
Resource Usage
```

not raw CPU speed.

---

### Can I create 1 million virtual threads?

✅ Yes, depending on available memory.

That is one of their main advantages.

---

### Do virtual threads replace ForkJoinPool?

❌ No.

|Use Case|Best Choice|
|---|---|
|CPU Intensive|ForkJoinPool|
|I/O Intensive|Virtual Threads|

---

### What is a Carrier Thread?

The platform (OS) thread that temporarily executes virtual threads.

---

### What is Pinning?

When a virtual thread cannot unmount from its carrier thread, often due to long-running synchronized blocks or native calls.

---

# Complete Java Concurrency Journey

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
Condition
 ↓
ReadWriteLock
 ↓
StampedLock
 ↓
BlockingQueue
 ↓
ThreadPoolExecutor
 ↓
CompletableFuture
 ↓
ConcurrentHashMap
 ↓
ForkJoinPool
 ↓
Work Stealing
 ↓
Parallel Streams
 ↓
Virtual Threads
 ↓
Modern Java Concurrency Mastery
```

At this point, the next layer isn't another concurrency utility—it's learning how all of these are applied in **Spring Boot, Kafka, database transactions, caching, and microservices**, which is where most senior backend interview scenarios come from.