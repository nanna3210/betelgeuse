---
notion_page_id: 3f5db6aa-17a8-8193-b7f5-c8ad57a1e7cd
---
# Lecture 2 — Local Transaction vs Distributed Transaction

Now let's make the difference **very concrete** using our running example:

> **Order → Inventory → Payment**

The goal is to understand exactly **where a normal database transaction ends** and why we need Outbox + Kafka + Saga later.

---

## 1. Start with a simple Order Service

Imagine our Order Service has this database:

```text
Order Service
     |
     ↓
PostgreSQL
     |
     └── orders
```

When a customer places an order, we do:

```java
@Transactional
public void createOrder(Order order) {

    orderRepository.save(order);

}
```

Everything is straightforward.

The transaction is:

```text
BEGIN
   |
   ↓
INSERT INTO orders ...
   |
   ↓
COMMIT
```

If the insert fails:

```text
BEGIN
   |
   ↓
INSERT → FAILURE
   |
   ↓
ROLLBACK
```

That's a **local transaction**.

---

# 2. Now add Payment Service

Our architecture becomes:

```text
                  ┌─────────────────┐
                  │  Order Service  │
                  │                 │
                  │   Order DB      │
                  └────────┬────────┘
                           │
                           │ HTTP
                           ↓
                  ┌─────────────────┐
                  │ Payment Service │
                  │                 │
                  │   Payment DB    │
                  └─────────────────┘
```

Now suppose we write:

```java
@Transactional
public void createOrder(Order order) {

    orderRepository.save(order);

    paymentClient.makePayment(order);

}
```

At first glance you might think:

> "If payment fails, Spring will rollback `orderRepository.save()`."

**No.**

That's the key thing to understand.

---

# 3. Why doesn't it work?

The transaction belongs to the **Order Service's database transaction manager**.

Conceptually:

```text
Order Service

@Transactional
      |
      ↓
┌─────────────────┐
│   Order DB      │
│                 │
│ BEGIN           │
│ INSERT ORDER    │
│ COMMIT          │
└─────────────────┘
```

Then your application makes an HTTP call:

```text
Order Service
     |
     | HTTP
     ↓
Payment Service
     |
     ↓
Payment DB
```

The Payment Service has its **own transaction**.

So you actually have:

```text
Transaction #1
Order DB
     |
     ↓
Order created


Transaction #2
Payment DB
     |
     ↓
Payment created
```

These are two independent transactions.

---

# 4. Let's see the failure

Suppose:

```text
Step 1
Order created
       ↓
SUCCESS

Step 2
Payment
       ↓
FAILURE
```

Your databases could now look like:

```text
Order DB
----------------
Order 101
Status = CREATED
```

while:

```text
Payment DB
----------------
Payment 101
Status = FAILED
```

The Order transaction cannot simply rollback the Payment transaction.

---

# 5. What if Payment Service has its own transaction?

It might do:

```java
@Transactional
public void makePayment(Payment payment) {

    paymentRepository.save(payment);

}
```

Now:

```text
Order Service
    |
    | Transaction A
    ↓
Order DB
    |
    | HTTP
    ↓
Payment Service
    |
    | Transaction B
    ↓
Payment DB
```

We have:

```text
Transaction A ≠ Transaction B
```

That's the fundamental problem.

---

# 6. Very important concept: Transaction Boundary

A transaction has a boundary.

For a normal Spring Boot application:

```text
@Transactional
        |
        ├── Database operation
        ├── Database operation
        └── Database operation
```

All these operations can participate in the same local transaction **if they use the same transaction infrastructure/database context**.

But:

```text
@Transactional
        |
        ↓
Order DB
        |
        X
        |
        ↓
HTTP
        |
        ↓
Payment DB
```

The transaction doesn't automatically cross that boundary.

---

# 7. What about calling another method?

This is different.

Suppose:

```java
@Transactional
public void createOrder() {

    saveOrder();

    saveOrderItem();

}
```

Both methods may participate in the same transaction because they're operating within the same transactional context.

Conceptually:

```text
          Transaction
              |
      ┌───────┴────────┐
      ↓                ↓
 saveOrder()     saveOrderItem()
      ↓                ↓
     DB               DB
```

But when you move into another independently running service:

```text
Order Service
      |
      ↓
Payment Service
```

you've crossed a **service/process boundary**.

---

# 8. What if we use Kafka instead of HTTP?

Now let's change the architecture.

Instead of:

```text
Order Service
      |
      | HTTP
      ↓
Payment Service
```

we do:

```text
Order Service
      |
      ↓
     Kafka
      |
      ↓
Payment Service
```

Order Service publishes:

```text
OrderCreated
```

Payment Service consumes it.

This gives us asynchronous communication.

But we introduce another problem.

---

# 9. The Kafka + Database Problem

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

There are now **two operations**:

```text
1. Database write
2. Kafka publish
```

They aren't automatically one atomic transaction.

---

## Scenario A — Database succeeds, Kafka fails

```text
Database
   ↓
SUCCESS

Kafka
   ↓
FAILURE
```

Result:

```text
Order exists
BUT

Payment Service never receives OrderCreated
```

---

## Scenario B — Kafka succeeds, database fails

```text
Kafka
   ↓
SUCCESS

Database
   ↓
FAILURE
```

Now:

```text
Payment Service thinks:

"Order 101 exists."

But Order DB says:

"Order 101 doesn't exist."
```

This is the **dual-write problem** from Lecture 1.

---

# 10. This is where Outbox enters

Instead of doing:

```text
Application
    |
    ├────────→ Database
    |
    └────────→ Kafka
```

we do:

```text
Application
    |
    ↓
Database Transaction
    |
    ├────────→ orders
    |
    └────────→ outbox
```

Both are in the **same database transaction**.

For example:

```sql
BEGIN;

INSERT INTO orders
    (id, customer_id, status)
VALUES
    ('order-101', 'customer-1', 'CREATED');

INSERT INTO outbox_event
    (id, event_type, aggregate_id, payload)
VALUES
    ('event-501',
     'OrderCreated',
     'order-101',
     '{...}');

COMMIT;
```

Now either:

```text
Both succeed
```

or:

```text
Both rollback
```

That's the major advantage.

---

# 11. But how does Outbox get to Kafka?

That's where **CDC** comes in.

Our flow becomes:

```text
Application
     |
     ↓
PostgreSQL
     |
     ├───────────┐
     ↓           ↓
  orders      outbox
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
          ┌──────┴──────┐
          ↓             ↓
      Payment       Inventory
```

The application doesn't directly publish the event to Kafka.

It only performs the database transaction.

Debezium watches database changes through PostgreSQL's WAL and publishes the relevant outbox event to Kafka.

---

# 12. Now we reach the real distributed transaction

Suppose the customer orders:

```text
iPhone
₹100,000
```

Our business process is:

```text
1. Create Order
2. Reserve Inventory
3. Take Payment
4. Confirm Order
```

We have:

```text
Order DB
Payment DB
Inventory DB
```

There is no single local transaction covering all three.

So:

```text
                    Order
                      |
                      ↓
                 Order DB
                      |
                      ↓
                    Kafka
                  /       \
                 ↓         ↓
          Inventory      Payment
             DB             DB
```

This is a **distributed business transaction**.

---

# 13. What happens if Payment fails?

Suppose:

```text
Order Created
      ↓
Inventory Reserved
      ↓
Payment FAILED
```

We don't want:

```text
Order = CREATED
Inventory = RESERVED
Payment = FAILED
```

We need some way to undo the successful previous operations.

For example:

```text
Payment Failed
      ↓
Release Inventory
      ↓
Cancel Order
```

These are called **compensating actions**.

And this leads us directly to the **Saga Pattern**.

---

# 14. The big picture

At this point, keep this mental model:

```text
                 DISTRIBUTED BUSINESS TRANSACTION
                              |
                              ↓
                  ┌───────────────────────┐
                  │     Order Service     │
                  └───────────┬───────────┘
                              ↓
                         Order DB
                              |
                         Outbox Table
                              |
                              ↓
                            CDC
                              |
                              ↓
                           Kafka
                         /       \
                        /         \
                       ↓           ↓
                Inventory       Payment
                  Service        Service
                     |              |
                     ↓              ↓
               Inventory DB     Payment DB
```

And if something fails:

```text
Payment FAILED
      |
      ↓
Compensating Actions
      |
      ├── Release Inventory
      |
      └── Cancel Order
```

That's the foundation of **Saga + Outbox + CDC**.

---

# 15. One distinction you absolutely must remember

This is probably the most important takeaway from the first two lectures:

### Outbox

Solves:

> **"How can I reliably make a database change and publish an event?"**

```text
DB Transaction
      ↓
Order + Outbox
      ↓
CDC
      ↓
Kafka
```

### Saga

Solves:

> **"How can I coordinate a business transaction across multiple independent services?"**

```text
Order
 ↓
Inventory
 ↓
Payment
 ↓
Success / Compensation
```

### Kafka

Solves:

> **"How can services communicate asynchronously and reliably through events?"**

```text
Service → Kafka → Service
```

### CDC / Debezium

Solves:

> **"How can database changes be captured and propagated to Kafka?"**

```text
PostgreSQL
    ↓
   WAL
    ↓
Debezium
    ↓
 Kafka
```

---

## Next: Lecture 3

In **Lecture 3**, we'll learn **ACID in distributed systems** and then introduce the idea of **2-Phase Commit (2PC/XA)**.

We'll answer the important question:

> **"If distributed transactions are difficult, why don't we just use one transaction coordinator to make Order DB + Payment DB + Inventory DB commit or rollback together?"**

Understanding that will make you appreciate **Saga + Outbox + CDC** much more.