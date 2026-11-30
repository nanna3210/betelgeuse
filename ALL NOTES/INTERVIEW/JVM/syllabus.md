---
notion_page_id: 3f5db6aa-17a8-8109-a6ce-cf6c525291bc
---
Nanna, since you're a Spring Boot developer and already understand Java collections, concurrency, HashMap internals, CAS, caching, Kafka, and microservices, don't learn JVM as an academic topic. Learn it from the perspective of **"why applications become slow, throw OutOfMemoryError, leak memory, pause due to GC, or consume too much CPU."**

# JVM Memory Architecture Mastery Roadmap

## Phase 1: JVM Fundamentals

### Module 1: JVM, JRE, JDK

- What is JVM?
    
- What is JRE?
    
- What is JDK?
    
- Java execution flow
    
- Source Code → Bytecode → JVM
    
- Class Loader
    
- Execution Engine
    
- Native Method Interface (JNI)
    

### Diagram

```text
Java Source
    |
    v
 javac
    |
    v
Bytecode (.class)
    |
    v
+----------------+
|      JVM       |
+----------------+
       |
       v
Machine Code
```

---

## Phase 2: Complete JVM Memory Architecture

### Module 2: JVM Runtime Memory Areas

Learn every memory area in detail:

### Heap Memory

- Young Generation
    
- Eden Space
    
- Survivor S0
    
- Survivor S1
    
- Old Generation
    

### Non Heap Memory

- Metaspace
    
- Code Cache
    
- Direct Memory
    

### Thread Specific Memory

- Java Stack
    
- Stack Frames
    
- Local Variables
    
- Operand Stack
    
- Program Counter Register
    
- Native Method Stack
    

### Master Diagram

```text
+--------------------------------------------------+
|                    JVM                           |
+--------------------------------------------------+

   Thread 1                Thread 2

+-------------+       +-------------+
| PC Register |       | PC Register |
+-------------+       +-------------+

+-------------+       +-------------+
| Java Stack  |       | Java Stack  |
+-------------+       +-------------+

+-------------+       +-------------+
| Native Stack|       | Native Stack|
+-------------+       +-------------+

----------------------------------------------------

                Shared Memory

+-----------------------------------------------+
|                  HEAP                         |
|                                               |
| +---------+ +---------+ +---------+          |
| |  Eden   | |Survivor0| |Survivor1|          |
| +---------+ +---------+ +---------+          |
|                                               |
| +---------------------------------------+    |
| |           Old Generation              |    |
| +---------------------------------------+    |
+-----------------------------------------------+

+-----------------------------------------------+
|                Metaspace                      |
+-----------------------------------------------+

+-----------------------------------------------+
|                Code Cache                     |
+-----------------------------------------------+
```

---

# Phase 3: Stack Memory Deep Dive

### Module 3

- Method Call Lifecycle
    
- Stack Frame Creation
    
- Local Variables
    
- Operand Stack
    
- Return Address
    

### Topics

- Why recursion causes StackOverflowError
    
- Why local variables are thread-safe
    
- Stack frame structure
    

### Practical

```java
main()
   |
   ---> methodA()
             |
             ---> methodB()
```

Visualize frame creation and destruction.

---

# Phase 4: Heap Memory Deep Dive

### Module 4

### Object Creation Lifecycle

```java
Employee emp = new Employee();
```

Learn:

- Where reference is stored
    
- Where object is stored
    
- Object header
    
- Object metadata
    
- Object alignment
    
- Compressed OOPS
    

### Topics

- Reference Types
    
- Strong References
    
- Soft References
    
- Weak References
    
- Phantom References
    

---

# Phase 5: Class Loading Architecture

### Module 5

### Class Loader Hierarchy

```text
Bootstrap ClassLoader
         |
Extension/Platform ClassLoader
         |
Application ClassLoader
         |
Custom ClassLoader
```

Topics:

- Parent Delegation Model
    
- Dynamic Class Loading
    
- Lazy Loading
    
- Class Unloading
    

Practical:

```java
Class.forName()
```

---

# Phase 6: Garbage Collection Foundations

### Module 6

### Why GC Exists

Without GC:

```c
malloc()
free()
```

Problems:

- Memory leak
    
- Dangling pointer
    
- Double free
    

Java Solution:

```java
new Employee()
```

GC cleans unreachable objects.

---

# Phase 7: Reachability Analysis

### Module 7

Topics:

- GC Roots
    
- Reachability Graph
    
- Strong Reachability
    

Diagram:

```text
GC Root
   |
   v
 Object A
   |
   v
 Object B
   |
   v
 Object C
```

Remove A:

```text
GC Root

Object A -> B -> C
```

Entire chain becomes garbage.

---

# Phase 8: Young Generation GC

### Module 8

### Minor GC

Learn:

- Eden
    
- Survivor Spaces
    
- Object Aging
    

Diagram

```text
Before GC

Eden:
A B C D E

S0:
-

S1:
-
```

After GC

```text
Eden:
-

S0:
A C D
```

Topics:

- Copying Algorithm
    
- Promotion Threshold
    
- Age Counter
    

---

# Phase 9: Old Generation GC

### Module 9

Learn:

- Promotion
    
- Long Living Objects
    
- Major GC
    

Diagram

```text
Young Gen
    |
Promotion
    v

Old Gen
```

Topics:

- Fragmentation
    
- Compaction
    
- Allocation Failure
    

---

# Phase 10: Garbage Collection Algorithms

### Module 10

#### Mark-Sweep

```text
1. Mark
2. Sweep
```

#### Mark-Compact

```text
1. Mark
2. Compact
```

#### Copying Algorithm

```text
From Space
     |
Copy
     v
To Space
```

#### Generational Collection

Understand why JVM uses generations.

---

# Phase 11: Modern Garbage Collectors

### Module 11

### Serial GC

### Parallel GC

### CMS GC (Historical)

### G1 GC

### ZGC

### Shenandoah

Comparison Table:

|GC|Pause Time|Throughput|Memory|
|---|---|---|---|
|Serial|High|Medium|Low|
|Parallel|Medium|High|Medium|
|G1|Low|High|Medium|
|ZGC|Very Low|High|High|
|Shenandoah|Very Low|High|High|

---

# Phase 12: G1 GC Mastery

### Module 12

This is the most important for Spring Boot developers.

Topics:

- Regions
    
- Humongous Objects
    
- Mixed GC
    
- Concurrent Marking
    
- Evacuation
    

Diagram

```text
+----+----+----+----+
| R1 | R2 | R3 | R4 |
+----+----+----+----+

Heap Regions
```

---

# Phase 13: ZGC Deep Dive

### Module 13

Topics:

- Colored Pointers
    
- Concurrent Relocation
    
- Load Barriers
    

Why:

```text
Pause Time < 1ms
```

even for hundreds of GB heap.

---

# Phase 14: Memory Leaks in Java

### Module 14

Most important for interviews.

Examples:

### Static Collection Leak

```java
static List<Employee> employees
```

### ThreadLocal Leak

### Cache Leak

### Listener Leak

### Connection Leak

### ClassLoader Leak

### Lambda Capture Leak

---

# Phase 15: OutOfMemoryError Mastery

### Module 15

Learn every OOM.

```text
Java Heap Space
GC Overhead Limit Exceeded
Metaspace
Direct Buffer Memory
Unable To Create New Native Thread
StackOverflowError
```

For each:

- Why it happens
    
- Diagram
    
- Reproduction code
    
- Fix
    

---

# Phase 16: JVM Monitoring Tools

### Module 16

### jps

### jstat

### jmap

### jstack

### jcmd

### VisualVM

### Java Mission Control (JMC)

### Eclipse MAT

Practical:

```bash
jmap -dump
```

Analyze heap dump.

---

# Phase 17: JVM Tuning

### Module 17

Heap Sizing

```bash
-Xms
-Xmx
```

Metaspace

```bash
-XX:MaxMetaspaceSize
```

GC Tuning

```bash
-XX:+UseG1GC
```

Pause Time Goals

```bash
-XX:MaxGCPauseMillis=200
```

---

# Phase 18: Production JVM Troubleshooting

### Module 18

Real Scenarios

#### Spring Boot Memory Leak

#### Kafka Consumer Memory Issue

#### Redis Cache Explosion

#### Thread Leak

#### High CPU

#### GC Pause Problem

#### Container Memory Limits

#### Kubernetes JVM Tuning

---

# Phase 19: Interview Mastery

### Common Questions

- Difference between Heap and Stack?
    
- Why local variables are thread-safe?
    
- Why String Pool is in Heap?
    
- Why Metaspace replaced PermGen?
    
- Minor GC vs Major GC?
    
- Full GC vs Minor GC?
    
- How G1 works?
    
- How ZGC works?
    
- What causes memory leak in Java?
    
- What causes OutOfMemoryError?
    
- How to analyze heap dump?
    
- Why JVM uses generations?
    

---

# Final Outcome

After completing this roadmap, you should be able to:

✅ Explain every JVM memory region from memory  
✅ Draw JVM architecture on a whiteboard  
✅ Debug OutOfMemoryError in production  
✅ Analyze heap dumps using MAT  
✅ Tune G1 GC confidently  
✅ Understand ZGC and modern collectors  
✅ Diagnose Spring Boot memory leaks  
✅ Answer 95% of JVM interview questions  
✅ Troubleshoot JVM issues in microservices and Kubernetes

For you specifically, I'd recommend we go in this order:

**JVM Architecture → Stack → Heap → Object Lifecycle → Class Loading → GC Roots → Young GC → Old GC → GC Algorithms → G1 → Memory Leaks → OOM Errors → JVM Tools → Tuning → Production Troubleshooting**

That sequence builds the intuition needed to understand _why_ the JVM is designed the way it is.
Perfect. If the goal is **true JVM mastery**, then diagrams should not be an afterthought—they should be the primary learning method.

For your learning style (you usually understand concepts better through detailed examples, flow diagrams, real-world scenarios, and interview discussions), I would expand the roadmap into a **Visual JVM Mastery Program**.

---

# JVM Mastery Program (Visual Edition)

Every topic we cover will contain:

✅ Theory  
✅ Mermaid Diagrams  
✅ Mind Maps  
✅ Memory Layout Diagrams  
✅ Object Movement Diagrams  
✅ GC Animation-Style Diagrams  
✅ Real Production Examples  
✅ Spring Boot Examples  
✅ Interview Questions  
✅ Troubleshooting Scenarios  
✅ JVM Commands  
✅ Hands-on Labs

---

# Level 1 — JVM Foundations

## Mind Map

```text
JVM
│
├── Class Loader
│
├── Runtime Data Areas
│   ├── Heap
│   ├── Stack
│   ├── Metaspace
│   ├── PC Register
│   └── Native Stack
│
├── Execution Engine
│
├── Garbage Collector
│
└── JIT Compiler
```

---

## Mermaid

```mermaid
flowchart TD

A[Java Source Code] --> B[javac]
B --> C[Bytecode .class]

C --> D[JVM]

D --> E[Class Loader]

E --> F[Runtime Memory]

F --> G[Execution Engine]

G --> H[JIT Compiler]

H --> I[Machine Code]
```

---

# Level 2 — JVM Memory Architecture

This is where JVM truly starts.

---

## Ultimate JVM Memory Diagram

```text
+-------------------------------------------------------+
|                      JVM                              |
+-------------------------------------------------------+

          THREAD 1                    THREAD 2

      +-------------+            +-------------+
      | PC Register |            | PC Register |
      +-------------+            +-------------+

      +-------------+            +-------------+
      | Java Stack  |            | Java Stack  |
      +-------------+            +-------------+

      +-------------+            +-------------+
      | Native Stack|            | Native Stack|
      +-------------+            +-------------+

---------------------------------------------------------

                 SHARED MEMORY

+-------------------------------------------------------+
|                        HEAP                           |
|                                                       |
|  +---------+ +---------+ +---------+                 |
|  |  Eden   | |   S0    | |   S1    |                 |
|  +---------+ +---------+ +---------+                 |
|                                                       |
|  +---------------------------------------------+     |
|  |             Old Generation                  |     |
|  +---------------------------------------------+     |
+-------------------------------------------------------+

+-------------------------------------------------------+
|                    Metaspace                          |
+-------------------------------------------------------+

+-------------------------------------------------------+
|                    Code Cache                         |
+-------------------------------------------------------+
```

---

## Mind Map

```text
JVM Memory
│
├── Thread Private
│   ├── Stack
│   ├── PC Register
│   └── Native Stack
│
└── Shared
    ├── Heap
    ├── Metaspace
    └── Code Cache
```

---

# Level 3 — Stack Deep Dive

Most developers know Stack exists.

Few know what is actually inside.

---

## Stack Frame Diagram

```text
main()

+---------------------+
| Stack Frame         |
|---------------------|
| local variables     |
| operand stack       |
| return address      |
+---------------------+

       |
       v

methodA()

+---------------------+
| Stack Frame         |
|---------------------|
| local variables     |
| operand stack       |
| return address      |
+---------------------+

       |
       v

methodB()

+---------------------+
| Stack Frame         |
|---------------------|
| local variables     |
| operand stack       |
| return address      |
+---------------------+
```

---

## Mermaid

```mermaid
sequenceDiagram

participant Main
participant MethodA
participant MethodB

Main->>MethodA: call

MethodA->>MethodB: call

MethodB-->>MethodA: return

MethodA-->>Main: return
```

---

# Level 4 — Heap Deep Dive

This is where most interview questions come from.

---

## Object Creation Flow

```java
Employee emp = new Employee();
```

---

### Memory Layout

```text
Stack

emp
 |
 |
 v

Heap

+--------------------+
| Employee Object    |
|--------------------|
| id = 1             |
| name = Nanna       |
+--------------------+
```

---

## Mermaid

```mermaid
flowchart LR

A[Reference Variable emp]
--> B[Employee Object]

B --> C[id=1]

B --> D[name=Nanna]
```

---

# Level 5 — Object Lifecycle

Most people don't know what happens after:

```java
new Employee();
```

We'll learn:

```text
Object Created
      |
      v
Eden
      |
Minor GC
      |
      v
Survivor
      |
Minor GC
      |
      v
Old Generation
      |
Major GC
      |
      v
Removed
```

---

# Level 6 — Garbage Collection

The most important section.

---

## GC Mind Map

```text
Garbage Collection
│
├── GC Roots
│
├── Reachability Analysis
│
├── Minor GC
│
├── Major GC
│
├── Full GC
│
├── G1
│
├── ZGC
│
└── Shenandoah
```

---

# Level 7 — GC Roots

The foundation of all garbage collection.

---

## Reachability Diagram

```text
GC Root
  |
  v

Object A
  |
  v

Object B
  |
  v

Object C
```

---

After reference removal:

```text
GC Root

Object A -> Object B -> Object C
```

Entire chain becomes collectible.

---

## Mermaid

```mermaid
flowchart TD

Root[GC Root]

Root --> A

A --> B

B --> C
```

---

# Level 8 — Minor GC Animation

We will literally track objects moving.

---

### Before GC

```text
Eden

A B C D E
```

### After GC

```text
Survivor S0

A C D
```

### Next GC

```text
Survivor S1

A C
```

### Promotion

```text
Old Generation

A
```

You will visually see objects traveling through memory.

---

# Level 9 — G1 GC Mastery

Most Spring Boot applications today use:

```text
G1GC
```

---

## Heap Region Diagram

```text
+----+----+----+----+
| R1 | R2 | R3 | R4 |
+----+----+----+----+

+----+----+----+----+
| R5 | R6 | R7 | R8 |
+----+----+----+----+
```

---

## Mermaid

```mermaid
flowchart LR

A[Eden Regions]

A --> B[Survivor Regions]

B --> C[Old Regions]

C --> D[Mixed GC]
```

---

# Level 10 — OutOfMemoryError Lab

We'll intentionally create:

```java
while(true){
   list.add(new byte[1024*1024]);
}
```

Then analyze:

```bash
jmap
jcmd
jstack
```

and open heap dumps.

---

# Level 11 — Production Troubleshooting

Real scenarios:

### Spring Boot Memory Leak

```text
Request
   |
   v
Cache
   |
Never Evicted
   |
Heap Growth
   |
Full GC
   |
OOM
```

---

### Kafka Consumer Leak

```text
Kafka Poll
      |
Messages Stored
      |
Never Released
      |
Heap Explosion
```

---

# Level 12 — JVM Internals (Advanced)

Very few developers reach this level.

Topics:

- Object Header
    
- Mark Word
    
- Klass Pointer
    
- Compressed OOPs
    
- Escape Analysis
    
- TLAB
    
- Off Heap Memory
    
- Direct Buffers
    
- Safepoints
    
- Biased Locking
    
- Lock Inflation
    
- JIT Compilation
    
- C1 Compiler
    
- C2 Compiler
    

---

# Final Deliverable

By the end, you'll be able to draw from memory:

```text
JVM
├── Class Loader
├── Heap
│   ├── Eden
│   ├── Survivor
│   └── Old Gen
├── Stack
├── Metaspace
├── JIT
├── GC Roots
├── Minor GC
├── Major GC
├── G1 GC
├── ZGC
├── Memory Leak
├── Heap Dump Analysis
└── JVM Tuning
```

And for every chapter, I'll include:

- Mermaid diagrams
    
- ASCII memory diagrams
    
- Mind maps
    
- Real Spring Boot examples
    
- JVM commands
    
- Heap dump screenshots/concepts
    
- Interview-ready answers
    
- Common mistakes
    
- Production troubleshooting cases
    

This will be much closer to a JVM architect's understanding than a typical Java developer's overview.