# Lecture 16 — Inbox Pattern: Idempotent Kafka Consumers

Now we will solve a very important production problem:

> **What if Kafka delivers the same event more than once?**

You already made your state transitions idempotent:

```text
PaymentCompleted
    ↓
Order = CONFIRMED

PaymentCompleted again
    ↓
Already CONFIRMED → Ignore
```

That works for this simple case.

But in real applications, processing an event may involve:

```text
Event
  ↓
Update Database
  ↓
Create another record
  ↓
Call business logic
  ↓
Create Outbox event
```

We need stronger protection.

---

# 1. Why can Kafka deliver duplicates?

Imagine this:

```text
Kafka
  ↓
Order Service receives PaymentCompleted
  ↓
Database updated successfully
  ↓
Order = CONFIRMED
  ↓
💥 Application crashes
```

Kafka may not have received confirmation that the message was successfully processed.

After restart:

```text
Kafka sends PaymentCompleted again
```

Therefore:

```text
Kafka delivery ≠ exactly once business processing
```

You should generally design consumers assuming:

```text
AT-LEAST-ONCE DELIVERY
```

Meaning:

```text
Event A
    ↓
May arrive once      ✅
May arrive twice     ⚠️
May arrive multiple times ⚠️
```

---

# 2. The Inbox Pattern

The Inbox Pattern stores information about events already processed.

```text
                  Kafka

                    │
                    ▼

              PaymentCompleted

                    │
                    ▼

             Order Service

                    │
                    ▼

             ┌─────────────┐
             │ Inbox Table │
             └─────────────┘
                    │
            Already exists?
             /           \
           YES            NO
            │              │
            ▼              ▼
          Ignore        Process
                           │
                           ▼
                    Save Inbox Record
```

---

# 3. Our Inbox table

Inside the **Order database**, create:

```text
processed_events
```

I prefer calling it:

```text
inbox_event
```

because we are implementing the **Inbox Pattern**.

The structure:

```text
inbox_event

id
event_id
event_type
processed_at
```

For example:

```text
id       event_id        event_type             processed_at

1        event-101       PaymentCompleted       2026-...
2        event-102       PaymentFailed          2026-...
```

The important field is:

```text
event_id
```

It must be unique.

---

# 4. First problem: Where does `eventId` come from?

Remember your Payment Service Outbox:

```java
OutboxEvent

id
aggregateType
aggregateId
eventType
payload
createdAt
```

We already have:

```text
OutboxEvent.id
```

That is an excellent candidate for:

```text
eventId
```

So conceptually:

```text
Payment Outbox Event
       │
       │ id = 123
       ▼
Kafka Event
       │
       ▼
Order Service Inbox
       │
       │ event_id = 123
       ▼
Duplicate detection
```

---

# 5. Important architectural improvement

Currently, your Debezium event payload may look like a nested JSON/string because of your current Outbox configuration.

For the Inbox Pattern, the consumer needs a reliable event identifier.

We should add an event ID **inside the event payload**.

So modify:

## `PaymentCompletedEvent`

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

And:

## `PaymentFailedEvent`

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

Now every business event carries its identity.

---

# 6. Generate the Event ID correctly

When Payment Service creates the Outbox event, do this:

```java
UUID eventId = UUID.randomUUID();
```

Then:

```java
PaymentCompletedEvent event =
        new PaymentCompletedEvent(
                eventId,
                payment.getId(),
                payment.getOrderId(),
                payment.getCustomerId(),
                payment.getAmount()
        );
```

Then use the **same ID** for the Outbox:

```java
OutboxEvent outboxEvent =
        OutboxEvent.builder()
                .id(eventId)
                .aggregateType("Payment")
                .aggregateId(payment.getId())
                .eventType("PaymentCompleted")
                .payload(payload)
                .createdAt(Instant.now())
                .build();
```

So:

```text
eventId
   │
   ├── Event.eventId
   │
   └── OutboxEvent.id
```

This is important.

We don't want:

```text
Event ID = AAA
Outbox ID = BBB
```

unless there is a specific reason.

---

# 7. Create `InboxEvent` Entity

Inside Order Service:

```text
order-service
└── inbox
    ├── InboxEvent.java
    └── InboxEventRepository.java
```

Create:

```java
package com.example.orderservice.inbox;

import jakarta.persistence.*;
import lombok.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(
        name = "inbox_event",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_inbox_event_event_id",
                        columnNames = "event_id"
                )
        }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class InboxEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(
            name = "event_id",
            nullable = false,
            unique = true
    )
    private UUID eventId;

    @Column(
            name = "event_type",
            nullable = false
    )
    private String eventType;

    @Column(
            name = "processed_at",
            nullable = false
    )
    private Instant processedAt;
}
```

---

# 8. Why use a unique database constraint?

This is extremely important.

Suppose two consumers somehow process the same event concurrently.

Both execute:

```text
Does event exist?

NO
```

Both try:

```text
INSERT inbox_event
```

Without a unique constraint:

```text
Duplicate records possible ❌
```

With:

```text
UNIQUE(event_id)
```

the database protects us.

Only one can successfully insert:

```text
Consumer A → INSERT → SUCCESS
Consumer B → INSERT → FAIL
```

The database becomes the final protection.

---

# 9. Create the Repository

```java
package com.example.orderservice.inbox;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface InboxEventRepository
        extends JpaRepository<InboxEvent, UUID> {

    boolean existsByEventId(UUID eventId);
}
```

---

# 10. Create an `InboxService`

Do not put all Inbox logic directly inside the Kafka Consumer.

Let's keep our architecture clean.

```text
Kafka Consumer
      ↓
Order Service
      ↓
Inbox Service
```

Create:

```java
package com.example.orderservice.inbox;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class InboxService {

    private final InboxEventRepository inboxEventRepository;

    public boolean alreadyProcessed(UUID eventId) {

        return inboxEventRepository
                .existsByEventId(eventId);
    }

    public void markProcessed(
            UUID eventId,
            String eventType
    ) {

        InboxEvent event =
                InboxEvent.builder()
                        .eventId(eventId)
                        .eventType(eventType)
                        .processedAt(Instant.now())
                        .build();

        inboxEventRepository.save(event);
    }
}
```

---

# 11. ⚠️ But there is a problem with this implementation

If we do:

```java
if (!alreadyProcessed(eventId)) {

    confirmOrder();

    markProcessed();
}
```

we have:

```text
Check
  ↓
Business operation
  ↓
Save inbox
```

But these must happen inside **one database transaction**.

Otherwise:

```text
Order confirmed
       ↓
💥 Crash
       ↓
Inbox event NOT saved
```

Kafka retries.

Then:

```text
Order processed again
```

So the correct structure is:

```text
BEGIN TRANSACTION

Check Inbox

Business Operation

Save Inbox

COMMIT
```

---

# 12. Correct transactional design

We'll create one method responsible for the whole operation.

For example:

```java
@Transactional
public void handlePaymentCompleted(
        PaymentCompletedEvent event
) {

    if (inboxEventRepository
            .existsByEventId(event.eventId())) {

        log.info(
                "Duplicate event ignored. eventId={}",
                event.eventId()
        );

        return;
    }

    confirmOrder(event.orderId());

    InboxEvent inboxEvent =
            InboxEvent.builder()
                    .eventId(event.eventId())
                    .eventType("PaymentCompleted")
                    .processedAt(Instant.now())
                    .build();

    inboxEventRepository.save(inboxEvent);
}
```

Now:

```text
BEGIN
   │
   ├── Check Inbox
   │
   ├── Confirm Order
   │
   ├── Save Inbox
   │
COMMIT
```

---

# 13. Important refactoring: `confirmOrder()` transaction

Currently:

```java
@Transactional
public void confirmOrder(...)
```

And now:

```java
@Transactional
public void handlePaymentCompleted(...)
```

Spring's default propagation is:

```text
REQUIRED
```

So both operations can participate in the same transaction.

But I recommend a clearer design.

Make `handlePaymentCompleted()` the transaction boundary:

```java
@Transactional
public void handlePaymentCompleted(
        PaymentCompletedEvent event
)
```

Then call:

```java
confirmOrder(...)
```

internally.

---

# 14. Create `PaymentEventHandler`

I recommend this structure:

```text
messaging
    │
    ├── PaymentEventConsumer
    │
    └── PaymentEventHandler
```

The consumer receives Kafka messages.

The handler contains the transactional business logic.

---

## `PaymentEventHandler`

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentEventHandler {

    private final InboxEventRepository inboxEventRepository;
    private final OrderRepository orderRepository;

    @Transactional
    public void handlePaymentCompleted(
            PaymentCompletedEvent event
    ) {

        if (inboxEventRepository
                .existsByEventId(event.eventId())) {

            log.info(
                    "Duplicate PaymentCompleted ignored. eventId={}",
                    event.eventId()
            );

            return;
        }

        Order order = orderRepository
                .findById(event.orderId())
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Order not found: "
                                        + event.orderId()
                        )
                );

        switch (order.getStatus()) {

            case CREATED -> {

                order.setStatus(
                        OrderStatus.CONFIRMED
                );

                log.info(
                        "Order confirmed. orderId={}",
                        event.orderId()
                );
            }

            case CONFIRMED -> {

                log.info(
                        "Order already confirmed. orderId={}",
                        event.orderId()
                );
            }

            case CANCELLED -> {

                log.warn(
                        "Cannot confirm cancelled order. orderId={}",
                        event.orderId()
                );
            }
        }

        InboxEvent inboxEvent =
                InboxEvent.builder()
                        .eventId(event.eventId())
                        .eventType(
                                "PaymentCompleted"
                        )
                        .processedAt(
                                Instant.now()
                        )
                        .build();

        inboxEventRepository.save(inboxEvent);
    }
}
```

Notice:

```text
Order operation
      +
Inbox record
```

are inside the same transaction.

---

# 15. Update Kafka Consumer

Now your consumer becomes thin.

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentEventConsumer {

    private final ObjectMapper objectMapper;

    private final PaymentEventHandler
            paymentEventHandler;

    @KafkaListener(
            topics = "outbox.event.PaymentCompleted",
            groupId = "order-service"
    )
    public void consume(
            String message
    ) throws Exception {

        JsonNode root =
                objectMapper.readTree(message);

        String payload;

        if (root.isTextual()) {

            payload = root.asText();

        } else if (root.hasNonNull("payload")) {

            payload =
                    root.get("payload")
                            .asText();

        } else {

            payload = message;
        }

        PaymentCompletedEvent event =
                objectMapper.readValue(
                        payload,
                        PaymentCompletedEvent.class
                );

        paymentEventHandler
                .handlePaymentCompleted(event);
    }
}
```

Notice the clean separation:

```text
Consumer
    ↓
Deserialize Kafka message
    ↓
Handler
    ↓
Transactional business logic
```

This is much cleaner.

---

# 16. Add PaymentFailed handling

We should use the same pattern.

Inside `PaymentEventHandler`:

```java
@Transactional
public void handlePaymentFailed(
        PaymentFailedEvent event
) {

    if (inboxEventRepository
            .existsByEventId(event.eventId())) {

        log.info(
                "Duplicate PaymentFailed ignored. eventId={}",
                event.eventId()
        );

        return;
    }

    Order order = orderRepository
            .findById(event.orderId())
            .orElseThrow(() ->
                    new IllegalArgumentException(
                            "Order not found: "
                                    + event.orderId()
                    )
            );

    switch (order.getStatus()) {

        case CREATED -> {

            order.setStatus(
                    OrderStatus.CANCELLED
            );

            log.info(
                    "Order cancelled. orderId={}",
                    event.orderId()
            );
        }

        case CANCELLED -> {

            log.info(
                    "Order already cancelled. orderId={}",
                    event.orderId()
            );
        }

        case CONFIRMED -> {

            log.warn(
                    "Cannot cancel confirmed order. orderId={}",
                    event.orderId()
            );
        }
    }

    InboxEvent inboxEvent =
            InboxEvent.builder()
                    .eventId(event.eventId())
                    .eventType("PaymentFailed")
                    .processedAt(Instant.now())
                    .build();

    inboxEventRepository.save(inboxEvent);
}
```

---

# 17. Consumer for PaymentFailed

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentFailedEventConsumer {

    private final ObjectMapper objectMapper;

    private final PaymentEventHandler
            paymentEventHandler;

    @KafkaListener(
            topics = "outbox.event.PaymentFailed",
            groupId = "order-service"
    )
    public void consume(
            String message
    ) throws Exception {

        JsonNode root =
                objectMapper.readTree(message);

        String payload;

        if (root.isTextual()) {

            payload = root.asText();

        } else if (root.hasNonNull("payload")) {

            payload =
                    root.get("payload")
                            .asText();

        } else {

            payload = message;
        }

        PaymentFailedEvent event =
                objectMapper.readValue(
                        payload,
                        PaymentFailedEvent.class
                );

        paymentEventHandler
                .handlePaymentFailed(event);
    }
}
```

---

# 18. Test duplicate events

This is the fun experiment.

Create an order.

Suppose the Payment Service produces:

```text
eventId = ABC-123
```

Order Service receives:

```text
PaymentCompleted
eventId = ABC-123
```

Database:

```text
orders

O-101 → CONFIRMED
```

And:

```text
inbox_event

event_id = ABC-123
```

Now send the **exact same event again**.

The result:

```text
Inbox check

ABC-123 exists?

YES
```

Therefore:

```text
Ignore event
```

No business processing occurs.

---

# 19. Important improvement: Database unique constraint

Our current code first does:

```java
existsByEventId()
```

Then:

```java
save()
```

There is still a tiny concurrency window.

Two threads could do:

```text
Thread A
exists? NO

Thread B
exists? NO

Thread A → process

Thread B → process
```

The unique constraint eventually prevents duplicate Inbox records.

But ideally, production systems often use the database's uniqueness guarantee as the main deduplication mechanism.

We'll explore this more deeply when we discuss concurrency and retries.

For now, understand:

```text
Application Check
        +
Database Unique Constraint
```

is stronger than only checking in Java.

---

# 20. Our architecture now

You have reached this:

```text
                       ORDER SERVICE

                  ┌──────────────────┐
                  │                  │
                  │     Order DB     │
                  │                  │
                  │ Orders           │
                  │ Outbox           │
                  │ Inbox            │
                  └────────┬─────────┘
                           │
                        Debezium
                           │
                           ▼

                         KAFKA

                           │
                           ▼

                      PAYMENT SERVICE

                  ┌──────────────────┐
                  │                  │
                  │    Payment DB    │
                  │                  │
                  │ Payments         │
                  │ Outbox           │
                  └────────┬─────────┘
                           │
                        Debezium
                           │
                           ▼

                         KAFKA

                           │
                           ▼

                       ORDER SERVICE

                       Inbox Check
                           │
                           ▼
                    Business Operation
                           │
                           ▼
                        COMMIT
```

---

# 21. What you have learned so far 🔥

Your project now contains:

|Concept|Implemented|
|---|---|
|Independent databases|✅|
|Kafka|✅|
|Consumer groups|✅|
|Kafka partitions|✅|
|Transactional Outbox|✅|
|CDC|✅|
|Debezium|✅|
|Saga choreography|✅|
|Compensating transactions|✅|
|Idempotent state changes|✅|
|Optimistic locking|✅|
|Inbox Pattern|✅|

This is already a **very strong practical distributed systems foundation**.

---

# 22. One important warning for your current implementation

Your current message parsing:

```java
JsonNode root = mapper.readTree(message);

if (root.isTextual()) {
    payload = root.asText();
} else if (root.hasNonNull("payload")) {
    payload = root.get("payload").asText();
}
```

works because of how your current Debezium/Kafka messages are configured.

But it is not the cleanest production event contract.

In the next stages, we should improve:

```text
Raw Kafka message
        ↓
Consistent Event Envelope
        ↓
eventId
eventType
aggregateId
occurredAt
payload
```

For example:

```json
{
  "eventId": "abc-123",
  "eventType": "PaymentCompleted",
  "occurredAt": "2026-08-30T10:30:00Z",
  "payload": {
    "paymentId": "...",
    "orderId": "...",
    "customerId": "...",
    "amount": 1000
  }
}
```

That will make the architecture much cleaner.

---

# Next: Lecture 17 🔥

The next topic I strongly recommend is:

# **Kafka Consumer Failures, Retries & Dead Letter Topics**

We will deliberately create failures:

```text
Kafka Event
    ↓
Consumer
    ↓
💥 Exception
```

Then learn:

```text
Retry
  ↓
Retry
  ↓
Retry
  ↓
Dead Letter Topic
```

This is essential because:

> A production distributed system must handle failures without getting stuck or losing messages.

**Before moving to Lecture 17, implement and test the Inbox Pattern exactly as above, including sending a duplicate event and verifying that only one Inbox record exists.**

I can also create an image explaining the complete **Outbox → Debezium → Kafka → Inbox → Saga** flow.

 Inbox is the receiver-side deduplication table.

  In your project, it means:

  - outbox = events your service publishes
  - inbox = events your service receives and wants to process safely only once

  Why inbox exists:

  - Kafka can deliver the same message more than once
  - your service may crash after doing the business work but before fully finishing the message handling
  - without inbox, the same event can be applied twice

  In your case, when order-service receives PaymentCompletedEvent:

  1. Read the Kafka message
  2. Check if this eventId is already in inbox_event
  3. If yes, ignore it
  4. If no, confirm the order
  5. Save the eventId in inbox_event
  6. Commit transaction

  So inbox is basically a “processed messages” log.

  Example:

  - Kafka sends PaymentCompletedEvent(id=123)
  - order service processes it and saves 123 in inbox
  - Kafka retries the same event later
  - order service sees 123 already in inbox and skips it

  What inbox is not:

  - it is not the business data itself
  - it is not the order table
  - it is not the event publisher table
  - it is just a safety record for consumed events

  In your project:

  - OrderCreated is written to outbox in order-service
  - PaymentCompleted is consumed by order-service
  - order-service should write that consumed event to inbox

  So the simple rule is:

  - Producer side uses outbox
  - Consumer side uses inbox