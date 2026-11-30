---
notion_page_id: 3f5db6aa-17a8-8193-857b-d4233add3315
---
Absolutely. Since you want to **learn distributed transactions practically using Kafka + Outbox + CDC**, I’d structure it like a small course where we build one realistic system progressively.

# Distributed Transactions — Complete Learning Syllabus

We will use one running example throughout:

> **Order Service → Payment Service → Inventory Service**

A customer places an order. The system needs to coordinate multiple services without using a traditional distributed database transaction.

### Technologies

- Java
    
- Spring Boot
    
- PostgreSQL
    
- Kafka
    
- Kafka Outbox Pattern
    
- CDC with Debezium
    
- Kafka Connect
    
- Docker / Docker Compose
    
- Eventually: Saga Pattern
    
- Eventually: CQRS concepts
    
- Eventually: failure/retry/idempotency
    

---

## Phase 1 — Foundations

### Lecture 1 — What is a Distributed Transaction?

- Local transaction vs distributed transaction
    
- Why distributed transactions are difficult
    
- ACID across multiple services
    
- The classic problem:
    

```text
Order DB
   |
   | transaction
   ↓
Order created

Payment DB
   |
   | transaction
   ↓
Payment created
```

What happens if Order succeeds but Payment fails?

- Partial failure
    
- Network failure
    
- Service crash
    
- Database crash
    
- Kafka failure
    

We'll understand this from first principles.

---

### Lecture 2 — Monolith Transaction vs Microservices

We'll compare:

```text
MONOLITH

Order + Payment + Inventory
          |
       One DB
          |
    @Transactional
```

with:

```text
MICROSERVICES

Order Service → Order DB

Payment Service → Payment DB

Inventory Service → Inventory DB
```

And understand **why `@Transactional` cannot solve the distributed problem**.

---

### Lecture 3 — ACID and Transaction Boundaries

- Atomicity
    
- Consistency
    
- Isolation
    
- Durability
    
- Transaction boundary
    
- Why transaction boundaries normally stop at a database connection
    

---

# Phase 2 — Kafka as the Communication Backbone

### Lecture 4 — Kafka Fundamentals for Distributed Systems

You'll learn Kafka specifically from a distributed-transaction perspective:

- Producer
    
- Consumer
    
- Topic
    
- Partition
    
- Offset
    
- Consumer group
    
- Broker
    
- Replication
    
- Acknowledgement
    
- Delivery semantics
    

---

### Lecture 5 — Kafka Failure Scenarios

We'll deliberately break things:

```text
Order Service
     |
     ↓
   Kafka
     |
     ↓
Payment Service
```

What if:

- Kafka is down?
    
- Producer crashes?
    
- Consumer crashes?
    
- Message is processed but acknowledgement fails?
    
- Same message arrives twice?
    

This lecture is extremely important.

---

### Lecture 6 — Kafka Delivery Semantics

- At-most-once
    
- At-least-once
    
- Exactly-once
    
- Why **exactly-once processing is not the same as exactly-once business behavior**
    
- Idempotency
    

---

# Phase 3 — The Dual-Write Problem

### Lecture 7 — The Dual-Write Problem

This is one of the most important lectures.

Suppose:

```java
@Transactional
public void createOrder(Order order) {

    orderRepository.save(order);

    kafkaTemplate.send("order-created", order);
}
```

Looks simple.

But what if:

```text
DB COMMIT succeeds
        ↓
Kafka SEND fails
```

Now:

```text
Database: Order exists
Kafka:    Event doesn't exist
```

Or the reverse.

We'll understand why this is called the **dual-write problem**.

---

# Phase 4 — Outbox Pattern

### Lecture 8 — Outbox Pattern

We'll introduce:

```text
              ┌──────────────┐
              │ Order Service│
              └──────┬───────┘
                     │
              DB Transaction
                     │
          ┌──────────┴──────────┐
          ↓                     ↓
    orders table          outbox table
```

Both are written in **the same database transaction**.

This is the key idea.

---

### Lecture 9 — Designing an Outbox Table

We'll design something like:

```text
outbox_event
-------------------------
id
aggregate_type
aggregate_id
event_type
payload
created_at
processed
```

We'll discuss:

- Event ID
    
- Aggregate ID
    
- Event type
    
- Payload
    
- Ordering
    
- Indexing
    
- Status
    
- Retention
    

---

### Lecture 10 — Implementing Outbox with Spring Boot

We'll actually write:

```java
@Transactional
public void createOrder(...) {

    Order order = ...
    orderRepository.save(order);

    OutboxEvent event = ...
    outboxRepository.save(event);
}
```

And test transaction rollback.

---

# Phase 5 — CDC + Debezium

### Lecture 11 — Why Polling the Outbox Isn't Ideal

We'll compare:

```text
Application → Outbox DB → Poller → Kafka
```

against:

```text
Application → Outbox DB
                    ↓
                 CDC
                    ↓
                 Kafka
```

---

### Lecture 12 — What is CDC?

CDC = **Change Data Capture**

We'll understand:

```text
PostgreSQL
    ↓
WAL
    ↓
Debezium
    ↓
Kafka Connect
    ↓
Kafka
```

And what actually happens underneath.

---

### Lecture 13 — PostgreSQL WAL

We'll go deeper into:

- WAL
    
- Logical replication
    
- Replication slots
    
- Why Debezium can see database changes
    
- Why CDC doesn't require the application to explicitly call Kafka
    

---

### Lecture 14 — Debezium Architecture

We'll build:

```text
Order Service
     |
     ↓
PostgreSQL
     |
     ↓
    WAL
     |
     ↓
 Debezium
     |
     ↓
Kafka Connect
     |
     ↓
   Kafka
```

---

### Lecture 15 — Implementing CDC

We'll actually configure:

- PostgreSQL
    
- Kafka
    
- Kafka Connect
    
- Debezium connector
    
- Outbox Event Router
    

using Docker Compose.

---

# Phase 6 — Complete Outbox + CDC Architecture

### Lecture 16 — End-to-End Order Flow

We'll build the complete flow:

```text
Client
  |
  ↓
Order Service
  |
  ├──────────────→ orders
  |
  └──────────────→ outbox_event
                       |
                       ↓
                      WAL
                       |
                       ↓
                   Debezium
                       |
                       ↓
                     Kafka
                       |
             ┌─────────┴─────────┐
             ↓                   ↓
       Payment Service     Inventory Service
```

This will be our main project.

---

# Phase 7 — Saga / Distributed Transaction

### Lecture 17 — Why Outbox Doesn't Solve Everything

Important distinction:

> **Outbox solves reliable event publishing.**

It does **not** automatically solve the entire business transaction.

For example:

```text
Order CREATED
      ↓
Payment FAILED
```

Now what?

We need a **Saga**.

---

### Lecture 18 — Saga Pattern

We'll learn:

```text
Create Order
     ↓
Reserve Inventory
     ↓
Process Payment
     ↓
Confirm Order
```

And compensating transactions:

```text
Payment Failed
     ↓
Release Inventory
     ↓
Cancel Order
```

---

### Lecture 19 — Choreography Saga

```text
Order Service
     ↓
OrderCreated
     ↓
Inventory Service
     ↓
InventoryReserved
     ↓
Payment Service
     ↓
PaymentCompleted
```

No central orchestrator.

---

### Lecture 20 — Orchestration Saga

We'll compare that with:

```text
             Saga Orchestrator
              /      |       \
             ↓       ↓        ↓
          Order   Inventory  Payment
```

And discuss when orchestration is better.

---

# Phase 8 — Reliability

### Lecture 21 — Idempotency

What happens if:

```text
PaymentCompleted
PaymentCompleted
PaymentCompleted
```

arrives three times?

We'll design idempotent consumers.

---

### Lecture 22 — Retry & Dead Letter Topics

We'll implement:

```text
Kafka
  ↓
Consumer
  ↓
Failure
  ↓
Retry
  ↓
Retry
  ↓
DLT
```

---

### Lecture 23 — Ordering

We'll understand:

- Kafka partition ordering
    
- Customer/order-based partition keys
    
- Why global ordering is difficult
    
- Ordering guarantees in distributed systems
    

---

### Lecture 24 — Failure Scenarios

We'll intentionally kill:

- Order service
    
- Payment service
    
- Kafka
    
- PostgreSQL
    
- Debezium
    
- Kafka Connect
    

and see whether the architecture recovers correctly.

---

# Phase 9 — Advanced Concepts

### Lecture 25 — Transactional Kafka Producer

- Kafka transactions
    
- `transactional.id`
    
- Exactly-once semantics
    
- Kafka-to-Kafka transactions
    

---

### Lecture 26 — Outbox vs Kafka Transactions

Very important interview topic:

```text
Outbox Pattern
       vs
Kafka Transactions
       vs
Distributed Transactions / 2PC
```

---

### Lecture 27 — 2PC / XA Transactions

We'll understand:

```text
Coordinator
   |
   ├── DB 1
   |
   └── DB 2
```

and why modern microservices often prefer **Saga + Outbox + CDC** instead.

---

### Lecture 28 — CQRS + Event-Driven Architecture

We'll connect this with:

```text
Command
   ↓
Write Model
   ↓
Event
   ↓
Kafka
   ↓
Read Model
```

---

### Lecture 29 — Temporal vs Kafka/Saga

Since you've also been learning Temporal, we'll compare:

```text
Kafka + Outbox + CDC + Saga
```

with:

```text
Temporal Workflow
```

and understand when each is appropriate.

---

# Phase 10 — Final Project

### Lecture 30 — Production-Style Distributed Order System

We'll build:

```text
                       ┌───────────────┐
                       │ API Gateway   │
                       └───────┬───────┘
                               ↓
                       ┌───────────────┐
                       │ Order Service │
                       └───────┬───────┘
                               ↓
                         PostgreSQL
                          /        \
                         /          \
                    orders       outbox
                                    |
                                    ↓
                                   WAL
                                    |
                                    ↓
                                Debezium
                                    |
                                    ↓
                                  Kafka
                         ┌──────────┼──────────┐
                         ↓          ↓          ↓
                      Payment   Inventory   Notification
                       Service    Service      Service
                         │          │
                         ↓          ↓
                       DB           DB
```

Then we'll introduce **Saga**, retries, idempotency, DLT, monitoring and failure recovery.

---

# 🚀 Lecture 1 — What Exactly Is a Distributed Transaction?

Let's start from the most fundamental question.

## 1. First understand a normal transaction

Suppose we have a banking application.

```text
Account A
   ↓
- ₹100

Account B
   ↓
+ ₹100
```

We want both operations to happen together.

```text
BEGIN TRANSACTION

Debit A ₹100
Credit B ₹100

COMMIT
```

If something fails:

```text
BEGIN

Debit A ₹100
Credit B ₹100  ← FAILED

ROLLBACK
```

The database can roll everything back.

That's a **local transaction**.

---

# 2. Now imagine microservices

Suppose we split the system:

```text
             ┌─────────────────┐
             │   Order Service │
             │                 │
             │   Order DB      │
             └─────────────────┘

             ┌─────────────────┐
             │ Payment Service │
             │                 │
             │   Payment DB    │
             └─────────────────┘

             ┌─────────────────┐
             │Inventory Service│
             │                 │
             │  Inventory DB   │
             └─────────────────┘
```

Each service owns its own database.

Now customer places an order.

We need:

```text
1. Create Order
2. Reserve Inventory
3. Take Payment
4. Confirm Order
```

These are **four different operations potentially involving different databases/services**.

---

# 3. The problem

Imagine:

```text
Order Service
      ↓
Order DB
      ↓
COMMIT SUCCESS
```

Then:

```text
Payment Service
      ↓
Payment DB
      ↓
FAILURE
```

Our system is now:

```text
Order = CREATED
Payment = FAILED
```

But what should happen to the order?

We cannot simply do:

```java
orderRepository.rollback();
```

because the Order Service's database transaction has already finished.

And even worse, the Order Service doesn't own the Payment database.

---

# 4. Why `@Transactional` doesn't solve it

You may have seen:

```java
@Transactional
public void createOrder() {

    orderRepository.save(order);

    paymentService.processPayment();
}
```

It looks like everything is inside one transaction.

But in a microservice architecture:

```text
Order Service
     |
     | HTTP
     ↓
Payment Service
```

The transaction doesn't magically travel through HTTP.

The Order Service has:

```text
Order DB
```

The Payment Service has:

```text
Payment DB
```

These are separate transaction managers and separate databases.

Therefore:

> **Spring's `@Transactional` normally provides local transaction management, not a transaction spanning independent microservices.**

This distinction is extremely important.

---

# 5. The distributed transaction problem

We can represent the problem as:

```text
             Distributed Operation
                     |
          ┌──────────┼──────────┐
          ↓          ↓          ↓
      Order DB   Payment DB  Inventory DB
```

We want:

```text
ALL SUCCESS
     ↓
COMMIT EVERYTHING
```

or:

```text
ANY FAILURE
     ↓
UNDO EVERYTHING
```

That sounds simple.

But distributed systems make this extremely difficult.

---

# 6. Why is it difficult?

Imagine:

```text
Order Service
     |
     ↓
Order DB
     |
     ↓
COMMIT
     |
     ↓
Payment Service
```

Immediately after Order commits:

```text
Payment Service crashes
```

Now:

```text
Order DB      → SUCCESS
Payment DB    → UNKNOWN
```

The system doesn't have a simple database rollback mechanism across both databases.

---

# 7. Network failures make it worse

Suppose Payment Service responds:

```text
Payment SUCCESS
```

But the response never reaches Order Service because:

```text
Payment Service
      |
      X
      | network failure
      ↓
Order Service
```

Order Service sees:

```text
TIMEOUT
```

What actually happened?

Possibility A:

```text
Payment never happened
```

Possibility B:

```text
Payment succeeded
but response was lost
```

The caller cannot necessarily distinguish the two.

This is one of the fundamental problems in distributed systems.

---

# 8. Enter Kafka

Instead of tightly coupling services through synchronous calls:

```text
Order
  ↓
Payment
  ↓
Inventory
```

we can use Kafka:

```text
                 Kafka
                   │
        ┌──────────┼──────────┐
        ↓          ↓          ↓
     Payment   Inventory   Notification
```

For example:

```text
Order Service
     |
     ↓
OrderCreated event
     |
     ↓
    Kafka
     |
     ├────────→ Payment Service
     |
     └────────→ Inventory Service
```

This gives us asynchronous communication.

But...

**Kafka introduces another problem.**

---

# 9. The Dual-Write Problem

Suppose we write:

```java
@Transactional
public void createOrder(Order order) {

    orderRepository.save(order);

    kafkaTemplate.send(
        "order-created",
        order
    );
}
```

We are trying to do two things:

```text
1. Write to database
2. Publish Kafka event
```

These are two different systems.

Imagine:

```text
orderRepository.save()
        ↓
     SUCCESS
        ↓
Kafka send()
        ↓
     FAILURE
```

Now:

```text
Database
──────────────
Order exists


Kafka
──────────────
OrderCreated doesn't exist
```

The database says:

> Order was created.

Kafka says:

> I never heard about it.

This is called the **dual-write problem**.

---

# 10. The Outbox Pattern

This is where our main architecture begins.

Instead of:

```text
Application
   |
   ├──→ Database
   |
   └──→ Kafka
```

we do:

```text
Application
     |
     ↓
Database Transaction
     |
     ├──────────────┐
     ↓              ↓
 Orders         Outbox
 Table           Table
                    |
                    ↓
                   CDC
                    |
                    ↓
                  Kafka
```

Now the application performs:

```text
BEGIN TRANSACTION

INSERT INTO orders ...

INSERT INTO outbox_event ...

COMMIT
```

Both happen inside the **same database transaction**.

---

# 11. Why is this better?

Suppose:

```text
INSERT order
     ↓
SUCCESS

INSERT outbox
     ↓
SUCCESS

COMMIT
     ↓
SUCCESS
```

Then the database contains:

```text
orders
-----------------
order-101
CREATED


outbox_event
-----------------
event-501
OrderCreated
order-101
```

CDC can later detect the outbox record and publish it to Kafka.

So:

```text
Order DB
   ↓
Outbox
   ↓
CDC
   ↓
Kafka
```

The application doesn't need to perform two independent writes.

---

# 12. But notice something important

**Outbox does NOT make the entire distributed business operation atomic.**

This is a very important distinction.

Outbox solves:

> **"How do I reliably publish an event after changing my database?"**

Saga solves:

> **"How do I coordinate a business transaction across multiple services?"**

So eventually our architecture becomes:

```text
                Order Service
                     |
                     ↓
              PostgreSQL
              /         \
             /           \
        orders         outbox
                         |
                         ↓
                        CDC
                         |
                         ↓
                       Kafka
                         |
             ┌───────────┴───────────┐
             ↓                       ↓
      Payment Service         Inventory Service
             |                       |
             ↓                       ↓
       Payment DB             Inventory DB
```

And then Saga coordinates what happens when something fails.

---

# 13. The learning path from here

Keep these three concepts separate in your mind:

|Concept|Main Problem It Solves|
|---|---|
|**Kafka**|Reliable asynchronous communication|
|**Outbox**|Database + event dual-write problem|
|**CDC/Debezium**|Reliably moves DB changes into Kafka|
|**Saga**|Coordinates distributed business transactions|
|**Idempotency**|Handles duplicate messages|
|**Retry/DLT**|Handles transient/permanent failures|

The architecture we'll eventually build is:

```text
                ┌─────────────────┐
                │  Order Service  │
                └────────┬────────┘
                         ↓
                   ┌───────────┐
                   │ PostgreSQL│
                   └─────┬─────┘
                         │
                  ┌──────┴──────┐
                  ↓             ↓
               orders         outbox
                                │
                                ↓
                               WAL
                                │
                                ↓
                           Debezium CDC
                                │
                                ↓
                              Kafka
                         ┌──────┼──────┐
                         ↓      ↓      ↓
                     Payment Inventory Notification
```

**Next lecture:** we'll go deeper into **Lecture 2 — Local Transaction vs Distributed Transaction**, using a concrete **Order → Payment → Inventory** example and showing exactly where `@Transactional` stops working.