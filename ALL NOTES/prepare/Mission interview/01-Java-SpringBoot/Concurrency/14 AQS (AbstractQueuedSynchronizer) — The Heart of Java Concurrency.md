---
notion_page_id: 3f5db6aa-17a8-8173-8162-ff4048d5a264
---
# AQS (AbstractQueuedSynchronizer) — The Heart of Java Concurrency

If you master AQS, you will understand how:

- ReentrantLock
    
- Semaphore
    
- CountDownLatch
    
- CyclicBarrier
    
- ReentrantReadWriteLock
    

work internally.

---

# What is AQS?

AQS stands for:

```text
AbstractQueuedSynchronizer
```

It is a framework provided by Java for building synchronization tools.

Think:

```text
HashMap is a framework for storing data.

AQS is a framework for building locks.
```

---

# Real Life Analogy

Imagine a movie theater.

```text
Ticket Counter = Lock

People = Threads

Queue = Waiting Threads

Security Guard = AQS
```

Security Guard decides:

```text
Who enters
Who waits
Who leaves
```

That Security Guard is AQS.

---

# Core Components

Every AQS object contains:

```java
volatile int state;
Node head;
Node tail;
```

Diagram:

```mermaid
flowchart TD

A[AQS]

A --> B[state]
A --> C[head]
A --> D[tail]
```

---

# Component 1: State Variable

Most important variable:

```java
private volatile int state;
```

---

For ReentrantLock:

```text
state = 0
```

means:

```text
Lock is free
```

---

```text
state = 1
```

means:

```text
Lock acquired once
```

---

```text
state = 3
```

means:

```text
Same thread acquired 3 times
```

---

Diagram

```mermaid
flowchart LR

0 --> 1 --> 2 --> 3
```

---

# Component 2: Queue

When thread fails to acquire lock:

```text
It joins queue
```

---

Example

```text
T1 owns lock

T2 arrives
T3 arrives
T4 arrives
```

Queue:

```text
HEAD

T2
 ↓
T3
 ↓
T4

TAIL
```

---

Diagram

```mermaid
flowchart TD

HEAD --> T2
T2 --> T3
T3 --> T4
T4 --> TAIL
```

---

# Component 3: Node

Every waiting thread becomes a Node.

Simplified:

```java
class Node {

    Thread thread;

    Node prev;

    Node next;

    int waitStatus;
}
```

---

Diagram

```mermaid
flowchart LR

Node1 <--> Node2 <--> Node3
```

Each node stores:

```text
Which thread is waiting
Who is before me
Who is after me
```

---

# Internal Queue Structure

```text
HEAD

┌───────┐
│  T2   │
└───┬───┘
    │
┌───▼───┐
│  T3   │
└───┬───┘
    │
┌───▼───┐
│  T4   │
└───────┘

TAIL
```

Doubly linked list.

---

# How Lock Acquisition Works

Suppose:

```java
lock.lock();
```

---

Thread-1 arrives.

State:

```text
0
```

---

CAS:

```text
CAS(0 → 1)
```

Success.

Thread-1 owns lock.

---

Diagram

```mermaid
sequenceDiagram

participant T1
participant AQS

T1->>AQS: lock()

AQS->>AQS: CAS(0->1)

AQS-->>T1: Lock Granted
```

---

# Thread-2 Arrives

```java
lock.lock();
```

State:

```text
1
```

Already occupied.

CAS fails.

---

AQS creates:

```java
Node(T2)
```

and inserts into queue.

---

Diagram

```mermaid
sequenceDiagram

participant T2
participant AQS
participant Queue

T2->>AQS: lock()

AQS->>Queue: Add Node(T2)

Queue-->>T2: Park
```

---

# What is Park?

Instead of:

```java
while(lockBusy){
}
```

(which burns CPU)

Java does:

```java
LockSupport.park();
```

Meaning:

```text
Sleep efficiently
```

---

Diagram

```mermaid
flowchart LR

Thread --> Queue

Queue --> Park

Park --> Sleeping
```

---

# Unlock Flow

Owner thread:

```java
unlock();
```

---

State:

```text
1 → 0
```

---

AQS checks queue.

Next waiting node:

```text
T2
```

---

AQS wakes T2.

Conceptually:

```java
LockSupport.unpark(T2);
```

---

Diagram

```mermaid
sequenceDiagram

participant T1
participant AQS
participant T2

T1->>AQS: unlock()

AQS->>T2: unpark()

T2->>AQS: acquire lock
```

---

# Why Head Node Exists?

Suppose:

```text
HEAD
 ↓
T2
 ↓
T3
```

When T2 gets lock:

```text
HEAD becomes T2
```

and old head removed.

---

Diagram

```text
Before

HEAD -> T2 -> T3

After T2 acquires

HEAD(T2) -> T3
```

This keeps queue operations fast.

---

# Wait Status

Each Node contains:

```java
int waitStatus;
```

---

Common values:

|Value|Meaning|
|---|---|
|0|Normal|
|-1|SIGNAL|
|-2|CONDITION|
|1|CANCELLED|

---

# SIGNAL (-1)

Means:

```text
When predecessor releases
wake me up.
```

---

Example

```text
T2 waiting

waitStatus = SIGNAL
```

---

# CANCELLED (1)

Thread gives up waiting.

Example:

```java
interrupt()
timeout
```

Node becomes:

```text
CANCELLED
```

and eventually removed.

---

# CONDITION (-2)

Used by:

```java
Condition.await()
```

Thread leaves lock queue and enters condition queue.

---

Diagram

```mermaid
flowchart LR

LockQueue --> ConditionQueue

await()

ConditionQueue --> LockQueue

signal()
```

---

# Exclusive vs Shared Mode

This is the most important AQS concept.

---

# Exclusive Mode

Only one thread allowed.

Used by:

```text
ReentrantLock
```

---

Diagram

```mermaid
flowchart LR

T1 --> Lock

T2 --> Wait

T3 --> Wait
```

---

# Shared Mode

Multiple threads allowed.

Used by:

```text
Semaphore
ReadLock
CountDownLatch
```

---

Diagram

```mermaid
flowchart LR

T1 --> Resource

T2 --> Resource

T3 --> Resource
```

---

# How ReentrantLock Uses AQS

State meaning:

```text
0 = unlocked

>0 = hold count
```

---

Example

```java
lock.lock();
```

State:

```text
1
```

---

Again

```java
lock.lock();
```

State:

```text
2
```

---

Again

```java
lock.lock();
```

State:

```text
3
```

---

Unlock

```text
3 → 2 → 1 → 0
```

---

# How Semaphore Uses AQS

Suppose:

```java
new Semaphore(3);
```

State:

```text
3 permits
```

---

Thread acquires:

```text
3 → 2
```

---

Another:

```text
2 → 1
```

---

Another:

```text
1 → 0
```

---

Fourth thread:

```text
Queue
```

---

Notice:

Same AQS.

Different interpretation of state.

---

# How CountDownLatch Uses AQS

```java
new CountDownLatch(3);
```

State:

```text
3
```

---

countDown()

```text
3 → 2 → 1 → 0
```

When reaches:

```text
0
```

Waiting threads released.

Again:

Same AQS.

Different meaning.

---

# AQS Mind Map

```mermaid
mindmap
  root((AQS))

    State
      volatile int

    Queue
      Head
      Tail

    Node
      Thread
      Prev
      Next
      Status

    CAS
      Atomic

    Park
      Sleep

    Unpark
      Wake

    Exclusive
      ReentrantLock

    Shared
      Semaphore
      ReadLock
      CountDownLatch
```

# Interview Answer

**AQS (AbstractQueuedSynchronizer) is a framework for building synchronizers. It maintains a volatile state variable and a FIFO CLH-based wait queue. Threads acquire synchronization using CAS operations on the state variable. If acquisition fails, they are placed into a queue and parked. When the state changes, waiting threads are unparked and allowed to retry acquisition. Many Java concurrency utilities such as ReentrantLock, Semaphore, CountDownLatch, and ReentrantReadWriteLock are built on top of AQS.**

---

# Common & Tricky Interview Questions

### Why is state volatile?

To ensure visibility of updates across threads.

---

### Why CAS instead of synchronized?

CAS allows lock-free atomic updates and reduces contention.

---

### Why maintain a queue?

To avoid thousands of threads repeatedly competing for the lock and wasting CPU.

---

### Does AQS itself represent a lock?

❌ No.

AQS is a framework used to build locks and synchronizers.

---

### What are the most important AQS fields?

```java
volatile int state;

Node head;

Node tail;
```

These three fields are the foundation of almost every AQS-based synchronizer.

---

## What to Learn Next

1. ReentrantReadWriteLock
    
2. Semaphore
    
3. CountDownLatch
    
4. CyclicBarrier
    
5. Phaser
    
6. StampedLock
    
7. LockSupport (park/unpark)
    

These all become much easier once AQS is clear.