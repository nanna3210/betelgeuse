---
notion_page_id: 3f5db6aa-17a8-8110-b641-d194290b31a2
---
Perfect. Let's forget theory for a minute and walk through an actual ConcurrentHashMap.

Assume:

```java
ConcurrentHashMap<Integer,String> map
    = new ConcurrentHashMap<>(16);
```

Internally:

```text
Array (Node[] table)

Index
0   -> null
1   -> null
2   -> null
3   -> null
4   -> null
5   -> null
6   -> null
7   -> null
8   -> null
9   -> null
10  -> null
11  -> null
12  -> null
13  -> null
14  -> null
15  -> null
```

---

# Scenario 1 : Thread-1 inserts (1,"X")

Suppose hash of key 1 gives:

```text
bucket = 10
```

Thread-1 executes:

```java
map.put(1,"X");
```

It reaches:

```text
table[10]
```

Current state:

```text
10 -> null
```

Thread-1 says:

```text
"If bucket is still null,
 insert my node."
```

Internally:

```text
CAS(
    expected = null,
    newNode = (1,X)
)
```

CPU performs atomically:

```text
table[10] == null ?
```

YES

```text
table[10] = (1,X)
```

Result:

```text
10 -> (1,X)
```

No lock.

No synchronized.

No waiting.

---

# Scenario 2 : Thread-1 and Thread-2 arrive together

Initial state:

```text
10 -> null
```

Thread-1:

```java
put(1,"X")
```

Thread-2:

```java
put(2,"Y")
```

Assume both hash to bucket 10.

---

Both try CAS:

```text
T1:
CAS(null , Node(1,X))

T2:
CAS(null , Node(2,Y))
```

Only one can win.

Let's say T1 wins.

After T1:

```text
10 -> (1,X)
```

---

Now T2 executes.

It checks:

```text
table[10] == null ?
```

NO

Current value:

```text
(1,X)
```

CAS fails.

```text
Expected : null
Found    : (1,X)

FAIL
```

---

Now T2 cannot simply overwrite.

Because:

```text
(1,X)
```

is already there.

Now it enters the collision path.

---

# Scenario 3 : Collision occurs

Current state:

```text
10

(1,X)
```

Thread-2 wants:

```java
put(2,"Y");
```

Bucket should become:

```text
10

(1,X)
   |
(2,Y)
```

Now multiple pointers must change.

CAS alone is insufficient.

So ConcurrentHashMap locks ONLY bucket 10.

```text
LOCK bucket 10
```

Internally (simplified):

```java
synchronized(firstNode){
    // modify chain
}
```

State:

```text
Thread-2
    |
    |---- owns bucket 10 lock
```

After insertion:

```text
10

(1,X)
   |
(2,Y)
```

Unlock.

---

# What happens to other buckets?

While bucket 10 is locked:

```text
Bucket 10 -> LOCKED
```

Thread-3 can still do:

```java
put(50,"A")
```

Suppose hash goes to bucket 5.

```text
5 -> null
```

Thread-3 inserts.

No problem.

```text
5 -> (50,A)
```

because bucket 5 is independent.

---

Diagram:

```text
table

0
1
2
3
4
5  -> (50,A)      ← Thread-3 working

6
7
8
9

10 -> (1,X)
        |
      (2,Y)       ← Thread-2 lock

11
12
13
14
15
```

Thread-3 never waits for Thread-2.

This is the entire reason ConcurrentHashMap scales.

---

# Why not use CAS for collision too?

Imagine bucket 10 contains:

```text
(1,X)
```

Two threads arrive.

```text
T2 -> add (2,Y)

T3 -> add (3,Z)
```

Both see:

```text
(1,X)
```

Both try:

```text
(1,X) -> (2,Y)

(1,X) -> (3,Z)
```

Which one should survive?

What if one thread is changing:

```text
next pointer
```

while another thread is changing the same pointer?

The linked list/tree structure can become corrupted.

Therefore:

```text
Structural modification
=
Need Lock
```

---

# Real ConcurrentHashMap Rule

```text
Bucket Empty
      ↓
   Use CAS
      ↓
   No Lock


Bucket Occupied
      ↓
 Collision
      ↓
 Lock That Bucket
      ↓
 Modify List/Tree
      ↓
 Unlock
```

---

# Now let's see get()

Current:

```text
10

(1,X)
   |
(2,Y)
```

Thread-4:

```java
map.get(2);
```

Thread-5:

```java
map.get(1);
```

Thread-6:

```java
map.get(50);
```

All run simultaneously.

No lock.

```text
T4 -> reading

T5 -> reading

T6 -> reading
```

They simply traverse nodes.

```text
10

(1,X)
   |
(2,Y)
```

and return values.

That's why people say:

```text
ConcurrentHashMap

Writes -> CAS + Bucket Locking

Reads  -> Lock Free
```

### The simplest mental model

Think of a 16-apartment building:

```text
Apartment 0
Apartment 1
Apartment 2
...
Apartment 15
```

Each bucket is an apartment.

When an apartment is empty:

```text
Drop package inside
```

(CAS)

No lock.

When apartment already has packages:

```text
Open apartment
Rearrange packages
Close apartment
```

(Bucket Lock)

But only that apartment is locked.

The entire building is never locked. That's the key idea behind ConcurrentHashMap.