---
notion_page_id: 3f5db6aa-17a8-81bc-85a7-f87bcdcbd763
---
# 🎓 Lecture 24 — Atomic Business Update + Failed Event Status + Outbox Event

Now we will complete the pattern we started in Lecture 23.

Currently, when `PaymentCompleted` is consumed, we have:

```text
PaymentCompleted
       ↓
Order Consumer
       ↓
@Transactional
       ↓
Confirm Order
       +
Mark FailedEvent REPLAYED
       ↓
COMMIT
```

Now we will add an outgoing event:

```text
OrderConfirmed
```

So the transaction becomes:

```text
BEGIN TRANSACTION

    1. Update Order → CONFIRMED

    2. Update FailedEvent → REPLAYED
       (only for replayed messages)

    3. Insert OrderConfirmed into Outbox

COMMIT
```

🔥 This is a very important production pattern.

---

# 1. Why do we need `OrderConfirmed`?

Our Order Service consumes:

```text
PaymentCompleted
```

After successfully processing it, the Order Service changes:

```text
Order

PAYMENT_COMPLETED
        ↓
CONFIRMED
```

Other services may need to know this.

For example:

```text
OrderConfirmed
       │
       ├── Inventory Service
       │
       ├── Shipping Service
       │
       └── Notification Service
```

So the Order Service should publish:

```text
OrderConfirmed
```

But remember:

❌ Don't directly do this:

```java
orderRepository.save(order);

kafkaTemplate.send(
    "OrderConfirmed",
    event
);
```

Because:

```text
DATABASE
    +
KAFKA
```

creates the distributed consistency problem again.

Instead:

```text
Order DB Transaction
        ↓
Order update
        +
Outbox insert
        ↓
COMMIT
        ↓
Debezium
        ↓
Kafka
```

---

# 2. Our new architecture

```text
                    PaymentCompleted
                           │
                           ▼
                  Order Kafka Consumer
                           │
                           ▼
            PaymentCompletedEventHandler
                           │
                    @Transactional
                           │
       ┌───────────────────┼───────────────────┐
       │                   │                   │
       ▼                   ▼                   ▼
 Confirm Order       FailedEvent          Outbox Event
                     → REPLAYED          OrderConfirmed
       │                   │                   │
       └───────────────────┴───────────────────┘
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
                outbox.event.OrderConfirmed
```

---

# 3. Create `OrderConfirmedEvent`

Since you already have a **common module**, put the event there.

For example:

```text
common
└── event
    ├── OrderCreatedEvent
    ├── PaymentCompletedEvent
    └── OrderConfirmedEvent
```

```java
package com.example.common.event;

import java.time.Instant;
import java.util.UUID;

public record OrderConfirmedEvent(
        UUID orderId,
        UUID customerId,
        Instant confirmedAt
) {
}
```

### Why include `customerId`?

Because other services might need to know:

```text
Which customer owns this order?
```

However, adjust this according to the fields that actually exist in your `Order` entity.

---

# 4. Important design principle

The event should contain enough information for consumers.

For example:

```text
OrderConfirmed
```

could contain:

```java
public record OrderConfirmedEvent(
        UUID orderId,
        UUID customerId,
        Instant confirmedAt
) {
}
```

A consumer should ideally not need to call the Order Service synchronously just to understand basic information about the event.

---

# 5. Modify `PaymentCompletedEventHandler`

Previously:

```java
@Service
@RequiredArgsConstructor
public class PaymentCompletedEventHandler {

    private final OrderService orderService;
    private final FailedEventRepository failedEventRepository;

    @Transactional
    public void handle(
            PaymentCompletedEvent event,
            UUID replayId
    ) {

        orderService.confirmOrder(event.orderId());

        if (replayId != null) {

            FailedEvent failedEvent =
                    failedEventRepository
                            .findById(replayId)
                            .orElseThrow();

            failedEvent.setStatus(
                    FailedEventStatus.REPLAYED
            );
        }
    }
}
```

Now we add:

```java
private final OutboxEventRepository outboxEventRepository;
```

and:

```java
private final ObjectMapper objectMapper;
```

---

# 6. Full handler implementation

Below is the structure I recommend.

⚠️ You may need to adjust `OutboxEvent` field names according to your existing entity.

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentCompletedEventHandler {

    private final OrderService orderService;
    private final FailedEventRepository failedEventRepository;
    private final OutboxEventRepository outboxEventRepository;
    private final ObjectMapper objectMapper;

    @Transactional
    public void handle(
            PaymentCompletedEvent event,
            UUID replayId
    ) throws JsonProcessingException {

        /*
         * 1. Confirm the order.
         */
        Order order =
                orderService.confirmOrder(
                        event.orderId()
                );

        /*
         * 2. If this was a replay,
         * mark the failed event as successfully replayed.
         */
        if (replayId != null) {

            FailedEvent failedEvent =
                    failedEventRepository
                            .findById(replayId)
                            .orElseThrow(() ->
                                    new IllegalStateException(
                                            "Failed event not found: "
                                                    + replayId
                                    )
                            );

            failedEvent.setStatus(
                    FailedEventStatus.REPLAYED
            );
        }

        /*
         * 3. Create OrderConfirmed event.
         */
        OrderConfirmedEvent orderConfirmedEvent =
                new OrderConfirmedEvent(
                        order.getId(),
                        order.getCustomerId(),
                        Instant.now()
                );

        /*
         * 4. Serialize event.
         */
        String payload =
                objectMapper.writeValueAsString(
                        orderConfirmedEvent
                );

        /*
         * 5. Save Outbox event.
         */
        OutboxEvent outboxEvent =
                OutboxEvent.builder()
                        .id(UUID.randomUUID())
                        .aggregateType("Order")
                        .aggregateId(order.getId())
                        .eventType("OrderConfirmed")
                        .payload(payload)
                        .createdAt(Instant.now())
                        .build();

        outboxEventRepository.save(outboxEvent);

        log.info(
                "Order confirmed and OrderConfirmed event added to Outbox. orderId={}",
                order.getId()
        );
    }
}
```

---

# 7. One important question: Does `confirmOrder()` return `Order`?

Previously, we used:

```java
orderService.confirmOrder(event.orderId());
```

But now we need information from the order:

```java
order.getId()
order.getCustomerId()
```

So we have two options.

## Option A — Return the `Order`

```java
public Order confirmOrder(UUID orderId) {

    Order order =
            orderRepository.findById(orderId)
                    .orElseThrow();

    order.confirm();

    return order;
}
```

Then:

```java
Order order =
        orderService.confirmOrder(
                event.orderId()
        );
```

This is simple for our current project.

---

## Option B — Load the order separately

```java
orderService.confirmOrder(event.orderId());

Order order =
        orderRepository.findById(event.orderId())
                .orElseThrow();
```

This works, but Option A is cleaner here.

---

# 8. What does the database transaction look like?

Suppose the event is a normal event:

```text
BEGIN

UPDATE orders
SET status = CONFIRMED


INSERT INTO outbox_event
(
    event_type = 'OrderConfirmed'
)

COMMIT
```

---

If it is a replay:

```text
BEGIN

UPDATE orders
SET status = CONFIRMED


UPDATE failed_event
SET status = REPLAYED


INSERT INTO outbox_event
(
    event_type = 'OrderConfirmed'
)

COMMIT
```

🔥 This is exactly what we want.

---

# 9. Failure scenario

Imagine:

```text
Order update                   ✅
FailedEvent update             ✅
Outbox insert                  💥 FAILS
```

Because everything is inside:

```java
@Transactional
```

the result is:

```text
Order update          ROLLBACK
FailedEvent update    ROLLBACK
Outbox                ROLLBACK
```

Final state:

```text
Nothing partially completed.
```

That is the benefit of a **local database transaction**.

---

# 10. What happens after commit?

After the transaction successfully commits:

```text
outbox_event
       │
       ▼
Debezium detects INSERT
       │
       ▼
Kafka
       │
       ▼
outbox.event.OrderConfirmed
```

Now Kafdrop should show:

```text
outbox.event.OrderConfirmed
```

🎉

---

# 11. Add a temporary consumer for testing

At this point, you don't necessarily need another microservice.

Create a temporary consumer to verify the event.

For example, in another service or simply for learning purposes:

```java
@Component
@Slf4j
public class OrderConfirmedConsumer {

    @KafkaListener(
            topics = "outbox.event.OrderConfirmed",
            groupId = "order-confirmed-test"
    )
    public void consume(String message) {

        log.info(
                "Received OrderConfirmed: {}",
                message
        );
    }
}
```

This is just for testing.

Later, this could be:

```text
Inventory Service
```

or:

```text
Shipping Service
```

---

# 12. Test normal processing

Trigger:

```text
OrderCreated
      ↓
Payment Service
      ↓
PaymentCompleted
      ↓
Order Service
      ↓
Order CONFIRMED
      ↓
Outbox OrderConfirmed
      ↓
Debezium
      ↓
Kafka
```

Verify:

### Orders table

```text
status = CONFIRMED
```

### Outbox table

```text
eventType = OrderConfirmed
```

### Kafka

```text
outbox.event.OrderConfirmed
```

---

# 13. Test replay processing

Now test the complete advanced flow.

## Step 1

Force failure:

```text
PaymentCompleted
      ↓
Order Service ❌
      ↓
Retry
      ↓
Retry
      ↓
DLT
      ↓
FailedEvent
```

Database:

```text
FailedEvent = FAILED
```

---

## Step 2

Fix the problem.

---

## Step 3

Replay:

```text
POST /failed-events/{id}/replay
```

This creates:

```text
FailedEvent = REPLAY_REQUESTED
        +
Replay Outbox Event
```

Then:

```text
Debezium
     ↓
Kafka
     ↓
PaymentCompleted
```

---

## Step 4

Order Service consumes it.

Inside **one transaction**:

```text
Confirm Order
      +
FailedEvent → REPLAYED
      +
OrderConfirmed Outbox Event
```

Then:

```text
COMMIT
```

Afterward:

```text
Debezium
     ↓
Kafka
     ↓
OrderConfirmed
```

🔥 Now your complete system has a reliable recovery chain.

---

# 14. One subtle problem: Duplicate `OrderConfirmed`

Let's think like a production engineer.

Kafka gives us **at-least-once delivery**.

Suppose:

```text
Order confirmed
        +
OrderConfirmed outbox inserted
        +
DB committed
```

Then:

```text
💥 Application crashes before Kafka offset commit
```

Kafka sends `PaymentCompleted` again.

What happens?

Potentially:

```text
OrderConfirmed
```

could be produced twice.

So our next challenge is:

# **Idempotency + Outgoing Event Deduplication**

We must ensure:

```text
PaymentCompleted delivered twice
        ↓
Order confirmed once
        ↓
OrderConfirmed emitted once
```

This is extremely important.

---

# 🎯 Lecture 24 Checklist

-  Create `OrderConfirmedEvent`
    
-  Put it in the common module
    
-  Add `OutboxEventRepository` to the handler
    
-  Add `ObjectMapper`
    
-  Confirm the order
    
-  Mark replay as `REPLAYED` when applicable
    
-  Create `OrderConfirmedEvent`
    
-  Insert it into the Outbox
    
-  Verify all operations are in one `@Transactional`
    
-  Verify Debezium publishes `OrderConfirmed`
    
-  Verify in Kafdrop
    

---

# 🏆 Your architecture now

```text
OrderCreated
    ↓
Outbox
    ↓
Debezium
    ↓
Kafka
    ↓
Payment Service
    ↓
PaymentCompleted
    ↓
Outbox
    ↓
Debezium
    ↓
Kafka
    ↓
Order Service
    ↓
┌─────────────────────────────┐
│      LOCAL TRANSACTION      │
├─────────────────────────────┤
│ Confirm Order               │
│ Mark Replay REPLAYED        │
│ Insert OrderConfirmed Outbox│
└──────────────┬──────────────┘
               ↓
             COMMIT
               ↓
            Debezium
               ↓
             Kafka
               ↓
        OrderConfirmed
```

## Next: 🎓 Lecture 25

In the next lecture, we'll solve the **duplicate processing problem properly** using an **Inbox / Processed Events pattern**.

The goal will be:

```text
Same Kafka message arrives twice
             ↓
First time → Process ✅
Second time → Ignore safely ✅
```

This is one of the most important patterns in real-world event-driven microservices.

I can also create an image explaining the complete **OrderConfirmed transactional flow**.