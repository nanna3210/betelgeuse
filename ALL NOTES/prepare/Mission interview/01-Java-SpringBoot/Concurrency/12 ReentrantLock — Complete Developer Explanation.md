---
notion_page_id: 3f5db6aa-17a8-81da-8b61-d465ab5d0602
---
# ReentrantLock — Complete Developer Explanation

When interviewers ask about **ReentrantLock**, they are usually testing:

1. Explicit Locking
    
2. Reentrancy
    
3. Fair vs Unfair Lock
    
4. tryLock()
    
5. lockInterruptibly()
    
6. Internal Working (AQS)
    

---

# What is ReentrantLock?

`ReentrantLock` is an implementation of the Lock interface.

```java
Lock lock = new ReentrantLock();
```

It provides **mutual exclusion**, meaning:

```text
Only one thread can execute
critical section at a time.
```

---

# Why Not Just Use synchronized?

```java
synchronized(account) {
    withdraw();
}
```

Works fine.

But what if you need:

- Try acquiring lock without waiting
    
- Wait only 5 seconds
    
- Interrupt waiting thread
    
- Fair scheduling
    
- Multiple condition queues
    

Impossible with `synchronized`.

That's why Java introduced:

```java
ReentrantLock
```

---

# 1. Explicit Locking

With synchronized:

```java
synchronized(lockObject) {

    updateBalance();

}
```

Lock acquisition and release are automatic.

---

With ReentrantLock:

```java
lock.lock();

try {

    updateBalance();

} finally {

    lock.unlock();

}
```

You manually control lock lifecycle.

---

## Why Explicit Locking?

Imagine:

### synchronized

```text
Automatic Car
```

Easy but less control.

---

### ReentrantLock

```text
Manual Car
```

More work but more control.

---

# Example

## Bank Account

Without lock:

```java
balance = 1000
```

---

Thread-1

```java
withdraw(500)
```

---

Thread-2

```java
withdraw(500)
```

Both read:

```java
1000
```

Both update:

```java
500
```

Final:

```java
500
```

Wrong.

---

Using lock:

```java
lock.lock();

try {

    balance -= amount;

} finally {

    lock.unlock();
}
```

Only one thread enters.

Correct result.

---

## Diagram

```mermaid
sequenceDiagram

participant T1
participant Lock
participant T2

T1->>Lock: lock()

Lock-->>T1: Granted

T2->>Lock: lock()

Lock-->>T2: Wait

T1->>Lock: unlock()

Lock-->>T2: Granted
```

---

# 2. Reentrancy

The word:

```text
Re + Enter
```

means:

```text
Same thread can acquire
same lock multiple times.
```

---

## Example

```java
class Service {

    Lock lock = new ReentrantLock();

    void methodA() {

        lock.lock();

        try {

            methodB();

        } finally {

            lock.unlock();
        }
    }

    void methodB() {

        lock.lock();

        try {

            System.out.println("Inside B");

        } finally {

            lock.unlock();
        }
    }
}
```

---

Thread enters:

```java
methodA()
```

acquires lock.

Then enters:

```java
methodB()
```

and acquires SAME lock again.

Allowed.

---

### Internal Count

```text
lock.lock()
count = 1

lock.lock()
count = 2

unlock()
count = 1

unlock()
count = 0
```

Released only when count reaches 0.

---

## Why Needed?

Without reentrancy:

```text
methodA
  ↓
methodB
```

Thread would deadlock itself.

---

# 3. Fair vs Unfair Lock

This is one of the favorite interview questions.

---

## Unfair Lock (Default)

```java
Lock lock =
    new ReentrantLock();
```

or

```java
new ReentrantLock(false);
```

---

### Scenario

Waiting Queue:

```text
T1 waiting
T2 waiting
```

New thread arrives:

```text
T3
```

Lock becomes free.

---

Possible result:

```text
T3 gets lock
```

even though

```text
T1 waited longer
```

---

### Diagram

```mermaid
flowchart LR

T1 --> Queue
T2 --> Queue

T3 --> Lock

Lock --> T3
```

---

### Why Use It?

Less context switching.

Higher throughput.

Faster.

Therefore default choice.

---

## Fair Lock

```java
Lock lock =
    new ReentrantLock(true);
```

---

FIFO order.

```text
First Come
First Served
```

---

Queue:

```text
T1
T2
T3
```

Lock order:

```text
T1
T2
T3
```

---

### Diagram

```mermaid
flowchart LR

T1 --> Lock
T2 --> Lock
T3 --> Lock

Lock --> T1
Lock --> T2
Lock --> T3
```

---

## Fairness Trade-off

|Fair|Unfair|
|---|---|
|Predictable|Faster|
|No starvation|Possible starvation|
|More context switching|Less context switching|
|Lower throughput|Higher throughput|

---

### Interview

**Which is default?**

```java
new ReentrantLock()
```

Default is:

```text
UNFAIR
```

---

# 4. tryLock()

One of the biggest advantages over synchronized.

---

Normally:

```java
lock.lock();
```

If unavailable:

```text
WAIT FOREVER
```

---

With:

```java
lock.tryLock();
```

Thread never waits.

---

## Example

```java
if(lock.tryLock()) {

    try {

        process();

    } finally {

        lock.unlock();
    }

} else {

    System.out.println(
        "Busy");
}
```

---

## Diagram

```mermaid
flowchart LR

A[tryLock]

A --> B{Lock Free?}

B -->|Yes| C[Acquire Lock]

B -->|No| D[Return False]
```

---

## Real World Example

ATM Machine

```text
ATM occupied?

YES
 ↓
Try another ATM
```

instead of standing forever.

---

# Timed tryLock()

```java
lock.tryLock(
    5,
    TimeUnit.SECONDS
);
```

Meaning:

```text
Wait up to 5 seconds.

If lock available:
   acquire

Else:
   return false
```

---

## Real Example

Food Delivery App

```text
Try Driver for 10 sec

No response?

Assign another driver
```

---

# 5. lockInterruptibly()

This is where ReentrantLock becomes very powerful.

---

Normally:

```java
lock.lock();
```

Thread waits.

Cannot stop waiting.

---

Example:

```java
T1 holds lock
```

```java
T2 waiting
```

---

Now:

```java
T2.interrupt();
```

Nothing happens.

Still waiting.

---

## lockInterruptibly()

```java
lock.lockInterruptibly();
```

Now waiting thread can be interrupted.

---

### Example

```java
try {

    lock.lockInterruptibly();

    try {

        process();

    } finally {

        lock.unlock();
    }

} catch (InterruptedException e) {

    System.out.println(
        "Interrupted");
}
```

---

## Diagram

```mermaid
sequenceDiagram

participant T1
participant Lock
participant T2

T1->>Lock: lock()

T2->>Lock: lockInterruptibly()

Lock-->>T2: Waiting

Main->>T2: interrupt()

T2-->>Main: InterruptedException
```

---

# Real Use Case

Imagine:

```text
Database Migration
```

Thread waiting for lock.

System shutdown starts.

You don't want:

```text
Wait forever
```

You want:

```text
Stop immediately
```

Use:

```java
lockInterruptibly()
```

---

# Summary Diagram

```mermaid
mindmap
  root((ReentrantLock))

    Explicit Locking
      lock
      unlock

    Reentrant
      Same thread
      Multiple acquisitions

    Fair Lock
      FIFO
      Predictable

    Unfair Lock
      Faster
      Default

    tryLock
      No Waiting
      Immediate Result

    tryLock Timeout
      Wait Limited Time

    lockInterruptibly
      Interrupt Waiting Thread
```

# Interview-Ready Answer

**ReentrantLock** is a Java synchronization mechanism that implements the `Lock` interface and provides features beyond `synchronized`, including:

- Explicit lock acquisition and release (`lock()` / `unlock()`)
    
- Reentrant behavior (same thread can acquire the lock multiple times)
    
- Fair and unfair locking policies
    
- Non-blocking lock attempts using `tryLock()`
    
- Timeout-based locking with `tryLock(timeout)`
    
- Interruptible lock acquisition using `lockInterruptibly()`
    
- Support for multiple `Condition` objects
    

It is internally built on **AbstractQueuedSynchronizer (AQS)** and is widely used in high-performance concurrent applications.

---

# Common & Tricky Interview Questions

### Why is ReentrantLock faster than synchronized in many scenarios?

Because it uses optimized queue management (AQS), supports lock barging (unfair mode), and provides advanced lock acquisition strategies.

---

### Can tryLock() cause starvation?

✅ Yes.

A thread repeatedly using `tryLock()` may keep acquiring the lock before waiting threads get a chance.

---

### Does fair lock guarantee strict ordering?

❌ Not 100%.

It guarantees fairness for queued threads, but OS scheduling can still affect execution timing.

---

### What happens if unlock() is called more times than lock()?

```java
lock.unlock();
```

without ownership throws:

```java
IllegalMonitorStateException
```

---

Next, the most important topic after this is **How ReentrantLock works internally using AQS (AbstractQueuedSynchronizer), CAS, state variable, and CLH queue**, which is what senior-level Java interviews often focus on.