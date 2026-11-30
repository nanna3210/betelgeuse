---
notion_page_id: 3f5db6aa-17a8-8140-807a-f71c78ed68e5
---
![6e70268a-bc09-46ff-a3df-262b370de190.png](.assets/obsidian-1796022676920/microser-Ali-gen-microservice-Ali-resources-6e70268a-bc09-46ff-a3df-262b370de190.png)

# Lecture 15 — Production-Grade Saga: State Transitions, Duplicates & Conflicting Events

You have now implemented the basic Saga. But we need to make it safer.

## The problem

Imagine this sequence:

```text
Order = CREATED

PaymentFailed arrives
        ↓
Order = CANCELLED

Later PaymentCompleted arrives
        ↓
???
```

We must prevent:

```text
CANCELLED → CONFIRMED ❌
```

Similarly:

```text
CONFIRMED → CANCELLED ❌
```

---

# 1. Define valid state transitions

Our Order state machine should be:

```text
                    CREATED
                   /       \
                  /         \
                 ▼           ▼
           CONFIRMED      CANCELLED
```

Once the Order reaches a final state:

```text
CONFIRMED
```

or:

```text
CANCELLED
```

it should not transition again.

So:

|Current Status|Event|New Status|
|---|---|---|
|CREATED|PaymentCompleted|CONFIRMED|
|CREATED|PaymentFailed|CANCELLED|
|CONFIRMED|PaymentCompleted|CONFIRMED|
|CANCELLED|PaymentFailed|CANCELLED|
|CANCELLED|PaymentCompleted|❌ Ignore|
|CONFIRMED|PaymentFailed|❌ Ignore|

---

# 2. Improve `confirmOrder()`

Previously we had:

```java
if (order.getStatus() == OrderStatus.CONFIRMED) {
    return;
}

if (order.getStatus() == OrderStatus.CANCELLED) {
    return;
}
```

Let's make the state transition explicit.

```java
@Transactional
public void confirmOrder(UUID orderId) {

    Order order = orderRepository.findById(orderId)
            .orElseThrow(() ->
                    new IllegalArgumentException(
                            "Order not found: " + orderId
                    )
            );

    switch (order.getStatus()) {

        case CREATED -> {

            order.setStatus(OrderStatus.CONFIRMED);

            orderRepository.save(order);

            log.info(
                    "Order confirmed. orderId={}",
                    orderId
            );
        }

        case CONFIRMED -> {

            log.info(
                    "Duplicate PaymentCompleted ignored. " +
                    "Order is already CONFIRMED. orderId={}",
                    orderId
            );
        }

        case CANCELLED -> {

            log.warn(
                    "PaymentCompleted ignored because order " +
                    "is already CANCELLED. orderId={}",
                    orderId
            );
        }
    }
}
```

Now the business rule is very clear.

---

# 3. Improve `cancelOrder()`

```java
@Transactional
public void cancelOrder(UUID orderId) {

    Order order = orderRepository.findById(orderId)
            .orElseThrow(() ->
                    new IllegalArgumentException(
                            "Order not found: " + orderId
                    )
            );

    switch (order.getStatus()) {

        case CREATED -> {

            order.setStatus(OrderStatus.CANCELLED);

            orderRepository.save(order);

            log.info(
                    "Order cancelled. orderId={}",
                    orderId
            );
        }

        case CANCELLED -> {

            log.info(
                    "Duplicate PaymentFailed ignored. " +
                    "Order is already CANCELLED. orderId={}",
                    orderId
            );
        }

        case CONFIRMED -> {

            log.warn(
                    "PaymentFailed ignored because order " +
                    "is already CONFIRMED. orderId={}",
                    orderId
            );
        }
    }
}
```

---

# 4. Test conflicting events manually

This is an excellent experiment.

### Scenario 1

Create an order:

```text
Order = CREATED
```

Then send:

```text
PaymentFailed
```

Result:

```text
Order = CANCELLED
```

Now somehow send:

```text
PaymentCompleted
```

Your logs should say:

```text
PaymentCompleted ignored because order is already CANCELLED
```

Final state:

```text
CANCELLED
```

✅ Good.

---

# 5. But there is a deeper problem: concurrent consumers

Suppose two events arrive almost simultaneously.

```text
Thread 1                     Thread 2

Read CREATED                 Read CREATED

CONFIRM                      CANCEL
```

Both could potentially update the database.

This is called a **race condition**.

For example:

```text
T1 → reads CREATED

T2 → reads CREATED

T1 → CONFIRMED

T2 → CANCELLED
```

Final status depends on timing.

❌ Dangerous.

---

# 6. Add Optimistic Locking

This is very common in production systems.

Add a version column to `Order`.

```java
@Entity
@Table(name = "orders")
public class Order {

    @Id
    private UUID id;

    private UUID customerId;

    private BigDecimal amount;

    @Enumerated(EnumType.STRING)
    private OrderStatus status;

    @Version
    private Long version;

    // getters/setters
}
```

Hibernate will now manage:

```text
version
```

Example:

```text
id       status       version
--------------------------------
O-101    CREATED         0
```

After confirmation:

```text
O-101    CONFIRMED       1
```

---

# 7. What happens during a race condition?

Initially:

```text
Order = CREATED
Version = 0
```

Two transactions read it.

```text
Transaction A:

CREATED
version = 0


Transaction B:

CREATED
version = 0
```

Transaction A updates:

```text
UPDATE orders
SET status = CONFIRMED,
    version = 1
WHERE id = ?
AND version = 0
```

Success.

Transaction B tries:

```text
UPDATE orders
SET status = CANCELLED,
    version = 1
WHERE id = ?
AND version = 0
```

But version is no longer `0`.

So Hibernate throws:

```text
OptimisticLockException
```

This prevents silent data corruption.

---

# 8. What should we do with `OptimisticLockException`?

Don't just swallow it.

For our learning project, let it fail:

```java
@KafkaListener(...)
public void consume(...) {

    PaymentCompletedEvent event = ...;

    orderService.confirmOrder(event.orderId());
}
```

If optimistic locking fails, the Kafka message should not be considered successfully processed.

Later we will properly discuss:

- Kafka retries
    
- Dead Letter Topics
    
- Retry topics
    
- Error handlers
    
- Poison messages
    

These are important production topics.

---

# 9. Another important production issue: database event idempotency

Currently, you protect against duplicate events by checking:

```text
Order status
```

That is useful.

But consider more complex events.

For example:

```text
PaymentCompleted
```

could be received 5 times.

A production system often stores processed event IDs.

Create:

```text
processed_events
```

Example:

```text
event_id
processed_at
```

Then:

```text
Kafka Event
    ↓
Is event_id already processed?
    │
    ├── YES → Ignore
    │
    └── NO
           ↓
       Process Event
           ↓
       Save event_id
```

This gives stronger idempotency.

---

# 10. But our current events don't have an event ID

Let's improve them.

Currently:

```java
public record PaymentCompletedEvent(
        UUID paymentId,
        UUID orderId,
        UUID customerId,
        BigDecimal amount
) {}
```

We could add:

```java
UUID eventId
```

For example:

```java
public record PaymentCompletedEvent(

        UUID eventId,

        UUID paymentId,

        UUID orderId,

        UUID customerId,

        BigDecimal amount

) {
}
```

Likewise:

```java
public record PaymentFailedEvent(

        UUID eventId,

        UUID paymentId,

        UUID orderId,

        UUID customerId,

        BigDecimal amount,

        String reason

) {
}
```

But notice something important.

Your Outbox already has:

```java
private UUID id;
```

That ID can become your event ID.

So instead of generating two IDs:

```text
Outbox ID
Event ID
```

we can eventually use:

```text
Outbox ID = Event ID
```

This is a cleaner design.

---

# 11. Current architecture

Your architecture is now:

```text
                 ORDER SERVICE

              ┌─────────────┐
              │ Order DB    │
              │             │
              │ Order       │
              │ Outbox      │
              └──────┬──────┘
                     │
                  Debezium
                     │
                     ▼

                    KAFKA

                     │
                     ▼

                PAYMENT SERVICE

              ┌─────────────┐
              │ Payment DB  │
              │             │
              │ Payment     │
              │ Outbox      │
              └──────┬──────┘
                     │
                  Debezium
                     │
                     ▼

                    KAFKA

                     │
                     ▼

                 ORDER SERVICE

               CREATED
                 │
        ┌────────┴────────┐
        ▼                 ▼
    CONFIRMED         CANCELLED
```

This is already a strong distributed systems project.

---

# 12. What I recommend you implement now

For **this lecture**, do these two things:

### Required

```text
1. Explicit state transition rules
```

Use the `switch` implementation for:

```java
confirmOrder()
```

and:

```java
cancelOrder()
```

### Required

```text
2. Add @Version to Order
```

```java
@Version
private Long version;
```

Then restart your application and check the database.

You should see:

```text
version
```

in the `orders` table.

---

# 13. Do NOT add `processed_events` yet

We'll implement that properly in a dedicated lecture because it introduces an important concept:

# Inbox Pattern / Consumer Idempotency Pattern

The correct flow is:

```text
Kafka Event
     ↓
BEGIN DB TRANSACTION
     │
     ├── Check Inbox
     │
     ├── Business Operation
     │
     └── Mark Event Processed
COMMIT
```

That deserves its own practical lecture.

---

# What comes next 🔥

## Lecture 16 — Inbox Pattern

We will implement:

```text
Kafka
   ↓
Order Service Consumer
   ↓
Is event already processed?
   │
   ├── YES → Ignore
   │
   └── NO
          ↓
     Process Event
          ↓
     Save Inbox Record
```

And we'll make:

```text
Kafka Consumer
      +
Database Transaction
      +
Idempotency
```

work together.

After Lecture 16, your architecture will have:

```text
Transactional Outbox
        +
CDC / Debezium
        +
Kafka
        +
Saga
        +
Compensation
        +
Optimistic Locking
        +
Inbox Pattern
```

That is moving very close to **real production-grade event-driven architecture**.

Let's go to **Lecture 16** after you complete the `@Version` and explicit state transition changes.