---
notion_page_id: 3f5db6aa-17a8-818a-9433-e0b3070c4d33
---
# ReentrantLock Internals — AQS, CAS, State & Queue

This is where most developers stop, but senior interviews start here.

---

# Big Picture

When you write:

```java
Lock lock = new ReentrantLock();

lock.lock();
```

Internally Java does **NOT** simply use a boolean:

```java
boolean locked;
```

That would fail under multiple threads.

Instead it uses:

```text
AQS
(AbstractQueuedSynchronizer)

    +
CAS
    +
State Variable
    +
CLH Queue
```

---

# Internal Architecture

```mermaid
flowchart TD

A[Thread] --> B[ReentrantLock]

B --> C[AQS]

C --> D[State Variable]

C --> E[CAS]

C --> F[CLH Waiting Queue]
```

---

# What is AQS?

AQS stands for:

```text
AbstractQueuedSynchronizer
```

Package:

```java
java.util.concurrent.locks
```

It is the foundation for:

- ReentrantLock
    
- ReentrantReadWriteLock
    
- Semaphore
    
- CountDownLatch
    
- CyclicBarrier
    

Think of AQS as:

```text
A generic engine
for building synchronizers.
```

---

# The State Variable

Inside AQS:

```java
volatile int state;
```

This single integer controls lock ownership.

For ReentrantLock:

```text
state = 0
```

means:

```text
Lock is FREE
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
state = 2
```

means:

```text
Same thread acquired twice
```

(reentrancy)

---

Diagram:

```mermaid
flowchart LR

A[state=0] --> B[state=1]
B --> C[state=2]
C --> D[state=3]
```

---

# Why volatile?

```java
volatile int state;
```

Ensures:

```text
CPU-1 sees updates
CPU-2 sees updates
CPU-3 sees updates
```

Immediately.

Without volatile:

```text
Thread-1 updates state

Thread-2 sees old value
```

Race condition.

---

# CAS (Compare And Swap)

This is the secret sauce.

---

Without CAS:

```java
if(state == 0){
    state = 1;
}
```

Problem:

```text
T1 sees 0
T2 sees 0

Both set 1
```

Both think they got lock.

Disaster.

---

# CAS Solution

```java
CAS(state, 0, 1)
```

Meaning:

```text
If state == 0

change to 1

otherwise fail
```

Atomic hardware operation.

---

Diagram

```mermaid
sequenceDiagram

participant T1
participant State

T1->>State: CAS(0→1)

State-->>T1: Success
```

---

At same moment:

```mermaid
sequenceDiagram

participant T2
participant State

T2->>State: CAS(0→1)

State-->>T2: Fail
```

Only one winner.

---

# lock() Flow

Suppose:

```java
lock.lock();
```

---

Step 1

Check:

```text
state == 0 ?
```

---

Step 2

Try:

```java
CAS(0,1)
```

---

Success?

```text
YES
```

Become owner.

---

Failure?

```text
NO
```

Go to waiting queue.

---

Diagram

```mermaid
flowchart TD

A[lock]

A --> B[state==0]

B --> C[CAS]

C -->|Success| D[Owner]

C -->|Fail| E[Queue]
```

---

# Owner Thread

AQS stores:

```java
Thread exclusiveOwnerThread;
```

Example:

```text
Owner = Thread-1
```

---

This helps support:

```text
Reentrancy
```

because Java knows who owns the lock.

---

# Reentrancy Internally

Suppose:

```java
lock.lock();
```

Thread-1 acquires lock.

---

Internal:

```text
state = 1
owner = T1
```

---

Again:

```java
lock.lock();
```

Same thread.

AQS checks:

```java
owner == currentThread
```

TRUE.

---

So:

```text
state++
```

becomes:

```text
state = 2
```

No blocking.

---

Diagram

```mermaid
flowchart LR

T1 --> state=1

T1 --> state=2

T1 --> state=3
```

---

# unlock()

When:

```java
lock.unlock();
```

AQS does:

```text
state--
```

---

Example:

```text
state=3
```

unlock

```text
state=2
```

---

unlock

```text
state=1
```

---

unlock

```text
state=0
```

Now lock becomes free.

---

Diagram

```mermaid
flowchart LR

3 --> 2 --> 1 --> 0
```

---

# What Happens When Lock Is Busy?

Suppose:

```text
T1 owns lock
```

---

Then:

```text
T2 arrives
T3 arrives
T4 arrives
```

They cannot acquire lock.

---

Where do they go?

Into AQS queue.

---

# CLH Queue

AQS uses a variation of:

```text
CLH Queue
(Craig Landin Hagersten)
```

---

Conceptually:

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

# Why Queue?

Without queue:

```text
1000 threads

all repeatedly try CAS
```

CPU explosion.

---

Queue ensures:

```text
Orderly waiting
```

and avoids excessive contention.

---

# Thread Parking

Waiting threads are NOT spinning forever.

Java parks them.

Conceptually:

```java
LockSupport.park();
```

Meaning:

```text
Thread sleeps
Consumes almost no CPU
```

---

Diagram

```mermaid
flowchart LR

Thread --> Queue

Queue --> Parked

Parked --> Sleeping
```

---

# Unlocking

When owner releases:

```text
state becomes 0
```

AQS wakes next thread.

Conceptually:

```java
LockSupport.unpark(nextThread);
```

---

Diagram

```mermaid
sequenceDiagram

participant T1
participant Queue
participant T2

T1->>Queue: unlock

Queue->>T2: unpark()

T2->>Queue: acquire lock
```

---

# Fair Lock Internals

```java
new ReentrantLock(true);
```

---

Before CAS:

AQS checks:

```text
Anyone waiting before me?
```

---

If YES:

```text
Join queue
```

---

If NO:

```text
Try CAS
```

---

Diagram

```mermaid
flowchart TD

Thread --> QueueCheck

QueueCheck -->|Someone Ahead| Wait

QueueCheck -->|Nobody Ahead| CAS
```

---

# Unfair Lock Internals

Default:

```java
new ReentrantLock()
```

---

Immediately:

```java
CAS(0,1)
```

No queue check.

---

Diagram

```mermaid
flowchart TD

Thread --> CAS

CAS --> Success

CAS --> Queue
```

This is why unfair locks are faster.

---

# Complete Lifecycle

```mermaid
sequenceDiagram

participant T1
participant AQS
participant Queue
participant T2

T1->>AQS: lock()

AQS->>AQS: CAS(0→1)

AQS-->>T1: Owner

T2->>AQS: lock()

AQS->>Queue: Enqueue

Queue->>T2: Park

T1->>AQS: unlock()

AQS->>Queue: Unpark(T2)

T2->>AQS: CAS(0→1)

AQS-->>T2: Owner
```

---

# Interview-Ready Answer

**ReentrantLock is built on AbstractQueuedSynchronizer (AQS). AQS maintains a volatile state variable and uses CAS operations for atomic lock acquisition. If a thread fails to acquire the lock, it is placed into a CLH-based waiting queue and parked. When the lock is released, AQS unparks the next waiting thread. Reentrancy is implemented by tracking the owner thread and incrementing/decrementing the state variable for repeated acquisitions by the same thread.**

---

# Common & Tricky Interview Questions

### Why does ReentrantLock use CAS?

Because multiple threads may try to acquire the lock simultaneously. CAS ensures only one thread can change `state` from `0` to `1` atomically.

### What does state represent?

For `ReentrantLock`:

```text
0 = unlocked
>0 = locked
```

and the value also represents the reentrant hold count.

### Why use a queue?

To avoid all waiting threads continuously competing for the lock and wasting CPU.

### Does ReentrantLock spin forever?

❌ No.

Threads may spin briefly during acquisition attempts, but waiting threads are generally parked using `LockSupport.park()`.

### What is the most important class behind ReentrantLock?

AbstractQueuedSynchronizer (AQS). Most advanced Java synchronizers are built on top of it.

The next topic that naturally follows is **AQS itself**—its `Node`, `head`, `tail`, wait statuses, exclusive vs shared modes, and how `Semaphore`, `CountDownLatch`, and `ReentrantReadWriteLock` are built using the same framework.