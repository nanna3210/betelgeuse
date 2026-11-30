---
notion_page_id: 3f5db6aa-17a8-811d-8a64-e8776a58ca8b
---
The picture is explaining a **Kafka Idempotent Consumer problem scenario** — specifically **what happens when processing succeeds but Kafka offset commit fails**.  
This is one of the most important real-world Kafka concepts.

Here’s the diagram from your uploaded file:

---

# First Understand the Flow

The diagram has 4 columns:

|Column|Meaning|
|---|---|
|Source Topic|Kafka topic where message comes from|
|Consumer|Your Kafka consumer app|
|Database|Where business data is stored|
|Another Topic|Another Kafka topic where event is published|

---

# What the Consumer is Doing

The consumer performs 4 steps:

```text
1. Consume Kafka message
2. Read/Write DB
3. Publish another Kafka event
4. Commit Kafka offset
```

---

# The Main Problem Being Explained

The course is showing:

> "What if business logic succeeds BUT offset commit fails?"

That creates **duplicate processing**.

---

# Let's Decode the Diagram Step-by-Step

---

# TOP HALF OF DIAGRAM (The Failure)

This is the first processing attempt.

---

## Step 1 — Consumer Reads Message

Kafka sends a message from `Source Topic`.

Example:

```json
{
  "orderId": 101,
  "amount": 500
}
```

---

## Step 2 — Business Logic Executes

The consumer:

- Reads DB
    
- Processes logic
    
- Writes to DB
    
- Publishes event to another topic
    

Meaning:

```text
Order inserted into DB
Payment event published
```

This already happened successfully.

---

## Step 3 — Offset Commit SHOULD Happen

Normally after successful processing:

```text
Kafka offset is committed
```

That tells Kafka:

> "I already processed this message."

---

# But FAILURE Happens

The red cross (`X`) in the diagram shows:

```text
Offset update failed
```

The text:

```text
max.poll.interval.ms exceeded
```

means:

The consumer took too long.

Kafka thinks:

> "This consumer is dead."

So Kafka triggers a rebalance.

---

# VERY IMPORTANT CONSEQUENCE

Kafka did NOT receive offset commit.

So Kafka still thinks:

```text
Message was NEVER processed
```

Even though:

- DB update happened
    
- Event publish happened
    

---

# SECOND HALF OF DIAGRAM (Duplicate Processing)

Kafka re-delivers SAME message again.

The consumer now processes it AGAIN.

So:

```text
DB write happens again
Event publish happens again
```

Now duplicates occur.

---

# Real-World Disaster Example

Imagine:

```text
Message = Transfer ₹1000
```

First attempt:

✅ Money deducted  
✅ Transaction saved  
✅ Notification published

BUT offset commit failed.

Kafka retries.

Second attempt:

❌ Money deducted AGAIN

Customer loses ₹2000.

---

# THIS is Why Idempotent Consumer Exists

The entire diagram is teaching:

> "Kafka can redeliver messages even after successful processing."

So your consumer MUST handle duplicates safely.

---

# What is Idempotent Consumer?

An idempotent consumer means:

> Processing same message multiple times produces SAME final result.

Mathematically:

```text
f(x) = f(f(x))
```

Same outcome no matter how many retries happen.

---

# How We Solve It Practically

Usually using:

---

# Method 1 — Store Processed Message IDs

Consumer checks:

```text
Did I already process this event?
```

Example table:

|event_id|
|---|
|evt-101|
|evt-102|

---

## Flow

Before processing:

```sql
SELECT * FROM processed_events
WHERE event_id='evt-101'
```

If exists:

```text
Skip processing
```

Else:

```text
Process and save event_id
```

---

# Spring Boot Practical Example

```java
@Transactional
public void consume(OrderCreatedEvent event) {

    boolean alreadyProcessed =
            processedEventRepository.existsById(event.getEventId());

    if(alreadyProcessed) {
        return;
    }

    orderRepository.save(...);

    processedEventRepository.save(
            new ProcessedEvent(event.getEventId())
    );
}
```

---

# Why This Works

Second delivery comes.

Consumer checks:

```text
Already processed?
YES
```

So duplicate DB write is avoided.

---

# Another Important Thing in Diagram

The consumer is ALSO:

```text
Publishing to another topic
```

That means duplicates can propagate downstream too.

Without idempotency:

```text
OrderCreated → PaymentCreated → EmailSent
```

could happen multiple times.

---

# What is `max.poll.interval.ms exceeded`

This line in diagram is VERY important.

Kafka expects:

```text
poll() should happen within configured interval
```

Default:

```text
5 minutes
```

If processing takes longer:

Kafka assumes consumer died.

Then:

- rebalance happens
    
- partition reassigned
    
- offsets may not commit
    

Result:

```text
duplicate processing
```

---

# Visual Timeline of Diagram

```text
Consumer receives message
        ↓
Business logic succeeds
        ↓
DB updated
        ↓
Another topic published
        ↓
Offset commit fails ❌
        ↓
Kafka retries same message
        ↓
Everything executes AGAIN ❌
```

---

# Most Important Learning From This Diagram

Kafka gives:

```text
At-Least-Once Delivery
```

NOT:

```text
Exactly Once Processing
```

So duplicates are NORMAL in Kafka systems.

Consumers MUST be idempotent.

---

# Interview-Ready Answer

## What problem does Idempotent Consumer solve in Kafka?

An idempotent consumer prevents duplicate side effects caused by Kafka's at-least-once delivery semantics. If message processing succeeds but offset commit fails, Kafka may redeliver the same message. The consumer ensures repeated processing of the same event does not produce duplicate DB writes, payments, emails, or downstream events.

---

# Common & Tricky Interview Questions

## Why can Kafka deliver duplicate messages?

Because Kafka commits offsets separately from business processing. If processing succeeds but offset commit fails, Kafka retries the message.

---

## Does Kafka guarantee exactly-once delivery?

Kafka provides:

```text
At-most-once
At-least-once
Exactly-once semantics (limited cases)
```

But application-level side effects (DB writes, APIs) still require idempotency.

---

## Is Kafka producer idempotency enough?

No.

Producer idempotency prevents duplicate PRODUCER writes to Kafka.

This diagram is about duplicate CONSUMER processing.

Different problem.

---

# Real Production Insight

In microservices:

```text
Kafka + DB + External APIs
```

almost always require:

- idempotency
    
- retries
    
- deduplication
    
- transactional outbox
    
- DLQ/DLT
    

This diagram is the foundation of all reliable event-driven systems.