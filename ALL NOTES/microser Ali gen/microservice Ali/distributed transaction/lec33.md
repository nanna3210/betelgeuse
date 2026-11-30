---
notion_page_id: 3f5db6aa-17a8-81b1-a2b7-cac72dde0885
---
# Lecture 19 — Dead Letter Topic (DLT) Recovery & Replay

Now we answer an important production question:

> **A message reached the DLT. What happens next?**

A DLT is **not a trash bin**. It is a place where failed messages wait for investigation and recovery.

---

# 1. The complete lifecycle of a failed event

```text
Original Topic
      │
      ▼
Consumer Processing
      │
      ▼
   💥 Failure
      │
      ▼
Retry Topic 1
      │
      ▼
Retry Topic 2
      │
      ▼
Retry Topic 3
      │
      ▼
      DLT
      │
      ▼
 Investigate
      │
      ▼
 Fix Problem
      │
      ▼
 Replay Event
      │
      ▼
Original Topic
      │
      ▼
 Process Successfully
```

---

# 2. A real example

Suppose this event arrives:

```json
{
  "eventId": "11111111-1111-1111-1111-111111111111",
  "paymentId": "22222222-2222-2222-2222-222222222222",
  "orderId": "33333333-3333-3333-3333-333333333333",
  "customerId": "44444444-4444-4444-4444-444444444444",
  "amount": 1000
}
```

Your consumer has a bug:

```java
throw new RuntimeException("TEST FAILURE");
```

After all retries:

```text
PaymentCompleted
       ↓
Retries
       ↓
DLT
```

You then fix the application:

```java
// Remove the exception
```

But the message is still sitting in:

```text
outbox.event.PaymentCompleted.DLT
```

Kafka will **not automatically put it back into the original topic**.

We need to replay it.

---

# 3. First understand DLT records

A DLT record generally contains the original record value plus headers describing the failure.

Conceptually:

```text
DLT Record

Value:
    Original Kafka message

Headers:
    Original topic
    Original partition
    Original offset
    Exception class
    Exception message
```

This information is extremely useful for debugging.

---

# 4. Our recovery strategy

For our learning project:

```text
DLT Consumer
     │
     ▼
Read failed message
     │
     ▼
Log information
     │
     ▼
Replay manually
     │
     ▼
Original Topic
```

Architecture:

```text
PaymentCompleted.DLT
         │
         ▼
    DLT Consumer
         │
         ▼
    Recovery Service
         │
         ▼
KafkaTemplate
         │
         ▼
PaymentCompleted
         │
         ▼
Normal Consumer
```

---

# 5. Important: Don't automatically replay forever

A dangerous design is:

```text
DLT
 ↓
Automatically replay
 ↓
Fails
 ↓
DLT
 ↓
Automatically replay
 ↓
Fails
 ↓
∞
```

This creates an infinite loop.

Instead:

```text
DLT
 ↓
Investigate
 ↓
Fix root cause
 ↓
Replay
```

---

# 6. Create a recovery producer

Inside `order-service`, create:

```text
messaging
└── DltRecoveryService.java
```

```java
package com.example.orderservice.messaging;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class DltRecoveryService {

    private final KafkaTemplate<String, String> kafkaTemplate;

    public void replayPaymentCompleted(
            String message
    ) {

        log.info(
                "Replaying message from DLT to original topic"
        );

        kafkaTemplate.send(
                "outbox.event.PaymentCompleted",
                message
        );

        log.info(
                "Message successfully sent for replay"
        );
    }
}
```

This is simple, but good for learning.

---

# 7. Add a REST endpoint for manual replay

In a real system, you might have:

- Admin UI
    
- Operations dashboard
    
- Dedicated recovery service
    

For learning, a REST endpoint is easiest.

Create:

```text
controller
└── DltRecoveryController.java
```

```java
package com.example.orderservice.controller;

import com.example.orderservice.messaging.DltRecoveryService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/dlt")
@RequiredArgsConstructor
public class DltRecoveryController {

    private final DltRecoveryService dltRecoveryService;

    @PostMapping("/replay/payment-completed")
    public ResponseEntity<Void> replayPaymentCompleted(
            @RequestBody String message
    ) {

        dltRecoveryService
                .replayPaymentCompleted(message);

        return ResponseEntity.ok().build();
    }
}
```

Now the flow is:

```text
POST /dlt/replay/payment-completed
              │
              ▼
     DltRecoveryService
              │
              ▼
        KafkaTemplate
              │
              ▼
Original Kafka Topic
```

---

# 8. Test the replay manually

## Step 1 — Force failure

Temporarily:

```java
throw new RuntimeException("TEST FAILURE");
```

Create a new order.

Wait until the event reaches:

```text
outbox.event.PaymentCompleted.DLT
```

---

## Step 2 — Copy the original message

From Kafdrop, copy the message value.

It may look like your existing Debezium JSON structure.

For example:

```json
{
  "payload": "{\"eventId\":\"...\",\"paymentId\":\"...\"}"
}
```

Use **exactly the same message value**.

---

## Step 3 — Fix the application

Remove:

```java
throw new RuntimeException("TEST FAILURE");
```

Restart the Order Service.

---

## Step 4 — Replay

Call:

```text
POST

/dlt/replay/payment-completed
```

with the original message as the request body.

For example:

```json
{
  "payload": "{\"eventId\":\"...\",\"paymentId\":\"...\"}"
}
```

The service publishes it again to:

```text
outbox.event.PaymentCompleted
```

---

# 9. What happens after replay?

```text
DLT Message
     │
     ▼
REST Endpoint
     │
     ▼
KafkaTemplate
     │
     ▼
PaymentCompleted Topic
     │
     ▼
Normal Consumer
     │
     ▼
Inbox Check
     │
     ▼
Business Processing
```

If the event was never successfully processed before:

```text
Inbox does not contain eventId
```

Therefore:

```text
Process event
     ↓
Confirm Order
     ↓
Save Inbox Event
```

---

# 10. What if we replay the same message twice?

This is where your Inbox Pattern helps.

```text
Replay #1
    ↓
Process successfully
    ↓
Inbox eventId saved


Replay #2
    ↓
Inbox eventId already exists
    ↓
Ignore
```

So:

```text
DLT Replay
     +
Inbox Pattern
```

is a very powerful combination.

---

# 11. Improve the DLT handler

Your current DLT handler is:

```java
@DltHandler
public void processDlt(
        String message,
        Exception exception
) {

    log.error(
            "PaymentCompleted permanently failed. message={}",
            message,
            exception
    );
}
```

Let's make it more useful.

```java
@DltHandler
public void processDlt(
        String message,
        Exception exception
) {

    log.error(
            """
            PaymentCompleted event reached DLT.

            Message: {}

            Exception: {}
            """,
            message,
            exception.getMessage(),
            exception
    );
}
```

This makes logs easier to investigate.

---

# 12. Better production design: store DLT failures in a database

In a real application, operators may not want to manually inspect Kafka.

We could store:

```text
failed_event

id
event_id
original_topic
message
error_message
failed_at
status
```

Example:

```text
failed_event

id       eventId      status
--------------------------------
101      ABC-123      FAILED
```

Then an admin could see:

```text
Failed Events

┌───────────────┬────────────┐
│ Event ID      │ Status     │
├───────────────┼────────────┤
│ ABC-123       │ FAILED     │
│ XYZ-999       │ FAILED     │
└───────────────┴────────────┘
```

And click:

```text
REPLAY
```

We don't need to build that yet, but this is how a more operational system could work.

---

# 13. ⚠️ Very important issue with blindly replaying DLT messages

Imagine the failure was:

```text
Order not found
```

The DLT event is:

```text
PaymentCompleted
orderId = XYZ
```

If you replay it without fixing the underlying problem:

```text
Replay
  ↓
Order not found
  ↓
Retries
  ↓
DLT again
```

Therefore, before replaying ask:

### Why did it fail?

|Failure|Correct action|
|---|---|
|Temporary DB outage|Replay after DB recovery|
|Application bug|Deploy fix, then replay|
|Bad event data|Correct data / investigate|
|Missing Order|Investigate data consistency|
|Optimistic locking|Usually retry may solve it|

---

# 14. A better recovery endpoint

Let's make the endpoint slightly cleaner.

Create a request DTO:

```java
package com.example.orderservice.messaging.dto;

public record ReplayRequest(
        String message
) {
}
```

Then:

```java
@PostMapping("/replay/payment-completed")
public ResponseEntity<String> replayPaymentCompleted(
        @RequestBody ReplayRequest request
) {

    dltRecoveryService.replayPaymentCompleted(
            request.message()
    );

    return ResponseEntity.ok(
            "Message sent for replay"
    );
}
```

Now the API request is:

```json
{
  "message": "YOUR ORIGINAL KAFKA MESSAGE"
}
```

---

# 15. Better Kafka replay code

Kafka's `send()` is asynchronous.

For learning:

```java
kafkaTemplate.send(
        "outbox.event.PaymentCompleted",
        message
);
```

is okay.

But let's log the result properly:

```java
public void replayPaymentCompleted(
        String message
) {

    kafkaTemplate
            .send(
                    "outbox.event.PaymentCompleted",
                    message
            )
            .whenComplete((result, exception) -> {

                if (exception != null) {

                    log.error(
                            "Failed to replay message",
                            exception
                    );

                    return;
                }

                log.info(
                        "Message replayed successfully. " +
                        "topic={}, partition={}, offset={}",
                        result.getRecordMetadata().topic(),
                        result.getRecordMetadata().partition(),
                        result.getRecordMetadata().offset()
                );
            });
}
```

Now we know whether Kafka actually accepted the replay.

---

# 16. A subtle but important problem: REST request body

Your Kafka message itself is JSON.

For example:

```json
{
  "payload": "{\"eventId\":\"123\"}"
}
```

If you send that inside:

```json
{
  "message": "..."
}
```

you must escape all quotes.

That becomes annoying.

For learning, you can instead make the endpoint accept raw text:

```java
@PostMapping(
        value = "/replay/payment-completed",
        consumes = "text/plain"
)
public ResponseEntity<String> replayPaymentCompleted(
        @RequestBody String message
) {

    dltRecoveryService
            .replayPaymentCompleted(message);

    return ResponseEntity.ok(
            "Message sent for replay"
    );
}
```

Then you can send the exact message directly as plain text.

This is easier for testing.

---

# 17. Production architecture

Eventually, recovery could look like:

```text
                   Kafka DLT
                       │
                       ▼
                 DLT Consumer
                       │
                       ▼
                Failed Event DB
                       │
                       ▼
                 Admin Dashboard
                       │
              ┌────────┴─────────┐
              │                  │
           Ignore              Replay
                                 │
                                 ▼
                           Recovery Service
                                 │
                                 ▼
                           Original Topic
                                 │
                                 ▼
                           Normal Consumer
                                 │
                                 ▼
                               Inbox
```

This separates:

- Kafka infrastructure
    
- Failure monitoring
    
- Operations
    
- Recovery
    

---

# 18. Your practical experiment

Do this in order.

### Experiment 1 — Send to DLT

- Add forced exception.
    
- Create order.
    
- Wait for retries.
    
- Confirm event reaches DLT.
    

### Experiment 2 — Fix application

Remove:

```java
throw new RuntimeException("TEST FAILURE");
```

Restart Order Service.

### Experiment 3 — Replay

Use:

```text
POST /dlt/replay/payment-completed
```

with the exact original Kafka message.

### Experiment 4 — Verify

Check:

```text
Order → CONFIRMED
```

Check:

```sql
SELECT * FROM inbox_event;
```

You should have:

```text
eventId
```

recorded exactly once.

### Experiment 5 — Replay again

Replay the same DLT message.

Expected:

```text
Duplicate event
     ↓
Inbox detects eventId
     ↓
Ignore
```

The Order should remain:

```text
CONFIRMED
```

---

# 19. What you have built now 🚀

Your architecture contains:

```text
Transactional Outbox
        +
Debezium CDC
        +
Kafka
        +
Independent Databases
        +
Saga Choreography
        +
Compensating Transactions
        +
Optimistic Locking
        +
Inbox Pattern
        +
Blocking Retries
        +
Non-Blocking Retries
        +
Dead Letter Topics
        +
DLT Recovery / Replay
```

You are now covering many of the core concepts used in **event-driven distributed systems**.

---

# Next — Lecture 20 🔥

Now we should discuss something extremely important:

## **Exactly-Once Processing: What It Really Means**

We'll answer questions such as:

```text
Can Kafka guarantee exactly-once delivery?

Does Inbox give exactly-once processing?

What happens with:

Database COMMIT
        ↓
💥 Application crash
        ↓
Kafka offset not committed?
```

And most importantly:

> Why is **exactly-once end-to-end processing across Kafka and a database much harder than it sounds**?

This will connect everything you've built so far into a deeper understanding of distributed transactions.

I can also create an image explaining the complete **DLT → investigation → replay → Inbox → successful recovery** flow.