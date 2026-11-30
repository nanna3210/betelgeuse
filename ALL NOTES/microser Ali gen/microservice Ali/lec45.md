---
notion_page_id: 3f5db6aa-17a8-8169-9d46-edd39703141d
---
# 🎓 Lecture 23 — Atomic Consumer Processing: Business Update + Replay Status + Outbox

In Lecture 22, we reached this point:

```text
Kafka Message
     ↓
Order Consumer
     ↓
Confirm Order
     ↓
Mark FailedEvent as REPLAYED
```

There is still an important reliability problem.

---

# 1. The Current Problem

Imagine your consumer does this:

```java
orderService.confirmOrder(event.orderId());

failedEventService.markAsReplayed(replayId);
```

Suppose:

```text
confirmOrder()                     ✅ SUCCESS
        ↓
Application crashes 💥
        ↓
markAsReplayed()                   ❌ NOT EXECUTED
```

Now your database looks like:

```text
Order
status = CONFIRMED

FailedEvent
status = REPLAY_REQUESTED
```

This is inconsistent.

The event was successfully replayed and processed, but our failure tracking system does not know that.

---

# 2. The Solution: One Local Database Transaction

Both operations belong to the **Order Service database**.

Therefore, we don't need a distributed transaction.

We simply use one normal database transaction:

```text
BEGIN TRANSACTION

    Confirm Order

    Mark FailedEvent REPLAYED

COMMIT
```

So:

```text
Either BOTH happen
```

or:

```text
Neither happens.
```

---

# 3. The Correct Architecture

Our consumer becomes:

```text
Kafka Consumer
       │
       ▼
Application Service
       │
       ▼
@Transactional
       │
       ├── Update Order
       │
       └── Update FailedEvent
              │
              ▼
            COMMIT
```

Later, if processing creates another outgoing event:

```text
@Transactional
       │
       ├── Update Order
       │
       ├── Mark FailedEvent REPLAYED
       │
       └── Insert Outbox Event
              │
              ▼
            COMMIT
```

🔥 This is the key pattern.

---

# 4. Important Design Improvement

Your Kafka listener should ideally **not contain business transaction logic**.

Instead:

```text
KafkaListener
      ↓
Deserialize
      ↓
Call Application Service
      ↓
@Transactional
      ↓
Business Logic
```

So we will create a service responsible for processing `PaymentCompleted`.

---

# 5. Create `PaymentCompletedEventHandler`

For example:

```text
order-service
└── payment
    └── PaymentCompletedEventHandler.java
```

```java
package com.example.orderservice.payment;

import com.example.common.event.PaymentCompletedEvent;
import com.example.orderservice.failed.FailedEvent;
import com.example.orderservice.failed.FailedEventRepository;
import com.example.orderservice.failed.FailedEventStatus;
import com.example.orderservice.order.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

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

        /*
         * 1. Process business event.
         */
        orderService.confirmOrder(
                event.orderId()
        );

        /*
         * 2. If this message came from a DLT replay,
         *    mark the failed event as successfully replayed.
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
    }
}
```

---

# 6. Why Don't We Call `save()`?

You may notice:

```java
failedEvent.setStatus(
        FailedEventStatus.REPLAYED
);
```

but:

```java
failedEventRepository.save(failedEvent);
```

is not explicitly called.

That is because the entity was loaded inside:

```java
@Transactional
```

Therefore it is a **managed JPA entity**.

JPA detects the change:

```text
FAILED
   ↓
REPLAYED
```

and automatically executes the update when the transaction commits.

This is called:

# Dirty Checking

Conceptually:

```text
Transaction starts
      ↓
Entity loaded
      ↓
Entity becomes managed
      ↓
Change field
      ↓
JPA detects change
      ↓
Transaction commits
      ↓
UPDATE executed
```

You can still call `save()` if you prefer explicit code, but understanding dirty checking is important.

---

# 7. Update Your Kafka Consumer

Your Kafka consumer should now focus only on:

1. Receiving the Kafka message.
    
2. Extracting the actual payload.
    
3. Detecting replay metadata.
    
4. Calling the transactional handler.
    

Something like this:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentCompletedConsumer {

    private final ObjectMapper objectMapper;
    private final PaymentCompletedEventHandler handler;

    @KafkaListener(
            topics = "outbox.event.PaymentCompleted",
            groupId = "order-service"
    )
    public void consume(String message) throws Exception {

        /*
         * Step 1:
         * Extract actual payload from the message.
         *
         * Use the extraction logic that is already
         * working in your project.
         */
        String payload = extractPayload(message);

        JsonNode root =
                objectMapper.readTree(payload);

        UUID replayId = null;

        PaymentCompletedEvent event;

        /*
         * Step 2:
         * Determine whether this is a replay envelope.
         */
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

            log.info(
                    "Received replayed PaymentCompleted event. replayId={}",
                    replayId
            );

        } else {

            event =
                    objectMapper.readValue(
                            payload,
                            PaymentCompletedEvent.class
                    );

            log.info(
                    "Received normal PaymentCompleted event"
            );
        }

        /*
         * Step 3:
         * Delegate transaction to application service.
         */
        handler.handle(
                event,
                replayId
        );
    }

    private String extractPayload(String message)
            throws Exception {

        JsonNode root =
                objectMapper.readTree(message);

        if (root.isTextual()) {
            return root.asText();
        }

        if (root.hasNonNull("payload")) {
            return root.get("payload").asText();
        }

        return message;
    }
}
```

---

# 8. What Happens if Business Processing Fails?

Suppose:

```java
orderService.confirmOrder(
        event.orderId()
);
```

throws:

```text
RuntimeException
```

Then:

```text
@Transactional
      ↓
Order update ❌ ROLLED BACK
      ↓
FailedEvent update ❌ ROLLED BACK
```

The exception then propagates back to the Kafka listener.

Because you already have:

```java
@RetryableTopic(...)
```

Kafka processing goes:

```text
Consumer
    ↓
❌ Exception
    ↓
Retry Topic
    ↓
Retry Topic
    ↓
Retry Topic
    ↓
DLT
```

So everything still works.

---

# 9. Full Failure Scenario

Imagine a replayed event.

Current state:

```text
Order
status = PAYMENT_COMPLETED

FailedEvent
status = REPLAY_REQUESTED
```

Consumer receives:

```json
{
  "eventId": "E-999",
  "eventType": "PaymentCompleted",
  "replayId": "F-123",
  "payload": {
    "paymentId": "P-100",
    "orderId": "O-100"
  }
}
```

The handler starts:

```text
BEGIN TRANSACTION
```

Then:

```text
1. Confirm Order
       ↓
2. Mark FailedEvent REPLAYED
       ↓
COMMIT
```

Final state:

```text
Order
status = CONFIRMED

FailedEvent
status = REPLAYED
```

Both changes are committed together.

---

# 10. Add an Outbox Event — The Next Level

Now let's think one step further.

What if confirming the order should produce:

```text
OrderConfirmed
```

event?

Then the transaction should become:

```text
BEGIN TRANSACTION

    UPDATE orders
    SET status = CONFIRMED

    UPDATE failed_event
    SET status = REPLAYED

    INSERT INTO outbox_event
    (
        event_type = OrderConfirmed
    )

COMMIT
```

Architecture:

```text
PaymentCompleted Consumer
          │
          ▼
@Transactional
          │
    ┌─────┼───────────────┐
    │     │               │
    ▼     ▼               ▼
 Order   FailedEvent     Outbox
 CONFIRM REPLAYED      OrderConfirmed
    │     │               │
    └─────┴───────────────┘
              │
            COMMIT
              │
              ▼
           Debezium
              │
              ▼
             Kafka
```

This is the real power of combining:

```text
Local Transaction
+
Transactional Outbox
```

---

# 11. Should We Implement `OrderConfirmed` Now?

Yes—but first, let's make Lecture 23 work **without adding another event**.

Your task is to prove that this transaction is atomic.

---

# 12. Test Atomicity

Temporarily modify the handler:

```java
@Transactional
public void handle(
        PaymentCompletedEvent event,
        UUID replayId
) {

    orderService.confirmOrder(
            event.orderId()
    );

    if (replayId != null) {

        FailedEvent failedEvent =
                failedEventRepository
                        .findById(replayId)
                        .orElseThrow();

        failedEvent.setStatus(
                FailedEventStatus.REPLAYED
        );
    }

    throw new RuntimeException(
            "Testing transaction rollback"
    );
}
```

Trigger a replay.

Expected:

```text
Order confirmed ❌
FailedEvent replayed ❌
```

Both should roll back.

Your database should remain:

```text
Order
status = previous status

FailedEvent
status = REPLAY_REQUESTED
```

---

# 13. Then Test Success

Remove:

```java
throw new RuntimeException(
        "Testing transaction rollback"
);
```

Replay again.

Now:

```text
Order
status = CONFIRMED
```

and:

```text
FailedEvent
status = REPLAYED
```

should happen together.

---

# 14. Important Kafka Detail

Your Kafka consumer offset is separate from your database transaction.

Conceptually:

```text
Kafka offset
     +
Database transaction
```

are not automatically one transaction.

Therefore, a possible scenario is:

```text
Database COMMIT succeeds
        ↓
Application crashes
        ↓
Kafka offset not committed
        ↓
Kafka delivers message again
```

This is why **idempotency** remains extremely important.

For example:

```java
orderService.confirmOrder(event.orderId());
```

must be safe if called more than once.

This is a fundamental concept:

```text
Transactional Outbox
does NOT remove
the need for Idempotency.
```

---

# 15. Where You Are Now

You have now connected:

```text
Kafka Consumer
      ↓
Retry
      ↓
DLT
      ↓
Failed Event DB
      ↓
Replay
      ↓
Transactional Outbox
      ↓
Debezium
      ↓
Kafka
      ↓
Transactional Business Processing
      ↓
REPLAYED
```

And inside your Order Service:

```text
ONE LOCAL TRANSACTION

Business Update
      +
Replay Status Update
```

---

# 🎯 Lecture 23 Checklist

-  Create `PaymentCompletedEventHandler`
    
-  Move business processing from Kafka listener into handler
    
-  Add `@Transactional`
    
-  Process `PaymentCompletedEvent`
    
-  If `replayId != null`, update `FailedEvent` to `REPLAYED`
    
-  Let exceptions propagate to Kafka
    
-  Test rollback with a forced exception
    
-  Verify both database changes roll back
    
-  Remove the exception
    
-  Verify both database changes commit
    

---

# Next: 🎓 Lecture 24

In the next lecture, we will complete the transaction by adding:

```text
Order update
     +
FailedEvent REPLAYED
     +
OrderConfirmed Outbox Event
```

inside **one local database transaction**.

Then Debezium will publish `OrderConfirmed`, and we will have a complete reliable event chain:

```text
PaymentCompleted
      ↓
Confirm Order
      ↓
OrderConfirmed Outbox
      ↓
Debezium
      ↓
Kafka
```

This is where the whole system starts looking like a real production event-driven microservice architecture.

I can also create an image explaining the complete atomic transaction flow.