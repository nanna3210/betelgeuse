---
notion_page_id: 3f5db6aa-17a8-815a-80f2-f30e23d9aec0
---
# Transaction Strategies in System Design

This is one of the most important backend architecture topics.

The strategy changes depending on:

- number of databases
    
- number of services
    
- sync vs async communication
    
- consistency requirements
    
- scalability requirements
    

---

# 1. Local Transaction (Single Database ACID)

## Architecture

```text
Application
    ↓
Single Database
```

---

## Uses

- Monoliths
    
- CRUD apps
    
- Admin panels
    
- Simple enterprise apps
    

---

## How It Works

Everything happens in ONE DB transaction.

```sql
START TRANSACTION;

UPDATE account SET balance = balance - 100 WHERE id = 1;

UPDATE account SET balance = balance + 100 WHERE id = 2;

COMMIT;
```

---

## Properties

|Property|Value|
|---|---|
|Consistency|Strong|
|Complexity|Low|
|Performance|Excellent|
|Scalability|Limited|
|Failure Handling|Easy|

---

## Spring Boot Example

Using Spring Boot:

```java
@Transactional
public void transfer() {
    debit();
    credit();
}
```

---

# 2. Stored Procedure Transaction

Logic moves INSIDE database.

---

## Architecture

```text
Application
    ↓
Stored Procedure
    ↓
Database
```

---

## Example

```sql
CREATE PROCEDURE transfer_money(...)
BEGIN
   START TRANSACTION;

   UPDATE accounts ...

   UPDATE accounts ...

   COMMIT;
END
```

---

## Best For

- Banking
    
- ERP
    
- Heavy SQL systems
    
- Reporting systems
    

---

## Advantages

|Advantage|Why|
|---|---|
|Fast|Runs inside DB|
|Less network overhead|One call|
|Strong consistency|ACID|
|Secure|Table access hidden|

---

## Problems

|Problem|Why|
|---|---|
|Vendor lock-in|DB-specific syntax|
|Hard CI/CD|DB deployments|
|Hard debugging|DB tooling|
|Poor for microservices|Centralized logic|

---

# 3. Application-Level Transaction

Business logic in service layer.

---

## Architecture

```text
Service
   ↓
Repository Layer
   ↓
Database
```

---

## Example

```java
@Transactional
public void placeOrder() {

   orderRepo.save(order);

   paymentRepo.save(payment);

   inventoryRepo.update(...);
}
```

---

## Why Popular

Modern systems prefer:

- version-controlled code
    
- service ownership
    
- easier testing
    

---

# 4. XA Transaction / 2PC (Two Phase Commit)

Classic distributed transaction strategy.

---

# Architecture

```text
Coordinator
   ↓
DB1   DB2   MQ
```

---

# How It Works

## Phase 1 — Prepare

Coordinator asks:

```text
Can you commit?
```

All participants:

- lock resources
    
- say YES/NO
    

---

## Phase 2 — Commit

If everyone agrees:

```text
Commit now
```

Else rollback all.

---

# Example Technologies

- Atomikos
    
- Narayana
    
- JTA
    
- XA drivers
    

---

# Advantages

|Advantage|Why|
|---|---|
|Strong consistency|True distributed ACID|
|Automatic rollback|Coordinated|

---

# Massive Problems

|Problem|Why|
|---|---|
|Slow|Network coordination|
|Blocking|Locks everywhere|
|Fragile|Coordinator failure|
|Hard scaling|Distributed locking|
|Poor cloud fit|Latency sensitive|

---

# Modern Systems Mostly Avoid It

Especially:

- microservices
    
- cloud-native apps
    
- high throughput systems
    

---

# 5. Saga Pattern

MOST popular modern distributed transaction strategy.

---

# Core Idea

Instead of ONE global transaction:

```text
Multiple local transactions
+
Compensating actions
```

---

# Architecture

```text
Order Service
    ↓
Payment Service
    ↓
Inventory Service
```

Each service:

- commits locally
    
- emits event
    

---

# Example

```text
1. Create Order
2. Charge Payment
3. Reserve Inventory
4. Create Shipment
```

If inventory fails:

```text
Refund Payment
Cancel Order
```

NOT rollback.

---

# Types of Saga

---

## A. Choreography Saga

Services react to events.

---

### Flow

```text
OrderCreated Event
      ↓
Payment Service reacts
      ↓
PaymentCompleted Event
      ↓
Inventory reacts
```

---

## Advantages

|Advantage|Why|
|---|---|
|Decentralized|No central controller|
|Scalable|Async|

---

## Problems

|Problem|Why|
|---|---|
|Hard debugging|Event chains|
|Event chaos|Complex systems|

---

---

## B. Orchestration Saga

Central orchestrator controls flow.

---

### Flow

```text
Saga Orchestrator
   ↓
Payment
   ↓
Inventory
   ↓
Shipping
```

---

## Technologies

- Temporal
    
- Camunda
    
- Netflix Conductor
    

---

## Advantages

|Advantage|Why|
|---|---|
|Easier monitoring|Central flow|
|Easier retries|Controlled|

---

## Problems

|Problem|Why|
|---|---|
|Orchestrator complexity|Central component|

---

# 6. Outbox Pattern

VERY important in microservices.

---

# Problem

This is dangerous:

```java
saveOrder();
publishKafkaEvent();
```

What if DB commit succeeds but Kafka publish fails?

Inconsistency.

---

# Solution

Write event into DB table FIRST.

---

## Flow

```text
Business Table Update
      +
Outbox Table Insert
      ↓
Same Local Transaction
```

Then separate worker publishes event.

---

# Example

```text
orders table
outbox_events table
```

---

# Advantages

|Advantage|Why|
|---|---|
|Reliable event publishing|No lost events|
|No distributed transaction|Local ACID only|

---

# Often Used With

- Apache Kafka
    
- Debezium
    

---

# 7. CDC (Change Data Capture)

Capture DB changes automatically.

---

# Flow

```text
Database Binlog
     ↓
CDC Tool
     ↓
Kafka/Event Bus
```

---

# Technologies

- Debezium
    
- MySQL binlog
    
- PostgreSQL WAL
    

---

# Advantages

|Advantage|Why|
|---|---|
|No app-level publishing|Automatic|
|Reliable|Reads DB logs|

---

# Problems

|Problem|Why|
|---|---|
|Operational complexity|Infra heavy|
|Event ordering issues|Distributed|

---

# 8. Event Sourcing

Store EVENTS instead of current state.

---

# Example

Instead of:

```text
balance = 500
```

Store:

```text
+1000
-200
-300
```

---

# Architecture

```text
Commands
    ↓
Events Store
    ↓
State Rebuilt
```

---

# Technologies

- Apache Kafka
    
- EventStoreDB
    

---

# Advantages

|Advantage|Why|
|---|---|
|Full audit trail|Immutable history|
|Replay possible|Rebuild state|

---

# Problems

|Problem|Why|
|---|---|
|Very complex|Learning curve|
|Hard debugging|Event chains|

---

# 9. TCC (Try Confirm Cancel)

Advanced distributed transaction strategy.

Popular in finance.

---

# Steps

## Try

Reserve resources.

---

## Confirm

Finalize transaction.

---

## Cancel

Undo reservation.

---

# Example

```text
Reserve hotel room
Reserve flight seat
Reserve payment amount
```

Then:

- confirm all  
    OR
    
- cancel all
    

---

# Advantage

Better control than Saga.

---

# Problem

Complex implementation.

---

# 10. Compensation-Based Transactions

Core idea:

```text
Undo using business actions
```

instead of DB rollback.

---

# Example

Instead of rollback:

```text
Issue Refund
Release Inventory
Cancel Shipment
```

Very common in:

- e-commerce
    
- booking systems
    
- payment systems
    

---

# 11. Idempotent Consumer Strategy

Important in event-driven systems.

---

# Problem

Kafka may redeliver events.

---

# Solution

Process same event safely multiple times.

---

# Example

```text
event_id already processed?
```

If yes:

- ignore duplicate
    

---

# Usually Uses

- processed_events table
    
- Redis
    
- unique constraints
    

---

# 12. Retry + DLT (Dead Letter Topic)

For async distributed failures.

---

# Flow

```text
Consumer fails
    ↓
Retry
    ↓
Retry
    ↓
DLT
```

---

# Technologies

- Apache Kafka
    
- RabbitMQ
    

---

# 13. Workflow Engines

Modern orchestration approach.

---

# Technologies

- Temporal
    
- Camunda
    
- Netflix Conductor
    

---

# Features

|Feature|Why Important|
|---|---|
|Durable execution|Survives crashes|
|Built-in retries|Automatic|
|Timers|Scheduling|
|Compensation|Saga support|
|State persistence|Reliable orchestration|

---

# Decision Matrix

|Scenario|Best Strategy|
|---|---|
|Single DB|Local ACID|
|Heavy SQL logic|Stored Procedures|
|Multiple services|Saga|
|Reliable event publishing|Outbox|
|Async microservices|Kafka + Saga|
|Audit-heavy systems|Event Sourcing|
|Financial reservations|TCC|
|Cloud-native systems|Saga + Outbox|
|Extreme consistency|2PC/XA|
|High scalability|Event-driven|

---

# What Big Tech Commonly Uses

|Company Style|Common Pattern|
|---|---|
|Traditional banks|Stored Procedures + XA|
|Modern startups|Saga + Kafka|
|Uber-like systems|Event-driven|
|Amazon-style systems|Eventually consistent|
|FinTech|TCC + Saga|
|Enterprise SaaS|Outbox + CDC|

---

# The Big Industry Shift

Old world:

```text
Strong consistency first
```

Modern world:

```text
Availability + scalability first
```

using:

- eventual consistency
    
- async messaging
    
- compensation logic
    

instead of giant distributed ACID transactions.