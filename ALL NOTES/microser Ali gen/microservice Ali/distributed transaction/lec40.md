---
notion_page_id: 3f5db6aa-17a8-81de-b353-ff6beb5c9ed8
---
Excellent 🔥 You have completed **Lecture 19** successfully.

Now let's move to:

# 🎓 Lecture 20 — DLT Replay (Industry-Style)

Currently your architecture is:

```text
PaymentCompleted
      ↓
Order Service Consumer
      ↓
❌ Processing fails
      ↓
Retry Topics
      ↓
DLT
      ↓
@DltHandler
      ↓
failed_event table
```

Now suppose you fix the problem.

For example:

```text
Bug fixed ✅
Database available again ✅
External service working again ✅
```

How do we process the failed event again?

That is **DLT Replay**.

---

# 1. Two ways to replay

There are two approaches.

## Approach A — Call the business method directly

```text
failed_event
     ↓
Deserialize payload
     ↓
orderService.confirmOrder()
```

Example:

```java
PaymentCompletedEvent event =
        objectMapper.readValue(
                failedEvent.getPayload(),
                PaymentCompletedEvent.class
        );

orderService.confirmOrder(event.orderId());
```

### Problem

This bypasses Kafka:

```text
❌ Kafka consumer
❌ Retry mechanism
❌ Retry topics
❌ DLT mechanism
```

If it fails again, we must manually implement retry logic.

So this is **not our preferred approach**.

---

# 2. Approach B — Republish to Kafka ✅

This is the industry-style approach we will implement.

```text
FailedEvent DB
      │
      │ Replay
      ▼
Kafka Original Topic
      │
      ▼
Normal Consumer
      │
      ▼
Normal Processing
```

If processing fails again:

```text
Normal Consumer
      ↓
Retry
      ↓
Retry Topics
      ↓
DLT again
```

This reuses our existing infrastructure.

---

# 3. Replay architecture

```text
                     ┌──────────────────┐
                     │  failed_event DB │
                     └────────┬─────────┘
                              │
                         REPLAY REQUEST
                              │
                              ▼
                     FailedEventService
                              │
                              ▼
                       KafkaTemplate
                              │
                              ▼
                 Original Kafka Topic
                              │
                              ▼
                      Normal Consumer
                              │
                    ┌─────────┴─────────┐
                    ▼                   ▼
                 SUCCESS               FAILURE
                    │                    │
                    ▼                    ▼
               REPLAYED               Retry/DLT
```

---

# 4. Add a status enum

Instead of this:

```java
private String status;
```

Let's make it better.

Create:

```java
public enum FailedEventStatus {

    FAILED,
    REPLAYING,
    REPLAYED
}
```

Then change your entity.

```java
@Enumerated(EnumType.STRING)
@Column(nullable = false)
private FailedEventStatus status;
```

Your entity becomes:

```java
@Entity
@Table(name = "failed_event")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FailedEvent {

    @Id
    private UUID id;

    @Column(nullable = false)
    private String topic;

    @Column(name = "event_key")
    private String eventKey;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String payload;

    @Column(name = "error_message", columnDefinition = "TEXT")
    private String errorMessage;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private FailedEventStatus status;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;
}
```

When creating the event:

```java
.status(FailedEventStatus.FAILED)
```

---

# 5. Important problem: Which topic do we replay to?

Your database currently stores:

```text
outbox.event.PaymentCompleted.DLT
```

❌ We should **not replay to the DLT**.

We need:

```text
outbox.event.PaymentCompleted
```

So for now, because we're specifically handling `PaymentCompleted`, we know the original topic.

Create:

```java
private static final String PAYMENT_COMPLETED_TOPIC =
        "outbox.event.PaymentCompleted";
```

Later, we'll improve this so the original topic is extracted from Kafka headers.

---

# 6. Create `FailedEventService`

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class FailedEventService {

    private static final String PAYMENT_COMPLETED_TOPIC =
            "outbox.event.PaymentCompleted";

    private final FailedEventRepository failedEventRepository;
    private final KafkaTemplate<String, String> kafkaTemplate;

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
                    "Event already replayed. id={}",
                    failedEventId
            );

            return;
        }

        failedEvent.setStatus(
                FailedEventStatus.REPLAYING
        );

        failedEventRepository.save(failedEvent);

        kafkaTemplate.send(
                PAYMENT_COMPLETED_TOPIC,
                failedEvent.getEventKey(),
                failedEvent.getPayload()
        );

        log.info(
                "Failed event republished to Kafka. id={}",
                failedEventId
        );
    }
}
```

---

# ⚠️ STOP — There is an important distributed transaction problem here

Look carefully:

```java
@Transactional
public void replay(...) {

    failedEvent.setStatus(REPLAYING);

    failedEventRepository.save(failedEvent);

    kafkaTemplate.send(...);
}
```

We are again doing:

```text
DATABASE
    +
KAFKA
```

Suppose:

```text
DB COMMIT succeeds ✅
Kafka send fails ❌
```

Then:

```text
failed_event = REPLAYING
```

but the event was never sent.

Or:

```text
Kafka send succeeds ✅
DB commit fails ❌
```

Then Kafka receives the event but DB doesn't reflect it.

🔥 This is the same distributed transaction problem we learned at the beginning.

So we should **not pretend this method is fully reliable**.

For learning purposes, let's first implement the replay flow and then improve it.

---

# 7. Add a REST Controller

```java
@RestController
@RequestMapping("/failed-events")
@RequiredArgsConstructor
public class FailedEventController {

    private final FailedEventService failedEventService;

    @PostMapping("/{id}/replay")
    public ResponseEntity<Void> replay(
            @PathVariable UUID id
    ) {

        failedEventService.replay(id);

        return ResponseEntity.accepted().build();
    }
}
```

Now you can call:

```text
POST

/failed-events/{failedEventId}/replay
```

Example:

```text
POST

http://localhost:8080/failed-events/
123e4567-e89b-12d3-a456-426614174000/replay
```

---

# 8. Test the replay

## Step 1 — Force failure

Keep:

```java
throw new RuntimeException("Testing DLT");
```

Trigger an event.

It reaches:

```text
.DLT
```

And is stored:

```text
failed_event

status = FAILED
```

---

## Step 2 — Fix the consumer

Remove:

```java
throw new RuntimeException(...);
```

Restart Order Service.

Now Order Service can successfully process:

```text
PaymentCompleted
```

---

## Step 3 — Call replay API

```text
POST /failed-events/{id}/replay
```

The application:

```text
FailedEvent
     ↓
KafkaTemplate
     ↓
outbox.event.PaymentCompleted
     ↓
Order Service Consumer
     ↓
confirmOrder()
     ↓
SUCCESS
```

You should see:

```text
Order status = CONFIRMED
```

---

# 9. But why didn't we set `REPLAYED`?

You might ask:

> After sending to Kafka, why not immediately do:

```java
failedEvent.setStatus(REPLAYED);
```

Because:

```text
Kafka published successfully
```

does **NOT** mean:

```text
Business processing succeeded.
```

Kafka only tells us:

```text
Message reached Kafka
```

The consumer could still fail.

Therefore:

```text
REPLAYED
```

should ideally mean:

> The replayed event was successfully processed.

This creates an important challenge:

```text
Replay API
   ↓
Kafka
   ↓
Consumer
   ↓
Success
   ↓
How does the consumer know which FailedEvent record to update?
```

🔥 This is where a **correlation ID / event ID** becomes important.

---

# 10. Our next improvement

Currently:

```text
FailedEvent
    │
    ▼
Kafka replay
    │
    ▼
Consumer
```

But the consumer doesn't know:

```text
Which FailedEvent record was replayed?
```

We need:

```text
eventId
```

Example:

```text
FailedEvent
id = ABC-123
```

When replaying:

```text
Kafka Header

x-replay-id = ABC-123
```

Then:

```text
Consumer receives event
      ↓
Successfully processes
      ↓
Reads x-replay-id
      ↓
Updates:

ABC-123
status = REPLAYED
```

That will be a more robust replay design.

---

# 11. Your task for now

Implement:

-  `FailedEventStatus`
    
-  Update `FailedEvent`
    
-  Create `FailedEventService`
    
-  Inject `KafkaTemplate<String, String>`
    
-  Republish the failed payload to:
    

```text
outbox.event.PaymentCompleted
```

-  Create:
    

```text
POST /failed-events/{id}/replay
```

Then test:

```text
FAILED
   ↓
Fix consumer
   ↓
POST replay
   ↓
Kafka
   ↓
Consumer
   ↓
Order CONFIRMED
```

---

# 🔥 What we'll do immediately after

We'll improve this implementation because the current replay solution still has a problem:

```text
FailedEvent DB
       +
Kafka publish
```

That's another distributed consistency problem.

In the next lecture, we'll make DLT replay **transactionally reliable using an Outbox-style approach**, and we'll add correlation so the final status becomes:

```text
FAILED
   ↓
REPLAY_REQUESTED
   ↓
REPLAYED
```

This is where all the concepts you've learned—**Kafka, Outbox, CDC, retries, DLT, idempotency, and Saga**—start connecting into one complete architecture. 🔥