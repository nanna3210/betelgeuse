---
notion_page_id: 3f5db6aa-17a8-81b7-a6ae-df1d33cb2ae7
---
# Java Concurrency in Real Spring Boot Microservices

You now know the theory:

```text
Thread
Lock
AQS
ThreadPool
CompletableFuture
ConcurrentHashMap
Virtual Threads
```

The next question is:

> Where do these actually appear in real Spring Boot applications?

This is where many interviews focus.

---

# 1. Request Processing in Spring Boot

When a request arrives:

```http
GET /users/101
```

Spring Boot doesn't create a new thread.

A thread from the web server pool handles it.

Example with embedded Apache Tomcat:

```mermaid
flowchart LR

Client --> TomcatThreadPool

TomcatThreadPool --> RequestThread

RequestThread --> Controller

Controller --> Service

Service --> Repository

Repository --> Database
```

---

## Traditional Flow

```java
@GetMapping("/users/{id}")
public User getUser(
        @PathVariable Long id) {

    return service.findUser(id);
}
```

Thread waits for:

```text
Database
Network
Disk
```

during execution.

---

# 2. Thread Pool in Spring

Internally:

```text
Tomcat Worker Threads
```

are basically:

```text
ThreadPoolExecutor
```

---

Imagine:

```text
200 worker threads
```

and

```text
5000 requests
```

Only:

```text
200 run immediately

4800 wait
```

---

# Interview Question

### Why can Spring Boot become slow under heavy load?

Because request threads may become blocked on:

```text
Database
REST calls
File I/O
```

and thread pools become exhausted.

---

# 3. CompletableFuture in Microservices

Suppose:

Order API needs:

```text
User Service
Payment Service
Inventory Service
```

---

## Sequential

```java
User user = userClient.get();

Payment payment = paymentClient.get();

Inventory inventory =
        inventoryClient.get();
```

Time:

```text
1s + 1s + 1s = 3s
```

---

## Parallel

```java
CompletableFuture<User> userFuture =
        CompletableFuture
                .supplyAsync(
                        userClient::get);

CompletableFuture<Payment> paymentFuture =
        CompletableFuture
                .supplyAsync(
                        paymentClient::get);

CompletableFuture<Inventory> inventoryFuture =
        CompletableFuture
                .supplyAsync(
                        inventoryClient::get);
```

---

Wait:

```java
CompletableFuture.allOf(
        userFuture,
        paymentFuture,
        inventoryFuture
).join();
```

---

Diagram

```mermaid
flowchart TD

Request

Request --> UserService

Request --> PaymentService

Request --> InventoryService

UserService --> Response

PaymentService --> Response

InventoryService --> Response
```

Time:

```text
~1 second
```

instead of:

```text
3 seconds
```

---

# 4. Kafka Consumer Example

You worked with Kafka before.

Imagine:

```text
Booking Created Event
```

published.

---

Consumer:

```java
@KafkaListener(
    topics = "booking-topic")
public void consume(
        BookingEvent event) {

    processBooking(event);
}
```

---

Multiple partitions:

```text
Partition 0
Partition 1
Partition 2
```

can be processed concurrently.

---

Diagram

```mermaid
flowchart LR

P0 --> Consumer1

P1 --> Consumer2

P2 --> Consumer3
```

---

# Interview Question

### Why is ConcurrentHashMap commonly used in Kafka consumers?

Because multiple consumer threads may access shared caches simultaneously.

---

# 5. Caching Example

Suppose:

```java
User findUser(Long id)
```

hits DB every time.

Expensive.

---

Use cache:

```java
ConcurrentHashMap<Long, User>
```

---

Bad:

```java
if(cache.get(id)==null){

    cache.put(
        id,
        loadFromDB(id));
}
```

Race condition.

---

Good:

```java
cache.computeIfAbsent(
        id,
        this::loadFromDB);
```

Atomic.

---

# 6. Producer Consumer Pattern

One of the most common patterns.

---

Example:

```text
Order API
```

receives orders.

---

Producer:

```java
queue.put(order);
```

---

Consumer:

```java
queue.take();
```

---

Diagram

```mermaid
flowchart LR

OrderAPI --> BlockingQueue

BlockingQueue --> Worker
```

---

Real examples:

```text
Email Sending
SMS Sending
Invoice Generation
Report Generation
```

---

# 7. Database Connection Pool

Most developers know thread pools.

Many forget:

Database connections are pooled too.

Example:

```text
20 DB Connections
```

using pools such as:

- HikariCP
    

---

Diagram

```mermaid
flowchart LR

Thread1 --> ConnectionPool

Thread2 --> ConnectionPool

Thread3 --> ConnectionPool

ConnectionPool --> Database
```

---

# Interview Question

### Why does increasing Tomcat threads not always improve performance?

Because database connections may become the bottleneck.

Example:

```text
500 Threads

10 DB Connections
```

490 threads will wait.

---

# 8. @Async in Spring

Spring can execute methods asynchronously.

---

Enable:

```java
@EnableAsync
```

---

Method:

```java
@Async
public CompletableFuture<User>
findUser() {

    return CompletableFuture
            .completedFuture(
                    userRepository.find());
}
```

---

Diagram

```mermaid
flowchart LR

Request --> AsyncPool

AsyncPool --> Task
```

---

# 9. Virtual Threads in Spring Boot

Java 21 changed everything.

Enable:

```properties
spring.threads.virtual.enabled=true
```

---

Before:

```text
Request
 ↓
Platform Thread
```

---

Now:

```text
Request
 ↓
Virtual Thread
```

---

Diagram

```mermaid
flowchart LR

Request1 --> VT1

Request2 --> VT2

Request3 --> VT3

VT1 --> CarrierThread

VT2 --> CarrierThread

VT3 --> CarrierThread
```

---

Excellent for:

```text
REST Calls
Database Calls
External APIs
```

---

# 10. Common Concurrency Interview Scenarios

---

## Scenario 1

### Prevent Duplicate Payments

Bad:

```java
if(!exists(paymentId)) {

    savePayment();
}
```

Two requests:

```text
Duplicate Payment
```

---

Solutions:

```text
Unique Constraint
Distributed Lock
Idempotency Key
```

---

## Scenario 2

### Inventory Update

```text
Stock = 1
```

Two users buy simultaneously.

Without synchronization:

```text
Stock = -1
```

Possible.

---

Solutions:

```text
Optimistic Locking
Pessimistic Locking
Atomic Update Query
```

---

## Scenario 3

### Cache Stampede

1000 requests:

```text
Cache Miss
```

All hit DB.

---

Solution:

```java
computeIfAbsent()
```

or distributed caching strategies.

---

# Spring Boot Concurrency Mind Map

```mermaid
mindmap
  root((Spring Concurrency))

    Tomcat Threads

    ThreadPoolExecutor

    CompletableFuture

    Kafka Consumers

    ConcurrentHashMap

    BlockingQueue

    Connection Pool

    Virtual Threads

    Async Processing

    Cache
```

---

# Senior Interview Answer

If someone asks:

> "How is Java concurrency used in real microservices?"

A concise answer:

```text
Thread pools handle requests,
CompletableFuture executes parallel service calls,
ConcurrentHashMap powers thread-safe caching,
BlockingQueue supports producer-consumer workflows,
Kafka consumers process events concurrently,
connection pools manage database access,
and Virtual Threads improve scalability for I/O-heavy workloads.
```

---

# What You Should Master Next (Backend Developer Path)

Since you're a Spring Boot + Microservices developer, the next advanced roadmap would be:

```text
JVM Memory Architecture ✅
Java Concurrency ✅
Garbage Collection
 ↓
Class Loaders
 ↓
JIT Compiler
 ↓
Spring Internals
 ↓
Transactions
 ↓
Kafka Internals
 ↓
Redis Internals
 ↓
Database Locking
 ↓
System Design
 ↓
Microservice Design Patterns
```

Given your backend focus, **Garbage Collection (GC) Internals** is usually the next highest-impact topic after concurrency because it appears frequently in senior Java and Spring Boot interviews and directly affects production performance.