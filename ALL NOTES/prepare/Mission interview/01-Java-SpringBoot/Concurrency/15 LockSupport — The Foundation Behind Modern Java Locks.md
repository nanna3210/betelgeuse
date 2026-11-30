---
notion_page_id: 3f5db6aa-17a8-8136-94d3-fb27a0f56bf3
---
# LockSupport — The Foundation Behind Modern Java Locks

After understanding **AQS**, the next important class is:

```java
java.util.concurrent.locks.LockSupport
```

Most developers use:

```java
lock.lock()
condition.await()
semaphore.acquire()
```

But internally many of these eventually use:

```java
LockSupport.park()
LockSupport.unpark()
```

---

# Why Was LockSupport Introduced?

Old thread coordination methods:

```java
wait()
notify()
notifyAll()
```

Problems:

❌ Must be inside synchronized block

❌ Easy to miss notifications

❌ Tied to monitor objects

Java introduced:

```java
LockSupport
```

which works directly with threads.

---

# The Core Idea

Think of every thread having a **permit**.

```text
Permit = 0
or
Permit = 1
```

Only one permit exists.

---

# park()

```java
LockSupport.park();
```

Meaning:

```text
Use permit

If permit available
    continue

Else
    sleep
```

---

# unpark()

```java
LockSupport.unpark(thread);
```

Meaning:

```text
Give permit to thread
```

---

# Real-Life Example

Imagine a parking gate.

```text
Permit = Parking Token

park()
    Need token

unpark()
    Give token
```

---

## Diagram

```mermaid
flowchart LR

A[Thread]

B[Permit]

A --> park

B --> park

park --> Continue

park --> Sleep
```

---

# Example 1

## Thread Sleeps

```java
import java.util.concurrent.locks.LockSupport;

public class Demo {

    public static void main(String[] args) {

        Thread t = new Thread(() -> {

            System.out.println("Before Park");

            LockSupport.park();

            System.out.println("After Park");

        });

        t.start();

        try {
            Thread.sleep(3000);
        } catch(Exception e){}

        LockSupport.unpark(t);
    }
}
```

---

Output

```text
Before Park

(3 second pause)

After Park
```

---

## Execution Flow

```mermaid
sequenceDiagram

participant T
participant Main

T->>T: park()

T-->>T: Blocked

Main->>T: unpark()

T-->>T: Continue
```

---

# Amazing Property of LockSupport

With wait/notify:

```java
notify();

wait();
```

Notification lost.

Thread waits forever.

---

With LockSupport:

```java
unpark(thread);

park();
```

Works perfectly.

---

Example:

```java
LockSupport.unpark(thread);

thread.start();
```

Later:

```java
LockSupport.park();
```

Thread immediately continues.

---

# Why?

Because permit is remembered.

```text
Permit = 1
```

until consumed.

---

## Diagram

```mermaid
flowchart LR

unpark --> Permit

Permit --> park

park --> Continue
```

---

# Internal Permit Model

Thread initially:

```text
Permit = 0
```

---

Call:

```java
LockSupport.unpark(t);
```

Now:

```text
Permit = 1
```

---

Call:

```java
LockSupport.park();
```

Consumes permit.

```text
Permit = 0
```

Thread proceeds.

---

# Multiple unpark() Calls

```java
unpark(t);
unpark(t);
unpark(t);
```

Still:

```text
Permit = 1
```

Only one permit allowed.

---

Diagram

```text
0 -> 1

1 -> 1

1 -> 1
```

Not:

```text
0 -> 1 -> 2 -> 3
```

---

# How AQS Uses LockSupport

Suppose:

```java
lock.lock();
```

---

Thread-1 gets lock.

```text
state=1
```

---

Thread-2 arrives.

CAS fails.

Added to queue.

---

Now AQS does:

```java
LockSupport.park();
```

Thread sleeps.

---

Diagram

```mermaid
flowchart TD

Thread

Thread --> Queue

Queue --> park

park --> Sleeping
```

---

# Unlock Flow

Owner thread:

```java
unlock();
```

AQS releases lock.

Finds next waiting thread.

Then:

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

T2->>Queue: Retry Lock
```

---

# park() Can Return Without unpark()

Interview favorite.

Sometimes:

```java
park()
```

returns unexpectedly.

Called:

```text
Spurious Wakeup
```

---

Therefore AQS never does:

```java
park();

continue;
```

Instead:

```java
while(!canProceed()) {
    park();
}
```

---

Example

```java
while(queueHead != me) {

    LockSupport.park();

}
```

Always recheck condition.

---

# parkNanos()

Sleep for limited time.

```java
LockSupport.parkNanos(
        TimeUnit.SECONDS.toNanos(5));
```

---

Equivalent idea:

```text
Wait up to 5 seconds
```

---

# parkUntil()

Sleep until specific timestamp.

```java
LockSupport.parkUntil(
        System.currentTimeMillis()+5000);
```

---

Diagram

```text
Current Time

10:00

parkUntil(10:05)

Wake at 10:05
```

---

# park() vs sleep()

|park()|sleep()|
|---|---|
|Permit based|Time based|
|Uses unpark()|Uses timeout|
|Used by AQS|General delay|
|Can wake immediately|Waits timeout or interrupt|

---

# park() vs wait()

|wait()|park()|
|---|---|
|Needs synchronized|No|
|Needs monitor|No|
|notify() required|unpark()|
|Can lose signal|Permit remembered|

---

# Internal JVM View

Conceptually:

```java
LockSupport.park();
```

eventually reaches JVM code that tells OS:

```text
Suspend this thread
```

---

```java
LockSupport.unpark(thread);
```

tells OS:

```text
Wake this thread
```

---

# How ReentrantLock Uses It

```text
Thread fails CAS
       ↓
Added to AQS Queue
       ↓
park()
       ↓
Sleeping
       ↓
unlock()
       ↓
unpark()
       ↓
Retry CAS
```

---

## Complete Flow

```mermaid
sequenceDiagram

participant T1
participant AQS
participant T2

T1->>AQS: lock()

AQS-->>T1: Owner

T2->>AQS: lock()

AQS->>T2: park()

T1->>AQS: unlock()

AQS->>T2: unpark()

T2->>AQS: CAS Retry

AQS-->>T2: Owner
```

---

# Interview-Ready Answer

**LockSupport is a low-level thread blocking utility used throughout Java concurrency. It provides `park()` and `unpark()` methods that operate using a per-thread permit mechanism. Unlike `wait()`/`notify()`, `unpark()` can be called before `park()`, and the permit is remembered. AQS, ReentrantLock, Semaphore, and many other concurrency utilities use LockSupport internally to efficiently block and wake threads.**

---

# Common & Tricky Interview Questions

### Q1: Can unpark() be called before park()?

✅ Yes.

```java
unpark(thread);

park();
```

Thread won't block.

---

### Q2: Can permits accumulate?

❌ No.

Maximum permit:

```text
1
```

Only.

---

### Q3: Why is LockSupport preferred over wait()/notify()?

- No synchronized block required
    
- No lost notifications
    
- Simpler low-level primitive
    
- Used by AQS
    

---

### Q4: Why does AQS use park/unpark?

Because blocking threads with `park()` consumes almost no CPU, while spinning continuously would waste processor time.

---

## Concurrency Roadmap (Senior-Level)

```text
Thread
   ↓
synchronized
   ↓
volatile
   ↓
CAS
   ↓
AQS
   ↓
LockSupport
   ↓
ReentrantLock
   ↓
ReadWriteLock
   ↓
Semaphore
   ↓
CountDownLatch
   ↓
StampedLock
   ↓
ForkJoinPool
   ↓
CompletableFuture
   ↓
Virtual Threads
```

At this point, the next high-value topic is **ReentrantReadWriteLock**, because it introduces **shared mode vs exclusive mode in AQS**, which is one of the most frequently asked concurrency interview concepts.