---
notion_page_id: 3f5db6aa-17a8-8116-883a-fae7b2630086
---
By **Normal Consumer**, I mean your **existing Kafka consumer that normally consumes `PaymentCompleted` events**—not the `@DltHandler`.

For example, you already have something like:

```java
@KafkaListener(
    topics = "outbox.event.PaymentCompleted",
    groupId = "order-service"
)
public void consume(String message) throws Exception {

    // Deserialize PaymentCompletedEvent

    // Call OrderService
    orderService.confirmOrder(...);
}
```

This is the **normal consumer** because it normally processes messages coming from:

```text
outbox.event.PaymentCompleted
```

---

## Your complete flow

### Normal processing

```text
Payment Service
       ↓
PaymentCompleted
       ↓
outbox.event.PaymentCompleted
       ↓
Normal Consumer 👈
       ↓
OrderService
       ↓
Order CONFIRMED
```

### If it fails

```text
Normal Consumer
       ↓
❌ Exception
       ↓
Retry Topics
       ↓
.DLT
       ↓
@DltHandler
       ↓
failed_event table
```

### Later, during replay

You fix the problem and call:

```text
POST /failed-events/{id}/replay
```

Your replay service republishes the message to:

```text
outbox.event.PaymentCompleted
```

Then **the same existing normal consumer receives it again**:

```text
failed_event
     ↓
Replay API
     ↓
KafkaTemplate
     ↓
outbox.event.PaymentCompleted
     ↓
Normal Consumer 👈 SAME CONSUMER
     ↓
OrderService.confirmOrder()
     ↓
Order CONFIRMED
```

## So you don't need to create another consumer.

You already have:

1. **Main/Normal Consumer** → processes `PaymentCompleted`
    
2. **`@DltHandler`** → handles messages after all retries fail
    

That's all for now. 👍