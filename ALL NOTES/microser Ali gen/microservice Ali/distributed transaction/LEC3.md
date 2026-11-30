---
notion_page_id: 3f5db6aa-17a8-8191-9f39-db84abd99dcb
---
# Lecture 3 — ACID, 2-Phase Commit, and Why Microservices Usually Avoid It

Now we are going one level deeper.

You already understand:

- **Local transaction** → one database
    
- **Distributed transaction** → multiple services/databases
    
- **Outbox** → solves the DB + event dual-write problem
    
- **Kafka** → transports events
    
- **CDC/Debezium** → captures database changes
    

Today we'll answer:

> **Can we simply make multiple databases participate in one transaction?**

The answer is **yes, technically — using distributed transaction protocols such as 2PC/XA.**

But there are important problems.

---

# 1. First: What does ACID actually guarantee?

A database transaction follows **ACID**.

|Property|Meaning|
|---|---|
|**Atomicity**|All operations happen or none happen|
|**Consistency**|Database moves from one valid state to another|
|**Isolation**|Concurrent transactions don't improperly interfere|
|**Durability**|Committed data survives failures|

Let's use our order example.

```text
Order:
₹1000

Payment:
₹1000

Inventory:
1 item
```

Suppose the order requires:

```text
Create Order
↓
Take Payment
↓
Reduce Inventory
```

Atomicity ideally means:

```text
ALL SUCCESS
     ↓
COMMIT
```

or:

```text
ANY FAILURE
     ↓
ROLLBACK
```

---

# 2. Local ACID is easy

Suppose everything is in one PostgreSQL database:

```text
                    PostgreSQL
                        |
          ┌─────────────┼─────────────┐
          ↓             ↓             ↓
       orders       payments      inventory
```

We can do:

```sql
BEGIN;

INSERT INTO orders ...;

INSERT INTO payments ...;

UPDATE inventory ...;

COMMIT;
```

If inventory fails:

```text
BEGIN
  ↓
Order INSERT       SUCCESS
  ↓
Payment INSERT     SUCCESS
  ↓
Inventory UPDATE   FAILURE
  ↓
ROLLBACK
```

Result:

```text
orders      → unchanged
payments    → unchanged
inventory   → unchanged
```

One database controls the transaction.

---

# 3. Now split the databases

Our microservices architecture is:

```text
Order Service
     |
     ↓
Order DB


Payment Service
     |
     ↓
Payment DB


Inventory Service
     |
     ↓
Inventory DB
```

Now we want:

```text
Order DB
   +
Payment DB
   +
Inventory DB
```

to behave like one transaction.

This is where **distributed transactions** come in.

---

# 4. 2-Phase Commit

One traditional approach is:

> **Two-Phase Commit (2PC)**

The basic idea is to introduce a **Coordinator**.

```text
                  Coordinator
                 /     |      \
                ↓      ↓       ↓
           Order DB  Payment DB Inventory DB
```

The coordinator controls the transaction.

It asks all participants:

> "Are you ready to commit?"

---

# 5. Phase 1 — Prepare

Suppose we're processing:

```text
Order 101
₹1000
```

The coordinator says:

```text
Coordinator
     |
     ├────→ Order DB
     |
     ├────→ Payment DB
     |
     └────→ Inventory DB
```

Each database performs its work but doesn't permanently commit yet.

They respond:

```text
Order DB       → READY
Payment DB     → READY
Inventory DB   → READY
```

So:

```text
              Coordinator
                    |
          "Everyone ready?"
                    |
       ┌────────────┼────────────┐
       ↓            ↓            ↓
     READY        READY        READY
    Order DB    Payment DB   Inventory DB
```

---

# 6. Phase 2 — Commit

Since everybody said:

> READY

the coordinator sends:

```text
COMMIT
```

to everyone.

```text
              Coordinator
                    |
             COMMIT COMMAND
          ┌─────────┼─────────┐
          ↓         ↓         ↓
       Order      Payment   Inventory
        DB          DB         DB
```

Now everybody commits.

So the transaction is effectively:

```text
Order DB       → COMMIT
Payment DB     → COMMIT
Inventory DB   → COMMIT
```

---

# 7. What if one participant says NO?

Suppose:

```text
Order DB       → READY
Payment DB     → READY
Inventory DB   → NO
```

The coordinator says:

```text
ROLLBACK
```

to everyone.

```text
              Coordinator
                    |
                 ROLLBACK
          ┌─────────┼─────────┐
          ↓         ↓         ↓
       Order      Payment   Inventory
        DB          DB         DB
```

Result:

```text
Order       → rollback
Payment     → rollback
Inventory   → rollback
```

This gives us the atomicity we wanted.

---

# 8. So why don't we just use 2PC everywhere?

This is the important part.

2PC has several serious disadvantages in distributed systems.

---

## Problem 1 — Coordinator failure

Imagine:

```text
                  Coordinator
                       X
                    CRASHED
```

The databases may already have prepared their transactions.

```text
Order DB       → PREPARED
Payment DB     → PREPARED
Inventory DB   → PREPARED
```

But they don't know whether they should commit or rollback.

They're waiting for the coordinator.

This can cause **blocking**.

---

# 9. Problem 2 — Network failure

Suppose:

```text
Coordinator
    |
    ├────→ Order DB       SUCCESS
    |
    ├────→ Payment DB     SUCCESS
    |
    X
    |
    └────→ Inventory DB   NETWORK FAILURE
```

What happened?

The coordinator doesn't necessarily know whether Inventory DB:

- received the request
    
- processed it
    
- committed it
    
- never received it
    

Distributed systems have this nasty property:

> **A timeout does not necessarily mean the operation failed.**

---

# 10. Problem 3 — Long-running transactions

Imagine:

```text
Order Service
     ↓
Payment Service
     ↓
Inventory Service
     ↓
Shipping Service
     ↓
Notification Service
```

If everything participates in one distributed transaction, resources may remain locked/prepared for a relatively long time.

That's not attractive for high-scale microservices.

---

# 11. Problem 4 — Tight coupling

With 2PC:

```text
Order DB
    ↕
Coordinator
    ↕
Payment DB
    ↕
Inventory DB
```

All participants must cooperate with the transaction protocol.

That creates strong coupling.

Modern microservices generally prefer:

```text
Order Service
     ↓
   Kafka
     ↓
Payment Service
```

where each service owns its own transaction boundary.

---

# 12. This leads us to the Saga Pattern

Instead of trying to make everything one giant ACID transaction:

```text
Order DB
+
Payment DB
+
Inventory DB
```

we break the business transaction into **local transactions**.

For example:

```text
Transaction 1
Create Order
     ↓
COMMIT

Transaction 2
Reserve Inventory
     ↓
COMMIT

Transaction 3
Process Payment
     ↓
COMMIT

Transaction 4
Confirm Order
     ↓
COMMIT
```

Each operation is independently committed.

---

# 13. But what happens when something fails?

Suppose:

```text
Create Order
     ↓
SUCCESS
     ↓
Reserve Inventory
     ↓
SUCCESS
     ↓
Payment
     ↓
FAILED
```

We cannot rollback the previous database transactions.

Instead we perform **compensating transactions**.

```text
Payment FAILED
      ↓
Release Inventory
      ↓
Cancel Order
```

This is the core idea of **Saga**.

---

# 14. Compare 2PC and Saga

|2PC|Saga|
|---|---|
|One distributed transaction|Multiple local transactions|
|Coordinator controls commit|Events/workflow coordinate business process|
|Rollback|Compensation|
|Stronger atomicity|Eventual consistency|
|Can block|Generally more resilient|
|Tightly coupled|Loosely coupled|
|Long transaction possible|Short local transactions|
|Traditional distributed transaction|Common microservices approach|

---

# 15. Where does Outbox fit?

Now connect everything you've learned.

Suppose Order Service needs to create an order and tell Kafka:

```text
OrderCreated
```

We don't do:

```text
DB → Kafka
```

directly.

We use:

```text
Order Service
      |
      ↓
PostgreSQL
      |
      ├──────────────┐
      ↓              ↓
   orders         outbox
                     |
                     ↓
                    WAL
                     |
                     ↓
                 Debezium
                     |
                     ↓
                   Kafka
```

So the **Outbox Pattern is infrastructure for reliably producing the events that drive our Saga.**

---

# 16. The complete mental model

This is the architecture I want you to keep in your head:

```text
                    ORDER REQUEST
                         |
                         ↓
                ┌─────────────────┐
                │  Order Service  │
                └────────┬────────┘
                         |
                  Local Transaction
                         |
                ┌────────┴────────┐
                ↓                 ↓
             orders            outbox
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
                 ┌────────────────┼────────────────┐
                 ↓                ↓                ↓
             Inventory         Payment        Notification
              Service          Service           Service
                 |                |
                 ↓                ↓
            Inventory DB      Payment DB
```

And the distributed business transaction is:

```text
Create Order
     ↓
Reserve Inventory
     ↓
Process Payment
     ↓
Confirm Order
```

If payment fails:

```text
Process Payment
       ↓
     FAILED
       ↓
Release Inventory
       ↓
Cancel Order
```

---

# 17. One very important distinction

Don't confuse these three things:

### Database transaction

```text
BEGIN
   ↓
SQL
   ↓
SQL
   ↓
COMMIT
```

### Distributed transaction

```text
DB 1
+
DB 2
+
DB 3
```

trying to behave atomically.

### Distributed business transaction

```text
Order
 ↓
Inventory
 ↓
Payment
 ↓
Confirmation
```

The third one is what we'll primarily solve using **Saga + Kafka + Outbox + CDC**.

---

# 🎯 What you should understand after Lecture 3

You should now be able to answer these interview questions:

**Q: Can `@Transactional` span multiple microservices?**

> Not by itself. A normal Spring transaction is tied to a transaction manager/resource context and does not automatically propagate as one atomic transaction across independently deployed services and databases.

**Q: Why not use one giant transaction across all microservices?**

> Distributed transaction protocols such as 2PC/XA exist, but they introduce coordination, blocking, latency, coupling, and operational complexity.

**Q: What does Saga do?**

> It breaks a distributed business transaction into a sequence of local transactions and uses compensating actions when later steps fail.

**Q: What does Outbox do?**

> It atomically persists the business change and the event record in the same local database transaction, avoiding the application-level dual-write problem.

**Q: What does CDC do?**

> It captures database changes, typically from the database's transaction log/WAL, and propagates them to Kafka.

---

## Next: Lecture 4 — Kafka for Distributed Transactions

Now we'll temporarily focus on **Kafka itself**.

We'll build the exact flow:

```text
Order Service
      ↓
Outbox
      ↓
Debezium
      ↓
Kafka Topic
      ↓
Payment Service
```

And we'll cover **partitions, consumer groups, offsets, acknowledgements, delivery guarantees, ordering, retries, and duplicate messages**—because you need these Kafka concepts before we implement the Outbox + CDC system.