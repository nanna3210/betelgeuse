---
notion_page_id: 3f5db6aa-17a8-81a5-babd-c3bb64032661
---
# Lecture 17 — Kafka Consumer Failures, Retries & Dead Letter Topics (DLT)

Now we move to a **very important production topic**.

So far, our consumer does this:

```text
Kafka
  ↓
Consumer
  ↓
Process Event
  ↓
Database
```

But what happens if processing fails?

```text
Kafka
  ↓
Consumer
  ↓
💥 Exception
```

We need a proper strategy.

---

# 1. The production problem

Suppose this event arrives:

```text
PaymentCompleted
eventId = 123
orderId = ABC
```

Your consumer calls:

```java
paymentEventHandler.handlePaymentCompleted(event);
```

But suppose:

```text
Database temporarily unavailable
```

or:

```text
OptimisticLockException
```

or:

```text
Unexpected application error
```

What should happen?

We **should not immediately lose the event**.

The normal approach is:

```text
Processing fails
      ↓
Retry
      ↓
Retry
      ↓
Retry
      ↓
Still failing?
      ↓
Dead Letter Topic
```

---

# 2. What is a Dead Letter Topic?

A Dead Letter Topic is a Kafka topic for messages that **could not be processed successfully after retries**.

Example:

```text
Original topic:

outbox.event.PaymentCompleted
             │
             ▼
        Consumer fails
             │
             ▼
           Retries
             │
             ▼
      Still failing?
             │
             ▼
outbox.event.PaymentCompleted.DLT
```

The original message is not silently lost.

It is moved to:

```text
DLT
```

so you can investigate it later.

---

# 3. Retry vs DLT

There are two major categories of failures.

## Temporary failure

```text
Database temporarily down
Network issue
Temporary service issue
```

These may succeed if retried:

```text
FAIL
 ↓
WAIT
 ↓
RETRY
 ↓
SUCCESS
```

## Permanent failure

Example:

```text
Invalid event format
Invalid business data
Programming/data error
```

Retrying forever is useless:

```text
FAIL
 ↓
RETRY
 ↓
FAIL
 ↓
RETRY
 ↓
FAIL forever ❌
```

Instead:

```text
FAIL
 ↓
Retries exhausted
 ↓
DLT
```

---

# 4. Our strategy

For this lecture, we'll configure:

```text
Initial attempt
     ↓
Retry 1 after 2 seconds
     ↓
Retry 2 after 4 seconds
     ↓
Retry 3 after 8 seconds
     ↓
DLT
```

Conceptually:

```text
PaymentCompleted
       ↓
    Consumer
       ↓
       💥
       ↓
    2 seconds
       ↓
    Retry 1
       ↓
       💥
       ↓
    4 seconds
       ↓
    Retry 2
       ↓
       💥
       ↓
    8 seconds
       ↓
    Retry 3
       ↓
       💥
       ↓
      DLT
```

---

# 5. Add Spring Kafka configuration

Create:

```text
order-service
└── config
    └── KafkaConsumerConfig.java
```

We will use Spring Kafka's `DefaultErrorHandler`.

```java
package com.example.orderservice.config;

import org.apache.kafka.common.TopicPartition;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.listener.DefaultErrorHandler;
import org.springframework.kafka.listener.DeadLetterPublishingRecoverer;
import org.springframework.kafka.support.ExponentialBackOffWithMaxRetries;
import org.springframework.kafka.core.KafkaTemplate;

@Configuration
public class KafkaConsumerConfig {

    @Bean
    public DefaultErrorHandler errorHandler(
            KafkaTemplate<Object, Object> kafkaTemplate
    ) {

        DeadLetterPublishingRecoverer recoverer =
                new DeadLetterPublishingRecoverer(
                        kafkaTemplate,
                        (record, exception) -> {

                            return new TopicPartition(
                                    record.topic() + ".DLT",
                                    record.partition()
                            );
                        }
                );

        ExponentialBackOffWithMaxRetries backOff =
                new ExponentialBackOffWithMaxRetries(3);

        backOff.setInitialInterval(2000L);

        backOff.setMultiplier(2.0);

        backOff.setMaxInterval(8000L);

        return new DefaultErrorHandler(
                recoverer,
                backOff
        );
    }
}
```

This gives:

```text
Attempt 1 → fail

Retry 1 → 2 seconds

Retry 2 → 4 seconds

Retry 3 → 8 seconds

Still failing
     ↓
DLT
```

---

# 6. Important: Do we already have a KafkaTemplate?

You may already have Kafka producer configuration.

Check your project.

If you have:

```java
private final KafkaTemplate<String, String> kafkaTemplate;
```

then Spring Boot may already create it automatically.

For our current project, you can usually change the configuration method to:

```java
@Bean
public DefaultErrorHandler errorHandler(
        KafkaTemplate<Object, Object> kafkaTemplate
) {
```

If Spring cannot inject this because your KafkaTemplate uses a different generic type, tell me the exact error and we will align it with your existing configuration.

---

# 7. Kafka Consumer stays simple

Your consumer should **not catch and swallow exceptions**.

For example:

```java
@KafkaListener(
        topics = "outbox.event.PaymentCompleted",
        groupId = "order-service"
)
public void consume(String message) throws Exception {

    JsonNode root = objectMapper.readTree(message);

    String payload;

    if (root.isTextual()) {

        payload = root.asText();

    } else if (root.hasNonNull("payload")) {

        payload = root.get("payload").asText();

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
```

If this throws:

```text
Exception
```

Spring Kafka's:

```text
DefaultErrorHandler
```

handles it.

---

# 8. ❌ Don't do this

Don't write:

```java
try {

    paymentEventHandler
            .handlePaymentCompleted(event);

} catch (Exception e) {

    log.error("Error occurred", e);
}
```

Why?

Because the exception is swallowed.

Spring Kafka thinks:

```text
Consumer processed message successfully
```

Even though your business processing failed.

The Kafka offset may then be committed.

💥 Potential message loss.

Instead:

```java
paymentEventHandler
        .handlePaymentCompleted(event);
```

Let the exception propagate.

---

# 9. Test retries

Now let's deliberately create a failure.

Inside:

```java
PaymentEventHandler
```

temporarily change:

```java
@Transactional
public void handlePaymentCompleted(
        PaymentCompletedEvent event
) {
```

Add:

```java
log.info(
        "Processing PaymentCompleted eventId={}",
        event.eventId()
);

throw new RuntimeException(
        "TEST FAILURE"
);
```

So:

```java
@Transactional
public void handlePaymentCompleted(
        PaymentCompletedEvent event
) {

    log.info(
            "Processing PaymentCompleted eventId={}",
            event.eventId()
    );

    throw new RuntimeException(
            "TEST FAILURE"
    );
}
```

Now produce a new order/payment.

Your logs should show approximately:

```text
Processing PaymentCompleted
```

then:

```text
Processing PaymentCompleted
```

again.

Then again.

Then again.

You should see retries.

---

# 10. Expected retry behavior

With:

```java
new ExponentialBackOffWithMaxRetries(3)
```

you have:

```text
Initial processing attempt

Retry 1
Retry 2
Retry 3
```

Then:

```text
Retries exhausted
       ↓
DLT
```

Total processing attempts:

```text
1 initial attempt + 3 retries = 4 attempts
```

---

# 11. Check Kafdrop

After retries fail, look in Kafdrop.

You should see:

```text
outbox.event.PaymentCompleted.DLT
```

Open it.

The original failed Kafka message should be there.

This is very important:

```text
Message was not silently lost.
```

It was moved aside for investigation.

---

# 12. What happens to the Inbox transaction?

Remember:

```text
BEGIN TRANSACTION

Check Inbox

Update Order

Save Inbox Event

COMMIT
```

Suppose an exception occurs before commit:

```text
BEGIN

Update Order

💥 Exception

ROLLBACK
```

The transaction rolls back.

So:

```text
Order NOT changed
```

and:

```text
Inbox record NOT inserted
```

Then Kafka retries safely.

This is exactly why the Inbox business operation should be transactional.

---

# 13. Important production classification of exceptions

Not every exception should be retried.

For example:

### Retriable

```text
Temporary database failure
Network timeout
Temporary infrastructure issue
Optimistic locking conflict
```

### Non-retriable

```text
Invalid JSON
Invalid event structure
Required data permanently missing
```

We can configure Spring Kafka accordingly.

For example:

```java
DefaultErrorHandler errorHandler =
        new DefaultErrorHandler(
                recoverer,
                backOff
        );

errorHandler.addNotRetryableExceptions(
        IllegalArgumentException.class
);
```

Meaning:

```text
IllegalArgumentException
        ↓
No retry
        ↓
Immediately DLT
```

But be careful:

Do **not** blindly classify every exception.

For now, keep the configuration simple.

---

# 14. Add better logging

Modify your consumer:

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
    public void consume(String message)
            throws Exception {

        log.info(
                "Received PaymentCompleted message"
        );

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

        log.info(
                "Processing PaymentCompleted " +
                "eventId={}, orderId={}",
                event.eventId(),
                event.orderId()
        );

        paymentEventHandler
                .handlePaymentCompleted(event);

        log.info(
                "Successfully processed PaymentCompleted " +
                "eventId={}",
                event.eventId()
        );
    }
}
```

Notice:

```text
Successfully processed
```

will **not** execute if an exception occurs.

Good.

---

# 15. Test the complete failure scenario

## Step 1

Add:

```java
throw new RuntimeException("TEST FAILURE");
```

## Step 2

Create a new order.

Flow:

```text
Order Created
     ↓
OrderCreated
     ↓
Payment Service
     ↓
PaymentCompleted
     ↓
Order Service Consumer
     ↓
💥 TEST FAILURE
     ↓
Retry
     ↓
💥
     ↓
Retry
     ↓
💥
     ↓
Retry
     ↓
💥
     ↓
DLT
```

---

# 16. Check the Order database

Because every processing attempt fails:

```text
Order should remain:

CREATED
```

It should **not** become:

```text
CONFIRMED
```

Also check:

```sql
SELECT * FROM inbox_event;
```

There should be:

```text
NO Inbox record
```

Because the transaction failed.

---

# 17. Now remove the exception

Remove:

```java
throw new RuntimeException("TEST FAILURE");
```

Now new events should process normally:

```text
PaymentCompleted
       ↓
Order CONFIRMED
       ↓
Inbox saved
```

---

# 18. Our architecture is getting stronger

You now have:

```text
                      Kafka
                        │
                        ▼
                    Consumer
                        │
                  💥 Failure?
                    /       \
                  YES        NO
                   │          │
                   ▼          ▼
                 Retry     Process
                   │          │
              Still fail?    COMMIT
                /    \
              YES     NO
               │       │
               ▼       ▼
              DLT    Success
```

Combined with your existing architecture:

```text
Order DB
   │
   ├── Orders
   ├── Outbox
   └── Inbox
        │
        ▼
     Debezium
        │
        ▼
      Kafka
        │
        ▼
 Payment Service
        │
   ├── Payments
   └── Outbox
        │
        ▼
     Debezium
        │
        ▼
      Kafka
        │
        ▼
 Order Consumer
        │
        ▼
 Retry / DLT
        │
        ▼
Inbox + Business Transaction
```

---

# 19. Important industry distinction

There are actually **two retry approaches** in Spring Kafka.

### Approach A — Blocking Retry

What we implemented:

```text
Consumer fails
     ↓
Wait
     ↓
Retry same consumer
```

Simple and useful.

But while waiting:

```text
That consumer thread is blocked.
```

### Approach B — Non-Blocking Retry Topics

Example:

```text
PaymentCompleted
      ↓
Failure
      ↓
PaymentCompleted-retry-0
      ↓
Failure
      ↓
PaymentCompleted-retry-1
      ↓
Failure
      ↓
PaymentCompleted.DLT
```

This is often more scalable in production.

We will implement that later because it deserves a separate lecture.

---

# 20. Your Lecture 17 checklist

-  Add `DefaultErrorHandler`
    
-  Add `DeadLetterPublishingRecoverer`
    
-  Configure 3 retries
    
-  Use exponential backoff
    
-  Don't swallow consumer exceptions
    
-  Force a test failure
    
-  Observe 4 total attempts
    
-  Check the `.DLT` topic
    
-  Verify Order remains `CREATED`
    
-  Verify no Inbox record is created
    
-  Remove failure and test successful processing
    

---

# What comes next: Lecture 18 🔥

In **Lecture 18**, I recommend we implement:

## Non-Blocking Retries + Retry Topics

You will learn the more advanced production flow:

```text
Original Topic
      ↓
Failure
      ↓
Retry Topic 1
      ↓
Failure
      ↓
Retry Topic 2
      ↓
Failure
      ↓
Dead Letter Topic
```

This is where you'll understand the difference between a **simple retry mechanism** and a **production-friendly Kafka retry architecture**.

I can also create an image explaining the complete **Kafka Consumer → Retry → DLT → Recovery** flow.