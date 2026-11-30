---
notion_page_id: 3f5db6aa-17a8-818a-b25d-cf58e377b1ca
---
# Chapter 10 — G1 GC Deep Dive

# The Garbage Collector Used By Most Modern Java Applications

If you start a modern Spring Boot application on Java 17, Java 21, or newer versions:

```bash
java -jar booking-service.jar
```

the JVM will typically use:

```text
G1 GC (Garbage First Garbage Collector)
```

by default.

So instead of treating G1 as just another collector, think:

> This is probably the GC running your microservices right now.

---

# Why Oracle Created G1

Let's first understand the problem.

Suppose you have:

```text
Heap = 32 GB
```

With older collectors:

```text
Young Generation

Old Generation
```

were large continuous memory areas.

Visualization:

```text
+----------------------+
| Young Generation     |
+----------------------+

+----------------------+
| Old Generation       |
+----------------------+
```

When GC runs:

```text
Large Area

↓

Large Scan

↓

Long Pause
```

Oracle wanted:

```text
Predictable Pause Times

Large Heap Support

Good Throughput
```

This led to G1.

---

# The Biggest G1 Innovation

Older collectors think:

```text
Heap
│
├── Young Generation
└── Old Generation
```

G1 thinks:

```text
Heap
│
├── Region 1
├── Region 2
├── Region 3
├── Region 4
├── Region 5
└── ...
```

---

# Heap Layout In G1

```text
+----+----+----+----+
| R1 | R2 | R3 | R4 |
+----+----+----+----+

+----+----+----+----+
| R5 | R6 | R7 | R8 |
+----+----+----+----+

+----+----+----+----+
| R9 |R10 |R11 |R12 |
+----+----+----+----+
```

These regions are usually:

```text
1 MB
2 MB
4 MB
8 MB
16 MB
32 MB
```

depending on heap size.

---

# Important Difference

In older collectors:

```text
Young Generation
```

was a fixed area.

In G1:

```text
Young Generation
```

is simply a group of regions.

---

Example:

```text
+----+----+----+----+
| Y  | Y  | Y  | O  |
+----+----+----+----+

+----+----+----+----+
| O  | O  | Y  | O  |
+----+----+----+----+
```

Where:

```text
Y = Young Region

O = Old Region
```

Notice:

Young regions don't need to be adjacent.

---

# Why Regions Are Powerful

Imagine:

```text
Region 1 = 90% Garbage

Region 2 = 85% Garbage

Region 3 = 10% Garbage

Region 4 = 5% Garbage
```

Which region should GC clean first?

Obviously:

```text
Region 1

Region 2
```

because they contain the most garbage.

That's why it's called:

```text
Garbage First
```

---

# Visualization

```mermaid
flowchart TD

Heap --> Region1["90% Garbage"]
Heap --> Region2["85% Garbage"]
Heap --> Region3["10% Garbage"]
Heap --> Region4["5% Garbage"]

Region1 --> CollectFirst
Region2 --> CollectFirst
```

---

# Region Types

A region can play different roles.

```text
Region Types

├── Eden Region
├── Survivor Region
├── Old Region
└── Humongous Region
```

---

# Eden Regions

New objects are created here.

Example:

```java
User user = new User();
```

Object goes into:

```text
Eden Region
```

---

Visualization:

```text
+----+----+----+----+
| E  | E  | E  | O  |
+----+----+----+----+
```

---

# Survivor Regions

Objects surviving a Minor GC move here.

```text
Before GC

Eden
 |
 v
Object
```

After surviving:

```text
Survivor Region
```

---

Visualization:

```text
+----+----+----+----+
| S  | S  | E  | O  |
+----+----+----+----+
```

---

# Old Regions

Long-lived objects eventually move here.

Examples:

```java
Cache Objects

Spring Singleton Beans

Large Shared Data
```

---

Visualization:

```text
+----+----+----+----+
| O  | O  | O  | O  |
+----+----+----+----+
```

---

# Object Lifecycle In G1

Suppose:

```java
User user = new User();
```

Lifecycle:

```mermaid
flowchart LR

A[Eden Region]

--> B[Survivor Region]

--> C[Old Region]

--> D[Collected]
```

Same concept as earlier chapters.

But now regions are involved.

---

# Minor GC In G1

Suppose Eden regions become full.

```text
+----+----+----+
| E  | E  | E  |
+----+----+----+

Full
```

G1 performs:

```text
Young Collection
```

---

Steps:

### Step 1

Find live objects.

### Step 2

Copy survivors.

### Step 3

Discard dead objects.

### Step 4

Free Eden regions.

---

Result:

```text
Before

Eden
A B C D E
```

Alive:

```text
A C
```

After GC:

```text
Survivor
A C
```

---

# Concurrent Marking

This is where G1 becomes interesting.

Remember CMS?

It tried:

```text
Application Running

+

GC Running
```

simultaneously.

G1 does something similar.

---

# Goal

Find:

```text
Which objects in Old Generation are still alive?
```

without pausing the application for a long time.

---

Visualization

```mermaid
sequenceDiagram

participant App
participant G1

App->>App: Processing Requests

G1->>G1: Marking Objects

App->>App: Continues Running

G1->>G1: Continue Marking
```

---

# Mixed GC

One of G1's most important concepts.

---

# Traditional Approach

Minor GC:

```text
Young Generation
```

Major GC:

```text
Old Generation
```

separately.

---

# G1 Approach

After concurrent marking:

G1 knows:

```text
Which old regions contain lots of garbage
```

Now it performs:

```text
Mixed GC
```

---

# What Is Mixed GC?

A collection that processes:

```text
Young Regions

+

Selected Old Regions
```

together.

---

Visualization

```text
Young Regions

+

Old Regions With Lots Of Garbage
```

This is one reason G1 avoids huge Full GCs.

---

# Why Mixed GC Is Smart

Suppose:

```text
Old Region A = 80% Garbage

Old Region B = 90% Garbage

Old Region C = 5% Garbage
```

Cleaning:

```text
A

B
```

gives maximum benefit.

Ignore:

```text
C
```

for now.

---

# Evacuation

This is a very important G1 term.

---

Imagine:

```text
Region

A B C D E
```

Alive:

```text
A C
```

Dead:

```text
B D E
```

Instead of cleaning in place:

G1 copies survivors elsewhere.

---

Visualization

```text
Old Region

A B C D E
```

↓

```text
New Region

A C
```

↓

```text
Old Region Released
```

This movement is called:

```text
Evacuation
```

---

# Why Evacuation Helps

It naturally performs:

```text
Compaction
```

which prevents fragmentation.

---

# Humongous Objects

G1 treats very large objects specially.

---

Example:

```java
byte[] data =
     new byte[20_000_000];
```

Large objects may occupy multiple regions.

---

Visualization

```text
+----+----+----+----+
| H1 | H2 | H3 | H4 |
+----+----+----+----+
```

where:

```text
H = Humongous Region
```

---

# Why Humongous Objects Matter

Too many huge objects can:

```text
Increase GC Pressure

Increase Memory Usage

Reduce Performance
```

---

# Pause Time Goal

One of G1's coolest features.

---

You can tell JVM:

```bash
-XX:MaxGCPauseMillis=200
```

Meaning:

> Try to keep GC pauses around 200 ms.

Notice:

```text
Try
```

not:

```text
Guarantee
```

---

# How G1 Uses This

G1 dynamically decides:

```text
How Many Regions To Collect
```

to meet the pause goal.

---

# Example

If collecting:

```text
50 Regions
```

might exceed:

```text
200 ms
```

G1 may collect:

```text
20 Regions
```

instead.

---

# Real Spring Boot Example

Suppose your booking service has:

```text
Heap = 8 GB
```

and receives:

```text
2000 Requests/Second
```

Every request creates:

```java
RequestDTO

ResponseDTO

ArrayList

Strings
```

Most objects:

```text
Created In Eden Regions

↓

Collected During Young GC
```

---

Cache:

```java
ConcurrentHashMap<Long, Movie>
```

Objects survive.

Eventually:

```text
Old Regions
```

store them.

---

# G1 Lifecycle Summary

```mermaid
flowchart TD

A[Object Created]

--> B[Eden Region]

--> C[Young GC]

--> D[Survivor Region]

--> E[Old Region]

--> F[Concurrent Marking]

--> G[Mixed GC]

--> H[Collected]
```

---

# Why G1 Became Default

Because it provides:

### Good Throughput

Application spends most time doing useful work.

---

### Predictable Pauses

Better user experience.

---

### Large Heap Support

Works well from a few hundred MB to many GB.

---

### Reduced Fragmentation

Evacuation naturally compacts memory.

---

# Mind Map

```text
G1 GC
│
├── Regions
│
├── Eden Regions
├── Survivor Regions
├── Old Regions
│
├── Young GC
├── Concurrent Marking
├── Mixed GC
│
├── Evacuation
│
├── Humongous Objects
│
└── Pause Time Goals
```

---

# Interview Questions

### Why is G1 called Garbage First?

Because it prioritizes regions containing the most garbage.

---

### What is a Region?

A small chunk of heap memory used by G1 instead of large continuous generations.

---

### What is Mixed GC?

A GC cycle that collects Young Regions and selected Old Regions together.

---

### What is Evacuation?

Copying live objects to new regions and releasing old regions.

---

### Why does G1 avoid fragmentation?

Because evacuation naturally compacts memory while moving live objects.

---

### Why did G1 replace CMS?

Because it provides better fragmentation handling, predictable pause times, and scales better for large heaps.

---

# Next Chapter (Very Important)

# Chapter 11 — JVM Memory Leaks

Now that you understand:

- Heap
    
- GC Roots
    
- Reachability
    
- Object Promotion
    
- G1 GC
    

we can finally answer:

> If Java has Garbage Collection, how can memory leaks still happen?

We'll cover:

- Static Collection Leaks
    
- ThreadLocal Leaks
    
- Cache Leaks
    
- Listener Leaks
    
- ClassLoader Leaks
    
- Spring Boot Memory Leaks
    
- Heap Dump Analysis
    

This is one of the most valuable chapters for real production troubleshooting.