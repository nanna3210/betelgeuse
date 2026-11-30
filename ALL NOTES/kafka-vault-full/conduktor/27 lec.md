---
notion_page_id: 3f5db6aa-17a8-81b1-8945-d17ec78fddea
---
![screenshot 2026-08-02 214728.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-214728.png)

# Kafka Consumer Delivery Semantics - Complete Explanation

This screenshot explains the three delivery semantics for Kafka consumers: **At Most Once**, **At Least Once**, and **Exactly Once**. Let me break it all down in detail.

---

## 1. The Core Problem: Consumer Offset Management

Before understanding delivery semantics, we need to understand the fundamental challenge:

```
┌─────────────────────────────────────────────────────────────────────┐
│              THE CONSUMER CHALLENGE                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Consumer reads message from Kafka:                               │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Read Message → Process Message → Commit Offset          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  The question is: WHEN should we commit the offset?               │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Option A: Commit BEFORE processing                      │   │
│  │  Option B: Commit AFTER processing                       │   │
│  │  Option C: Use transactions for perfect balance          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Each option has different trade-offs!                           │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 2. At Most Once (The Risky Option)

### How It Works

```
┌─────────────────────────────────────────────────────────────────────┐
│              AT MOST ONCE SEMANTICS                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Step 1: Read message from Kafka                                  │
│     │                                                              │
│     ▼                                                              │
│  Step 2: ✅ COMMIT OFFSET IMMEDIATELY (Before processing)        │
│     │                                                              │
│     ▼                                                              │
│  Step 3: Process the message                                     │
│     │                                                              │
│     ├──► ✅ If processing succeeds → Message processed ✅        │
│     │                                                              │
│     └──► ❌ If processing fails → Offset is already committed!  │
│              Message is LOST forever! 😱                          │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  "At most once" = Message is processed at most once       │   │
│  │  But may be processed ZERO times (if processing fails)   │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Visual Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              AT MOST ONCE - SUCCESS CASE                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Message → Read → Commit Offset → Process → ✅ Done              │
│                     ▲                                              │
│                     │                                              │
│                  Offset committed                                 │
│                  before processing!                               │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│              AT MOST ONCE - FAILURE CASE                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Message → Read → Commit Offset → Process → ❌ FAIL!             │
│                     ▲                                              │
│                     │                                              │
│                  Offset committed!                               │
│                  Message is LOST!                                │
│                  Can't read it again!                            │
└─────────────────────────────────────────────────────────────────────┘
```

### When to Use At Most Once

| Use Case | Why |
|----------|-----|
| **Metrics/Monitoring** | A few lost metrics don't matter |
| **Logging** | Missing a few logs is acceptable |
| **Non-critical data** | Data loss is acceptable |
| **High throughput requirements** | Fastest option (no waiting for commit) |

---

## 3. At Least Once (The Preferred Option)

### How It Works

```
┌─────────────────────────────────────────────────────────────────────┐
│              AT LEAST ONCE SEMANTICS                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Step 1: Read message from Kafka                                  │
│     │                                                              │
│     ▼                                                              │
│  Step 2: Process the message                                     │
│     │                                                              │
│     ├──► ✅ If processing succeeds → Commit Offset → ✅ Done    │
│     │                                                              │
│     └──► ❌ If processing fails → DON'T commit offset!          │
│              Message will be read again on next poll!            │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  "At least once" = Message is processed at least once     │   │
│  │  But may be processed MULTIPLE times (duplicates)        │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Visual Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              AT LEAST ONCE - SUCCESS CASE                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Message → Read → Process → ✅ Success → Commit Offset            │
│                                           ▲                        │
│                                           │                        │
│                                        Offset committed          │
│                                        after processing!          │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│              AT LEAST ONCE - FAILURE CASE                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Message → Read → Process → ❌ FAIL!                              │
│                              │                                      │
│                              ▼                                      │
│                         DON'T commit offset!                      │
│                              │                                      │
│                              ▼                                      │
│  Next poll → Read SAME message again → Retry processing          │
│                                                                     │
│  ⚠️  Duplicate processing risk!                                  │
└─────────────────────────────────────────────────────────────────────┘
```

### The Duplicate Problem

```
┌─────────────────────────────────────────────────────────────────────┐
│              DUPLICATE PROCESSING EXAMPLE                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Scenario: Processing an order for 2 pizzas                       │
│                                                                     │
│  Attempt 1:                                                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Read: Order for 2 pizzas                               │   │
│  │  Process: Send to kitchen                                │   │
│  │  ❌ Database crashes before commit!                      │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Attempt 2:                                                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Read: Same order (offset not committed)               │   │
│  │  Process: Send to kitchen AGAIN! ❌ DUPLICATE!         │   │
│  │  ✅ Commit                                                │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Result: Kitchen makes 4 pizzas instead of 2! 🍕🍕🍕🍕           │
│  💡  SOLUTION: Make your processing IDEMPOTENT!                  │
└─────────────────────────────────────────────────────────────────────┘
```

### Making Processing Idempotent

```java
// ❌ NOT Idempotent - Duplicates cause problems
public void processOrder(Order order) {
    // Adds money to account
    account.balance += order.getAmount();  // If called twice, adds twice!
}

// ✅ IDEMPOTENT - Duplicates don't cause problems
public void processOrder(Order order) {
    // Check if already processed using unique ID
    if (!orderRepository.existsById(order.getId())) {
        orderRepository.save(order);
        account.balance += order.getAmount();
    } else {
        // Already processed, skip!
        log.info("Order {} already processed, skipping", order.getId());
    }
}
```

---

## 4. Exactly Once (The Ideal)

### How It Works (Kafka Streams Transactional API)

```
┌─────────────────────────────────────────────────────────────────────┐
│              EXACTLY ONCE SEMANTICS                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Using Kafka Transactions:                                        │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  1. Begin Transaction                                     │   │
│  │  2. Read message from source topic                       │   │
│  │  3. Process message                                       │   │
│  │  4. Write result to destination topic                    │   │
│  │  5. Commit offset for source topic                       │   │
│  │  6. Commit Transaction (ALL or NOTHING)                  │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  If anything fails:                                               │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Transaction is rolled back                            │   │
│  │  • No messages are committed                             │   │
│  │  • Consumer still has the offset                          │   │
│  │  • Message will be re-read and processed exactly once   │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Exactly Once Scenarios

```
┌─────────────────────────────────────────────────────────────────────┐
│              EXACTLY ONCE USE CASES                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Scenario 1: Kafka → Kafka (e.g., Kafka Streams)                 │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Source Topic → Process → Output Topic                   │   │
│  │  ✅ Easy with Kafka Streams API                          │   │
│  │  ✅ Built-in exactly-once support                         │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Scenario 2: Kafka → Sink (e.g., Database)                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Source Topic → Process → Database                      │   │
│  │  ⚠️  More complex                                          │   │
│  │  💡 Use IDEMPOTENT consumer (check before insert)        │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 5. Complete Comparison Table

| Aspect | At Most Once | At Least Once | Exactly Once |
|--------|--------------|---------------|--------------|
| **Commit Timing** | BEFORE processing | AFTER processing | WITH transaction |
| **Data Loss** | ✅ Possible | ❌ No | ❌ No |
| **Duplicates** | ❌ No | ✅ Possible | ❌ No |
| **Performance** | ⚡ Fastest | 🚀 Fast | 🐢 Slowest |
| **Complexity** | Simple | Simple | Complex |
| **Processing Guarantee** | 0 or 1 times | 1 or more times | Exactly 1 time |
| **Use Case** | Non-critical | Most applications | Financial, critical data |
| **Idempotency Required** | No | ✅ Yes | No (if using transactions) |

---

## 6. Code Examples

### At Most Once (Manual Commit Before Processing)

```java
@KafkaListener(topics = "orders", groupId = "order-group")
public void atMostOnce(ConsumerRecord<String, String> record) {
    try {
        // ❌ COMMIT BEFORE PROCESSING
        // This is the default with enable.auto.commit=true
        
        // Process message
        processOrder(record.value());
        
        // Risk: If processing fails, message is LOST!
    } catch (Exception e) {
        // Too late! Message already committed!
        log.error("Message lost!", e);
    }
}
```

### At Least Once (Manual Commit After Processing)

```java
@KafkaListener(topics = "orders", groupId = "order-group")
public void atLeastOnce(ConsumerRecord<String, Order> record, 
                        Acknowledgment ack) {
    try {
        // ✅ Process first
        processOrder(record.value());
        
        // ✅ Commit AFTER successful processing
        ack.acknowledge();
        
    } catch (Exception e) {
        // ⚠️ Don't commit! Message will be retried
        log.error("Processing failed, will retry", e);
        throw e; // Exception triggers retry
    }
}
```

### Idempotent Processing (At Least Once Safe)

```java
@KafkaListener(topics = "orders", groupId = "order-group")
public void idempotentProcessing(ConsumerRecord<String, Order> record,
                                  Acknowledgment ack) {
    try {
        String messageId = record.key(); // Unique ID
        
        // ✅ Check if already processed
        if (processedIds.contains(messageId)) {
            log.info("Message {} already processed, skipping", messageId);
            ack.acknowledge();
            return;
        }
        
        // Process the message
        processOrder(record.value());
        
        // ✅ Mark as processed (idempotent)
        processedIds.add(messageId);
        saveToDatabase(messageId);
        
        // ✅ Commit
        ack.acknowledge();
        
    } catch (Exception e) {
        log.error("Processing failed, will retry", e);
        throw e; // Don't commit!
    }
}
```

### Exactly Once with Transactions

```java
@Autowired
private KafkaTemplate<String, String> kafkaTemplate;

@KafkaListener(topics = "orders", groupId = "order-group")
public void exactlyOnce(ConsumerRecord<String, String> record) {
    
    // Begin transaction
    kafkaTemplate.executeInTransaction(operations -> {
        try {
            // 1. Process the message
            String processedData = processOrder(record.value());
            
            // 2. Write to output topic
            operations.send("processed-orders", 
                           record.key(), 
                           processedData);
            
            // 3. Commit offset (automatically in transaction)
            // Everything commits together!
            
            return true; // Success
            
        } catch (Exception e) {
            // Transaction rolled back automatically
            log.error("Transaction failed, will retry", e);
            throw e;
        }
    });
}
```

---

## 7. Configuration Examples

### Enable Auto-Commit (At Most Once)

```yaml
spring:
  kafka:
    consumer:
      enable-auto-commit: true
      auto-commit-interval: 1000  # Commit every 1 second
```

### Disable Auto-Commit (At Least Once)

```yaml
spring:
  kafka:
    consumer:
      enable-auto-commit: false  # Manual commit
```

### Manual Commit with Acknowledgment

```java
@Configuration
public class KafkaConsumerConfig {
    
    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, String>
    kafkaListenerContainerFactory(
            ConsumerFactory<String, String> consumerFactory) {
        
        ConcurrentKafkaListenerContainerFactory<String, String> factory =
            new ConcurrentKafkaListenerContainerFactory<>();
        
        factory.setConsumerFactory(consumerFactory);
        
        // ✅ Enable manual acknowledgment
        factory.getContainerProperties().setAckMode(
            ContainerProperties.AckMode.MANUAL
        );
        
        return factory;
    }
}
```

---

## 8. Decision Flowchart

```
┌─────────────────────────────────────────────────────────────────────┐
│              DELIVERY SEMANTICS DECISION TREE                     │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  START                                                             │
│     │                                                              │
│     ▼                                                              │
│  Is data loss acceptable?                                          │
│     │                                                              │
│     ├──► YES → Use At Most Once (fastest)                        │
│     │                                                              │
│     └──► NO  → Continue                                           │
│              │                                                     │
│              ▼                                                     │
│  Is duplicate processing acceptable?                              │
│     │                                                              │
│     ├──► YES → Use At Least Once (with idempotent processing)    │
│     │                                                              │
│     └──► NO  → Continue                                           │
│              │                                                     │
│              ▼                                                     │
│  Is processing Kafka → Kafka?                                     │
│     │                                                              │
│     ├──► YES → Use Exactly Once (Kafka Streams / Transactions)   │
│     │                                                              │
│     └──► NO  → Use Idempotent Consumer + At Least Once          │
│              (Kafka → Sink applications)                          │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 9. Real-World Examples

### Example 1: Order Processing (Financial)

```java
@Component
public class OrderProcessor {
    
    @KafkaListener(topics = "orders", groupId = "order-processor")
    public void processOrder(ConsumerRecord<String, Order> record,
                             Acknowledgment ack) {
        try {
            Order order = record.value();
            
            // ✅ Idempotent processing
            if (!orderService.isAlreadyProcessed(order.getId())) {
                // Process payment
                paymentService.chargeCard(order);
                
                // Update inventory
                inventoryService.reduceStock(order);
                
                // Send confirmation
                notificationService.sendConfirmation(order);
                
                // Mark as processed
                orderService.markAsProcessed(order.getId());
            }
            
            // ✅ Commit only after successful processing
            ack.acknowledge();
            
        } catch (Exception e) {
            // ❌ Don't commit! Retry
            log.error("Order processing failed: {}", record.key(), e);
            throw new RuntimeException("Processing failed", e);
        }
    }
}
```

### Example 2: Log Processing (Non-Critical)

```java
@Component
public class LogProcessor {
    
    @KafkaListener(topics = "logs", groupId = "log-processor")
    public void processLog(ConsumerRecord<String, String> record) {
        try {
            // Process log
            logStorage.save(record.value());
            
            // Auto-commit will happen automatically
            // If processing fails, log is lost (acceptable)
            
        } catch (Exception e) {
            // Just log the error
            log.error("Log processing failed, but we don't care", e);
        }
    }
}
```

---

## 10. Summary: Bottom Line

```
┌─────────────────────────────────────────────────────────────────────┐
│              RECOMMENDED APPROACH                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ For MOST applications:                                        │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Use AT LEAST ONCE semantics                           │   │
│  │  • Disable auto-commit (manual commit)                   │   │
│  │  • Commit AFTER successful processing                    │   │
│  │  • Make your processing IDEMPOTENT                       │   │
│  │  • This is the SAFEST and most COMMON approach          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  🎯 IDEMPOTENCY IS THE KEY:                                      │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  "Processing again the same message should NOT impact    │   │
│  │   your systems"                                          │   │
│  │                                                            │   │
│  │  How to achieve idempotency:                             │   │
│  │  1. Use unique message IDs (like transaction IDs)        │   │
│  │  2. Check if already processed before acting             │   │
│  │  3. Use database UPSERT instead of INSERT                │   │
│  │  4. Use versioning to detect duplicates                  │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ⚠️  Remember:                                                    │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • At Most Once = Data Loss                               │   │
│  │  • At Least Once = Duplicates (fix with idempotency)     │   │
│  │  • Exactly Once = Complex but perfect                    │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **For most applications, use At Least Once semantics with idempotent processing:**
>
> 1. **Commit AFTER processing** (not before)
> 2. **Make your processing idempotent** (processing twice has same effect as once)
> 3. **Handle failures gracefully** (don't commit if processing fails)
>
> This gives you:
> - ✅ No data loss (messages are retried on failure)
> - ✅ No duplicate problems (idempotency prevents issues)
> - ✅ Simpler than exactly-once transactions
> - ✅ The most common and recommended approach
>
> **Bottom Line:** At Least Once + Idempotent Processing = Production Best Practice! 🚀