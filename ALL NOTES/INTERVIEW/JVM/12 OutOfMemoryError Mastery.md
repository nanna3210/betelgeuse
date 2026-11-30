---
notion_page_id: 3f5db6aa-17a8-8174-b77a-e3e232838455
---
# Chapter 12 — OutOfMemoryError Mastery

# Why JVM Crashes Even Though It Has Garbage Collection

One of the biggest misconceptions in Java is:

> "Java has Garbage Collection, so it should never run out of memory."

Wrong.

GC is not magic.

If the JVM cannot find enough memory to satisfy an allocation request, it throws:

```java
java.lang.OutOfMemoryError
```

Think of GC as a cleaner.

If your house is full and every room is still occupied, the cleaner cannot create new space.

---

# First Understand The Difference

Many developers confuse:

```java
OutOfMemoryError
```

and

```java
StackOverflowError
```

These are completely different problems.

|Error|Problem|
|---|---|
|OutOfMemoryError|JVM cannot allocate more memory|
|StackOverflowError|Stack ran out of space because too many stack frames were created|

---

# JVM Memory Areas Recap

```text
JVM
│
├── Heap
├── Metaspace
├── Java Stack
├── Native Stack
├── Direct Memory
└── Code Cache
```

Different memory areas can produce different OutOfMemoryErrors.

---

# OOM Type 1 — Java Heap Space

This is the most common one.

---

## Example

```java
List<byte[]> list = new ArrayList<>();

while (true) {
    list.add(new byte[1024 * 1024]);
}
```

---

# What Happens?

Every iteration:

```text
Allocate 1 MB
```

Heap grows:

```text
1 MB
2 MB
3 MB
4 MB
...
```

Eventually:

```text
Heap Full
```

---

# JVM Reaction

```text
Run GC
```

---

GC checks:

```text
Can I free memory?
```

Answer:

```text
No
```

because:

```text
List
 |
 +--> All Arrays
```

still references every array.

---

Result:

```java
java.lang.OutOfMemoryError:
Java heap space
```

---

# Visualization

```mermaid
flowchart TD

List --> Array1

List --> Array2

List --> Array3

List --> Array4

List --> Array5

List --> ArrayN
```

Everything is reachable.

GC cannot help.

---

# Real Spring Boot Example

Bad cache:

```java
Map<Long, User> cache =
        new ConcurrentHashMap<>();
```

Millions of users added.

Nothing removed.

Eventually:

```java
OutOfMemoryError:
Java heap space
```

---

# OOM Type 2 — GC Overhead Limit Exceeded

This one confuses many developers.

---

# Meaning

The JVM says:

> "I am spending almost all my time doing GC and recovering almost no memory."

---

Imagine:

```text
Heap = 4 GB
```

Used:

```text
3.95 GB
```

GC runs:

```text
Frees 5 MB
```

Runs again:

```text
Frees 2 MB
```

Runs again:

```text
Frees 1 MB
```

Runs again:

```text
Frees 0 MB
```

---

JVM notices:

```text
CPU = Busy

GC = Busy

Memory = Still Full
```

---

Result:

```java
OutOfMemoryError:
GC overhead limit exceeded
```

---

# Visualization

```text
GC
 ↓
2 MB freed

GC
 ↓
1 MB freed

GC
 ↓
0 MB freed

GC
 ↓
0 MB freed

OOM
```

---

# Real Meaning

Usually:

```text
Memory Leak
```

or

```text
Heap Too Small
```

---

# OOM Type 3 — Metaspace

Remember:

```text
Heap
```

stores objects.

---

But:

```text
Metaspace
```

stores:

```text
Class Metadata

Method Metadata

Annotations

ClassLoader Information
```

---

# Example

Imagine continuously creating new classes.

Frameworks like:

- Spring
    
- Hibernate
    
- ByteBuddy
    
- CGLIB
    

generate classes dynamically.

---

If classes keep loading and never unloading:

```text
Metaspace
```

fills up.

---

Result:

```java
OutOfMemoryError:
Metaspace
```

---

# Visualization

```text
Metaspace

Class1

Class2

Class3

Class4

...

Class1000000
```

Eventually full.

---

# Real Production Example

ClassLoader leak.

```text
ClassLoader
      |
      v
Loaded Classes
```

ClassLoader never dies.

Classes never unload.

Metaspace grows forever.

---

# OOM Type 4 — Direct Buffer Memory

This one surprises many developers.

---

# What Is Direct Memory?

Normal object:

```java
byte[] data
```

lives in:

```text
Heap
```

---

Direct buffer:

```java
ByteBuffer.allocateDirect(...)
```

lives outside Heap.

---

Visualization

```text
JVM

Heap

Metaspace

Direct Memory
```

---

# Why Use Direct Memory?

Avoid copying data between:

```text
Java

↓

Operating System

↓

Network
```

Useful for:

- Netty
    
- Kafka
    
- High-performance networking
    

---

# Example

```java
while(true){

 ByteBuffer.allocateDirect(
      1024 * 1024);
}
```

Eventually:

```java
OutOfMemoryError:
Direct buffer memory
```

---

# Real Spring Boot Example

Netty applications.

Large file processing.

Streaming systems.

---

# OOM Type 5 — Unable To Create New Native Thread

This is not usually a heap problem.

---

Example

```java
while(true){

 new Thread(() -> {

     while(true){}

 }).start();
}
```

---

JVM keeps creating:

```text
Thread 1

Thread 2

Thread 3

Thread 4
...
```

---

Each thread requires:

```text
Native OS Memory

Stack Memory

Thread Metadata
```

Eventually OS refuses.

---

Result:

```java
OutOfMemoryError:
Unable to create new native thread
```

---

# Visualization

```text
Thread1

Thread2

Thread3

Thread4

...

Thread100000
```

Operating system says:

```text
Enough.
```

---

# Real Production Example

Bad thread creation.

Instead of:

```java
ExecutorService
```

developer does:

```java
new Thread()
```

for every request.

---

# OOM Type 6 — Requested Array Size Exceeds VM Limit

Example:

```java
int[] arr =
    new int[Integer.MAX_VALUE];
```

---

JVM says:

```text
Array Too Large
```

Result:

```java
OutOfMemoryError:
Requested array size exceeds VM limit
```

---

# StackOverflowError

Not technically OOM.

But frequently confused with it.

---

## Example

```java
void test() {

   test();
}
```

---

Stack grows:

```text
test()

test()

test()

test()

test()
```

---

Eventually:

```text
Stack Full
```

Result:

```java
StackOverflowError
```

---

# Difference

Heap OOM:

```text
Cannot Allocate Object
```

---

Stack Overflow:

```text
Too Many Method Calls
```

---

# Real Production Symptoms

## Heap OOM

Before crash:

```text
Heap Usage Rising
```

---

## GC Overhead

Before crash:

```text
CPU High

GC Running Constantly
```

---

## Metaspace

Before crash:

```text
Class Count Rising
```

---

## Native Thread OOM

Before crash:

```text
Thread Count Exploding
```

---

# Diagnosing OOM

Most useful JVM flags:

```bash
-XX:+HeapDumpOnOutOfMemoryError

-XX:HeapDumpPath=/tmp
```

---

When OOM occurs:

```text
Heap Dump Created
```

---

Example

```text
java_pid1234.hprof
```

---

Analyze with:

[Eclipse MAT](https://eclipse.dev/mat/?utm_source=chatgpt.com)

---

# Real Troubleshooting Workflow

Application crashes.

Step 1:

```text
Read Exact OOM Message
```

Example:

```java
OutOfMemoryError:
Java heap space
```

---

Step 2:

Determine memory area.

```text
Heap?

Metaspace?

Direct Memory?

Threads?
```

---

Step 3:

Capture heap dump.

---

Step 4:

Analyze biggest objects.

---

Step 5:

Find GC Root path.

Example:

```text
Static Variable
      |
      v
ArrayList
      |
      v
5 Million Objects
```

Root cause discovered.

---

# Interview Questions

### What causes Java Heap Space OOM?

Heap cannot allocate more objects and GC cannot free enough memory.

---

### What causes GC Overhead Limit Exceeded?

JVM spends most of its time performing GC while recovering very little memory.

---

### What causes Metaspace OOM?

Too many loaded classes or ClassLoader leaks.

---

### What causes Direct Buffer Memory OOM?

Excessive direct memory allocation outside the heap.

---

### What causes Unable To Create New Native Thread?

The JVM or operating system cannot create additional threads.

---

### Difference Between Heap OOM and StackOverflowError?

Heap OOM is object allocation failure. StackOverflowError is caused by excessive stack frame creation.

---

# Mind Map

```text
OutOfMemoryError
│
├── Java Heap Space
├── GC Overhead Limit Exceeded
├── Metaspace
├── Direct Buffer Memory
├── Native Thread OOM
├── Array Size Exceeds Limit
│
└── Diagnostics
     │
     ├── Heap Dump
     ├── MAT
     └── GC Logs
```

---

# Where We Go Next

Now you know:

- Heap
    
- Stack
    
- GC
    
- G1
    
- Memory Leaks
    
- OOM Errors
    

The next chapter is where senior JVM engineers spend a lot of time:

# Chapter 13 — JVM Monitoring & Troubleshooting Tools

We'll learn:

- `jps`
    
- `jcmd`
    
- `jstat`
    
- `jmap`
    
- `jstack`
    
- VisualVM
    
- Java Mission Control (JMC)
    
- Heap Dumps
    
- Thread Dumps
    
- GC Analysis
    

This chapter turns JVM theory into real production debugging skills.