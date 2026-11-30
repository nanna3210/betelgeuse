---
notion_page_id: 3f5db6aa-17a8-81b9-b581-c14c72d04e7c
---
# 🎓 Lecture 21 — Reliable DLT Replay Using the Transactional Outbox

This lecture is important because we are going to connect everything you have learned:

```text
Database Transaction
        +
Transactional Outbox
        +
Debezium CDC
        +
Kafka
        +
Retry
        +
DLT
        +
Replay
```

---

# 1. Problem with our current replay implementation

Currently, we have something like:

```java
@Transactional
public void replay(UUID id) {

    FailedEvent failedEvent =
            failedEventRepository.findById(id)
                    .orElseThrow();

    failedEvent.setStatus(
            FailedEventStatus.REPLAYING
    );

    failedEventRepository.save(failedEvent);

    kafkaTemplate.send(
            "outbox.event.PaymentCompleted",
            failedEvent.getEventKey(),
            failedEvent.getPayload()
    );
}
```

This looks okay, but there is a problem.

We are doing:

```text
DATABASE
    +
KAFKA
```

inside one business operation.

---

# 2. Failure scenario ❌

Imagine:

```text
DB UPDATE succeeds
       ↓
Kafka send fails 💥
```

Then:

```text
failed_event = REPLAYING
```

But:

```text
Kafka never received the replay event.
```

The system is inconsistent.

---

Another possibility:

```text
Kafka send succeeds ✅
       ↓
DB transaction fails 💥
```

Now:

```text
Kafka received event
```

but:

```text
failed_event is still FAILED
```

Again inconsistent.

This is exactly the same problem that caused us to introduce the **Transactional Outbox** originally.

---

# 3. Solution — Use Outbox again 🔥

Instead of:

```text
FailedEvent
      ↓
KafkaTemplate.send()
```

we will do:

```text
FailedEvent
      +
Replay Outbox Event
      ↓
ONE DATABASE TRANSACTION
      ↓
COMMIT
      ↓
Debezium
      ↓
Kafka
```

Now:

```text
FailedEvent update
       +
Outbox insert
```

are in the **same database transaction**.

---

# 4. New architecture

```text
                 POST /failed-events/{id}/replay
                              │
                              ▼
                    FailedEventService
                              │
                              ▼
                    DATABASE TRANSACTION
                    ┌───────────────────┐
                    │                   │
                    │ FailedEvent       │
                    │ FAILED            │
                    │       ↓           │
                    │ REPLAY_REQUESTED  │
                    │                   │
                    │       +           │
                    │                   │
                    │ INSERT OUTBOX     │
                    │                   │
                    └─────────┬─────────┘
                              │
                            COMMIT
                              │
                              ▼
                         Debezium CDC
                              │
                              ▼
                            Kafka
                              │
                              ▼
                    PaymentCompleted Topic
                              │
                              ▼
                     Normal Order Consumer
```

---

# 5. First change — update the status enum

Currently, you have:

```java
public enum FailedEventStatus {

    FAILED,
    REPLAYING,
    REPLAYED
}
```

Change it to:

```java
public enum FailedEventStatus {

    FAILED,

    REPLAY_REQUESTED,

    REPLAYED
}
```

Why?

Because:

```text
REPLAYING
```

sounds like Kafka processing is currently happening.

But we don't actually know that.

After the database transaction commits, Debezium still needs to detect the outbox record.

So:

```text
REPLAY_REQUESTED
```

is more accurate.

It means:

> We successfully requested a replay, and the outbox record guarantees it will eventually be published.

---

# 6. Important question: Which Outbox table?

You already have an Outbox table in the **Order Service database**.

Something like:

```text
orders database

├── orders
│
├── outbox_event
│
└── failed_event
```

We will reuse:

```text
outbox_event
```

We do **not** need another outbox table.

---

# 7. Replay service — remove `KafkaTemplate`

Your current service probably has:

```java
private final KafkaTemplate<String, String> kafkaTemplate;
```

❌ Remove it.

Instead inject:

```java
private final OutboxEventRepository outboxEventRepository;
```

Now:

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class FailedEventService {

    private final FailedEventRepository failedEventRepository;
    private final OutboxEventRepository outboxEventRepository;

}
```

---

# 8. Implement reliable replay

Now let's implement it.

⚠️ I will use the same general Outbox structure you already created. You may need to adjust field names to match your existing `OutboxEvent` entity.

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class FailedEventService {

    private final FailedEventRepository failedEventRepository;
    private final OutboxEventRepository outboxEventRepository;

    @Transactional
    public void replay(UUID failedEventId) {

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
                    "Event already successfully replayed. id={}",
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
         * 1. Update FailedEvent status
         */

        failedEvent.setStatus(
                FailedEventStatus.REPLAY_REQUESTED
        );

        /*
         * 2. Create Outbox event
         */

        OutboxEvent outboxEvent =
                OutboxEvent.builder()
                        .id(UUID.randomUUID())
                        .aggregateType("FailedEventReplay")
                        .aggregateId(failedEvent.getId())
                        .eventType("PaymentCompleted")
                        .payload(failedEvent.getPayload())
                        .createdAt(Instant.now())
                        .build();

        /*
         * 3. Save Outbox
         */

        outboxEventRepository.save(outboxEvent);

        log.info(
                "Replay requested successfully. failedEventId={}",
                failedEventId
        );
    }
}
```

Notice:

```java
failedEvent.setStatus(...)
```

and:

```java
outboxEventRepository.save(...)
```

are inside:

```java
@Transactional
```

---

# 9. What happens in the database?

When you call:

```text
POST /failed-events/{id}/replay
```

The transaction does:

```text
BEGIN TRANSACTION

UPDATE failed_event

SET status = REPLAY_REQUESTED


INSERT INTO outbox_event
(
    event_type,
    payload
)

COMMIT
```

So we get:

```text
Either BOTH happen
```

or:

```text
Neither happens.
```

This is exactly what we want.

---

# 10. Now Debezium does the Kafka publishing

After commit:

```text
outbox_event
     ↓
Debezium detects INSERT
     ↓
Kafka
```

Your existing Debezium Outbox Event Router will create the topic based on:

```java
.eventType("PaymentCompleted")
```

Therefore:

```text
outbox.event.PaymentCompleted
```

will receive the replayed message.

Then:

```text
outbox.event.PaymentCompleted
          ↓
Order Service Consumer
          ↓
orderService.confirmOrder(...)
```

---

# 11. Full replay flow 🔥

```text
                    failed_event
                    status=FAILED
                         │
                         │
                         ▼
           POST /failed-events/{id}/replay
                         │
                         ▼
                 FailedEventService
                         │
                         ▼
               @Transactional
                         │
          ┌──────────────┴──────────────┐
          │                             │
          ▼                             ▼
 FailedEvent status               Outbox Event
 REPLAY_REQUESTED                 PaymentCompleted
          │                             │
          └──────────────┬──────────────┘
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
          outbox.event.PaymentCompleted
                         │
                         ▼
                  Order Consumer
                         │
                         ▼
                   Order CONFIRMED
```

---

# 12. Test database failure

This is an important experiment.

Temporarily cause an exception **after changing the status but before saving the Outbox**:

```java
failedEvent.setStatus(
        FailedEventStatus.REPLAY_REQUESTED
);

throw new RuntimeException(
        "Testing transaction rollback"
);

OutboxEvent outboxEvent = ...
```

Then call:

```text
POST /failed-events/{id}/replay
```

Expected result:

```text
failed_event remains FAILED
```

And:

```text
No new Outbox event.
```

Because:

```text
TRANSACTION ROLLBACK
```

---

# 13. Test normal replay

Remove the exception.

Call:

```text
POST /failed-events/{id}/replay
```

Check:

## `failed_event`

```text
status = REPLAY_REQUESTED
```

## `outbox_event`

A new event should exist:

```text
event_type = PaymentCompleted
```

Then wait for Debezium.

You should see:

```text
outbox.event.PaymentCompleted
```

in Kafdrop.

Then your normal Order consumer should receive it.

---

# 14. But we still have one missing thing

After successful processing, our database still says:

```text
REPLAY_REQUESTED
```

How do we change it to:

```text
REPLAYED
```

?

We need the consumer to know:

> Which `FailedEvent` was replayed?

Currently, the replayed payload is just:

```json
{
  "paymentId": "...",
  "orderId": "..."
}
```

The consumer cannot know:

```text
FailedEvent ID = ?
```

---

# 15. The production solution — Replay ID

When replaying, we need metadata:

```text
FailedEvent
id = ABC-123
```

When the event is replayed:

```text
Event Metadata

replayId = ABC-123
```

Then:

```text
Kafka Consumer
      ↓
Successfully processes event
      ↓
Reads replayId
      ↓
UPDATE failed_event
SET status = REPLAYED
WHERE id = ABC-123
```

There are several ways to do this:

### Option A — Put replay ID inside the payload

```json
{
  "replayId": "ABC-123",
  "event": {
    "paymentId": "...",
    "orderId": "..."
  }
}
```

### Option B — Kafka headers

```text
x-replay-id = ABC-123
```

### Option C — Add an event envelope

```json
{
  "eventId": "...",
  "eventType": "PaymentCompleted",
  "payload": {},
  "replayId": "ABC-123"
}
```

For our project, we will use the cleanest approach in the **next lecture**.

---

# 🎯 Lecture 21 checklist

-  Change `REPLAYING` → `REPLAY_REQUESTED`
    
-  Remove `KafkaTemplate` from replay service
    
-  Inject `OutboxEventRepository`
    
-  Update `FailedEvent`
    
-  Create a replay Outbox event
    
-  Ensure both operations are inside one transaction
    
-  Test rollback
    
-  Test successful replay
    
-  Verify Debezium publishes the event
    
-  Verify Order consumer receives the event
    

---

## Most important lesson

Your replay operation has become:

```text
FAILED EVENT
      +
OUTBOX EVENT
```

inside one local database transaction.

So once again, we avoid:

```text
Database transaction
       +
Direct Kafka publish
```

and instead use:

```text
Database transaction
       ↓
Transactional Outbox
       ↓
CDC
       ↓
Kafka
```

🔥 This is exactly how the concepts are supposed to connect.

---

# Next: Lecture 22

In **Lecture 22**, we'll implement a proper **event envelope / replay metadata** so that after successful processing we can reliably update:

```text
FAILED
   ↓
REPLAY_REQUESTED
   ↓
REPLAYED
```

We'll also discuss an important production concept: **event identity vs business identity**.

I can also create an image explaining the complete reliable DLT replay flow.