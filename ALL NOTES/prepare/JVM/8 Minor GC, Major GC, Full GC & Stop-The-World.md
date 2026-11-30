---
notion_page_id: 3f5db6aa-17a8-81f5-8f5e-f172b3faf613
---
# Chapter 8 — Minor GC, Major GC, Full GC & Stop-The-World

This chapter answers one of the most common production questions:

> "My Spring Boot application suddenly became slow for a few seconds. Why?"

In many cases, the answer is:

```text
Garbage Collection Pause
```

To understand that, we first need to understand:

- Minor GC
    
- Major GC
    
- Full GC
    
- Stop-The-World (STW)
    

---

# The Most Common Confusion

Many developers think:

```text
Minor GC
Major GC
Full GC
```

are the same thing.

They are not.

---

# Quick Overview

|GC Type|Works On|
|---|---|
|Minor GC|Young Generation|
|Major GC|Old Generation|
|Full GC|Entire Heap + Related Areas|

Think of it like cleaning a house.

```text
Minor GC
---------
Clean One Room

Major GC
---------
Clean Entire Floor

Full GC
---------
Clean Entire House
```

---

# Let's Revisit Heap Structure

```text
+------------------------------------------------+
|                    Heap                        |
+------------------------------------------------+

+-----------------------------------------------+
| Young Generation                              |
|                                               |
| Eden | Survivor 0 | Survivor 1                |
+-----------------------------------------------+

+-----------------------------------------------+
| Old Generation                                |
+-----------------------------------------------+
```

---

# Minor GC

Minor GC works only on:

```text
Young Generation
```

Specifically:

```text
Eden
Survivor Spaces
```

---

# Example

Suppose your application receives:

```text
1000 Requests
```

Objects created:

```java
RequestDTO
ResponseDTO
ArrayList
StringBuilder
```

Heap:

```text
Young Generation

+----+----+----+----+----+
| A  | B  | C  | D  | E  |
+----+----+----+----+----+
```

Most are temporary.

---

# Minor GC Runs

JVM checks:

```text
Which objects are still reachable?
```

Result:

```text
Alive:
A
C

Dead:
B
D
E
```

---

# After Minor GC

```text
Survivor Space

+----+----+
| A  | C  |
+----+----+
```

Dead objects disappear.

---

# Why Minor GC Is Usually Fast

Because:

```text
Young Generation
```

is relatively small.

Example:

```text
Heap Size = 8 GB

Young Gen = 1 GB

Old Gen = 7 GB
```

Minor GC scans:

```text
1 GB
```

instead of:

```text
8 GB
```

---

# Important Interview Point

Minor GC does NOT clean Old Generation.

---

# Major GC

Now let's move to:

```text
Old Generation
```

---

# Why Old Generation Exists

Some objects survive for a long time.

Examples:

```java
Cache Entries

Spring Beans

Connection Pools

Large In-Memory Data
```

These eventually get promoted.

---

# Visualization

```text
Young Generation
      |
      |
      v

Old Generation
```

---

# Example

```java
ConcurrentHashMap<Long, User> cache;
```

Users remain in cache.

Objects survive many GCs.

Eventually:

```text
Old Generation
```

contains:

```text
User1
User2
User3
User4
...
```

---

# When Major GC Happens

Suppose Old Generation becomes nearly full.

```text
Old Generation

+----+----+----+----+----+
| A  | B  | C  | D  | E  |
+----+----+----+----+----+

95% Full
```

JVM needs space.

Major GC starts.

---

# Major GC Checks

```text
Are these objects still reachable?
```

Example:

```text
Alive:
A
C
D

Dead:
B
E
```

---

# After Major GC

```text
Old Generation

+----+----+----+
| A  | C  | D  |
+----+----+----+
```

Memory reclaimed.

---

# Why Major GC Is Expensive

Old Generation contains:

```text
Long-Lived Objects
```

and usually much more memory.

Example:

```text
Young Gen = 1 GB

Old Gen = 7 GB
```

Scanning 7 GB takes longer.

---

# Full GC

This is the one developers fear.

---

# What Is Full GC?

Full GC cleans:

```text
Young Generation

+

Old Generation

+

Other Related JVM Areas
```

depending on the collector.

---

# Visualization

```text
+--------------------------+
| Young Generation         |
+--------------------------+

+--------------------------+
| Old Generation           |
+--------------------------+

Both Processed
```

---

# Why Full GC Is Dangerous

Because Full GC often causes:

```text
Long Pause Times
```

---

# Real Production Story

Imagine:

```text
E-commerce Application
```

receiving:

```text
5000 Requests/Second
```

Suddenly:

```text
Full GC Starts
```

---

Users experience:

```text
Slow Responses

Timeouts

Latency Spikes
```

because application threads may be paused.

---

# Stop-The-World (STW)

This is one of the most important JVM concepts.

---

# What Is Stop-The-World?

During certain GC phases, JVM pauses application threads.

Think:

```text
Everyone Stop Working

GC Needs To Inspect Memory
```

---

# Visualization

```mermaid
sequenceDiagram

participant User
participant App
participant GC

User->>App: Request

App->>App: Processing

GC->>App: STOP

Note over App: Application Paused

GC->>GC: Memory Cleanup

GC->>App: Resume

App->>User: Response
```

---

# Real Example

Suppose:

```java
@GetMapping("/users")
```

is processing requests.

At the same time:

```text
GC Starts
```

During STW:

```text
Controller Paused

Service Paused

Repository Paused

Worker Threads Paused
```

---

# Important Clarification

The application has NOT crashed.

It is simply paused.

Think:

```text
Movie = Paused

Not Stopped
```

---

# Why Does JVM Pause Threads?

Imagine:

Thread 1:

```java
user.setName("Nanna");
```

Thread 2:

```java
user.setAge(30);
```

GC:

```text
Inspecting user object
```

If threads continue modifying memory during GC:

```text
Heap Changes Constantly
```

GC results become unreliable.

Therefore JVM pauses threads during critical phases.

---

# Timeline Example

```text
0 ms    Request Processing

50 ms   Request Processing

100 ms  Minor GC Starts

105 ms  Minor GC Ends

110 ms  Request Processing Continues
```

Pause:

```text
5 ms
```

Usually unnoticed.

---

# Full GC Example

```text
0 ms    Running

100 ms  Full GC Starts

2500 ms Full GC Ends

2501 ms Application Continues
```

Pause:

```text
2400 ms
```

Users notice this immediately.

---

# Why Modern Collectors Exist

Older collectors often caused:

```text
Long Stop-The-World Pauses
```

Modern collectors try to reduce them.

Examples:

- G1 GC
    
- ZGC
    
- Shenandoah
    

---

# Collector Evolution

```text
Serial GC

      ↓

Parallel GC

      ↓

CMS

      ↓

G1 GC

      ↓

ZGC

      ↓

Shenandoah
```

Goal:

```text
Less Pause Time
```

---

# Real Spring Boot Symptoms

If GC becomes a problem, you may observe:

### Symptom 1

```text
API Response Suddenly Slow
```

---

### Symptom 2

```text
CPU Usage Spikes
```

---

### Symptom 3

```text
Frequent Full GC Logs
```

---

### Symptom 4

```text
OutOfMemoryError
```

even after repeated GC attempts.

---

# Visual Summary

```mermaid
flowchart TD

A[Object Creation]

--> B[Eden]

--> C[Minor GC]

--> D[Survivor]

--> E[Old Generation]

--> F[Major GC]

--> G[Full GC]
```

---

# Mind Map

```text
Garbage Collection
│
├── Minor GC
│   └── Young Generation
│
├── Major GC
│   └── Old Generation
│
├── Full GC
│   └── Entire Heap
│
└── Stop-The-World
     │
     ├── Pause Threads
     └── Cleanup Memory
```

---

# Interview Questions

### What is Minor GC?

A GC that primarily collects objects in the Young Generation.

---

### What is Major GC?

A GC focused on the Old Generation.

---

### What is Full GC?

A collection cycle involving the entire heap and related memory areas, usually more expensive than Minor GC.

---

### What is Stop-The-World?

A period during which application threads are paused so the JVM can perform critical GC work safely.

---

### Why is Minor GC faster than Major GC?

Because it typically processes a much smaller memory region and most young objects die quickly.

---

# One Important Note Before Next Chapter

In modern JVMs (especially G1 GC), the terms:

```text
Minor GC
Major GC
Full GC
```

are not always implemented exactly as described in older collectors.

The concepts are still useful for understanding GC, but modern collectors have more sophisticated phases.

That's why the next chapter is the turning point.

# Chapter 9 — Garbage Collectors Evolution

We'll study:

- Serial GC
    
- Parallel GC
    
- CMS GC
    
- G1 GC
    
- ZGC
    
- Shenandoah
    

and answer:

> Why did Oracle keep inventing new garbage collectors?

Once you understand that evolution, G1 GC and ZGC become much easier to understand.