---
notion_page_id: 3f5db6aa-17a8-81bc-aebb-e6a1a1a7bee1
---
# StampedLock — Why Java Introduced It

After Java 5, we had `ReentrantLock` and `ReentrantReadWriteLock`. Many developers assumed the locking problem was solved. It was not.

In **read-heavy systems** (roughly 99% reads, 1% writes), even `ReentrantReadWriteLock` adds overhead on every read. Java 8 introduced **`StampedLock`** to address exactly this gap.

---

## The Problem with ReadWriteLock

Consider a cache read by 100 threads:

```java
readLock.lock();
try {
    getData();
} finally {
    readLock.unlock();
}
```

Even a **reader** must:
1. Acquire the read lock
2. Update the lock's internal counters
3. Release the read lock

**Every read still interacts with the synchronization machinery** — even when no writer is active. That bookkeeping is the overhead.

### Real-life analogy

- **ReadWriteLock** is like a library where every reader must **sign the register, read the book, then sign out** — even if no one is modifying the books.
- **StampedLock** lets a reader **glance at the book quickly**; if nobody changed it, they are done. Only if it changed do they take a proper lock.

---

## The Three Modes

```java
StampedLock lock = new StampedLock();
```

| Mode | Method | Sharing |
|---|---|---|
| **Write** | `writeLock()` | Exclusive — one writer |
| **Read** | `readLock()` | Shared — many readers |
| **Optimistic Read** | `tryOptimisticRead()` | **No lock acquired** |

```mermaid
mindmap
  root((StampedLock))
    Write Lock
      Exclusive
    Read Lock
      Shared
    Optimistic Read
      Lock Free
```

---

## Mode 1: Write Lock

Same semantics as the write lock in `ReadWriteLock` — only one writer at a time, and readers are blocked while it is held.

```java
long stamp = lock.writeLock();
try {
    balance += 100;
} finally {
    lock.unlockWrite(stamp);
}
```

**Note:** `writeLock()` returns a **stamp** (a `long`), and you must pass that same stamp to `unlockWrite()`. Unlike `ReentrantLock`, there is no argument-less `unlock()`.

---

## Mode 2: Read Lock

Multiple readers can hold the read lock simultaneously.

```java
long stamp = lock.readLock();
try {
    return balance;
} finally {
    lock.unlockRead(stamp);
}
```

Again, the stamp returned by `readLock()` must be passed to `unlockRead()`.

---

## Mode 3: Optimistic Read — why StampedLock exists

```java
long stamp = lock.tryOptimisticRead();
double currentBalance = balance;
```

**No lock is acquired.** You assume nobody is writing, read the data, and **validate afterward**.

```mermaid
flowchart LR
    Reader --> ReadData
    ReadData --> Validate
    Validate --> Success
```

---

## Why "Stamped"?

Every acquisition method returns a **stamp** — a version-like token.

```java
long stamp = lock.tryOptimisticRead();   // e.g. stamp = 12345
```

Think of the stamp as a **version number** of the data at the moment you read it.

---

## Validation

After reading, check whether a writer changed anything since you obtained the stamp:

```java
if (lock.validate(stamp)) {
    // safe — no writer intervened
}
```

`validate(stamp)` returns `true` if the version has **not** changed since the stamp was issued.

---

## Full Example

```java
long stamp = lock.tryOptimisticRead();

double x = this.x;
double y = this.y;

if (!lock.validate(stamp)) {
    // a writer changed the data — fall back to a real read lock
    stamp = lock.readLock();
    try {
        x = this.x;
        y = this.y;
    } finally {
        lock.unlockRead(stamp);
    }
}
```

### What happened

| Step | Action |
|---|---|
| 1 | Optimistic read — **no lock acquired** |
| 2 | Read `x` and `y` into local variables |
| 3 | **Validate** — did any writer change the data? |
| If **NO** | Done — the values are safe to use |
| If **YES** | Fall back to `readLock()`, re-read, then unlock |

```mermaid
flowchart TD
    Start --> OptimisticRead
    OptimisticRead --> Validate
    Validate -->|Valid| Finish
    Validate -->|Invalid| ReadLock
    ReadLock --> ReRead
    ReRead --> Finish
```

---

## Real Example: Google Maps

Thousands of users reading coordinates (latitude, longitude); updates are rare.

- **Read lock:** every user acquires a lock just to read.
- **Optimistic read:** read immediately, validate later.

Huge performance gain because the common case (no concurrent write) never touches a lock.

---

## Why Is It Faster?

| ReadWriteLock | Optimistic Read |
|---|---|
| Acquire lock | Read |
| Read | Validate |
| Release lock | — |

No lock acquisition → less contention → higher throughput.

---

## Lock Conversion

Another important feature: you can **convert** a read lock into a write lock.

```java
long stamp = lock.readLock();
// later:
long writeStamp = lock.tryConvertToWriteLock(stamp);
```

If successful, **no separate unlock is needed first** — the read lock is upgraded in place.

```mermaid
flowchart LR
    ReadLock --> WriteLock
```

With `ReentrantReadWriteLock`, **read → write upgrade deadlocks**. `StampedLock` supports conversion (though the conversion may fail, in which case you fall back and re-acquire).

---

## Important Limitation: Not Reentrant

This is an interview favorite.

**ReentrantLock:**
```java
lock.lock();
methodA();   // inside: lock.lock(); → works (reentrant)
```

**StampedLock:**
```java
writeLock();
// inside: writeLock(); → DEADLOCK (not reentrant)
```

```mermaid
flowchart LR
    Thread --> WriteLock
    WriteLock --> WriteLock
    WriteLock --> Deadlock
```

**Why not reentrant?** Reentrancy tracking costs memory and CPU. `StampedLock` was designed for **maximum performance**, not convenience.

---

## ReentrantReadWriteLock vs StampedLock

| Feature | RRWL | StampedLock |
|---|---|---|
| Read Lock | ✅ | ✅ |
| Write Lock | ✅ | ✅ |
| Optimistic Read | ❌ | ✅ |
| Reentrant | ✅ | ❌ |
| Read → Write Conversion | ❌ | ✅ |
| Throughput | Good | Better |
| Complexity | Easier | Harder |

---

## Internal Working

`StampedLock` maintains a **version number**.

```
Version = 100
Reader gets stamp = 100
Writer updates data → version becomes 101
validate(100) → false (version changed)
```

```mermaid
flowchart LR
    Version100 --> Reader
    Writer --> Version101
    Reader --> Validate
    Validate --> Invalid
```

---

## Typical Interview Example

```java
class Point {
    private double x, y;
    private final StampedLock lock = new StampedLock();

    public double distance() {
        long stamp = lock.tryOptimisticRead();

        double currentX = x;
        double currentY = y;

        if (!lock.validate(stamp)) {
            stamp = lock.readLock();
            try {
                currentX = x;
                currentY = y;
            } finally {
                lock.unlockRead(stamp);
            }
        }

        return Math.sqrt(currentX * currentX + currentY * currentY);
    }
}
```

---

## When Should You Use It?

**Excellent for** (reads >>> writes):
- Caches
- Location systems
- Stock market data
- Reference data
- Configuration stores

**Avoid when:**
- Complex locking logic
- You need reentrancy
- Simple applications

---

## Interview-Ready Answer

> **StampedLock is a Java 8 synchronization mechanism that provides read locks, write locks, and optimistic reads. Optimistic reads allow threads to read data without acquiring a lock and later validate whether a write occurred during the read. This can significantly improve performance in read-heavy workloads. Unlike ReentrantLock and ReentrantReadWriteLock, StampedLock is not reentrant but supports lock conversion and generally offers higher throughput.**

---

## Common & Tricky Interview Questions

**Why was StampedLock introduced?**
To reduce the overhead of read locks in read-heavy workloads using optimistic reads.

**Is StampedLock reentrant?**
❌ No. One of the most commonly asked questions.

**What is a stamp?**
A version-like token returned by lock acquisition methods, used later for validation or unlocking.

**Can optimistic reads see stale data?**
✅ Yes — that's expected. You must call `lock.validate(stamp)` to verify the read was safe.

**Biggest advantage over ReentrantReadWriteLock?**
Optimistic reads — they can avoid lock acquisition entirely for many reads.

---

## Concurrency Hierarchy

```
synchronized
      ↓
ReentrantLock
      ↓
AQS
      ↓
LockSupport
      ↓
ReentrantReadWriteLock
      ↓
StampedLock
      ↓
Optimistic Read
      ↓
High-Performance Concurrent Systems
```

At this point, you've covered the core locking ecosystem. The next major area in Java concurrency is **Thread Pools → ExecutorService → Future → CompletableFuture** — equally important in modern backend interviews.