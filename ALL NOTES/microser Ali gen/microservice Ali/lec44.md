---
notion_page_id: 3f5db6aa-17a8-81e7-acb4-c5fa4cf82268
---
# 🎓 Lecture 22 — Event Envelope, Replay Metadata & Reliable `REPLAYED` Status

In Lecture 21, we solved this problem:

```text
FailedEvent DB update
        +
Replay publication
```

by using:

```text
FailedEvent
      +
OutboxEvent
      ↓
Same DB transaction
      ↓
Debezium
      ↓
Kafka
```

But we still have one problem.

---

# 1. The missing link

Suppose we have:

```text
FailedEvent

id = F-123
status = REPLAY_REQUESTED
```

We replay it.

```text
FailedEvent F-123
       ↓
Outbox
       ↓
Debezium
       ↓
Kafka
       ↓
Order Consumer
       ↓
Successfully processed
```

Now we want:

```text
F-123

REPLAY_REQUESTED
       ↓
REPLAYED
```

But how does the consumer know that this Kafka message came from:

```text
FailedEvent = F-123
```

Currently, the payload is probably just:

```json
{
  "paymentId": "...",
  "orderId": "...",
  "customerId": "...",
  "amount": 100
}
```

There is no information about:

```text
FailedEvent ID
```

So we need **event metadata**.

---

# 2. Event Envelope

Instead of sending only:

```json
{
  "paymentId": "P-100",
  "orderId": "O-100"
}
```

we can wrap the event.

```json
{
  "eventId": "E-123",
  "eventType": "PaymentCompleted",
  "replayId": "F-123",
  "payload": {
    "paymentId": "P-100",
    "orderId": "O-100"
  }
}
```

This outer object is called an:

# **Event Envelope**

```text
┌─────────────────────────────────┐
│          EVENT ENVELOPE         │
├─────────────────────────────────┤
│ eventId                         │
│ eventType                       │
│ replayId                        │
│                                 │
│ payload                         │
│   ├── paymentId                 │
│   ├── orderId                   │
│   └── amount                    │
└─────────────────────────────────┘
```

---

# 3. Important concept: Event ID vs Business ID

This is very important.

Suppose:

```text
Order ID = O-100
```

That identifies the business object:

```text
Order
```

But:

```text
Event ID = E-100
```

identifies one particular message/event.

For example:

```text
Order O-100
      │
      ├── Event E-1: OrderCreated
      │
      ├── Event E-2: OrderConfirmed
      │
      └── Event E-3: OrderShipped
```

So:

```text
Business ID != Event ID
```

Also:

```text
Failed Event ID != Event ID
```

Example:

```text
Event ID        = E-100
Failed Event ID = F-200
```

The failed event record represents a **processing failure**.

The event ID represents the **message itself**.

---

# 4. Our approach for this project

We don't want to completely redesign all your existing events yet.

Your current events are already working.

So we will introduce an envelope primarily for **replayed events**.

This allows us to add:

```text
replayId
```

without changing your original:

```java
PaymentCompletedEvent
```

---

# 5. Create `EventEnvelope`

Since you have a common module, this is a good place for it.

Create:

```text
common
└── event
    └── EventEnvelope.java
```

```java
package com.example.common.event;

import java.time.Instant;
import java.util.UUID;

public record EventEnvelope<T>(
        UUID eventId,
        String eventType,
        UUID replayId,
        Instant createdAt,
        T payload
) {
}
```

The fields are:

|Field|Purpose|
|---|---|
|`eventId`|Identifies this event/message|
|`eventType`|Example: `PaymentCompleted`|
|`replayId`|Links the replay to `FailedEvent`|
|`createdAt`|Event creation time|
|`payload`|Actual business event|

---

# 6. Original events vs replay events

A normal event could look like:

```text
Payment Service
       ↓
PaymentCompletedEvent
       ↓
Outbox
       ↓
Kafka
```

A replayed event:

```text
FailedEvent
       ↓
EventEnvelope
       │
       ├── eventId
       ├── eventType
       ├── replayId
       └── payload
               ↓
       PaymentCompletedEvent
```

---

# 7. Modify the replay service

In Lecture 21, we were doing something like:

```java
.payload(failedEvent.getPayload())
```

Now we'll create an envelope.

First inject:

```java
private final ObjectMapper objectMapper;
```

So:

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class FailedEventService {

    private final FailedEventRepository failedEventRepository;
    private final OutboxEventRepository outboxEventRepository;
    private final ObjectMapper objectMapper;

}
```

Now modify the replay method.

---

# 8. Deserialize the original event

Remember your failed payload contains the original `PaymentCompletedEvent`.

So:

```java
PaymentCompletedEvent paymentCompletedEvent =
        objectMapper.readValue(
                failedEvent.getPayload(),
                PaymentCompletedEvent.class
        );
```

---

# 9. Create the envelope

```java
EventEnvelope<PaymentCompletedEvent> envelope =
        new EventEnvelope<>(
                UUID.randomUUID(),
                "PaymentCompleted",
                failedEvent.getId(),
                Instant.now(),
                paymentCompletedEvent
        );
```

Notice:

```java
failedEvent.getId()
```

becomes:

```text
replayId
```

For example:

```text
FailedEvent

id = F-123
```

Then:

```json
{
  "eventId": "E-999",
  "eventType": "PaymentCompleted",
  "replayId": "F-123",
  "payload": {
    "paymentId": "P-1",
    "orderId": "O-1"
  }
}
```

---

# 10. Serialize the envelope

```java
String envelopeJson =
        objectMapper.writeValueAsString(
                envelope
        );
```

Now put this into the Outbox.

---

# 11. Full replay service

Your implementation should be approximately like this:

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class FailedEventService {

    private final FailedEventRepository failedEventRepository;
    private final OutboxEventRepository outboxEventRepository;
    private final ObjectMapper objectMapper;

    @Transactional
    public void replay(UUID failedEventId)
            throws JsonProcessingException {

        FailedEvent failedEvent =
                failedEventRepository.findById(failedEventId)
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Failed event not found: "
                                                + failedEventId
                                )
                        );

        if (failedEvent.getStatus()
                == FailedEventStatus.REPLAYED) {

            log.info(
                    "Event already replayed successfully. id={}",
                    failedEventId
            );

            return;
        }

        if (failedEvent.getStatus()
                == FailedEventStatus.REPLAY_REQUESTED) {

            log.info(
                    "Replay already requested. id={}",
                    failedEventId
            );

            return;
        }

        /*
         * Deserialize original business event.
         */
        PaymentCompletedEvent event =
                objectMapper.readValue(
                        failedEvent.getPayload(),
                        PaymentCompletedEvent.class
                );

        /*
         * Create replay envelope.
         */
        EventEnvelope<PaymentCompletedEvent> envelope =
                new EventEnvelope<>(
                        UUID.randomUUID(),
                        "PaymentCompleted",
                        failedEvent.getId(),
                        Instant.now(),
                        event
                );

        String envelopeJson =
                objectMapper.writeValueAsString(
                        envelope
                );

        /*
         * Update failed event.
         */
        failedEvent.setStatus(
                FailedEventStatus.REPLAY_REQUESTED
        );

        /*
         * Create Outbox record.
         */
        OutboxEvent outboxEvent =
                OutboxEvent.builder()
                        .id(UUID.randomUUID())
                        .aggregateType("FailedEventReplay")
                        .aggregateId(failedEvent.getId())
                        .eventType("PaymentCompleted")
                        .payload(envelopeJson)
                        .createdAt(Instant.now())
                        .build();

        outboxEventRepository.save(outboxEvent);

        log.info(
                "Replay requested. failedEventId={}",
                failedEventId
        );
    }
}
```

---

# ⚠️ Important issue

Your **normal consumer currently expects this**:

```text
PaymentCompletedEvent
```

But now it receives:

```text
EventEnvelope<PaymentCompletedEvent>
```

So we must update the consumer.

---

# 12. Update the normal consumer

Previously you probably had:

```java
PaymentCompletedEvent event =
        objectMapper.readValue(
                payload,
                PaymentCompletedEvent.class
        );
```

Now we need to detect whether the message is:

### Normal event

```json
{
  "paymentId": "...",
  "orderId": "..."
}
```

or:

### Replay event

```json
{
  "eventId": "...",
  "eventType": "PaymentCompleted",
  "replayId": "...",
  "payload": {
    "paymentId": "...",
    "orderId": "..."
  }
}
```

---

# 13. First parse as JSON

```java
JsonNode root =
        objectMapper.readTree(message);
```

Remember, depending on your Debezium configuration, you might first have to extract the `payload`, exactly as you already did.

For now assume you have already obtained the actual business JSON:

```java
String payload = extractPayload(message);
```

Then:

```java
JsonNode root =
        objectMapper.readTree(payload);
```

---

# 14. Detect replay event

```java
UUID replayId = null;

PaymentCompletedEvent event;

if (root.has("replayId")) {

    EventEnvelope<PaymentCompletedEvent> envelope =
            objectMapper.readValue(
                    payload,
                    new TypeReference<
                            EventEnvelope<PaymentCompletedEvent>
                    >() {}
            );

    replayId = envelope.replayId();

    event = envelope.payload();

} else {

    event =
            objectMapper.readValue(
                    payload,
                    PaymentCompletedEvent.class
            );
}
```

You need:

```java
import com.fasterxml.jackson.core.type.TypeReference;
```

---

# 15. Process normally

Whether it is:

```text
Normal event
```

or:

```text
Replay event
```

the business processing is identical.

```java
orderService.confirmOrder(
        event.orderId()
);
```

Then, **only if it is a replay**, update the failed event.

---

# 16. Create a method to mark replay successful

Inside a service:

```java
@Transactional
public void markAsReplayed(UUID failedEventId) {

    FailedEvent failedEvent =
            failedEventRepository.findById(failedEventId)
                    .orElseThrow();

    failedEvent.setStatus(
            FailedEventStatus.REPLAYED
    );
}
```

Because the entity is managed by JPA, you technically don't need an explicit `save()` after changing the status, although calling it is also common and clear.

---

# 17. Full consumer logic

Conceptually:

```java
@KafkaListener(
        topics = "outbox.event.PaymentCompleted",
        groupId = "order-service"
)
public void consume(String message)
        throws Exception {

    String payload =
            extractActualPayload(message);

    JsonNode root =
            objectMapper.readTree(payload);

    UUID replayId = null;

    PaymentCompletedEvent event;

    if (root.hasNonNull("replayId")) {

        EventEnvelope<PaymentCompletedEvent> envelope =
                objectMapper.readValue(
                        payload,
                        new TypeReference<
                                EventEnvelope<PaymentCompletedEvent>
                        >() {}
                );

        replayId = envelope.replayId();

        event = envelope.payload();

    } else {

        event =
                objectMapper.readValue(
                        payload,
                        PaymentCompletedEvent.class
                );
    }

    /*
     * Normal business processing.
     */
    orderService.confirmOrder(
            event.orderId()
    );

    /*
     * Only for replay events.
     */
    if (replayId != null) {

        failedEventService.markAsReplayed(
                replayId
        );
    }
}
```

---

# 18. Full flow now 🔥

```text
Failed Event

F-123
status = FAILED
       │
       ▼
POST /failed-events/F-123/replay
       │
       ▼
DATABASE TRANSACTION
       │
       ├── FailedEvent
       │     status = REPLAY_REQUESTED
       │
       └── Outbox
              │
              │ EventEnvelope
              │
              ├── eventId = E-999
              ├── eventType = PaymentCompleted
              ├── replayId = F-123
              └── payload
                    │
                    ▼
             PaymentCompleted
       │
       ▼
COMMIT
       │
       ▼
Debezium
       │
       ▼
Kafka
       │
       ▼
Normal Consumer
       │
       ▼
Process Order
       │
       ▼
Reads replayId = F-123
       │
       ▼
FailedEvent
status = REPLAYED
```

---

# 19. Test it step by step

## Step 1 — Create failure

Force:

```java
throw new RuntimeException("Testing DLT");
```

Message goes:

```text
Retry
  ↓
Retry
  ↓
Retry
  ↓
DLT
```

Database:

```text
F-123
status = FAILED
```

---

## Step 2 — Fix the consumer

Remove the forced exception.

Restart Order Service.

---

## Step 3 — Call replay

```text
POST /failed-events/F-123/replay
```

Verify database:

```text
F-123

status = REPLAY_REQUESTED
```

Verify Outbox:

```text
eventType = PaymentCompleted
```

---

## Step 4 — Debezium

Verify Kafka:

```text
outbox.event.PaymentCompleted
```

The replayed message should now contain:

```json
{
  "eventId": "...",
  "eventType": "PaymentCompleted",
  "replayId": "F-123",
  "createdAt": "...",
  "payload": {
    "paymentId": "...",
    "orderId": "..."
  }
}
```

---

## Step 5 — Consumer

The Order Service should:

```text
Receive envelope
      ↓
Extract payload
      ↓
confirmOrder()
      ↓
Success
      ↓
Read replayId
      ↓
FAILED EVENT → REPLAYED
```

Final database:

```text
F-123

status = REPLAYED
```

🎉

---

# 20. One very important limitation

Look at this:

```java
orderService.confirmOrder(...);

failedEventService.markAsReplayed(...);
```

These are currently separate logical operations unless we carefully design the transaction boundary.

Imagine:

```text
Order CONFIRMED ✅
       ↓
💥 Application crashes
       ↓
FailedEvent remains REPLAY_REQUESTED
```

Later, this can cause confusion.

So the next step toward a stronger design is:

```text
One local transaction
```

containing:

```text
Confirm Order
      +
Mark Failed Event REPLAYED
      +
Any required outgoing Outbox event
```

That is exactly where we are heading.

---

# 🎯 Lecture 22 checklist

-  Create `EventEnvelope<T>` in the common module
    
-  Add `eventId`
    
-  Add `eventType`
    
-  Add `replayId`
    
-  Add `createdAt`
    
-  Add `payload`
    
-  Wrap replayed `PaymentCompletedEvent`
    
-  Save envelope JSON into Outbox
    
-  Update consumer to detect `replayId`
    
-  Process the actual business payload
    
-  Update `FailedEvent` to `REPLAYED`
    
-  Verify the complete flow
    

---

# What you have built now

Your replay architecture is becoming quite sophisticated:

```text
Kafka
 ↓
Consumer
 ↓
Retry
 ↓
DLT
 ↓
Failed Event DB
 ↓
Replay Request
 ↓
Transactional Outbox
 ↓
Debezium CDC
 ↓
Kafka
 ↓
Event Envelope
 ↓
Normal Consumer
 ↓
Business Processing
 ↓
REPLAYED
```

## Next: **Lecture 23**

We'll make the consumer-side operation atomic:

```text
Business update
      +
Replay status update
      +
Outgoing Outbox event
```

all inside **one local database transaction**.

This is a key step toward understanding how real event-driven systems achieve **reliable business processing without distributed transactions**.

I can also create an image explaining the complete event-envelope and replay flow.