---
notion_page_id: 3f5db6aa-17a8-814f-9c8b-f1451953b7d1
---
# BlockingQueue — The Backbone of Producer-Consumer

This is one of the most important classes in Java Concurrency.

Many developers use:

```java
ExecutorService
ThreadPoolExecutor
Kafka Consumers
Message Queues
Producer Consumer
```

without realizing that internally they heavily rely on:

```java
BlockingQueue
```

---

# What Problem Does BlockingQueue Solve?

Suppose we have:

```java
Queue<String> queue = new LinkedList<>();
```

Producer:

```java
queue.add("Order-1");
```

Consumer:

```java
queue.remove();
```

Problem:

### Queue Empty

```java
queue.remove();
```

throws:

```java
NoSuchElementException
```

---

### Queue Full

Producer keeps adding.

Eventually:

```text
Out Of Memory
```

---

### Multiple Threads

```text
Producer Thread
Consumer Thread
```

Race conditions.

---

# Solution

Use:

```java
BlockingQueue
```

Package:

```java
java.util.concurrent
```

---

# Real-Life Example

Imagine a restaurant.

### Producer

Chef cooks food.

### Consumer

Waiter serves food.

### Counter

Food waiting area.

```text
Chef ---> Counter ---> Waiter
```

The counter is:

```text
BlockingQueue
```

---

Diagram

```mermaid
flowchart LR

Producer --> Queue

Queue --> Consumer
```

---

# What Makes It "Blocking"?

Suppose queue is empty.

Consumer calls:

```java
take()
```

Instead of:

```text
Exception
```

Consumer waits.

---

Suppose queue is full.

Producer calls:

```java
put()
```

Instead of:

```text
Failure
```

Producer waits.

---

Diagram

```mermaid
flowchart TD

Consumer --> take()

take() --> QueueEmpty?

QueueEmpty? -->|Yes| WAIT

QueueEmpty? -->|No| Consume
```

---

# Core Methods

## put()

Insert item.

Blocks if full.

```java
queue.put("Pizza");
```

---

## take()

Remove item.

Blocks if empty.

```java
String item = queue.take();
```

---

## offer()

Non-blocking insert.

```java
queue.offer("Pizza");
```

Returns:

```java
true
```

or

```java
false
```

---

## poll()

Non-blocking remove.

```java
queue.poll();
```

Returns:

```java
item
```

or

```java
null
```

---

# Memory Trick

|Method|Full Queue|Empty Queue|
|---|---|---|
|put()|Wait|-|
|take()|-|Wait|
|offer()|false|-|
|poll()|-|null|

---

# Producer Consumer Example

---

## Shared Queue

```java
BlockingQueue<String> queue =
    new ArrayBlockingQueue<>(5);
```

Capacity:

```text
5
```

---

## Producer

```java
class Producer implements Runnable {

    private BlockingQueue<String> queue;

    Producer(BlockingQueue<String> queue) {
        this.queue = queue;
    }

    @Override
    public void run() {

        try {

            for(int i=1;i<=10;i++) {

                String order =
                        "Order-" + i;

                queue.put(order);

                System.out.println(
                        "Produced : " + order);

                Thread.sleep(1000);
            }

        } catch(Exception e) {
        }
    }
}
```

---

## Consumer

```java
class Consumer implements Runnable {

    private BlockingQueue<String> queue;

    Consumer(BlockingQueue<String> queue) {
        this.queue = queue;
    }

    @Override
    public void run() {

        try {

            while(true) {

                String order =
                        queue.take();

                System.out.println(
                        "Consumed : " + order);

                Thread.sleep(2000);
            }

        } catch(Exception e) {
        }
    }
}
```

---

## Main

```java
public static void main(String[] args) {

    BlockingQueue<String> queue =
            new ArrayBlockingQueue<>(5);

    new Thread(
            new Producer(queue))
            .start();

    new Thread(
            new Consumer(queue))
            .start();
}
```

---

# Execution Flow

```mermaid
sequenceDiagram

participant Producer
participant Queue
participant Consumer

Producer->>Queue: put(Order1)

Consumer->>Queue: take()

Queue-->>Consumer: Order1
```

---

# Why BlockingQueue Is Awesome

Without BlockingQueue:

```java
while(queue.isEmpty()) {
}
```

This is called:

```text
Busy Waiting
```

CPU burns continuously.

---

With BlockingQueue:

```java
queue.take();
```

Internally:

```text
Thread Sleeps
```

No CPU waste.

---

# Common Implementations

---

# 1. ArrayBlockingQueue

Most asked in interviews.

```java
BlockingQueue<String> queue =
    new ArrayBlockingQueue<>(10);
```

---

Internal Structure

```text
Fixed Size Array
```

Diagram

```text
+----+----+----+----+----+
| A  | B  | C  | D  | E  |
+----+----+----+----+----+
```

---

Characteristics

✅ Bounded

✅ Memory predictable

✅ Fast

---

❌ Size cannot grow

---

# Internal Locking

Uses:

```java
ReentrantLock
```

and

```java
Condition
```

Internally.

---

Diagram

```mermaid
flowchart LR

Producer --> notFull

Consumer --> notEmpty
```

Remember this?

This is exactly what we studied earlier.

---

# Internal Code (Conceptual)

Producer:

```java
while(queueFull)
    notFull.await();
```

Consumer:

```java
while(queueEmpty)
    notEmpty.await();
```

---

Producer after insert:

```java
notEmpty.signal();
```

---

Consumer after remove:

```java
notFull.signal();
```

---

# 2. LinkedBlockingQueue

Uses:

```text
Linked List
```

instead of array.

---

Diagram

```text
HEAD

A -> B -> C -> D

TAIL
```

---

Example

```java
BlockingQueue<String> queue =
    new LinkedBlockingQueue<>();
```

---

Characteristics

✅ Can be very large

✅ Dynamic growth

---

❌ More memory

❌ Node allocation overhead

---

# Internal Locks

Interesting interview question.

ArrayBlockingQueue:

```text
One Lock
```

---

LinkedBlockingQueue:

```text
Two Locks
```

```java
putLock
takeLock
```

---

Diagram

```mermaid
flowchart LR

Producer --> putLock

Consumer --> takeLock
```

This allows:

```text
Producer and Consumer
work simultaneously
```

better throughput.

---

# 3. PriorityBlockingQueue

Orders elements by priority.

Example:

```java
PriorityBlockingQueue<Integer> queue =
        new PriorityBlockingQueue<>();
```

---

Insert:

```java
queue.put(50);
queue.put(10);
queue.put(30);
```

---

Remove order:

```text
10
30
50
```

not insertion order.

---

# 4. DelayQueue

Tasks become available only after delay.

Used in:

```text
Cache Expiration
Retry Mechanisms
Schedulers
```

---

# 5. SynchronousQueue

Interview favorite.

Capacity:

```text
ZERO
```

---

Diagram

```text
Producer
   |
   |
Consumer
```

No storage.

Direct handoff.

---

Producer:

```java
put()
```

must wait.

---

Consumer:

```java
take()
```

must arrive.

---

Then exchange happens.

---

Diagram

```mermaid
flowchart LR

Producer --> Consumer
```

---

# How ThreadPoolExecutor Uses BlockingQueue

Remember:

```java
newFixedThreadPool(5)
```

Internally:

```java
ThreadPoolExecutor
```

contains:

```java
BlockingQueue<Runnable>
```

---

Diagram

```mermaid
flowchart TD

Task --> BlockingQueue

BlockingQueue --> Worker1

BlockingQueue --> Worker2

BlockingQueue --> Worker3
```

---

Submit:

```java
executor.submit(task);
```

Actually:

```text
Task goes into BlockingQueue
```

Worker threads:

```java
queue.take();
```

and execute.

---

# Interview Answer

### What is BlockingQueue?

A thread-safe queue that blocks producers when the queue is full and blocks consumers when the queue is empty. It is widely used in producer-consumer systems and thread pools.

---

### Difference Between Queue and BlockingQueue

|Queue|BlockingQueue|
|---|---|
|Not necessarily thread-safe|Thread-safe|
|remove() may fail|take() waits|
|add() may fail|put() waits|
|No coordination|Built-in coordination|

---

# Common & Tricky Interview Questions

### Why doesn't take() waste CPU?

Because internally it uses locking and condition waiting, causing the thread to sleep instead of busy waiting.

---

### Which BlockingQueue does FixedThreadPool use?

Internally equivalent to:

```java
new LinkedBlockingQueue<Runnable>()
```

(unbounded queue).

---

### Which queue is used by CachedThreadPool?

```java
SynchronousQueue
```

Interview favorite.

---

### ArrayBlockingQueue vs LinkedBlockingQueue

|ArrayBlockingQueue|LinkedBlockingQueue|
|---|---|
|Fixed size|Dynamic|
|One lock|Two locks|
|Less memory|More memory|
|Faster cache locality|Better concurrency|

---

# Big Concurrency Picture So Far

```text
Thread
   ↓
synchronized
   ↓
volatile
   ↓
CAS
   ↓
AQS
   ↓
LockSupport
   ↓
ReentrantLock
   ↓
Condition
   ↓
BlockingQueue
   ↓
ThreadPoolExecutor
   ↓
ExecutorService
   ↓
CompletableFuture
```

## Next High-Value Topic

The next topic that ties everything together is:

```text
ConcurrentHashMap Internals
```

Because it combines:

- CAS
    
- volatile
    
- synchronized
    
- AQS concepts
    
- Lock striping
    
- Resize algorithms
    

and is one of the most frequently asked senior Java interview topics.