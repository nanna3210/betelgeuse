---
notion_page_id: 3f5db6aa-17a8-81fd-8471-cff10670616b
---
Yes — your interview answer should absolutely start with:

# “There are two types of idempotency in Kafka”

That structure itself makes you sound experienced.

A strong senior-style answer is:

---

# How I Would Answer in an Interview

When we talk about idempotency in Kafka, we generally divide it into two major categories: producer idempotency and consumer idempotency. Both solve different duplicate-processing problems in distributed systems. Kafka by default provides at-least-once delivery semantics, which means duplicate messages are possible during retries, broker failures, rebalances, offset commit failures, or network issues. Therefore, idempotency becomes extremely important in production systems like payments, banking, inventory, and order management where duplicate processing can create severe business issues.

---

# 1. Producer Idempotency

Producer idempotency is used to prevent duplicate writes from the producer side. Suppose the producer sends a message to Kafka, but due to a network issue or acknowledgment timeout, the producer does not know whether the broker received the message successfully or not. The producer retries sending the same message again. Without idempotency, Kafka may store duplicate records.

Kafka solves this using:

```properties
enable.idempotence=true
```

Internally Kafka uses:

- Producer ID (PID)
    
- Sequence numbers
    
- Broker-side deduplication
    

to identify duplicate retries from the same producer session.

For a truly robust idempotent producer, we should also configure:

```properties
acks=all
```

This ensures the leader waits for all in-sync replicas before acknowledging the write.

We should also configure:

```properties
max.in.flight.requests.per.connection=5
```

or lower.

Because if too many requests are in-flight during retries, message ordering can break. Kafka guarantees ordering with idempotent producer only up to 5 in-flight requests.

So a production-grade idempotent producer configuration usually looks like:

```properties
enable.idempotence=true
acks=all
retries=Integer.MAX_VALUE
max.in.flight.requests.per.connection=5
```

This combination gives strong producer-side delivery guarantees.

However, producer idempotency only prevents duplicate records inside Kafka. It does NOT solve duplicate business processing in consumers.

---

# 2. Consumer Idempotency

Consumer idempotency is actually more important in real enterprise systems because Kafka consumers can receive duplicate messages during perfectly normal failure scenarios.

The most common scenario is:

```text
Business processing succeeds
BUT offset commit fails
```

For example:

Consumer receives:

```text
Transfer ₹1000
```

Then the consumer:

1. Reads message
    
2. Performs calculations/business logic
    
3. Saves transaction into database
    
4. Publishes another event to another Kafka topic
    
5. Finally commits Kafka offset
    

Now imagine after database update and event publishing, the consumer becomes slow and exceeds:

```properties
max.poll.interval.ms
```

Kafka broker thinks the consumer is dead.

Then Kafka:

- removes consumer from consumer group
    
- triggers rebalance
    
- reassigns partition to another consumer
    

BUT offset commit never happened.

Kafka therefore thinks:

```text
message was never processed
```

So Kafka redelivers the SAME message again to another consumer.

Without consumer idempotency:

- money may be deducted twice
    
- duplicate emails may be sent
    
- duplicate orders may be created
    
- duplicate downstream events may be published
    

This is one of the most important realities of Kafka’s at-least-once delivery model.

---

# 3. What is an Idempotent Consumer?

An idempotent consumer ensures:

> Even if the same message is processed multiple times, the final business result remains correct and happens only once.

The most common approach is using a unique event identifier.

Every event should contain:

- eventId
    
- transactionId
    
- orderId
    
- paymentId
    

Example:

```json
{
  "eventId":"evt-101",
  "paymentId":"PAY-1001",
  "amount":1000
}
```

Before processing the message, the consumer first checks whether this event was already processed.

Usually we maintain a table like:

|event_id|
|---|
|evt-101|
|evt-102|

Flow becomes:

```text
Consume message
    ↓
Check processed_event table
    ↓
Already processed?
    ↓
YES → Skip
NO  → Process + Save Event ID
```

This guarantees duplicate deliveries do not create duplicate business side effects.

---

# 4. Making Consumer Idempotency More Robust

A very important production-level improvement is:

> Use business entity IDs instead of random event IDs whenever possible.

For example:

Instead of only:

```text
eventId
```

also enforce uniqueness on:

```text
paymentId
orderId
transactionId
```

because retries across services may generate new event IDs, but the actual business entity remains the same.

Example:

```sql
payment_id UNIQUE
```

This creates a final protection layer at database level.

Even if application logic fails, database still prevents duplicates.

This is extremely common in:

- payment gateways
    
- banking systems
    
- inventory management
    
- e-commerce order systems
    

---

# 5. Kafka Consumer Groups and Duplicate Processing

Consumer groups themselves can create duplicates during:

- rebalance
    
- scaling consumers
    
- consumer crash
    
- heartbeat timeout
    
- max.poll.interval.ms exceeded
    

Suppose Consumer-A is processing a message.

Before committing offset:

```text
rebalance occurs
```

Partition moves to Consumer-B.

Consumer-B receives same message again.

This is expected Kafka behavior because Kafka guarantees:

```text
At-Least-Once Delivery
```

NOT exactly-once business processing.

That is why consumer idempotency is mandatory in production Kafka architectures.

---

# 6. Headers for Idempotency and Tracing

Many enterprise systems store unique identifiers inside Kafka headers.

Example:

```java
record.headers().add(
    "eventId",
    UUID.randomUUID().toString().getBytes()
);
```

Benefits:

- lightweight metadata
    
- tracing support
    
- distributed correlation
    
- easier middleware processing
    
- interceptor support
    

Consumers then read:

```java
@Header("eventId") String eventId
```

and perform deduplication.

---

# 7. Final Conclusion

So overall, Kafka idempotency is about protecting distributed systems from duplicate processing. Producer idempotency prevents duplicate writes into Kafka itself using sequence numbers and acknowledgments, while consumer idempotency prevents duplicate business effects caused by Kafka’s at-least-once delivery semantics. In real-world systems, true reliability usually requires a combination of idempotent producers, idempotent consumers, unique business identifiers, transactional processing, retries, dead letter topics, and database-level uniqueness constraints to ensure the same event does not produce duplicate side effects even during failures, retries, rebalances, or broker crashes.