---
notion_page_id: 3f5db6aa-17a8-8184-ab92-ff5393160204
---
# Apache Kafka Consumer Groups & Delivery Semantics
## A Comprehensive Guide with Examples and Diagrams

---

## 1. Consumer Groups

### What are Consumer Groups?
![screenshot 2026-07-27 224204.png](.assets/obsidian-1796022676920/kafka-vault-full-conduktor-files-Screenshot-2026-07-27-224204.png)
A **Consumer Group** is a set of consumers that work together to consume messages from one or more Kafka topics. Each consumer within a group is assigned to read from **exclusive partitions** - meaning no two consumers in the same group will read from the same partition simultaneously.

### How It Works

```text
                    KAFKA TOPIC WITH 5 PARTITIONS
    ┌─────────────────────────────────────────────────────────┐
    │                                                         │
    │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐ │
    │  │Partition │  │Partition │  │Partition │  │Partition │  │Partition │ │
    │  │    0     │  │    1     │  │    2     │  │    3     │  │    4     │ │
    │  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘ │
    └───────┼─────────────┼─────────────┼─────────────┼─────────────┼───────┘
            │             │             │             │             │
            │             │             │             │             │
            ▼             ▼             ▼             ▼             ▼
    ┌───────────────────────────────────────────────────────────────────┐
    │                    CONSUMER GROUP APPLICATION                     │
    │                                                                   │
    │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │
    │  │  CONSUMER   │  │  CONSUMER   │  │  CONSUMER   │              │
    │  │     1       │  │     2       │  │     3       │              │
    │  │             │  │             │  │             │              │
    │  │ Reads from  │  │ Reads from  │  │ Reads from  │              │
    │  │ Partition 0 │  │ Partition 1 │  │ Partition 2 │              │
    │  │ & Partition │  │ & Partition │  │ & Partition │              │
    │  │     3       │  │     4       │  │      (Idle) │              │
    │  └─────────────┘  └─────────────┘  └─────────────┘              │
    └───────────────────────────────────────────────────────────────────┘
```

### Key Points:

1. **Partition Assignment**: Each partition is consumed by exactly one consumer in the group
2. **Load Balancing**: Kafka automatically distributes partitions among consumers
3. **Scalability**: Maximum parallelism = number of partitions (you can't have more active consumers than partitions)
4. **Fault Tolerance**: If a consumer fails, its partitions are reassigned to other consumers in the group

---

## 2. Multiple Consumer Groups on One Topic

### The Power of Independent Consumption

Kafka allows **multiple consumer groups** to read from the **same topic** independently. Each group maintains its own offset position, enabling different applications to process the same data in different ways.
![screenshot 2026-07-27 224244.png](.assets/obsidian-1796022676920/kafka-vault-full-conduktor-files-Screenshot-2026-07-27-224244.png)
### Example Scenario
![screenshot 2026-07-27 224446.png](.assets/obsidian-1796022676920/kafka-vault-full-conduktor-files-Screenshot-2026-07-27-224446.png)

Imagine you have a `user-activity` topic. Three different applications need to read this data:

```text
                    TOPIC-A WITH 3 PARTITIONS
    ┌──────────────────────────────────────────────────────┐
    │                                                      │
    │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
    │  │  Partition 0 │  │  Partition 1 │  │  Partition 2 │ │
    │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ │
    └─────────┼─────────────────┼─────────────────┼─────────┘
              │                 │                 │
    ┌─────────┼─────────────────┼─────────────────┼─────────┐
    │         │                 │                 │         │
    │         ▼                 ▼                 ▼         │
    │  ┌──────────────────────────────────────────────────┐ │
    │  │         CONSUMER GROUP APPLICATION 1             │ │
    │  │         (Real-time Analytics)                    │ │
    │  │                                                  │ │
    │  │  ┌────────┐  ┌────────┐  ┌────────┐           │ │
    │  │  │Consumer│  │Consumer│  │Consumer│           │ │
    │  │  │   1    │  │   2    │  │   3    │           │ │
    │  │  └────────┘  └────────┘  └────────┘           │ │
    │  └──────────────────────────────────────────────────┘ │
    │                                                      │
    │              ┌──────────────────────────┐            │
    │              │         CONSUMER GROUP    │            │
    │              │         APPLICATION 2     │            │
    │              │         (Email Notifications)         │
    │              │                           │            │
    │              │  ┌────────┐  ┌────────┐  │            │
    │              │  │Consumer│  │Consumer│  │            │
    │              │  │   1    │  │   2    │  │            │
    │              │  └────────┘  └────────┘  │            │
    │              └──────────────────────────┘            │
    │                                                      │
    │                   ┌──────────────────┐               │
    │                   │  CONSUMER GROUP  │               │
    │                   │  APPLICATION 3   │               │
    │                   │  (Data Archiving)│               │
    │                   │                  │               │
    │                   │  ┌────────────┐  │               │
    │                   │  │ Consumer 1 │  │               │
    │                   │  └────────────┘  │               │
    │                   └──────────────────┘               │
    └──────────────────────────────────────────────────────┘
```

### Real-World Example:

```java
// Group 1: Real-time Analytics (3 consumers)
Properties props1 = new Properties();
props1.put("group.id", "analytics-group");
// Consumer 1 reads Partition 0
// Consumer 2 reads Partition 1  
// Consumer 3 reads Partition 2

// Group 2: Email Service (2 consumers)
Properties props2 = new Properties();
props2.put("group.id", "email-group");
// Consumer 1 reads Partitions 0 & 1
// Consumer 2 reads Partition 2

// Group 3: Archival Service (1 consumer)
Properties props3 = new Properties();
props3.put("group.id", "archive-group");
// Consumer 1 reads all 3 partitions
```

---

## 3. Consumer Offsets

### What Are Consumer Offsets?
![screenshot 2026-07-27 224733.png](.assets/obsidian-1796022676920/kafka-vault-full-conduktor-files-Screenshot-2026-07-27-224733.png)
**Consumer offsets** are markers that track how far a consumer group has read into each partition. Kafka stores these offsets in a special internal topic called **`__consumer_offsets`**.

### How Offset Management Works

```text
    ┌─────────────────────────────────────────────────────┐
    │              KAFKA TOPIC PARTITION                   │
    │                                                     │
    │  ┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐      │
    │  │Msg │ │Msg │ │Msg │ │Msg │ │Msg │ │Msg │      │
    │  │ 0  │ │ 1  │ │ 2  │ │ 3  │ │ 4  │ │ 5  │      │
    │  └──┬─┘ └──┬─┘ └──┬─┘ └──┬─┘ └──┬─┘ └──┬─┘      │
    │     │      │      │      │      │      │         │
    │     └──────┼──────┼──────┼──────┼──────┘         │
    │            │      │      │      │                │
    │            ▼      ▼      ▼      ▼                │
    │    ┌──────────────────────────────┐              │
    │    │   COMMITTED OFFSET = 4       │              │
    │    │   (Next message to read is 4)│              │
    │    └──────────────┬───────────────┘              │
    └───────────────────┼──────────────────────────────┘
                        │
                        │ "Reads messages from offset 4"
                        ▼
    ┌─────────────────────────────────────────────────────┐
    │         CONSUMER FROM CONSUMER GROUP                │
    │                                                     │
    │  ┌─────────────────────────────────────────┐       │
    │  │  Consumer reads messages 4, 5, 6...     │       │
    │  │  Processes them                          │       │
    │  │  Periodically commits new offset (e.g., 7)      │
    │  └─────────────────────────────────────────┘       │
    └─────────────────────────────────────────────────────┘
                        │
                        │ Commit offset 7
                        ▼
    ┌─────────────────────────────────────────────────────┐
    │          __consumer_offsets TOPIC                   │
    │  (Kafka Broker stores the committed offset)         │
    │                                                     │
    │  ┌─────────────────────────────────────────┐       │
    │  │  Group: analytics-group                 │       │
    │  │  Partition: 0                          │       │
    │  │  Committed Offset: 7                   │       │
    │  └─────────────────────────────────────────┘       │
    └─────────────────────────────────────────────────────┘
```

### Important Points:

1. **Not Consumer-Controlled Storage**: The consumer doesn't store offsets; Kafka brokers store them in `__consumer_offsets`
2. **Fault Recovery**: If a consumer dies, a new consumer in the same group starts reading from the last committed offset
3. **Periodic Committing**: Consumers commit offsets periodically (default: every 5 seconds with auto-commit)

### Code Example - Manual Offset Committing:

```java
// Consumer subscribing to a topic
KafkaConsumer<String, String> consumer = new KafkaConsumer<>(props);
consumer.subscribe(Arrays.asList("user-activity"));

while (true) {
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(100));
    
    for (ConsumerRecord<String, String> record : records) {
        System.out.printf("Processing: offset = %d, value = %s%n", 
                          record.offset(), record.value());
        
        // Process the message
        processMessage(record);
        
        // Commit offset synchronously after processing
        consumer.commitSync();
    }
}
```

---

## 4. Delivery Semantics for Consumers

### The Three Delivery Guarantees

When manually managing offsets, you can choose between three different delivery semantics based on when you commit the offset.
![screenshot 2026-07-27 225138.png](.assets/obsidian-1796022676920/kafka-vault-full-conduktor-files-Screenshot-2026-07-27-225138.png)
### Comparison Table

| Delivery Semantic | Commit Timing | If Processing Fails | Duplicates | Message Loss |
|-------------------|---------------|-------------------|------------|--------------|
| **At Least Once** | After processing | Message is re-read | ✅ Yes | ❌ No |
| **At Most Once** | Before processing | Message is lost | ❌ No | ✅ Yes |
| **Exactly Once** | Using transactions | No duplicates or loss | ❌ No | ❌ No |

### 1. At Least Once (Most Common)

```text
    ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
    │  POLL FOR   │     │  PROCESS    │     │  COMMIT     │
    │  MESSAGES   │────▶│  MESSAGE    │────▶│  OFFSET     │
    └─────────────┘     └─────────────┘     └─────────────┘
                                  │
                                  │ If processing fails
                                  ▼
                        ┌─────────────────────┐
                        │   NO OFFSET COMMIT  │
                        │   Consumer restarts  │
                        │   Re-reads message   │
                        └─────────────────────┘

    Time:      t0           t1              t2
    Offset:    5            5               6
    
    Result: Messages processed AT LEAST ONCE
            (Duplicate processing possible)
```

**Code Example:**
```java
try {
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(1000));
    for (ConsumerRecord<String, String> record : records) {
        // Process message (e.g., save to database)
        database.save(record.value()); 
    }
    // Commit ONLY after successful processing
    consumer.commitSync(); 
} catch (Exception e) {
    // DON'T commit offset - message will be re-read
    log.error("Processing failed, will retry");
}
```

**Best For:** Financial transactions, order processing - where losing data is worse than duplicate processing.

---

### 2. At Most Once

```text
    ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
    │  COMMIT     │     │  POLL FOR   │     │  PROCESS    │
    │  OFFSET     │────▶│  MESSAGES   │────▶│  MESSAGE    │
    └─────────────┘     └─────────────┘     └─────────────┘
                                  │
                                  │ If processing fails
                                  ▼
                        ┌─────────────────────┐
                        │   OFFSET ALREADY    │
                        │   COMMITTED         │
                        │   Message is LOST!  │
                        └─────────────────────┘

    Time:      t0           t1              t2
    Offset:    5 → 6        6               
    
    Result: Messages processed AT MOST ONCE
            (Potential message loss)
```

**Code Example:**
```java
try {
    // Commit offset BEFORE processing
    consumer.commitSync();
    
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(1000));
    for (ConsumerRecord<String, String> record : records) {
        // Process message
        processMessage(record); // If this fails, message is lost!
    }
} catch (Exception e) {
    log.error("Message lost - offset already committed");
}
```

**Best For:** Metrics, logging, monitoring - where occasional data loss is acceptable for lower latency.

---

### 3. Exactly Once

```text
    ┌─────────────────────────────────────────────────────┐
    │               KAFKA TRANSACTIONAL API               │
    │                                                     │
    │  ┌────────────┐  ┌────────────┐  ┌────────────┐   │
    │  │  POLL FOR  │  │  PROCESS   │  │  COMMIT    │   │
    │  │  MESSAGES  │  │  MESSAGE   │  │  OFFSET +  │   │
    │  │            │  │  & PRODUCE │  │  PRODUCED  │   │
    │  └────────────┘  └────────────┘  │  RESULTS   │   │
    │                                   └────────────┘   │
    │                                        │           │
    │                                        ▼           │
    │                          ┌──────────────────────┐  │
    │                          │  ATOMIC COMMIT       │  │
    │                          │  (All or Nothing)    │  │
    │                          └──────────────────────┘  │
    └─────────────────────────────────────────────────────┘

    If any step fails: Everything is rolled back
    If successful: Both consumer offset and producer output are committed atomically
```

**Code Example - Transactional Consumer-Producer:**
```java
// Initialize producer with idempotent and transactional properties
Properties props = new Properties();
props.put("enable.idempotence", "true");
props.put("transactional.id", "my-transactional-id");
KafkaProducer<String, String> producer = new KafkaProducer<>(props);
producer.initTransactions();

while (true) {
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(1000));
    
    // Begin transaction
    producer.beginTransaction();
    
    try {
        for (ConsumerRecord<String, String> record : records) {
            // Process and produce results
            String processedData = process(record.value());
            producer.send(new ProducerRecord<>("output-topic", processedData));
        }
        
        // Send consumer offsets to the transaction
        producer.sendOffsetsToTransaction(
            getOffsets(consumer), 
            consumer.groupMetadata()
        );
        
        // Commit transaction - ALL or NOTHING
        producer.commitTransaction();
        consumer.commitSync(); // Only now commit consumer offset
        
    } catch (Exception e) {
        // Abort transaction - everything is rolled back
        producer.abortTransaction();
        log.error("Transaction failed, rolling back");
    }
}
```

**Best For:** Banking systems, inventory management - where duplicates and data loss are unacceptable.

---

## 5. Complete Practical Example

### Scenario: E-commerce Order Processing System

```java
public class OrderProcessingSystem {
    
    public static void main(String[] args) {
        // Consumer Configuration
        Properties consumerProps = new Properties();
        consumerProps.put("bootstrap.servers", "localhost:9092");
        consumerProps.put("group.id", "order-processor-group");
        consumerProps.put("key.deserializer", StringDeserializer.class);
        consumerProps.put("value.deserializer", OrderDeserializer.class);
        
        // AT LEAST ONCE configuration
        consumerProps.put("enable.auto.commit", "false");
        consumerProps.put("auto.offset.reset", "earliest");
        
        KafkaConsumer<String, Order> consumer = 
            new KafkaConsumer<>(consumerProps);
        consumer.subscribe(Arrays.asList("orders"));
        
        // Producer for acknowledgments
        Properties producerProps = new Properties();
        producerProps.put("bootstrap.servers", "localhost:9092");
        producerProps.put("enable.idempotence", "true");
        producerProps.put("acks", "all");
        
        KafkaProducer<String, String> producer = 
            new KafkaProducer<>(producerProps);
        
        while (true) {
            ConsumerRecords<String, Order> records = 
                consumer.poll(Duration.ofMillis(5000));
            
            for (ConsumerRecord<String, Order> record : records) {
                try {
                    Order order = record.value();
                    
                    // Process order (idempotent operation)
                    processOrder(order);
                    
                    // Send acknowledgment
                    producer.send(new ProducerRecord<>(
                        "order-ack", 
                        order.getId(), 
                        "SUCCESS"
                    ));
                    
                    // Commit offset after successful processing
                    consumer.commitSync();
                    
                    System.out.printf("Successfully processed order %s at offset %d%n", 
                                     order.getId(), record.offset());
                                     
                } catch (Exception e) {
                    // DON'T commit offset - will retry
                    System.err.printf("Failed to process order %s: %s%n", 
                                    record.value().getId(), e.getMessage());
                }
            }
        }
    }
    
    // Idempotent processing to handle duplicates
    private static void processOrder(Order order) {
        // Use database UPSERT instead of INSERT
        // Check if order already processed
        if (!orderRepository.existsById(order.getId())) {
            // Only process if not already done
            inventoryService.reserveStock(order);
            paymentService.processPayment(order);
            shippingService.createShipment(order);
            orderRepository.save(order);
        } else {
            System.out.println("Order " + order.getId() + " already processed");
        }
    }
}
```

---

## Summary Diagram - Complete Picture

```text
┌────────────────────────────────────────────────────────────────────┐
│                     KAFKA TOPIC (3 PARTITIONS)                     │
│                                                                     │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │
│  │ Partition 0 │  │ Partition 1 │  │ Partition 2 │              │
│  │ [0][1][2][3]│  │ [0][1][2][3]│  │ [0][1][2][3]│              │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘              │
└─────────┼─────────────────┼─────────────────┼─────────────────────┘
          │                 │                 │
          ▼                 ▼                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    GROUP 1: Analytics (3 Consumers)                │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │
│  │ Consumer A  │  │ Consumer B  │  │ Consumer C  │              │
│  │ Offset: 4   │  │ Offset: 2   │  │ Offset: 5   │              │
│  └─────────────┘  └─────────────┘  └─────────────┘              │
│  AT LEAST ONCE: Process → Commit                                  │
└─────────────────────────────────────────────────────────────────────┘

          │                 │                 │
          ▼                 ▼                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    GROUP 2: Email (2 Consumers)                   │
│  ┌─────────────┐  ┌─────────────┐                                │
│  │ Consumer D  │  │ Consumer E  │                                │
│  │ Offset: 7   │  │ Offset: 9   │                                │
│  └─────────────┘  └─────────────┘                                │
│  AT MOST ONCE: Commit → Process                                   │
└─────────────────────────────────────────────────────────────────────┘

          │                 │                 │
          ▼                 ▼                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    GROUP 3: Archiving (1 Consumer)               │
│  ┌─────────────────────────────────────────────────────────┐     │
│  │ Consumer F - Reads ALL partitions                       │     │
│  │ Offsets: [P0:12, P1:10, P2:8]                         │     │
│  └─────────────────────────────────────────────────────────┘     │
│  EXACTLY ONCE: Transactions + Idempotent processing             │
└─────────────────────────────────────────────────────────────────────┘
```

### Key Takeaways:

1. **Consumer Groups** allow parallel processing of partitions
2. **Multiple Groups** can independently consume the same topic
3. **Offsets** stored in `__consumer_offsets` enable fault tolerance
4. **At Least Once** is preferred for critical data (handle duplicates)
5. **At Most Once** for non-critical, high-throughput scenarios
6. **Exactly Once** requires transactions and idempotent processing

**Remember**: The choice of delivery semantics depends on your business requirements - whether you can tolerate duplicates, data loss, or need absolute consistency.