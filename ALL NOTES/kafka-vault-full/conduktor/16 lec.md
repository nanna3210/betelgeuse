---
notion_page_id: 3f5db6aa-17a8-8162-b27a-d176ea217382
---
# ProducerRecord Explained

`ProducerRecord` is a **core Kafka class** that represents a **message/record** being sent to a Kafka topic. It's the actual **data container** that you send via `KafkaTemplate`.

---

## 1. What is ProducerRecord?

Think of `ProducerRecord` as the **envelope** that contains everything Kafka needs to deliver your message:

```
┌─────────────────────────────────────────────┐
│            ProducerRecord                   │
├─────────────────────────────────────────────┤
│ • Topic        → "product-created-events"  │
│ • Partition    → 2 (optional)              │
│ • Key          → "product-123"             │
│ • Value        → ProductCreatedEvent{...}  │
│ • Timestamp    → 1690123456789 (optional)  │
│ • Headers      → [("source", "web")]       │
└─────────────────────────────────────────────┘
```

---

## 2. Constructor Options

```java
// 1. Simplest - Topic + Value
ProducerRecord<String, ProductCreatedEvent> record = 
    new ProducerRecord<>("topic-name", event);

// 2. Topic + Key + Value
ProducerRecord<String, ProductCreatedEvent> record = 
    new ProducerRecord<>("topic-name", "product-123", event);

// 3. Topic + Partition + Key + Value
ProducerRecord<String, ProductCreatedEvent> record = 
    new ProducerRecord<>("topic-name", 2, "product-123", event);

// 4. Topic + Partition + Timestamp + Key + Value
ProducerRecord<String, ProductCreatedEvent> record = 
    new ProducerRecord<>("topic-name", 2, 1690123456789L, "product-123", event);

// 5. With Headers
ProducerRecord<String, ProductCreatedEvent> record = 
    new ProducerRecord<>("topic-name", 2, "product-123", event);
record.headers().add("source", "web-app".getBytes());
record.headers().add("version", "1.0".getBytes());
```

---

## 3. Constructor Parameters Explained

| Parameter | Type | Required? | Purpose |
|-----------|------|-----------|---------|
| **Topic** | `String` | ✅ Yes | Which Kafka topic to send to |
| **Partition** | `Integer` | ❌ No | Specific partition (null = Kafka decides) |
| **Timestamp** | `Long` | ❌ No | Custom timestamp (null = system time) |
| **Key** | `K` | ❌ No | For partitioning, ordering, and compression |
| **Value** | `V` | ❌ No | The actual message payload |
| **Headers** | `Headers` | ❌ No | Metadata for routing/processing |

---

## 4. How to Use ProducerRecord in Your Code

### Option A: Without ProducerRecord (Simpler)
```java
@Service
public class ProductService {
    
    @Autowired
    private KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate;
    
    public void createProduct(Product product) {
        ProductCreatedEvent event = new ProductCreatedEvent(product);
        
        // ✅ Simple approach - KafkaTemplate creates ProducerRecord internally
        kafkaTemplate.send("product-created-events-topic", 
                          product.getId(), 
                          event);
    }
}
```

### Option B: With ProducerRecord (More Control)
```java
@Service
public class ProductService {
    
    @Autowired
    private KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate;
    
    public void createProduct(Product product) {
        ProductCreatedEvent event = new ProductCreatedEvent(product);
        
        // ✅ Create explicit ProducerRecord
        ProducerRecord<String, ProductCreatedEvent> record = 
            new ProducerRecord<>(
                "product-created-events-topic",  // topic
                product.getId(),                  // key (for partitioning)
                event                             // value
            );
        
        // Add custom headers
        record.headers()
            .add("event-type", "product-created".getBytes())
            .add("source", "product-service".getBytes())
            .add("userId", currentUser.getId().getBytes());
        
        // Send the record
        kafkaTemplate.send(record);
    }
}
```

---

## 5. Complete Working Example

```java
@RestController
@RequestMapping("/api/products")
public class ProductController {
    
    @Autowired
    private KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate;
    
    @PostMapping
    public ResponseEntity<String> createProduct(@RequestBody Product product) {
        
        // 1. Create the event
        ProductCreatedEvent event = new ProductCreatedEvent(
            product.getId(),
            product.getName(),
            product.getPrice(),
            Instant.now()
        );
        
        // 2. Build ProducerRecord with all details
        ProducerRecord<String, ProductCreatedEvent> record = 
            new ProducerRecord<>(
                "product-created-events-topic",  // Topic
                2,                                // Partition (optional)
                product.getId(),                  // Key
                event                             // Value
            );
        
        // 3. Add metadata as Headers
        record.headers()
            .add("X-User-Id", "user-123".getBytes(StandardCharsets.UTF_8))
            .add("X-Request-Id", UUID.randomUUID().toString().getBytes())
            .add("Content-Type", "application/json".getBytes());
        
        // 4. Send with callback to handle result
        CompletableFuture<SendResult<String, ProductCreatedEvent>> future = 
            kafkaTemplate.send(record);
        
        future.whenComplete((result, ex) -> {
            if (ex == null) {
                // Success
                RecordMetadata metadata = result.getRecordMetadata();
                System.out.println("Sent to partition: " + metadata.partition());
                System.out.println("Offset: " + metadata.offset());
            } else {
                // Failure
                System.err.println("Failed to send: " + ex.getMessage());
            }
        });
        
        return ResponseEntity.ok("Product created. Event sent to Kafka.");
    }
}
```

---

## 6. Why Use ProducerRecord Instead of KafkaTemplate.send()?

| Feature | `kafkaTemplate.send(topic, key, value)` | `kafkaTemplate.send(ProducerRecord)` |
|---------|------------------------------------------|---------------------------------------|
| **Headers** | ❌ Not directly | ✅ Full header support |
| **Custom Partition** | ❌ No (partition is selected by Kafka) | ✅ Can specify exact partition |
| **Custom Timestamp** | ❌ No | ✅ Can specify timestamp |
| **Complex Routing** | ❌ Limited | ✅ Full control |
| **Simplicity** | ✅ Simpler | ❌ More verbose |

---

## 7. ProducerRecord + Headers Pattern (Best Practice)

Headers are useful for **metadata** without modifying the payload:

```java
// Sender Service
public void sendProductEvent(ProductCreatedEvent event) {
    ProducerRecord<String, ProductCreatedEvent> record = 
        new ProducerRecord<>("product-created-events-topic", 
                            event.getProductId(), 
                            event);
    
    // Add tracing/observability headers
    record.headers()
        .add("trace-id", currentTraceId.getBytes())
        .add("span-id", currentSpanId.getBytes())
        .add("user-id", currentUserId.getBytes())
        .add("tenant-id", tenantId.getBytes())
        .add("event-version", "2.0".getBytes());
    
    kafkaTemplate.send(record);
}

// Consumer side
@KafkaListener(topics = "product-created-events-topic")
public void consume(ConsumerRecord<String, ProductCreatedEvent> record) {
    // Extract headers
    String traceId = new String(record.headers()
        .lastHeader("trace-id").value());
    
    String tenantId = new String(record.headers()
        .lastHeader("tenant-id").value());
    
    // Process with context
    processEvent(record.value(), traceId, tenantId);
}
```

---

## 8. Advanced Usage: Custom Partitioning

```java
// Force specific partition based on business logic
public void sendToSpecificPartition(ProductCreatedEvent event, int partition) {
    ProducerRecord<String, ProductCreatedEvent> record = 
        new ProducerRecord<>(
            "product-created-events-topic",
            partition,                    // Force partition
            event.getProductId(),
            event
        );
    
    kafkaTemplate.send(record);
}

// Or let Kafka decide based on key hash
public void sendWithKey(ProductCreatedEvent event) {
    // Kafka will hash the key to determine partition
    ProducerRecord<String, ProductCreatedEvent> record = 
        new ProducerRecord<>(
            "product-created-events-topic",
            event.getProductId(),         // Key
            event
        );
    
    kafkaTemplate.send(record);
}
```

---

## 9. Send with Callback (Async)

```java
public void sendWithCallback(ProductCreatedEvent event) {
    ProducerRecord<String, ProductCreatedEvent> record = 
        new ProducerRecord<>("product-created-events-topic", event);
    
    kafkaTemplate.send(record)
        .addCallback(
            // Success
            result -> {
                RecordMetadata meta = result.getRecordMetadata();
                log.info("Sent to partition {}, offset {}", 
                    meta.partition(), meta.offset());
            },
            // Failure
            failure -> {
                log.error("Failed to send: {}", failure.getMessage(), failure);
                // Retry logic or dead-letter queue
            }
        );
}
```

---

## 10. Summary Comparison

```java
// ❌ Without ProducerRecord - Less control
kafkaTemplate.send("topic", key, value);

// ✅ With ProducerRecord - Full control
ProducerRecord<String, ProductCreatedEvent> record = 
    new ProducerRecord<>("topic", key, value);

// Add extras
record.headers().add("header", "value".getBytes());

kafkaTemplate.send(record);
```

---

## When to Use ProducerRecord?

| Scenario | Recommendation |
|----------|----------------|
| **Simple messaging** | Use `kafkaTemplate.send(topic, key, value)` |
| **Need headers** | Use `ProducerRecord` |
| **Custom partitioning** | Use `ProducerRecord` |
| **Tracing/Distributed systems** | Use `ProducerRecord` with headers |
| **Event sourcing** | Use `ProducerRecord` with timestamps |

**Bottom Line:** `ProducerRecord` gives you **full control** over every aspect of your Kafka message. Use it when you need more than just sending a simple payload.