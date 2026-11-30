---
notion_page_id: 3f5db6aa-17a8-815e-8d40-dae61996d7b5
---
Excellent! 🔥 That means you have completed **Lecture 20 — Manual DLT Replay**.

Your system now supports this full failure-recovery flow:

```text
PaymentCompleted
       ↓
Order Service Consumer
       ↓
❌ Processing fails
       ↓
Retry-2000
       ↓
Retry-4000
       ↓
Retry-8000
       ↓
DLT
       ↓
@DltHandler
       ↓
failed_event table
       ↓
Fix the underlying problem
       ↓
POST /failed-events/{id}/replay
       ↓
KafkaTemplate
       ↓
outbox.event.PaymentCompleted
       ↓
Same Normal Consumer
       ↓
Order CONFIRMED ✅
```

## What you have learned so far 🔥

You now have a practical implementation of:

- Kafka producers and consumers
    
- Consumer groups and partitions
    
- Independent databases per service
    
- Transactional Outbox
    
- Debezium CDC
    
- Saga choreography
    
- Compensating transactions
    
- Idempotent processing
    
- Kafka retry topics
    
- Exponential backoff
    
- Dead Letter Topics
    
- `@DltHandler`
    
- Failed event persistence
    
- Manual DLT replay
    

---

# Next: Lecture 21 — Making DLT Replay Reliable

There is still a distributed transaction problem in our current replay implementation.

We currently do something like:

```java
@Transactional
public void replay(UUID id) {

    failedEvent.setStatus(REPLAYING);

    failedEventRepository.save(failedEvent);

    kafkaTemplate.send(
        "outbox.event.PaymentCompleted",
        failedEvent.getEventKey(),
        failedEvent.getPayload()
    );
}
```

The problem:

```text
Database update
      +
Kafka publish
```

Suppose:

### Case 1

```text
DB update succeeds ✅
Kafka publish fails ❌
```

The database says:

```text
REPLAYING
```

But the event was never replayed.

### Case 2

```text
Kafka publish succeeds ✅
DB transaction fails ❌
```

The event is replayed, but the database doesn't reflect it.

So in **Lecture 21**, we'll solve this using the same principle you already learned:

# 🔥 Transactional Outbox for DLT Replay

The design will become:

```text
POST /failed-events/{id}/replay
             ↓
Database Transaction
             │
             ├── Update FailedEvent
             │       FAILED → REPLAY_REQUESTED
             │
             └── Insert Replay Event into Outbox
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
```

This will connect **DLT Replay + Transactional Outbox + CDC + Kafka** into one reliable architecture.

🚀 **Next is Lecture 21.**

I can also create an image showing the complete architecture we've built from Order → Outbox → Debezium → Kafka → Retry → DLT → Replay.