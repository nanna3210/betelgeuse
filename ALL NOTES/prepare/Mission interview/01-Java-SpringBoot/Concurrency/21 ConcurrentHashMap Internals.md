---
notion_page_id: 3f5db6aa-17a8-816b-925a-d9324fe68c41
---
# ConcurrentHashMap Internals — One of the Most Important Java Interview Topics

If there is **one collection every backend developer should master**, it's:

ConcurrentHashMap

---

# Why Not Use HashMap?

Suppose:

```java
Map<Integer, String> map =
        new HashMap<>();
```

Multiple threads:

```java
Thread-1 -> put()
Thread-2 -> put()
Thread-3 -> get()
```

Problem:

```text
Race Conditions
Data Corruption
Infinite Loops (old JDKs)
Lost Updates
```

HashMap is:

```text
NOT THREAD SAFE
```

---

# Why Not Use Hashtable?

Java already had:

```java
Hashtable
```

---

Internally:

```java
public synchronized V put(...)
```

Every operation:

```text
One Big Lock
```

---

Diagram

```mermaid
flowchart LR

T1 --> Lock

T2 --> Lock

T3 --> Lock

T4 --> Lock
```

Only one thread at a time.

Terrible scalability.

---

# ConcurrentHashMap Goal

Need:

```text
Thread Safety
+
High Concurrency
+
Good Performance
```

---

# Evolution

## Java 7

Used:

```text
Segment Locks
```

Diagram:

```text
Segment 1
Segment 2
Segment 3
Segment 4
```

Each segment had its own lock.

---

## Java 8+

Completely redesigned.

Uses:

```text
CAS
+
synchronized (small scope)
+
volatile
```

No segments.

Most interviews today mean **Java 8+ ConcurrentHashMap**.

---

# Internal Structure

Looks similar to HashMap.

```java
Node<K,V>[] table;
```

Diagram:

```text
Index

0 -> Node
1 -> Node
2 -> Node -> Node
3 -> Node
4 -> Node -> Node
```

---

# Node Structure

Simplified:

```java
static class Node<K,V> {

    final int hash;

    final K key;

    volatile V value;

    volatile Node<K,V> next;
}
```

Notice:

```java
volatile
```

Used heavily.

---

# Why volatile?

Suppose:

```java
map.put("A",100);
```

Thread-1 updates value.

---

Thread-2 immediately sees:

```java
100
```

because:

```java
volatile V value;
```

guarantees visibility.

---

# put() Operation

Let's understand step by step.

---

# Scenario

```java
map.put(1,"A");
```

---

Hash calculated:

```java
hash(key)
```

Suppose:

```text
Bucket 10
```

---

Table:

```text
Bucket 10 = EMPTY
```

---

# Java Uses CAS

Instead of:

```java
table[10] = newNode;
```

Java does:

```text
CAS(null,newNode)
```

---

Why?

Imagine:

```text
T1 inserting
T2 inserting
```

same bucket.

Without CAS:

```text
Both succeed
```

Corruption.

---

With CAS:

```text
Only one wins.
```

---

Diagram

```mermaid
sequenceDiagram

participant T1
participant Bucket

T1->>Bucket: CAS(null,node)

Bucket-->>T1: Success
```

---

Thread-2

```mermaid
sequenceDiagram

participant T2
participant Bucket

T2->>Bucket: CAS(null,node)

Bucket-->>T2: Fail
```

---

# What If Bucket Already Contains Data?

Suppose:

```text
Bucket 10

Node1
```

New insertion arrives.

Now CAS isn't enough.

Need linked-list modification.

---

Java locks only that bucket.

```java
synchronized(firstNode)
```

---

Important:

```text
NOT whole map
```

Only:

```text
That bucket
```

---

Diagram

```mermaid
flowchart LR

Bucket1 --> Free

Bucket2 --> Locked

Bucket3 --> Free

Bucket4 --> Free
```

Only one bucket locked.

---

# Why synchronized Returned?

Interview favorite.

Many developers think:

```text
ConcurrentHashMap
=
No synchronized
```

Wrong.

Java 8 uses:

```java
synchronized
```

but only on individual buckets.

Very small lock scope.

---

# get() Operation

Best part.

Normally:

```java
map.get(key);
```

No lock required.

---

Why?

Because:

```java
volatile
```

guarantees visibility.

Reads are mostly:

```text
LOCK FREE
```

---

Diagram

```mermaid
flowchart LR

Thread --> Bucket

Bucket --> Value
```

No synchronization.

---

# Collision Handling

Just like HashMap.

---

Before threshold:

```text
Linked List
```

```text
A -> B -> C
```

---

Diagram

```text
Bucket 5

A
 ↓
B
 ↓
C
```

---

# Treeification

If bucket becomes large:

```text
8+ nodes
```

Linked list becomes:

```text
Red Black Tree
```

---

Diagram

```text
       B
      / \
     A   D
        /
       C
```

---

Reason:

Linked List

```text
O(n)
```

---

Tree

```text
O(log n)
```

---

Interview Question:

### When does ConcurrentHashMap treeify?

Generally:

```text
Bucket size >= 8
AND
Table size >= 64
```

---

# Resize Operation

Suppose:

```text
Capacity = 16
```

Now:

```text
Load Factor exceeded
```

Need resize.

---

HashMap:

```text
One thread resizes
```

---

ConcurrentHashMap:

```text
Multiple threads can help resize
```

Huge optimization.

---

Diagram

```mermaid
flowchart LR

Thread1 --> Resize

Thread2 --> HelpResize

Thread3 --> HelpResize
```

---

# Size Calculation Problem

Interview favorite.

Suppose:

```java
map.size();
```

while 100 threads modify map.

---

Exact counting is expensive.

ConcurrentHashMap uses techniques similar to:

```java
LongAdder
```

internally.

---

This reduces contention.

---

# Why LongAdder?

Imagine:

```text
100 threads
```

all updating:

```java
AtomicLong.incrementAndGet();
```

---

Single variable:

```text
Heavy contention
```

---

LongAdder uses:

```text
Multiple Counters
```

Diagram:

```text
Counter1
Counter2
Counter3
Counter4
```

Final size:

```text
Sum all counters
```

Much faster.

---

# computeIfAbsent()

Interview favorite for caching.

---

Bad

```java
if(map.get(key)==null){

    map.put(key,load());
}
```

Race condition.

---

Good

```java
map.computeIfAbsent(
        key,
        k -> load()
);
```

Atomic.

---

Real Example

```java
User user =
    cache.computeIfAbsent(
        id,
        this::loadUserFromDB
    );
```

Perfect cache loading pattern.

---

# Internal Flow Summary

```mermaid
flowchart TD

Put --> Bucket

Bucket --> Empty?

Empty? -->|Yes| CAS

Empty? -->|No| BucketLock

BucketLock --> Insert

Insert --> Treeify?

Treeify? -->|Yes| RedBlackTree

Treeify? -->|No| Done
```

---

# ConcurrentHashMap vs Hashtable

|Feature|Hashtable|ConcurrentHashMap|
|---|---|---|
|Thread Safe|✅|✅|
|Whole Map Lock|✅|❌|
|Bucket Locking|❌|✅|
|CAS|❌|✅|
|Lock-Free Reads|❌|✅|
|Scalability|Poor|Excellent|

---

# ConcurrentHashMap vs HashMap

|Feature|HashMap|ConcurrentHashMap|
|---|---|---|
|Thread Safe|❌|✅|
|Null Key|✅|❌|
|Null Value|✅|❌|
|Concurrent Reads|Unsafe|Safe|
|Concurrent Writes|Unsafe|Safe|

---

# Why Null Keys/Values Not Allowed?

Interview favorite.

---

Imagine:

```java
map.get("A")
```

returns:

```java
null
```

Question:

```text
Key absent?
OR
Value actually null?
```

Cannot know.

In concurrent environments this ambiguity is dangerous.

Therefore:

```text
No null keys
No null values
```

---

# Interview-Ready Answer

**ConcurrentHashMap is a highly scalable thread-safe map implementation. In Java 8+, it uses CAS for inserting into empty buckets, synchronized blocks for bucket-level updates, volatile fields for visibility, lock-free reads, and treeification for heavily contended buckets. It provides significantly better concurrency than Hashtable because it avoids locking the entire map and instead synchronizes only the affected bucket when necessary.**

---

# Common & Tricky Interview Questions

### Is ConcurrentHashMap completely lock-free?

❌ No.

Reads are mostly lock-free.

Writes may use:

```java
synchronized(bucket)
```

---

### Why is get() usually faster than put()?

Because get() generally doesn't acquire locks.

---

### Does ConcurrentHashMap use ReentrantLock?

❌ Not in Java 8+.

Uses:

```java
CAS
+
synchronized
```

---

### Can ConcurrentHashMap store null?

❌ No.

Neither key nor value.

---

### What is the biggest improvement in Java 8?

Removal of segment-based locking and adoption of CAS + bucket-level synchronization.

---

# Senior-Level Concurrency Roadmap

```text
Thread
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
Virtual Threads (Java 21)
```

The next topic I would strongly recommend is **ForkJoinPool and Work-Stealing**, because it explains how Parallel Streams and many high-performance Java tasks execute under the hood.