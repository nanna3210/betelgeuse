---
notion_page_id: 3f5db6aa-17a8-8132-ba2d-d1f2d47c4eee
---
Excellent question. This is exactly where many developers get confused.

You are asking:

> If ConcurrentHashMap is locking buckets anyway, why introduce CAS in Java 8? Why not just lock the bucket immediately?

Let's first see what happened **before Java 8**.

# Java 7 ConcurrentHashMap

Java 7 used **Segment Locking**.

Imagine 16 buckets.

```text
Buckets

0
1
2
3

4
5
6
7

8
9
10
11

12
13
14
15
```

They were divided into segments.

```text
Segment 0
-----------
0
1
2
3

Segment 1
-----------
4
5
6
7

Segment 2
-----------
8
9
10
11

Segment 3
-----------
12
13
14
15
```

Each segment had a lock.

Suppose bucket 10 is being modified.

```text
Segment 2 LOCKED

8
9
10
11
```

Now another thread wants bucket 8.

Unfortunately:

```text
bucket 8
    ↓
same segment
```

It must wait.

```text
T1 -> bucket 10

T2 -> bucket 8

T2 blocked ❌
```

Even though bucket 8 and bucket 10 are unrelated.

This was good but not perfect.

---

# Java 8 Improvement

Doug Lea redesigned ConcurrentHashMap.

No more segments.

Direct bucket access.

```text
Bucket 10 locked

0
1
2
3
4
5
6
7
8
9

10 ← locked

11
12
13
14
15
```

Now bucket 8 can still work.

```text
T1 -> bucket 10

T2 -> bucket 8

Both run ✔
```

Concurrency increased.

---

# But why CAS?

Let's take an empty bucket.

```text
10 -> null
```

Thread wants:

```java
put(1,"X")
```

Option 1: Lock first.

```java
synchronized(bucket10){
    insert
}
```

Problem:

```text
Acquire lock
Insert
Release lock
```

Locking is not free.

Even when nobody is competing.

---

Imagine a supermarket.

### Lock approach

```text
Need permission
Open gate
Put item
Close gate
```

Even if no one else is there.

Overhead exists.

---

### CAS approach

```text
Shelf empty?

YES

Place item
Done
```

No lock creation.

No lock acquisition.

No lock release.

Much cheaper.

---

# Why is CAS special?

Because CAS is a CPU instruction.

Not a Java lock.

For example:

```text
LOCK CMPXCHG
```

on x86 CPUs.

The CPU itself guarantees:

```text
Check value
+
Update value
```

as one indivisible operation.

No thread scheduling.

No monitor.

No synchronization object.

No context switching.

Very fast.

---

# Example

Empty bucket:

```text
10 -> null
```

Thread T1:

```text
CAS(null , Node(1,X))
```

CPU does:

```text
Is value null?

YES

Replace
```

Done.

A few machine instructions.

---

With synchronized:

```java
synchronized(bucket10){
   bucket10 = node;
}
```

JVM must:

```text
Acquire monitor
Memory barriers
Insert node
Release monitor
```

Much heavier.

---

# Why didn't Java 7 use CAS everywhere?

Because CAS is easy for:

```text
null -> node
```

Single value replacement.

Example:

```text
null
  ↓
node
```

One atomic change.

Perfect for CAS.

---

But suppose:

```text
(1,X)
   |
(2,Y)
```

and you want:

```text
(1,X)
   |
(2,Y)
   |
(3,Z)
```

Now multiple pointers change.

Potential resizing.

Potential tree conversion.

Potential traversal.

CAS becomes difficult.

Locking is simpler and safer.

---

# So what exactly did Java 8 improve?

For the most common case:

```java
put()
```

into an empty bucket.

Java 7:

```text
Acquire segment lock
Insert
Release segment lock
```

Java 8:

```text
CAS Insert
Done
```

No lock.

Faster.

---

# Real-world analogy

Imagine a parking lot.

### Java 7

To park:

```text
Call security
Get permission
Park
Leave
```

Even if parking slot is empty.

---

### Java 8

```text
See empty slot?
Park immediately.
```

Only call security when there's a dispute.

```text
Two cars want same slot
```

Then locking happens.

---

# Interview-ready answer

**Why does Java 8 ConcurrentHashMap use CAS?**

Because most insertions occur into empty buckets. Using a lock for every insertion would introduce unnecessary synchronization overhead. Java 8 uses CAS for the simple case of inserting into an empty bucket, avoiding locks entirely. When collisions occur and the bucket structure must be modified, it falls back to fine-grained bucket-level locking. This reduces contention and improves throughput compared to the Java 7 segmented-lock design.

### One-line memory trick

```text
CAS = Fast path

Lock = Complex path
```

Java 8 tries the fast path first and uses locking only when CAS alone is insufficient.