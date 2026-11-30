---
notion_page_id: 3f5db6aa-17a8-818b-8287-d3a08c1e0414
---
# Lock Interface in Java — Complete Developer Guide

Before understanding `ReentrantLock`, first understand the **Lock interface**.

```java
public interface Lock
```

Package:

```java
java.util.concurrent.locks
```

The Lock interface provides **explicit locking** operations.

Think of it as a more powerful version of:

```java
synchronized
```

---

# Why Was Lock Introduced?

Before Java 5:

```java
synchronized (obj) {
    // critical section
}
```

Problems:

❌ Cannot interrupt while waiting

❌ Cannot timeout

❌ Cannot check whether lock is available

❌ Only one condition queue

❌ Lock automatically tied to block scope

To solve these limitations Java introduced:

```java
Lock
Condition
```

---

# Big Picture

```mermaid
classDiagram

class Lock{
<<interface>>
+lock()
+unlock()
+tryLock()
+tryLock(timeout)
+lockInterruptibly()
+newCondition()
}

Lock <|-- ReentrantLock
Lock <|-- ReentrantReadWriteLock.WriteLock
Lock <|-- ReentrantReadWriteLock.ReadLock
```

Most commonly used implementation:

```java
Lock lock = new ReentrantLock();
```

---

# Basic Example

### synchronized

```java
synchronized(obj) {

    updateBalance();

}
```

### Lock

```java
Lock lock = new ReentrantLock();

lock.lock();

try {

    updateBalance();

} finally {

    lock.unlock();

}
```

---

# Why finally?

Suppose:

```java
lock.lock();

int x = 10 / 0;

lock.unlock();
```

Exception occurs.

```java
ArithmeticException
```

Lock never released.

Other threads:

```java
WAIT FOREVER
```

Deadlock-like situation.

Correct:

```java
lock.lock();

try {

    int x = 10 / 0;

} finally {

    lock.unlock();
}
```

---

# Important Methods

---

# 1. lock()

Acquires lock.

If lock already occupied:

```java
thread waits
```

---

### Example

```java
Lock lock = new ReentrantLock();

lock.lock();

try {

    System.out.println(
        "Critical Section");

} finally {

    lock.unlock();
}
```

---

### Diagram

```mermaid
flowchart LR

T1[Thread 1] --> L[Lock]

T2[Thread 2] --> L

L --> T1

T2 --> WAIT
```

---

# 2. unlock()

Releases lock.

```java
lock.unlock();
```

Must be called by owner thread.

---

### Wrong

```java
Thread A locks

Thread B unlocks
```

Result:

```java
IllegalMonitorStateException
```

---

# 3. tryLock()

Attempts to acquire lock immediately.

Returns:

```java
true
```

or

```java
false
```

Never waits.

---

### Example

```java
if(lock.tryLock()) {

    try {

        System.out.println("Got Lock");

    } finally {

        lock.unlock();
    }

} else {

    System.out.println(
        "Lock Busy");
}
```

---

### Real World Example

ATM machine:

```text
If ATM occupied
Don't wait
Try another ATM
```

---

### Diagram

```mermaid
flowchart LR

A[tryLock]

A --> B{Available?}

B -->|Yes| C[Acquire]

B -->|No| D[Return False]
```

---

# 4. tryLock(timeout)

Waits for a specific duration.

---

### Example

```java
if(lock.tryLock(
        5,
        TimeUnit.SECONDS)) {

    try {

        process();

    } finally {

        lock.unlock();
    }

}
```

Meaning:

```text
Wait maximum 5 seconds

If lock available
    acquire

Else
    return false
```

---

### Real Example

Food delivery app:

```text
Try contacting driver
for 10 seconds

No response?

Assign another driver
```

---

# 5. lockInterruptibly()

Allows waiting thread to be interrupted.

This is one of the biggest advantages over synchronized.

---

### Example

```java
lock.lockInterruptibly();

try {

    process();

} finally {

    lock.unlock();
}
```

---

### Scenario

Thread-1:

```java
holds lock
```

Thread-2:

```java
waiting
```

Main Thread:

```java
thread2.interrupt();
```

Result:

```java
InterruptedException
```

Thread-2 exits.

---

### synchronized Problem

```java
synchronized(obj) {
}
```

Waiting thread cannot be interrupted.

Must wait.

---

# 6. newCondition()

Creates a Condition queue.

```java
Condition condition =
        lock.newCondition();
```

Used with:

```java
await()
signal()
signalAll()
```

---

### Example

```java
Lock lock = new ReentrantLock();

Condition foodReady =
        lock.newCondition();
```

---

### Diagram

```mermaid
flowchart LR

Lock --> Condition1
Lock --> Condition2
Lock --> Condition3
```

Multiple waiting queues.

Huge improvement over:

```java
wait()
notify()
```

---

# Internal Structure (Conceptual)

```text
ReentrantLock

 ┌─────────────┐
 │ Owner Thread│
 └──────┬──────┘
        │

 Waiting Queue

 ┌─────┐
 │ T2  │
 ├─────┤
 │ T3  │
 ├─────┤
 │ T4  │
 └─────┘
```

When owner unlocks:

```text
Next waiting thread
gets lock
```

---

# Fair vs Non-Fair Lock

### Non-Fair (Default)

```java
new ReentrantLock()
```

A new thread can jump ahead.

```text
T1 waiting
T2 waiting

T3 arrives

T3 may acquire lock
```

Higher performance.

---

### Fair Lock

```java
new ReentrantLock(true)
```

FIFO ordering.

```text
T1 → T2 → T3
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

# Reentrancy (Most Important)

Same thread can acquire lock multiple times.

```java
lock.lock();

lock.lock();
```

Allowed.

---

### Example

```java
Lock lock = new ReentrantLock();

lock.lock();

try {

    methodA();

} finally {

    lock.unlock();
}
```

```java
void methodA() {

    lock.lock();

    try {

        methodB();

    } finally {

        lock.unlock();
    }
}
```

Same thread acquires lock twice.

No deadlock.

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

Lock released only when count reaches 0.


## What "Internal Count" Means

`ReentrantLock` keeps a **private counter** that tracks **how many times the current thread has acquired the lock**. The lock is **not released** when you call `unlock()` once — it is released **only when the counter drops back to `0`**.

This counter is the `state` field inside AQS (the `AbstractQueuedSynchronizer` that `ReentrantLock` is built on). It starts at `0` and is incremented on every `lock()`, decremented on every `unlock()`.

### The Trace, Step by Step

```text
lock.lock()     →  count = 1     ← lock acquired (thread now owns it)
lock.lock()     →  count = 2     ← same thread re-enters (reentrancy)
unlock()        →  count = 1     ← one hold released, but lock NOT free yet
unlock()        →  count = 0     ← now the lock is fully released
```

| After this call | Count | Who holds the lock? |
|---|---|---|
| `lock()` | 1 | Current thread — lock is **owned** |
| `lock()` | 2 | Same thread — still owned, deeper |
| `unlock()` | 1 | Same thread — **still owned** (not free!) |
| `unlock()` | 0 | **Nobody** — lock is now **free** |

### Why the Lock Is Not Released at Count 1

At `count = 1`, the thread **still holds the lock**. If another thread tried `lock()` at that moment, it would **block** — because the lock is still owned.

Only when `count = 0` does the lock become free, and only then does the waiting thread get a chance to acquire it.

### Why This Exists — Reentrancy

This counter is exactly what makes `ReentrantLock` **reentrant**. Without it, this code would **self-deadlock**:

```java
public void outer() {
    lock.lock();           // count = 1
    try {
        inner();           // calls lock.lock() again
    } finally {
        lock.unlock();     // count = 1 (still held!)
    }
}

public void inner() {
    lock.lock();           // count = 2 — allowed, same thread
    try {
        // work
    } finally {
        lock.unlock();     // count = 1 — still held by outer()
    }
}
```

- `outer()` locks → count 1.
- `inner()` locks again → count 2 (**allowed** because it's the same thread).
- `inner()` unlocks → count 1 (**lock still held** — outer is not done yet).
- `outer()` unlocks → count 0 (**lock finally released**).

If the lock were released at count 1, another thread could enter while `outer()` is still running — breaking mutual exclusion.

### The Rule You Must Never Break

**Every `lock()` must have exactly one matching `unlock()`.** If you lock twice but unlock once, the count stays at 1 forever → the lock is **never released** → **lock leak** → every other thread waiting on it **starves**.

```java
lock.lock();
lock.lock();       // count = 2
try {
    // work
} finally {
    lock.unlock(); // count = 1 — ❌ leaked! never reaches 0
}
```

### How to Inspect the Count

`ReentrantLock.getHoldCount()` returns the current thread's hold count:

```java
lock.lock();
lock.lock();
System.out.println(lock.getHoldCount());   // 2
lock.unlock();
System.out.println(lock.getHoldCount());   // 1
lock.unlock();
System.out.println(lock.getHoldCount());   // 0
```


---

# Lock vs synchronized

|Feature|synchronized|Lock|
|---|---|---|
|Explicit Locking|❌|✅|
|tryLock()|❌|✅|
|Timeout|❌|✅|
|Interruptible|❌|✅|
|Multiple Conditions|❌|✅|
|Fairness|❌|✅|
|Auto Unlock|✅|❌|
|Easier to Use|✅|❌|

---

# Interview Answer

### What is Lock Interface?

The `Lock` interface is an advanced synchronization mechanism introduced in Java 5 that provides explicit lock management and more features than `synchronized`, including timeout-based locking, interruptible locking, fairness policies, and multiple condition variables.

### When should you use Lock instead of synchronized?

Use `Lock` when you need:

- `tryLock()`
    
- Timeout support
    
- Interruptible lock acquisition
    
- Multiple condition queues
    
- Fair locking policy
    

Use `synchronized` for simple mutual exclusion because it is simpler and less error-prone.

---

# Common & Tricky Interview Questions

### Q1. Is ReentrantLock a spin lock?

❌ No.

It uses the JVM's queueing mechanism (built on AQS - AbstractQueuedSynchronizer), not pure CPU spinning.

---

### Q2. Can unlock() be called without lock()?

❌ No.

Throws:

```java
IllegalMonitorStateException
```

---

### Q3. Can multiple threads hold a ReentrantLock?

❌ No.

Only one thread at a time.

---

### Q4. Why is it called ReentrantLock?

Because the same thread can enter (acquire) the lock multiple times without blocking itself.

---

### Q5. Which classes implement Lock?

Common implementations:

- ReentrantLock
    
- ReentrantReadWriteLock (ReadLock and WriteLock)
    
- StampedLock (not directly implementing `Lock` for all modes, but related concurrency utility)
    

Understanding `Lock` deeply makes learning `AQS`, `ReentrantLock`, `ReadWriteLock`, thread pools, and many Java concurrent collections much easier.