---
notion_page_id: 3f5db6aa-17a8-81eb-9084-ddeaf7735a98
---
# Lecture 20 — Exactly-Once Processing: What It Really Means

This lecture is **extremely important** because many developers misunderstand "exactly once."

You have already built:

- Kafka
    
- Outbox Pattern
    
- Debezium CDC
    
- Inbox Pattern
    
- Saga
    
- Retries
    
- DLT
    
- DLT Replay
    

Now let's understand what guarantees your system actually provides.

---

# 1. The big question

Suppose Payment Service sends:

```text
PaymentCompleted
eventId = 123
```

Can we guarantee:

```text
Order Service processes eventId=123 exactly one time
```

?

The answer is:

> **Not simply by using Kafka.**

We need to distinguish three different concepts.

```text
Message Delivery
        ≠
Message Processing
        ≠
Business Effect
```

This distinction is critical.

---

# 2. Three delivery guarantees

## At-most-once

```text
Producer
   ↓
Message
   ↓
Consumer
   ↓
💥 Crash
```

The message might be lost.

```text
0 or 1 delivery
```

No duplicates, but possible data loss.

---

## At-least-once

```text
Producer
   ↓
Message
   ↓
Consumer processes
   ↓
💥 Crash before offset commit
   ↓
Kafka delivers again
```

Now:

```text
Message processed more than once
```

But we don't lose it.

This is the most common distributed-systems model.

---

## Exactly-once

The ideal:

```text
Message
   ↓
Business operation happens
exactly one time
```

But achieving this **across Kafka + your database** is much harder.

---

# 3. Our current architecture

You have this:

```text
Order Service
     │
     ▼
Order DB
     │
     ▼
Outbox
     │
     ▼
Debezium
     │
     ▼
Kafka
     │
     ▼
Payment Service
     │
     ▼
Payment DB
     │
     ▼
Outbox
     │
     ▼
Debezium
     │
     ▼
Kafka
     │
     ▼
Order Service
     │
     ▼
Inbox + Order DB
```

Let's focus on the final consumer.

---

# 4. The dangerous scenario

Suppose Order Service consumes:

```text
PaymentCompleted
eventId = 123
```

Then:

```text
Kafka Consumer
       │
       ▼
BEGIN DATABASE TRANSACTION
       │
       ▼
Update Order → CONFIRMED
       │
       ▼
Insert Inbox eventId=123
       │
       ▼
COMMIT DATABASE TRANSACTION
       │
       ▼
💥 APPLICATION CRASH
       │
       ▼
Kafka offset NOT committed
```

What happens when the application starts again?

Kafka says:

```text
I don't know that you processed this message.
```

Therefore Kafka sends:

```text
PaymentCompleted
eventId=123
```

again.

---

# 5. Is that a problem?

Without an Inbox:

```text
First delivery
     ↓
Order CONFIRMED

Crash

Second delivery
     ↓
Process again ❌
```

Maybe:

```text
Email sent twice
Money charged twice
Inventory reduced twice
```

Very dangerous.

---

# 6. What happens with our Inbox?

First delivery:

```text
PaymentCompleted
eventId = 123
       ↓
BEGIN
       ↓
Check Inbox
       ↓
Not found
       ↓
Update Order
       ↓
Insert eventId=123
       ↓
COMMIT
       ↓
💥 Crash before Kafka offset commit
```

Kafka delivers again:

```text
PaymentCompleted
eventId = 123
       ↓
Check Inbox
       ↓
eventId=123 FOUND
       ↓
IGNORE
       ↓
Commit Kafka offset
```

Result:

```text
Business effect = exactly once
```

Even though:

```text
Kafka delivery = at least once
```

This is the key idea.

# At-least-once delivery + Idempotent processing = effectively-once business effect

---

# 7. Very important terminology

People often say:

> "My system has exactly-once processing."

But usually the more accurate statement is:

```text
Kafka:
At-least-once delivery

Application:
Idempotent processing

Business effect:
Effectively once
```

This is what your Inbox Pattern helps achieve.

---

# 8. Let's see the failure scenarios

## Scenario A — Crash before database commit

```text
Receive event
      ↓
BEGIN
      ↓
Update Order
      ↓
Insert Inbox
      ↓
💥 Crash
```

Database transaction rolls back.

Result:

```text
Order NOT updated
Inbox NOT saved
```

Kafka retries.

Then:

```text
Process normally
```

Safe ✅

---

## Scenario B — Crash after DB commit but before Kafka offset commit

```text
BEGIN
   ↓
Update Order
   ↓
Insert Inbox
   ↓
COMMIT ✅
   ↓
💥 Crash
   ↓
Kafka offset not committed
```

Kafka delivers again.

Inbox says:

```text
Already processed
```

Ignore it.

Safe ✅

---

## Scenario C — Crash after offset commit

```text
Database COMMIT
      ↓
Kafka offset COMMIT
      ↓
💥 Crash
```

Kafka won't deliver again.

Database already contains the business result.

Safe ✅

---

# 9. Why Inbox must be in the same transaction

This is very important.

Imagine:

```java
updateOrder();

saveInbox();
```

But they are separate transactions.

Example:

```text
Update Order
     ↓
COMMIT
     ↓
💥 CRASH
     ↓
Inbox never saved
```

Kafka retries.

Inbox says:

```text
Event not processed
```

So it processes again.

❌ Duplicate business processing.

Therefore:

```text
BEGIN TRANSACTION

Update Order

Insert Inbox

COMMIT
```

must happen atomically.

---

# 10. Your correct structure

Your handler should conceptually look like this:

```java
@Transactional
public void handlePaymentCompleted(
        PaymentCompletedEvent event
) {

    if (inboxRepository.existsByEventId(event.eventId())) {

        log.info(
                "Event already processed: {}",
                event.eventId()
        );

        return;
    }

    Order order = orderRepository
            .findById(event.orderId())
            .orElseThrow(
                    () -> new IllegalStateException(
                            "Order not found"
                    )
            );

    order.confirm();

    inboxRepository.save(
            new InboxEvent(
                    event.eventId(),
                    "PaymentCompleted"
            )
    );
}
```

Conceptually:

```text
One DB Transaction

┌──────────────────────────────┐
│                              │
│ Check Inbox                  │
│                              │
│ Update Order                 │
│                              │
│ Insert Inbox                 │
│                              │
└──────────────┬───────────────┘
               │
            COMMIT
```

---

# 11. But there is a race condition ⚠️

Suppose two consumer instances receive the same event.

```text
Instance 1                   Instance 2

Check Inbox → Not found      Check Inbox → Not found
        │                            │
        ▼                            ▼
Process                       Process
        │                            │
        ▼                            ▼
Save Inbox                    Save Inbox
```

Both might check before either inserts.

So:

```java
existsByEventId()
```

alone is not sufficient.

---

# 12. Industry-standard solution: Database unique constraint

Your Inbox table must have:

```text
event_id UNIQUE
```

For example:

```java
@Entity
@Table(
    name = "inbox_event",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_inbox_event_id",
            columnNames = "event_id"
        )
    }
)
public class InboxEvent {

    @Id
    @GeneratedValue
    private UUID id;

    @Column(
            name = "event_id",
            nullable = false,
            unique = true
    )
    private UUID eventId;

    private String eventType;
}
```

The database becomes the final authority.

---

# 13. What happens in a race?

```text
Instance A                  Instance B

eventId not found           eventId not found
      │                          │
      ▼                          ▼
Insert Inbox                Insert Inbox
      │                          │
      ✅                         ❌
                           Unique violation
```

Only one can insert:

```text
event_id = 123
```

The database guarantees it.

This is very important in production.

---

# 14. Better industry approach

Instead of:

```java
if (existsByEventId()) {
    return;
}

process();

saveInbox();
```

A common approach is to use the database uniqueness guarantee as part of the processing strategy.

The exact implementation depends on your transaction boundaries and ORM behavior, but the fundamental guarantee is:

```text
event_id UNIQUE
```

must exist.

Never rely only on:

```text
Java if statement
```

for distributed duplicate protection.

---

# 15. The complete guarantee

Your system now works like:

```text
Kafka
  │
  │ At-least-once delivery
  ▼
Consumer
  │
  ▼
Database Transaction
  │
  ├── Business update
  │
  └── Inbox event_id UNIQUE
  │
  ▼
COMMIT
```

Therefore:

```text
Duplicate Kafka messages
        ↓
Duplicate Inbox insert prevented
        ↓
Duplicate business effect prevented
```

---

# 16. What about Kafka Exactly-Once Semantics?

Kafka itself has support for:

```text
Exactly-Once Semantics (EOS)
```

using:

```text
Kafka Transactions
```

Conceptually:

```text
Consume Kafka message
        ↓
Process
        ↓
Produce another Kafka message
        ↓
Commit Kafka transaction
```

Example:

```text
Topic A
   ↓
Kafka Application
   ↓
Topic B
```

Kafka can atomically coordinate:

```text
Consumed offset
       +
Produced Kafka record
```

within Kafka.

---

# 17. But Kafka EOS does NOT magically solve DB transactions

Suppose:

```text
Kafka
   ↓
Consumer
   ↓
Database update
   ↓
Kafka offset
```

Now we have:

```text
Database transaction
       +
Kafka transaction
```

These are different systems.

The difficult question is:

```text
Can we atomically commit both?
```

Traditional distributed transaction solutions include:

```text
Two-Phase Commit
```

But modern microservices often avoid using distributed 2PC across independent services because of complexity and operational drawbacks.

Instead, architectures commonly use:

```text
Transactional Outbox
        +
At-least-once delivery
        +
Idempotent consumers
        +
Inbox
```

Which is exactly what you are learning.

---

# 18. Why Outbox exists again

Let's connect everything.

Without Outbox:

```text
BEGIN DB TRANSACTION

Save Order

COMMIT

Publish Kafka Event

💥 Crash
```

Result:

```text
Order exists
Event never published
```

❌

With Outbox:

```text
BEGIN

Save Order

Save Outbox Event

COMMIT
```

Both are saved together.

Then:

```text
Debezium
   ↓
Reads Outbox
   ↓
Kafka
```

So:

```text
Database State
      +
Event Intent
```

are atomic.

---

# 19. Why Inbox exists

At the consumer side:

```text
Kafka
   ↓
Consumer
   ↓
Business DB
```

Kafka may deliver again.

Inbox makes the business operation idempotent:

```text
Event ID
   ↓
Already processed?
   │
 ┌─┴───┐
 │     │
YES    NO
 │      │
 ▼      ▼
Ignore Process
```

---

# 20. The full end-to-end story

This is one of the most important diagrams in your course:

```text
                  ORDER SERVICE

     BEGIN DATABASE TRANSACTION
              │
              ├── Save Order
              │
              └── Save Outbox
              │
            COMMIT
              │
              ▼
           Debezium
              │
              ▼
             Kafka
              │
              ▼

                PAYMENT SERVICE

          Kafka Consumer
                │
                ▼
     BEGIN DATABASE TRANSACTION
                │
                ├── Check Inbox
                │
                ├── Create Payment
                │
                └── Save Inbox
                │
              COMMIT
                │
                ▼
            Save Outbox
                │
                ▼
             Debezium
                │
                ▼
               Kafka
                │
                ▼

                  ORDER SERVICE

          Kafka Consumer
                │
                ▼
     BEGIN DATABASE TRANSACTION
                │
                ├── Check Inbox
                │
                ├── Confirm Order
                │
                └── Save Inbox
                │
              COMMIT
```

More accurately, when producing an event after a business operation, the business data and that service's Outbox record should be written **in the same database transaction**.

---

# 21. The key architecture principle

## Producer side

```text
Business Data
      +
Outbox Event
```

in one transaction.

### This prevents:

```text
DB committed
but event missing
```

---

## Consumer side

```text
Business Processing
       +
Inbox Record
```

in one transaction.

### This prevents:

```text
Duplicate event
      ↓
Duplicate business effect
```

---

# 22. The formula to remember

## Producer

```text
DB Transaction
     =
Business Change
     +
Outbox
```

## Transport

```text
Debezium
     +
Kafka
```

## Consumer

```text
DB Transaction
     =
Business Change
     +
Inbox
```

Therefore:

```text
OUTBOX
   +
CDC
   +
KAFKA
   +
INBOX
   +
IDEMPOTENCY
```

gives you a very robust distributed event architecture.

---

# 23. Practical experiment

Let's test the most important duplicate scenario.

## Step 1

Take one:

```text
PaymentCompleted
eventId = X
```

Let it process successfully.

Check:

```sql
SELECT * FROM inbox_event;
```

You should see:

```text
eventId = X
```

And:

```text
Order = CONFIRMED
```

---

## Step 2

Produce the **same message again** with the same:

```text
eventId = X
```

Expected:

```text
Kafka delivers event
       ↓
Inbox finds X
       ↓
Ignore
```

The Order should not be processed again.

---

## Step 3

Produce another event with:

```text
eventId = Y
```

Expected:

```text
Inbox does not find Y
       ↓
Process
       ↓
Insert Y
```

Now Inbox contains:

```text
X
Y
```

---

# 24. What you should remember from Lecture 20

### Kafka delivery:

```text
At-least-once
```

### Duplicates:

```text
Expected
```

### Consumer:

```text
Must be idempotent
```

### Inbox:

```text
event_id UNIQUE
```

### Database transaction:

```text
Business update
+
Inbox insert
=
One transaction
```

### Result:

```text
At-least-once delivery
+
Idempotency
=
Effectively-once business processing
```

---

# Where we go next — Lecture 21 🔥

The next important practical problem is:

# **Concurrency, Ordering and Kafka Partitions**

You already experimented with:

- 3 partitions
    
- 2 Payment Service instances
    
- Consumer groups
    

Now we'll go deeper and answer:

```text
How does Kafka guarantee ordering?

Ordering per topic?

Ordering per partition?

What happens with multiple service instances?

How should we choose the Kafka message key?

Why should orderId usually be the Kafka key?
```

This will connect directly to the experiments you already did with multiple Payment Service instances and partitions.

I can also create an image explaining the complete **Outbox → Debezium → Kafka → Inbox → effectively-once processing** flow.