---
notion_page_id: 3f5db6aa-17a8-811f-9948-e48f5a53cf6c
---
`KafkaTemplate.send()` is an **overloaded method** in Spring Kafka. Depending on how much control you want, you can send just a value, or specify the topic, key, partition, timestamp, or even an entire `ProducerRecord`.

## 1. Send only the value

```java
kafkaTemplate.sendDefault("Hello Kafka");
```

Uses the default topic configured for the `KafkaTemplate`.

---

## 2. Topic + Value

```java
kafkaTemplate.send("orders", "Order Created");
```

**Parameters**

```java
send(String topic, V data)
```

- `topic` → Kafka topic
    
- `data` → Message payload
    

Example:

```java
kafkaTemplate.send("banking-transactions", "Deposit ₹100");
```

---

## 3. Topic + Key + Value ⭐ (Most Common)

```java
kafkaTemplate.send("orders", "customer-101", order);
```

Method

```java
send(String topic, K key, V data)
```

Parameters

|Parameter|Purpose|
|---|---|
|topic|Topic name|
|key|Used for partition selection|
|data|Message payload|

Example

```java
kafkaTemplate.send(
    "banking-transactions",
    "customer-101",
    "Deposit ₹100"
);
```

Kafka hashes the key:

```
customer-101
      │
      ▼
Hash
      │
      ▼
Partition 2
```

Every message with the same key goes to the same partition (unless the partition count changes).

---

# 4. Topic + Partition + Key + Value

```java
kafkaTemplate.send(
    "orders",
    1,
    "customer-101",
    order
);
```

Method

```java
send(String topic,
     Integer partition,
     K key,
     V data)
```

Example

```java
kafkaTemplate.send(
    "banking-transactions",
    2,
    "customer-101",
    "Withdraw ₹500"
);
```

Here **you choose the partition**, so Kafka doesn't hash the key to determine it.

```
Producer
    │
    ▼
Partition = 2
```

---

# 5. Topic + Partition + Timestamp + Key + Value

```java
kafkaTemplate.send(
    "orders",
    2,
    System.currentTimeMillis(),
    "customer-101",
    order
);
```

Method

```java
send(String topic,
     Integer partition,
     Long timestamp,
     K key,
     V data)
```

Parameters

|Parameter|Meaning|
|---|---|
|topic|Topic name|
|partition|Destination partition|
|timestamp|Event timestamp|
|key|Message key|
|data|Payload|

Example

```java
kafkaTemplate.send(
    "transactions",
    0,
    System.currentTimeMillis(),
    "txn-1001",
    transaction
);
```

---

# 6. Send a ProducerRecord

Most flexible.

```java
ProducerRecord<String, String> record =
    new ProducerRecord<>(
        "orders",
        1,
        System.currentTimeMillis(),
        "customer-101",
        "Order Created"
    );

kafkaTemplate.send(record);
```

Method

```java
send(ProducerRecord<K,V> record)
```

This lets you specify:

- Topic
    
- Partition
    
- Timestamp
    
- Key
    
- Value
    
- Headers
    

Example with headers:

```java
ProducerRecord<String, String> record =
    new ProducerRecord<>("orders", "customer-101", "Created");

record.headers()
      .add("source", "mobile".getBytes());

kafkaTemplate.send(record);
```

---

# 7. Send a Message<?> (Spring Messaging)

```java
Message<String> message = MessageBuilder
    .withPayload("Deposit ₹100")
    .setHeader(KafkaHeaders.TOPIC, "transactions")
    .setHeader(KafkaHeaders.KEY, "customer-101")
    .build();

kafkaTemplate.send(message);
```

Useful when you're already using Spring Messaging abstractions.

---

# What does `send()` return?

Every overload returns:

```java
CompletableFuture<SendResult<K, V>>
```

Example:

```java
CompletableFuture<SendResult<String, String>> future =
        kafkaTemplate.send(
            "transactions",
            "customer-101",
            "Deposit ₹100"
        );
```

You can attach callbacks:

```java
future.whenComplete((result, ex) -> {
    if (ex == null) {
        System.out.println("Sent to partition: "
                + result.getRecordMetadata().partition());

        System.out.println("Offset: "
                + result.getRecordMetadata().offset());
    } else {
        ex.printStackTrace();
    }
});
```

---

# When should you use each overload?

|Method|Use Case|
|---|---|
|`send(value)`|Default topic configured|
|`send(topic, value)`|Simple producer|
|`send(topic, key, value)`|**Most common**; preserves ordering per key|
|`send(topic, partition, key, value)`|Explicit partition control|
|`send(topic, partition, timestamp, key, value)`|Event-time or custom timestamp use cases|
|`send(ProducerRecord)`|Maximum control, including headers|
|`send(Message<?>)`|Integration with Spring Messaging|

### In enterprise Spring Boot applications

The vast majority of code uses one of these two:

```java
kafkaTemplate.send(topic, event);
```

or

```java
kafkaTemplate.send(topic, key, event);
```

The second form is especially common because using a **key** allows Kafka to consistently route related messages (such as all events for the same customer or order) to the same partition, preserving their order.