---
notion_page_id: 3f5db6aa-17a8-81e9-a870-fdaca10ac279
---
# Kafka Learning Notes: `KafkaTemplate.send()` & `ProducerRecord`

> **Topic:** Spring Boot Kafka Producer - `KafkaTemplate`, `ProducerRecord`, Headers & Message Metadata

---

# 1. What is `KafkaTemplate.send()`?

`KafkaTemplate` is Spring Kafka's high-level API used to send messages to Kafka.

Internally, **every `send()` call creates a `ProducerRecord`**.

```text
Application
      │
      ▼
KafkaTemplate.send(...)
      │
      ▼
ProducerRecord
      │
      ▼
KafkaProducer
      │
      ▼
Kafka Broker
```

So even if we never create a `ProducerRecord`, Spring creates one for us.

---

# 2. Different `send()` methods

## Send only value

```java
kafkaTemplate.sendDefault(productCreatedEvent);
```

Uses the default topic.

---

## Topic + Value

```java
kafkaTemplate.send(
        "product-created-events-topic",
        productCreatedEvent
);
```

---

## Topic + Key + Value (Most Common)

```java
kafkaTemplate.send(
        "product-created-events-topic",
        productId,
        productCreatedEvent
);
```

Parameters

```
Topic
Key
Value
```

Kafka hashes the key to determine the partition.

---

## Topic + Partition + Key + Value

```java
kafkaTemplate.send(
        "product-created-events-topic",
        2,
        productId,
        productCreatedEvent
);
```

Kafka ignores hashing and sends directly to Partition 2.

---

## Topic + Partition + Timestamp + Key + Value

```java
kafkaTemplate.send(
        "product-created-events-topic",
        2,
        System.currentTimeMillis(),
        productId,
        productCreatedEvent
);
```

Useful when the event time should be explicitly set.

---

## Send ProducerRecord

```java
ProducerRecord<String, ProductCreatedEvent> record =
        new ProducerRecord<>(
                "product-created-events-topic",
                productId,
                productCreatedEvent
        );

kafkaTemplate.send(record);
```

This gives complete control over the message.

---

# 3. What is ProducerRecord?

A `ProducerRecord` represents **one Kafka message**.

It contains

```text
Topic
Partition (optional)
Timestamp (optional)
Key (optional)
Value
Headers (optional)
```

Think of it as an envelope.

```
Envelope
---------
Destination
Sender
Letter
Instructions

↓

ProducerRecord
--------------
Topic
Key
Value
Headers
Partition
Timestamp
```

---

# 4. ProducerRecord Constructors

## Constructor 1

```java
new ProducerRecord<>(
        topic,
        value
);
```

Kafka decides

- partition
    
- timestamp
    

---

## Constructor 2

```java
new ProducerRecord<>(
        topic,
        key,
        value
);
```

Kafka hashes the key.

Example

```
product-101

↓

Hash

↓

Partition 1
```

---

## Constructor 3

```java
new ProducerRecord<>(
        topic,
        partition,
        key,
        value
);
```

Kafka uses the specified partition.

---

## Constructor 4

```java
new ProducerRecord<>(
        topic,
        partition,
        timestamp,
        key,
        value
);
```

Everything is controlled manually.

---

# 5. Why use ProducerRecord?

Without ProducerRecord

```java
kafkaTemplate.send(
        topic,
        key,
        value
);
```

Available

```
Topic
Key
Value
```

---

With ProducerRecord

```
Topic
Key
Value
Partition
Timestamp
Headers
```

More flexibility.

---

# 6. Kafka Headers

Headers are metadata attached to the message.

Example

```java
record.headers().add(
        "event-type",
        "PRODUCT_CREATED".getBytes()
);

record.headers().add(
        "service",
        "catalog-service".getBytes()
);

record.headers().add(
        "trace-id",
        UUID.randomUUID().toString().getBytes()
);
```

Headers are stored separately from the JSON payload.

```
Kafka Message

Key

Headers
-------
event-type
service
trace-id

Value
-----
ProductCreatedEvent
```

---

# 7. Why use Headers?

Instead of putting everything inside JSON

```json
{
    "eventType":"PRODUCT_CREATED",
    "traceId":"abc",
    "service":"catalog-service",
    "productId":"101"
}
```

Store metadata separately

Headers

```
event-type
trace-id
service
```

Payload

```json
{
    "productId":"101",
    "title":"Laptop",
    "price":50000
}
```

Benefits

- cleaner payload
    
- routing
    
- tracing
    
- versioning
    
- security
    
- filtering
    

---

# 8. Spring automatically adds headers

Using

```java
JsonSerializer
```

Spring automatically adds

```
__TypeId__
```

Example

```
__TypeId__

↓

com.nanna.kafDemo.service.ProductCreatedEvent
```

Purpose

Allows Spring consumers to deserialize back into the correct Java class.

This is **not** added by us.

---

# 9. How to inspect headers

Using Conduktor

```
Topics

↓

Consume

↓

Click Record

↓

Headers Tab
```

Example

```
__TypeId__

event-type

service

trace-id
```

---

# 10. Debugging lesson learned

Initially only

```
__TypeId__
```

was visible.

Our headers were missing.

Possible reasons considered

```
UI issue

↓

Producer issue

↓

Wrong method called
```

Actual problem

Controller was still calling

```java
productService.createProduct(...)
```

instead of

```java
productService.createProductWithRecord(...)
```

The old method used

```java
kafkaTemplate.send(
        topic,
        key,
        value
);
```

No custom headers.

After changing the API, headers appeared.

### Lesson

Always verify **which code path is executing** before assuming Kafka or the UI is at fault.

---

# 11. What does `send()` return?

Every send method returns

```java
CompletableFuture<
        SendResult<String, ProductCreatedEvent>
>
```

Example

```java
CompletableFuture<SendResult<String, ProductCreatedEvent>> future =
        kafkaTemplate.send(record);
```

The send operation is asynchronous.

---

# 12. What is inside `SendResult`?

```
SendResult

↓

ProducerRecord

↓

RecordMetadata
```

RecordMetadata contains

```
Topic

Partition

Offset

Timestamp
```

Example

```java
future.whenComplete((result, ex) -> {

    if (ex == null) {

        System.out.println(
                result.getRecordMetadata().partition()
        );

        System.out.println(
                result.getRecordMetadata().offset()
        );
    }

});
```

---

# 13. Should the REST API return `SendResult`?

Generally **No**.

A REST client usually doesn't care about

- offset
    
- partition
    
- timestamp
    

It only needs to know whether the request was accepted.

Recommended

```java
return productId;
```

Kafka continues sending asynchronously.

---

# 14. Typical Production Flow

```
HTTP Request

↓

Controller

↓

Service

↓

Generate Product ID

↓

Create ProducerRecord

↓

Add Headers

↓

KafkaTemplate.send(record)

↓

Return Product ID Immediately

↓

Kafka sends message asynchronously

↓

Broker stores message

↓

Consumer receives message
```

---

# 15. Current ProducerRecord Example

```java
ProducerRecord<String, ProductCreatedEvent> record =
        new ProducerRecord<>(
                "product-created-events-topic",
                productId,
                productCreatedEvent
        );

record.headers().add(
        "event-type",
        "PRODUCT_CREATED".getBytes()
);

record.headers().add(
        "service",
        "catalog-service".getBytes()
);

record.headers().add(
        "trace-id",
        UUID.randomUUID().toString().getBytes()
);

kafkaTemplate.send(record);

return productId;
```

---

# 16. Key Takeaways

- `KafkaTemplate.send()` internally creates a `ProducerRecord`.
    
- `ProducerRecord` is the actual message sent to Kafka.
    
- A Kafka message consists of **Topic, Key, Value, Partition, Timestamp, and Headers**.
    
- `ProducerRecord` gives fine-grained control over all these fields.
    
- Headers carry metadata and are separate from the payload.
    
- Spring's `JsonSerializer` automatically adds the `__TypeId__` header.
    
- `KafkaTemplate.send()` is asynchronous and returns a `CompletableFuture<SendResult<K, V>>`.
    
- Returning the generated `productId` from a REST endpoint is the common approach; Kafka acknowledgment can be handled asynchronously.
    
- When debugging Kafka, verify the execution path first (controller → service → producer) before suspecting Kafka or UI issues.
    

---

# What's Next?

A good sequence to continue your Kafka learning is:

1. **`ProducerRecord` source code** (all constructors and fields).
    
2. **`SendResult`** and `RecordMetadata` in depth.
    
3. **`ConsumerRecord`** and how consumers read headers.
    
4. **Kafka headers**: best practices and common enterprise use cases.
    
5. **Producer interceptors** and how they can automatically add headers like trace IDs.
    
6. **How `KafkaTemplate.send()` works internally**, tracing the call down to the Kafka Java client (`KafkaProducer.send()`). This is where you'll see the complete journey from your Spring Boot code to the Kafka broker.