---
notion_page_id: 3f5db6aa-17a8-817c-b4d1-ff6df420d0fa
---
# ForkJoinPool & Work-Stealing — The Engine Behind Parallel Streams

This is one of the most elegant pieces of Java concurrency.

When you write:

```java
list.parallelStream()
```

or

```java
CompletableFuture.supplyAsync(...)
```

very often the work eventually runs on:

ForkJoinPool

---

# Why ThreadPoolExecutor Was Not Enough

Suppose you have:

```text
Process 1,000,000 records
```

Using ThreadPoolExecutor:

```text
Task1
Task2
Task3
Task4
```

distributed to workers.

Problem:

```text
Worker-1 busy
Worker-2 idle
Worker-3 idle
Worker-4 idle
```

Some CPUs sit idle.

---

## Real-Life Example

Imagine 4 workers moving boxes.

```text
Worker1 -> 100 boxes
Worker2 -> 2 boxes
Worker3 -> 1 box
Worker4 -> 0 boxes
```

Not balanced.

---

# Solution: Work Stealing

If Worker-4 becomes idle:

```text
Steal work from Worker-1
```

---

Diagram

```mermaid
flowchart LR

W1[Worker1 Queue<br>100 Tasks]

W2[Worker2 Queue<br>2 Tasks]

W3[Worker3 Queue<br>1 Task]

W4[Worker4 Queue<br>Empty]

W1 --> W4
```

This idea is called:

```text
Work Stealing
```

---

# What is ForkJoinPool?

A specialized thread pool for:

```text
Recursive Tasks
Divide & Conquer
Parallel Computation
Work Stealing
```

---

Examples:

- Parallel Streams
    
- Large Array Processing
    
- Sorting Algorithms
    
- Image Processing
    
- Scientific Computation
    

---

# Fork + Join

The name itself explains it.

---

## Fork

Split big task into smaller tasks.

```text
1 Million Records
       ↓
 500K + 500K
```

---

## Join

Combine results.

```text
Result1 + Result2
```

---

Diagram

```mermaid
flowchart TD

BigTask

BigTask --> TaskA

BigTask --> TaskB

TaskA --> ResultA

TaskB --> ResultB

ResultA --> Final

ResultB --> Final
```

---

# Core Idea

Instead of:

```text
One Huge Task
```

Do:

```text
Many Small Tasks
```

that can run simultaneously.

---

# Example: Sum Array

Suppose:

```java
int[] arr = new int[1000000];
```

Need total sum.

---

## Traditional

```java
for(...)
```

One CPU.

---

## ForkJoin

Split:

```text
0-500000
500001-1000000
```

Run on different cores.

---

Diagram

```mermaid
flowchart TD

Array

Array --> LeftHalf

Array --> RightHalf

LeftHalf --> Sum1

RightHalf --> Sum2

Sum1 --> Total

Sum2 --> Total
```

---

# ForkJoinTask

Base abstraction.

Two major subclasses:

```java
RecursiveTask<T>
RecursiveAction
```

---

# RecursiveTask

Returns result.

Example:

```java
class SumTask
    extends RecursiveTask<Long>
```

---

# RecursiveAction

Returns nothing.

Example:

```java
class FileProcessingTask
    extends RecursiveAction
```

---

# RecursiveTask Example

Let's build array sum.

---

## Task

```java
class SumTask
        extends RecursiveTask<Long> {

    private int[] arr;
    private int start;
    private int end;

    SumTask(
            int[] arr,
            int start,
            int end) {

        this.arr = arr;
        this.start = start;
        this.end = end;
    }

    @Override
    protected Long compute() {

        if(end-start <= 1000) {

            long sum = 0;

            for(int i=start;i<end;i++) {
                sum += arr[i];
            }

            return sum;
        }

        int mid =
                (start+end)/2;

        SumTask left =
                new SumTask(
                        arr,
                        start,
                        mid);

        SumTask right =
                new SumTask(
                        arr,
                        mid,
                        end);

        left.fork();

        Long rightResult =
                right.compute();

        Long leftResult =
                left.join();

        return leftResult +
                rightResult;
    }
}
```

---

# Important Methods

## fork()

Schedules task asynchronously.

```java
left.fork();
```

Think:

```text
Execute later
```

---

## compute()

Execute current task.

```java
right.compute();
```

Think:

```text
Do it now
```

---

## join()

Wait for result.

```java
left.join();
```

Think:

```text
Give me result
```

---

# Why fork one side and compute other side?

Interview favorite.

Bad:

```java
left.fork();
right.fork();
```

Current thread becomes idle.

---

Good:

```java
left.fork();

right.compute();

left.join();
```

Current thread stays productive.

---

# Work-Stealing Internals

Every worker has:

```text
Own Deque
(Double Ended Queue)
```

---

Diagram

```text
Worker1

TaskA
TaskB
TaskC
TaskD
```

---

Worker executes from:

```text
TAIL
```

---

Idle worker steals from:

```text
HEAD
```

---

Diagram

```mermaid
flowchart LR

Head --> A

A --> B

B --> C

C --> D

D --> Tail
```

Worker takes:

```text
D
```

---

Thief takes:

```text
A
```

This minimizes contention.

---

# Complete Example

Suppose:

```text
Worker1 Queue

A B C D E F
```

---

Worker1 executes:

```text
F
E
D
```

---

Worker2 idle.

Steals:

```text
A
```

---

Worker3 idle.

Steals:

```text
B
```

---

Diagram

```mermaid
flowchart LR

W1 --> F

W2 --> A

W3 --> B
```

All CPUs busy.

---

# Common Pool

Java maintains:

```java
ForkJoinPool.commonPool()
```

Shared global pool.

---

Used by:

```java
parallelStream()
```

and often:

```java
CompletableFuture.supplyAsync()
```

(without custom executor).

---

# Parallel Stream

Example:

```java
list.parallelStream()
    .map(...)
    .filter(...)
    .toList();
```

Internally:

```text
ForkJoinPool
```

splits work among CPUs.

---

Diagram

```mermaid
flowchart TD

List

List --> Worker1

List --> Worker2

List --> Worker3

List --> Worker4
```

---

# ForkJoinPool vs ThreadPoolExecutor

|Feature|ThreadPoolExecutor|ForkJoinPool|
|---|---|---|
|General Tasks|✅|✅|
|Recursive Tasks|❌|✅|
|Work Stealing|❌|✅|
|Divide & Conquer|❌|✅|
|Parallel Streams|❌|✅|
|Load Balancing|Basic|Excellent|

---

# When to Use ForkJoinPool

Excellent for:

```text
Large Arrays
Matrix Operations
Sorting
Image Processing
Recursive Algorithms
Parallel Streams
```

---

Avoid for:

```text
Database Calls
HTTP Calls
Blocking I/O
```

because workers can become blocked.

---

# Interview-Ready Answer

**ForkJoinPool is a specialized ExecutorService designed for divide-and-conquer algorithms. Tasks recursively split into smaller subtasks using fork(), execute in parallel, and combine results using join(). Each worker thread maintains its own deque, and idle workers steal tasks from other workers to improve CPU utilization. This work-stealing mechanism provides excellent scalability for CPU-intensive workloads.**

---

# Common & Tricky Interview Questions

### What is work stealing?

Idle worker threads steal tasks from busy worker threads' queues to improve load balancing and CPU utilization.

---

### Why does each worker have its own queue?

To reduce contention compared to a single shared queue.

---

### Difference between fork() and join()?

|Method|Purpose|
|---|---|
|fork()|Schedule subtask|
|join()|Wait for result|

---

### Why steal from head but execute from tail?

This reduces contention because the owning worker and stealing worker usually operate on opposite ends of the deque.

---

### What uses ForkJoinPool internally?

- Parallel Streams
    
- RecursiveTask
    
- RecursiveAction
    
- Many CompletableFuture operations (when using the common pool)
    

---

# Next Topic: Virtual Threads (Java 21)

This is currently one of the hottest Java interview topics.

```text
Traditional Thread
       ↓
OS Thread
       ↓
Heavyweight

Virtual Thread
       ↓
JVM Managed
       ↓
Lightweight
       ↓
Millions Possible
```

Understanding Virtual Threads explains why Java's concurrency model changed dramatically in modern versions.