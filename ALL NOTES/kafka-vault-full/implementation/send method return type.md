---
notion_page_id: 3f5db6aa-17a8-81b1-87e4-ffa653660eb8
---
Great question. Many Java developers use `kafkaTemplate.send(...)` without understanding what it actually returns.

## Method Signature

```java
CompletableFuture<SendResult<K, V>> send(
        String topic,
        K key,
        V data
);
```

For your example:

```java
CompletableFuture<SendResult<String, TransactionEvent>> future =
        kafkaTemplate.send(topic, key, message);
```

It returns a **`CompletableFuture<SendResult<K, V>>`**.

It **does not return the message**, and it **does not block** until Kafka acknowledges the write.

---

# What is inside SendResult?

`SendResult` contains two important objects:

```text
SendResult
│
├── ProducerRecord
└── RecordMetadata
```

Let's see both.

```
                    SendResult
               ┌─────────────────────┐
               │                     │
               │ ProducerRecord      │
               │ RecordMetadata      │
               │                     │
               └─────────┬───────────┘
                         │
        ┌────────────────┴────────────────┐
        │                                 │
        ▼                                 ▼
ProducerRecord                     RecordMetadata
(What you sent)                  (Where Kafka stored it)
```

---

# 1. ProducerRecord

This contains exactly what your application sent.

```java
ProducerRecord
```

Contains

```
Topic      : banking-transactions
Key        : CUST1001
Value      : TransactionEvent
Headers    : traceId
Timestamp  : Producer timestamp
Partition  : (optional)
```

Think of it as

> "This is the packet I sent."

---

# 2. RecordMetadata

This is returned by the broker after successfully writing the message.

```
RecordMetadata
```

Contains

```
Topic
Partition
Offset
Timestamp
Serialized Key Size
Serialized Value Size
```

This is usually what applications care about.

---

# Example

```java
CompletableFuture<SendResult<String, TransactionEvent>> future =
        kafkaTemplate.send(
                "banking-transactions",
                "CUST1001",
                transactionEvent
        );
```

After success

```
SendResult

ProducerRecord
--------------
Topic      = banking-transactions
Key        = CUST1001
Value      = TransactionEvent

RecordMetadata
--------------
Partition  = 17
Offset     = 892345
Timestamp  = 1720680610000
```

---

# Accessing the Metadata

```java
future.whenComplete((result, ex) -> {

    if (ex == null) {

        RecordMetadata metadata = result.getRecordMetadata();

        System.out.println("Topic      : " + metadata.topic());
        System.out.println("Partition  : " + metadata.partition());
        System.out.println("Offset     : " + metadata.offset());
        System.out.println("Timestamp  : " + metadata.timestamp());

    } else {

        System.out.println(ex.getMessage());

    }

});
```

Example output

```
Topic      : banking-transactions
Partition  : 17
Offset     : 892345
Timestamp  : 1720680610000
```

---

# Visual Flow

```
Application

kafkaTemplate.send(...)
        │
        ▼
Producer creates ProducerRecord
        │
        ▼
Serializes Key & Value
        │
        ▼
Sends to Broker
        │
        ▼
Broker writes to Partition
        │
        ▼
Offset = 892345
Partition = 17
Timestamp = 1720680610000
        │
        ▼
Broker sends ACK
        │
        ▼
CompletableFuture completes
        │
        ▼
SendResult
     │
     ├── ProducerRecord
     └── RecordMetadata
```

---

# Blocking vs Non-Blocking

### Asynchronous (Recommended)

```java
CompletableFuture<SendResult<String, String>> future =
        kafkaTemplate.send(topic, key, message);

future.thenAccept(result -> {
    System.out.println(result.getRecordMetadata().offset());
});
```

The producer thread continues immediately without waiting.

---

### Synchronous

If you really want to wait for Kafka to acknowledge the message:

```java
SendResult<String, String> result =
        kafkaTemplate
            .send(topic, key, message)
            .get();      // Blocks until ACK arrives
```

Now you can access:

```java
System.out.println(result.getRecordMetadata().offset());
```

---

# Complete Anatomy of the Return Object

```
CompletableFuture
        │
        ▼
┌──────────────────────────────────────────┐
│ SendResult<K,V>                          │
├──────────────────────────────────────────┤
│                                          │
│ ProducerRecord<K,V>                      │
│   Topic                                  │
│   Key                                    │
│   Value                                  │
│   Headers                                │
│                                          │
│ RecordMetadata                           │
│   Topic                                  │
│   Partition                              │
│   Offset                                 │
│   Timestamp                              │
│   Serialized Key Size                    │
│   Serialized Value Size                  │
└──────────────────────────────────────────┘
```

### Banking Example

Suppose you send:

```java
kafkaTemplate.send(
    "banking-transactions",
    "ACC12345",
    transactionEvent
);
```

The broker stores it in:

- **Topic:** `banking-transactions`
    
- **Partition:** `7`
    
- **Offset:** `1256789`
    
- **Timestamp:** `2026-07-13T10:45:22Z`
    

Your `CompletableFuture` completes with a `SendResult` containing that metadata. This is particularly useful for logging, auditing, debugging, or correlating application logs with Kafka records.