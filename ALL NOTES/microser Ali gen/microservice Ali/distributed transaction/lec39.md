---
notion_page_id: 3f5db6aa-17a8-8154-9be5-fd562dd85c20
---
Excellent 🔥 You have successfully completed the **Retry + DLT handling** part.

You are now ready for:

# 🎓 Lecture 19 — DLT Persistence and Manual Replay

So far, when a message reaches the DLT:

```text
PaymentCompleted
      ↓
.retry-2000
      ↓
.retry-4000
      ↓
.retry-8000
      ↓
.DLT
      ↓
@DltHandler
      ↓
Log only
```

Currently, your failed message is visible in:

- Kafka/Kafdrop
    
- Application logs
    

But this is not enough for a real production system.

---

# 1. The Production Problem

Imagine:

```text
10,000 messages reach the DLT
```

You don't want to investigate logs manually.

You want something like:

```text
┌─────────────────────────┐
│ Failed Events Database  │
├─────────────────────────┤
│ Event ID                │
│ Original Topic          │
│ Payload                 │
│ Error                   │
│ Status                  │
│ Failed At               │
└─────────────────────────┘
```

So our architecture becomes:

```text
Kafka
  │
  ▼
Consumer
  │
  ▼
Processing ❌
  │
  ▼
Retry Topics
  │
  ▼
DLT
  │
  ▼
@DltHandler
  │
  ▼
Failed Event DB
```

---

# 2. Where should we store failed events?

Since you are currently working with:

```text
PaymentCompleted
       ↓
Order Service
```

The failure occurs in the **Order Service consumer**.

Therefore, the failed event should be stored in:

```text
Order DB
```

Each service owns its own failure records.

```text
Order Service
├── Orders
├── Outbox
└── Failed Events

Payment Service
├── Payments
├── Outbox
└── Its own failed events
```

---

# 3. Create `FailedEvent`

Inside **Order Service**:

```text
order-service
└── src/main/java
    └── ...
        └── failed
            ├── FailedEvent.java
            └── FailedEventRepository.java
```

Create:

```java
package com.example.orderservice.failed;

import jakarta.persistence.*;
import lombok.*;

import java.time.Instant;
import java.util.UUID;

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

    @Column(nullable = false)
    private String status;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;
}
```

---

# 4. Create Repository

```java
package com.example.orderservice.failed;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface FailedEventRepository
        extends JpaRepository<FailedEvent, UUID> {
}
```

---

# 5. Improve our `@DltHandler`

Currently, you probably have something similar:

```java
@DltHandler
public void consumeDlt(
        ConsumerRecord<String, String> record,
        Exception exception
) {

    log.error(
            "Message reached DLT. topic={}, value={}",
            record.topic(),
            record.value()
    );
}
```

Now inject:

```java
private final FailedEventRepository failedEventRepository;
```

Then:

```java
@DltHandler
public void consumeDlt(
        ConsumerRecord<String, String> record,
        Exception exception
) {

    log.error(
            "Message reached DLT. topic={}, partition={}, offset={}",
            record.topic(),
            record.partition(),
            record.offset(),
            exception
    );

    FailedEvent failedEvent =
            FailedEvent.builder()
                    .id(UUID.randomUUID())
                    .topic(record.topic())
                    .eventKey(record.key())
                    .payload(record.value())
                    .errorMessage(exception.getMessage())
                    .status("FAILED")
                    .createdAt(Instant.now())
                    .build();

    failedEventRepository.save(failedEvent);

    log.info(
            "Failed event stored successfully. id={}",
            failedEvent.getId()
    );
}
```

Add imports:

```java
import java.time.Instant;
import java.util.UUID;

import org.apache.kafka.clients.consumer.ConsumerRecord;
import org.springframework.kafka.retrytopic.DltHandler;
```

---

# 6. Test it

Keep your forced failure:

```java
throw new RuntimeException("Testing DLT");
```

Then trigger a **new order/payment flow**.

The flow should be:

```text
PaymentCompleted
      ↓
Order Service
      ↓
❌ Failure
      ↓
Retry 1
      ↓
Retry 2
      ↓
Retry 3
      ↓
DLT
      ↓
@DltHandler
      ↓
INSERT INTO failed_event
```

---

# 7. Verify the Order Database

Run:

```sql
SELECT *
FROM failed_event;
```

You should see something like:

```text
id          = 1d4...
topic       = outbox.event.PaymentCompleted.DLT
event_key   = ...
payload     = {...}
error       = Testing DLT
status      = FAILED
created_at  = ...
```

---

# ⚠️ Important observation

Notice:

```text
record.topic()
```

will probably give:

```text
outbox.event.PaymentCompleted.DLT
```

But we may eventually want the **original topic**:

```text
outbox.event.PaymentCompleted
```

Kafka/Spring retry infrastructure stores useful information in **headers** about the original record.

For now, let's first make persistence work.

Later we'll improve our `FailedEvent` table to store:

```text
Original Topic
Original Partition
Original Offset
Exception Class
Exception Message
Failed Timestamp
```

That is closer to production quality.

---

# 8. Why persist the payload?

Because later:

```text
FailedEvent Database
        │
        ▼
Developer investigates
        │
        ▼
Fixes bug/problem
        │
        ▼
Replay the event
```

For example:

```text
FAILED
   ↓
Problem fixed
   ↓
REPLAYING
   ↓
REPLAYED
```

---

# 9. What is coming next?

After this lecture works, we'll implement:

# 🔥 Lecture 20 — Manual DLT Replay

We will create:

```text
POST /failed-events/{id}/replay
```

The process:

```text
Failed Event DB
      │
      ▼
Load Payload
      │
      ▼
Deserialize Event
      │
      ▼
Process Again
      │
      ▼
Success?
   /       \
 YES       NO
 │          │
 ▼          ▼
REPLAYED   FAILED
```

And we'll discuss a very important question:

> Should replay call the business service directly, or should we republish the message back to Kafka?

We'll implement the safer approach and understand the difference.

---

## Your Lecture 19 task

-  Create `FailedEvent`
    
-  Create `FailedEventRepository`
    
-  Inject the repository into your consumer
    
-  Save DLT messages in the Order DB
    
-  Trigger another failure
    
-  Verify the record in `failed_event`
    

Once that is working, we'll go directly to **Lecture 20: DLT Replay** 🚀