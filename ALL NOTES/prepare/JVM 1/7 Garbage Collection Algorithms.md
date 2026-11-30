---
notion_page_id: 3f5db6aa-17a8-819b-8a48-e1ab0b19ad36
---
# Chapter 7 — Garbage Collection Algorithms

# The Engineering Behind Every Modern GC

Now you know:

1. Objects live in Heap.
    
2. JVM finds live objects using GC Roots.
    
3. Reachability Analysis determines what is alive and dead.
    

The next question is:

> Once JVM knows which objects are garbage, how does it actually clean them?

This chapter answers that question.

---

# Why Do We Need GC Algorithms?

Imagine a heap containing 10 objects.

```text
+----+----+----+----+----+
| A  | B  | C  | D  | E  |
+----+----+----+----+----+

+----+----+----+----+----+
| F  | G  | H  | I  | J  |
+----+----+----+----+----+
```

Suppose GC determines:

```text
Alive:
A C D G I

Dead:
B E F H J
```

Now JVM must reclaim memory.

There are multiple ways to do that.

Each approach has advantages and disadvantages.

---

# The Four Core Algorithms

Modern collectors are built from combinations of these algorithms:

```text
Garbage Collection Algorithms

├── Mark-Sweep
├── Mark-Compact
├── Copying
└── Generational Collection
```

You must understand these before learning G1 GC or ZGC.

---

# Algorithm 1 — Mark-Sweep

This is the simplest GC algorithm.

It works in two phases:

```text
1. Mark
2. Sweep
```

---

# Phase 1 — Mark

JVM starts from GC Roots.

Marks all reachable objects.

Example:

```text
Reachable:

A
C
D
G
I
```

Marked:

```text
A ✓
C ✓
D ✓
G ✓
I ✓
```

---

# Visualization

Before Mark:

```text
+----+----+----+----+----+
| A  | B  | C  | D  | E  |
+----+----+----+----+----+

+----+----+----+----+----+
| F  | G  | H  | I  | J  |
+----+----+----+----+----+
```

After Mark:

```text
+----+----+----+----+----+
|A✓  | B  |C✓  |D✓  | E  |
+----+----+----+----+----+

+----+----+----+----+----+
| F  |G✓  | H  |I✓  | J  |
+----+----+----+----+----+
```

---

# Phase 2 — Sweep

Remove unmarked objects.

```text
B
E
F
H
J
```

become free memory.

Result:

```text
+----+      +----+----+
|A✓  |      |C✓  |D✓  |
+----+      +----+----+

      +----+      +----+
      |G✓  |      |I✓  |
      +----+      +----+
```

---

# The Problem With Mark-Sweep

Look carefully.

```text
+----+      +----+----+
|A✓  |      |C✓  |D✓  |
+----+      +----+----+

      +----+      +----+
      |G✓  |      |I✓  |
      +----+      +----+
```

Free memory exists.

But it is scattered.

This is called:

# Memory Fragmentation

---

# Fragmentation Example

Suppose JVM wants:

```java
new BigObject()
```

requiring:

```text
3 contiguous blocks
```

Available memory:

```text
+----+FREE +----+----+
| A  |     | C  | D  |
+----+-----+----+----+

FREE

+----+FREE +----+
| G  |     | I  |
+----+-----+----+
```

Total free memory:

```text
3 blocks
```

But not contiguous.

Allocation fails.

This is fragmentation.

---

# Mind Map

```text
Mark-Sweep
│
├── Mark Live Objects
├── Remove Dead Objects
│
└── Problem
    │
    └── Fragmentation
```

---

# Algorithm 2 — Mark-Compact

Engineers noticed fragmentation was a huge problem.

So they improved Mark-Sweep.

---

# Phase 1

Mark live objects.

Same as before.

---

# Phase 2

Instead of leaving gaps:

Move all live objects together.

---

# Before Compaction

```text
+----+FREE +----+----+
| A  |     | C  | D  |
+----+-----+----+----+

FREE

+----+FREE +----+
| G  |     | I  |
+----+-----+----+
```

---

# After Compaction

```text
+----+----+----+----+----+
| A  | C  | D  | G  | I  |
+----+----+----+----+----+

FREE FREE FREE FREE FREE
```

---

# Benefit

Now JVM can allocate large objects easily.

---

# Drawback

Moving objects is expensive.

Every reference pointing to moved objects must be updated.

Example:

```text
Employee moved

Address changed

References updated
```

This costs CPU time.

---

# Mind Map

```text
Mark-Compact
│
├── Mark
├── Compact
│
├── No Fragmentation
│
└── Drawback
     │
     └── Object Movement Cost
```

---

# Algorithm 3 — Copying Algorithm

This algorithm is the foundation of Young Generation GC.

And explains why:

```text
Eden
S0
S1
```

exist.

---

# Basic Idea

Instead of cleaning memory:

Copy only live objects.

Ignore garbage.

---

# Memory Layout

```text
From Space

+----+----+----+----+
| A  | B  | C  | D  |
+----+----+----+----+
```

Suppose:

```text
Alive:
A
C

Dead:
B
D
```

---

# Copy Phase

Copy only:

```text
A
C
```

to another area.

---

# Result

```text
To Space

+----+----+
| A  | C  |
+----+----+
```

---

# Then

Entire original space is discarded.

```text
Old Space

FREE FREE FREE FREE
```

---

# Why Is This Fast?

Instead of processing:

```text
A B C D
```

JVM processes only:

```text
A C
```

the surviving objects.

Since most young objects die quickly:

```text
Very efficient
```

---

# This Is Exactly Why Survivor Spaces Exist

Remember:

```text
Young Generation

Eden
S0
S1
```

During Minor GC:

```text
Eden

↓

S0

↓

S1

↓

S0
```

Objects are copied between survivor spaces.

That's the Copying Algorithm in action.

---

# Visualization

```mermaid
flowchart LR

Eden --> S0

S0 --> S1

S1 --> S0

S0 --> OldGen

S1 --> OldGen
```

---

# Why Copying Is Perfect For Young Generation

Because JVM discovered:

> Most objects die young.

Imagine:

```text
1000 Objects Created
```

After GC:

```text
950 Dead

50 Alive
```

Instead of cleaning 1000 objects:

JVM copies only:

```text
50 Objects
```

Huge performance gain.

---

# Algorithm 4 — Generational Collection

This is the biggest breakthrough in JVM history.

---

# Observation

Most objects die quickly.

Few objects live long.

Examples:

### Die Quickly

```java
new String()
new ArrayList()
RequestDTO
ResponseDTO
```

---

### Live Long

```java
Cache Objects

Spring Beans

Singleton Services

Connection Pools
```

---

# JVM Strategy

Separate them.

---

# Heap Structure

```text
+----------------------------------+
| Young Generation                 |
|                                  |
| Eden | S0 | S1                   |
+----------------------------------+

+----------------------------------+
| Old Generation                   |
+----------------------------------+
```

---

# GC Strategy

Young Generation:

```text
Frequent GC

Fast GC

Copying Algorithm
```

---

Old Generation:

```text
Less Frequent GC

More Expensive GC

Mark-Sweep
Mark-Compact
```

---

# Why This Is Brilliant

Without generations:

```text
Every GC scans everything
```

---

With generations:

```text
Most GCs scan only Young Gen
```

which is much smaller.

Huge performance improvement.

---

# Real Spring Boot Example

Request:

```java
@GetMapping("/users")
```

creates:

```java
RequestDTO
ResponseDTO
ArrayList
```

These objects usually:

```text
Created

Used

Dead
```

inside Young Generation.

---

Cache:

```java
ConcurrentHashMap<Long, User>
```

Objects survive for hours.

Eventually promoted to:

```text
Old Generation
```

---

# Which Algorithm Does Modern JVM Use?

Modern collectors combine algorithms.

For example:

|Collector|Young Gen|Old Gen|
|---|---|---|
|Serial GC|Copying|Mark-Compact|
|Parallel GC|Copying|Mark-Compact|
|G1 GC|Copying + Regions|Mark-Compact|
|ZGC|Concurrent Relocation|Advanced Compacting|
|Shenandoah|Concurrent Relocation|Advanced Compacting|

---

# Complete Picture

```mermaid
flowchart TD

A[GC Roots]

--> B[Reachability Analysis]

--> C[Mark Live Objects]

C --> D[Copying]

C --> E[Mark Sweep]

C --> F[Mark Compact]

D --> G[Young Generation]

E --> H[Old Generation]

F --> H
```

---

# Interview Questions

### Why is Mark-Sweep not ideal?

Because it creates memory fragmentation.

---

### What problem does Mark-Compact solve?

It eliminates fragmentation by moving live objects together.

---

### Why is Copying GC fast?

Because it copies only surviving objects.

---

### Why are there two Survivor Spaces?

To support the Copying Algorithm.

---

### Why does JVM use Generational Collection?

Because most objects die young, so it is more efficient to collect young objects frequently.

---

# What Comes Next?

Now we are finally ready for:

# Chapter 8 — Major GC, Full GC & Garbage Collector Types

We'll cover:

- Minor GC
    
- Major GC
    
- Full GC
    
- Stop-The-World
    
- Serial GC
    
- Parallel GC
    
- CMS GC
    
- G1 GC overview
    
- Why applications pause during GC
    

This is where you start understanding real production JVM behavior.