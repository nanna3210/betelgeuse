---
notion_page_id: 3f5db6aa-17a8-81ff-b289-d9f8f51c1cbf
---
# Chapter 9 — Why So Many Garbage Collectors?

# Serial GC → Parallel GC → CMS → G1 → ZGC → Shenandoah

Most developers memorize:

```text
Serial GC
Parallel GC
CMS
G1
ZGC
Shenandoah
```

and then forget them after the interview.

Instead, let's understand the **problem each collector was trying to solve**.

Think of GC evolution as a story.

---

# The Original Problem

Imagine it's 1998.

Your Java application has:

```text
Heap = 128 MB
```

which was considered large at that time.

The JVM has one garbage collector.

```text
Serial GC
```

---

# Serial GC

The name tells you everything.

```text
One GC Thread
```

for garbage collection.

---

# How It Works

```text
Application Running

↓

Stop-The-World

↓

One GC Thread Cleans Memory

↓

Application Resumes
```

---

## Visualization

```mermaid
flowchart TD

A[Application Running]

--> B[Stop The World]

--> C[Single GC Thread]

--> D[Resume Application]
```

---

# Example

Suppose:

```text
Heap = 500 MB
```

GC starts.

```text
Application Paused
```

One GC thread cleans memory.

Pause:

```text
500 ms
```

Application resumes.

---

# Why Serial GC Became A Problem

Imagine:

```text
CPU Cores = 16
```

GC uses:

```text
1 Core
```

The other:

```text
15 Cores
```

sit idle.

Huge waste.

---

# Solution: Parallel GC

Engineers thought:

> Why use one GC thread when modern CPUs have many cores?

---

# Parallel GC

Instead of:

```text
1 GC Thread
```

use:

```text
Multiple GC Threads
```

---

## Visualization

```text
Before

GC Thread 1
```

---

```text
After

GC Thread 1

GC Thread 2

GC Thread 3

GC Thread 4
```

working simultaneously.

---

# Example

Suppose:

```text
10 Million Objects
```

Need cleaning.

---

Serial GC:

```text
One Worker

10 Million Objects
```

---

Parallel GC:

```text
Worker1 -> 2.5 Million

Worker2 -> 2.5 Million

Worker3 -> 2.5 Million

Worker4 -> 2.5 Million
```

Much faster.

---

# Did Parallel GC Solve Everything?

No.

Because:

```text
Application Still Pauses
```

---

Timeline:

```text
Application Running

↓

Stop-The-World

↓

Many GC Threads

↓

Resume
```

Pause is shorter.

But still exists.

---

# New Problem

By the early 2000s:

Web applications exploded.

---

Imagine:

```text
Online Banking

E-Commerce

Stock Trading
```

A pause of:

```text
3 Seconds
```

became unacceptable.

---

# Solution: CMS

CMS means:

```text
Concurrent Mark Sweep
```

---

# Idea Behind CMS

Instead of:

```text
Pause Everything
Then Collect
```

CMS tries:

```text
Application Running

+

GC Running
```

at the same time.

---

## Visualization

```mermaid
timeline
    title CMS

    App Running : Processing Requests

    GC Running : Marking Objects

    App Running : Continues

    GC Running : Sweeping Memory
```

---

# Huge Improvement

Instead of:

```text
Pause = 3 Seconds
```

CMS reduced pauses dramatically.

---

# But CMS Had A Problem

Remember:

```text
Mark-Sweep
```

creates:

```text
Fragmentation
```

---

Visualization:

```text
+----+FREE +----+
| A  |     | B  |
+----+-----+----+

FREE

+----+FREE +----+
| C  |     | D  |
+----+-----+----+
```

Lots of free memory.

But scattered.

---

Eventually CMS would struggle to allocate large objects.

This became a serious issue.

---

# Solution: G1 GC

Oracle needed:

```text
Low Pause Times

+

No Severe Fragmentation

+

Large Heaps
```

---

Thus:

# G1 GC

```text
Garbage First
```

was born.

---

# Biggest Innovation

Old collectors viewed heap as:

```text
Young Generation

Old Generation
```

large continuous areas.

---

G1 divides heap into many small regions.

Visualization:

```text
+----+----+----+----+
| R1 | R2 | R3 | R4 |
+----+----+----+----+

+----+----+----+----+
| R5 | R6 | R7 | R8 |
+----+----+----+----+
```

---

# Why Regions Are Powerful

Instead of cleaning:

```text
Entire Heap
```

G1 can choose:

```text
Only Regions With Most Garbage
```

Hence the name:

```text
Garbage First
```

---

# Example

Heap:

```text
Region 1 -> 90% Garbage

Region 2 -> 80% Garbage

Region 3 -> 5% Garbage

Region 4 -> 10% Garbage
```

G1 prioritizes:

```text
Region 1

Region 2
```

first.

---

# Why G1 Became Default

Because it provides:

```text
Good Throughput

Reasonable Pause Times

Large Heap Support
```

without excessive tuning.

---

# Is G1 Perfect?

No.

---

Imagine:

```text
Heap = 1 TB
```

Even G1 can struggle.

---

Modern systems:

```text
Large Financial Systems

AI Platforms

Massive Caches

Huge Databases
```

started using:

```text
Hundreds Of GB
```

of heap.

---

# New Problem

Even a small pause becomes noticeable.

Suppose:

```text
Pause = 200 ms
```

For:

```text
High Frequency Trading
```

that's huge.

---

# Solution: ZGC

Goal:

```text
Pause Time Under 10 ms
```

regardless of heap size.

---

# ZGC Philosophy

Instead of:

```text
Pause

Move Objects

Resume
```

ZGC tries:

```text
Move Objects While Application Runs
```

---

# Visualization

```mermaid
flowchart LR

Application

<--> ZGC

Application

<--> ZGC

Application

<--> ZGC
```

Both operate concurrently.

---

# Amazing Result

Heap:

```text
8 GB
```

Pause:

```text
< 1 ms
```

---

Heap:

```text
500 GB
```

Pause:

```text
Still Around 1 ms
```

---

That's why ZGC became revolutionary.

---

# Shenandoah

Created by:

Red Hat

around the same time.

---

# Goal

Very similar to ZGC.

```text
Extremely Low Pause Times
```

even for very large heaps.

---

# Collector Evolution Timeline

```text
Serial GC
    |
    | Solve Multi-Core Problem
    v
Parallel GC
    |
    | Solve Long Pauses
    v
CMS
    |
    | Solve Fragmentation
    v
G1 GC
    |
    | Solve Large Heap Pauses
    v
ZGC
    |
    v
Shenandoah
```

---

# Real Spring Boot Perspective

Suppose your application:

```text
Heap = 2 GB
Traffic = Medium
```

Use:

```text
G1 GC
```

which is already the default in modern Java.

---

Suppose:

```text
Heap = 64 GB
```

and latency matters.

Consider:

```text
ZGC
```

---

Suppose:

```text
Heap = 500 MB
```

simple internal application.

Even:

```text
Serial GC
```

may be acceptable.

---

# Quick Comparison

|Collector|Main Goal|Pause Time|
|---|---|---|
|Serial|Simplicity|High|
|Parallel|Throughput|Medium|
|CMS|Lower Pause|Lower|
|G1|Balanced Performance|Low|
|ZGC|Ultra Low Pause|Very Low|
|Shenandoah|Ultra Low Pause|Very Low|

---

# Mind Map

```text
Garbage Collectors
│
├── Serial GC
│   └── One GC Thread
│
├── Parallel GC
│   └── Multiple GC Threads
│
├── CMS
│   └── Concurrent Collection
│
├── G1
│   └── Region Based Collection
│
├── ZGC
│   └── Ultra Low Pause
│
└── Shenandoah
    └── Ultra Low Pause
```

---

# Interview Questions

### Why was Parallel GC introduced?

To utilize multiple CPU cores and improve GC throughput.

---

### Why was CMS introduced?

To reduce long Stop-The-World pauses.

---

### What was CMS's biggest problem?

Memory fragmentation.

---

### Why did G1 replace CMS?

Because G1 handles fragmentation better, scales well, and provides more predictable pause times.

---

### Why is ZGC special?

Because pause times remain extremely low even with very large heaps.

---

### Which GC is the default today?

In modern Java versions:

```text
G1 GC
```

is the default collector.

---

# Before We Continue

The next chapter is the most important GC chapter for a Spring Boot developer:

# Chapter 10 — G1 GC Deep Dive

We'll cover:

- Regions
    
- Eden Regions
    
- Survivor Regions
    
- Old Regions
    
- Humongous Objects
    
- Mixed GC
    
- Concurrent Marking
    
- Evacuation
    
- Pause Time Goals
    
- How G1 actually works internally
    

After Chapter 10, you'll understand the GC that runs in most production Java applications today.