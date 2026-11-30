---
notion_page_id: 3f5db6aa-17a8-8152-b2dc-d73e4804f30a
---
# Idempotent Producer in Kafka - Complete Explanation

These screenshots explain one of the most important features in Kafka: the **Idempotent Producer**. Let me break it down in detail.

---
![screenshot 2026-08-01 213719.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-213719.png)

![screenshot 2026-08-01 213919.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-213919.png)
## 1. What is an Idempotent Producer?

**Idempotence** means that **producing the same message multiple times has the same effect as producing it once**. 

In simple terms: **No duplicates!** Even if the producer retries due to network issues, the message is written to Kafka **exactly once**.

---

## 2. The Problem: Duplicate Messages Without Idempotence

### The Network Error Scenario:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    WITHOUT IDEMPOTENCE                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  PRODUCER                          KAFKA BROKER                    │
│     │                                    │                         │
│     │  1. Produce Message               │                         │
│     │──────────────────────────────────►│                         │
│     │                                    │  ✅ Message written    │
│     │                                    │  to Partition 0       │
│     │  2. Ack (success)                 │                         │
│     │◄──────────────────────────────────│                         │
│     │                                    │                         │
│     │  💥 NETWORK ERROR! Ack is lost!   │                         │
│     │                                    │                         │
│     │  3. Producer doesn't know         │                         │
│     │     if message was received       │                         │
│     │                                    │                         │
│     │  4. Retry Produce (DUPLICATE!)    │                         │
│     │──────────────────────────────────►│                         │
│     │                                    │  ❌ DUPLICATE written! │
│     │                                    │  Message appears TWICE │
│     │  5. Ack                            │                         │
│     │◄──────────────────────────────────│                         │
│                                                                     │
│  RESULT: Duplicate message in Kafka! 😱                           │
└─────────────────────────────────────────────────────────────────────┘
```

### Why This Happens:

1. Producer sends message to broker
2. Broker **successfully** writes the message
3. Broker sends acknowledgment (ACK)
4. **Network error** - ACK never reaches producer
5. Producer assumes message wasn't sent
6. Producer **retries** - sends the same message again
7. Broker writes it **again** → DUPLICATE!

---

## 3. The Solution: Idempotent Producer

### How It Works:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    WITH IDEMPOTENCE                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  PRODUCER                          KAFKA BROKER                    │
│     │                                    │                         │
│     │  1. Produce Message               │                         │
│     │     (with unique PID + Seq #)    │                         │
│     │──────────────────────────────────►│                         │
│     │                                    │  ✅ Check: Have I seen │
│     │                                    │  this sequence #?     │
│     │                                    │  No → Write message   │
│     │  2. Ack (success)                 │                         │
│     │◄──────────────────────────────────│                         │
│     │                                    │                         │
│     │  💥 NETWORK ERROR! Ack is lost!   │                         │
│     │                                    │                         │
│     │  3. Producer retries with         │                         │
│     │     same PID + Sequence #         │                         │
│     │──────────────────────────────────►│                         │
│     │                                    │  ✅ Check: Have I seen │
│     │                                    │  this sequence #?     │
│     │                                    │  YES! → Skip write   │
│     │  4. Ack (success)                 │                         │
│     │◄──────────────────────────────────│                         │
│                                                                     │
│  RESULT: Only ONE copy in Kafka! ✅                              │
└─────────────────────────────────────────────────────────────────────┘
```

### The Magic: Producer ID + Sequence Number

```
┌─────────────────────────────────────────────────────────────────────┐
│                    IDEMPOTENCE MECHANISM                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Each message gets a unique identifier:                           │
│                                                                     │
│  ┌────────────────────────────────────────────────────────┐       │
│  │  Message = {                                         │       │
│  │    Producer ID (PID):  12345                        │       │
│  │    Sequence Number:    99                          │       │
│  │    Topic:              "orders"                   │       │
│  │    Partition:          2                         │       │
│  │    Value:              "Order #5001"            │       │
│  │  }                                                │       │
│  └────────────────────────────────────────────────────────┘       │
│                                                                     │
│  Kafka Broker maintains:                                          │
│  ┌────────────────────────────────────────────────────────┐       │
│  │  For (PID=12345, Partition=2):                       │       │
│  │  Last seen sequence number: 98                      │       │
│  │  Next expected: 99                                 │       │
│  └────────────────────────────────────────────────────────┘       │
│                                                                     │
│  When retry arrives:                                              │
│  Expected sequence: 99 → Matches → Skip write! ✅               │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 4. Configuration Details (From Screenshot 2)

### You Only Need This One Line:

```java
producerProps.put("enable.idempotence", true);
```

### Automatically Applied Settings:

| Setting | Value | Why |
|---------|-------|-----|
| **`retries`** | `Integer.MAX_VALUE` (2147483647) | Retry as many times as needed to ensure delivery |
| **`max.in.flight.requests`** | `1` (Kafka 0.11) or `5` (Kafka 1.0+) | Limits concurrent requests to maintain ordering |
| **`acks`** | `all` (=-1) | Wait for all replicas to confirm |
| **`enable.idempotence`** | `true` | The main switch |

### Version Differences:

| Kafka Version | `max.in.flight.requests` | Note |
|---------------|-------------------------|------|
| **Kafka 0.11** | `1` | Strict ordering, slightly lower throughput |
| **Kafka 1.0+** | `5` | Better performance while maintaining ordering (KAFKA-5494) |

---

## 5. Visual Example: Order Processing

### Scenario Without Idempotence:
```
┌─────────────────────────────────────────────────────────────────────┐
│  CUSTOMER ORDERS 2 PIZZAS                                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Order #5001: 2x Margherita Pizza                                 │
│                                                                     │
│  1. Producer sends order to Kafka                                 │
│  2. Broker confirms ✅                                            │
│  3. Network error - ACK lost                                      │
│  4. Producer retries                                              │
│  5. Broker writes duplicate ✅                                    │
│  6. Consumer reads: "2x Margherita" ✓                            │
│  7. Consumer reads: "2x Margherita" ✓ (DUPLICATE!)              │
│  8. Kitchen makes 4 Pizzas instead of 2! 🍕🍕🍕🍕              │
│                                                                     │
│  RESULT: Customer gets double the food! 😱                       │
└─────────────────────────────────────────────────────────────────────┘
```

### Scenario With Idempotence:
```
┌─────────────────────────────────────────────────────────────────────┐
│  CUSTOMER ORDERS 2 PIZZAS                                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Order #5001: 2x Margherita Pizza                                 │
│                                                                     │
│  1. Producer sends order with PID=12345, Seq=100                  │
│  2. Broker writes and stores Seq=100                             │
│  3. Network error - ACK lost                                     │
│  4. Producer retries same PID=12345, Seq=100                     │
│  5. Broker checks: "Seen Seq=100 before? YES → Skip"            │
│  6. Consumer reads ONCE: "2x Margherita" ✅                     │
│                                                                     │
│  RESULT: Kitchen makes exactly 2 Pizzas! 🍕🍕                   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 6. Complete Configuration Example

```java
@Configuration
public class KafkaProducerConfig {
    
    @Bean
    public ProducerFactory<String, Object> producerFactory() {
        Map<String, Object> config = new HashMap<>();
        
        // Basic settings
        config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        config.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
        config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, JsonSerializer.class);
        
        // ✅ ENABLE IDEMPOTENCE (The Magic Line!)
        config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        
        // These are auto-set, but you can explicitly set them:
        config.put(ProducerConfig.ACKS_CONFIG, "all");  // Auto-set with idempotence
        config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);  // Auto-set
        
        // For Kafka 1.0+, you can use up to 5 for better performance
        config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // Additional timeout settings
        config.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
        config.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        
        return new DefaultKafkaProducerFactory<>(config);
    }
    
    @Bean
    public KafkaTemplate<String, Object> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }
}
```

---

## 7. Benefits of Idempotent Producer

| Benefit | Explanation |
|---------|-------------|
| **✅ Exactly-Once Semantics** | No duplicates even with retries |
| **✅ Simpler Code** | No need to handle duplicate logic in application |
| **✅ Safe Retries** | Retry with confidence |
| **✅ Ordering Guaranteed** | Messages stay in order (within partition) |
| **✅ Default in Kafka 3.0+** | Best practice, enabled by default |

---

## 8. Comparison: All Producer Guarantees

| Feature | At-Most-Once | At-Least-Once | Exactly-Once (Idempotent) |
|---------|--------------|---------------|---------------------------|
| **Acks** | `0` | `1` or `all` | `all` |
| **Retries** | `0` | `> 0` | `Integer.MAX_VALUE` |
| **Idempotence** | ❌ | ❌ | ✅ |
| **Duplicates** | No duplicates (but data loss) | May have duplicates | ✅ No duplicates |
| **Data Loss** | ✅ Yes | ❌ No | ❌ No |
| **Performance** | ⚡ Fastest | 🚀 Fast | 🐢 Slightly slower |

---

## 9. Important Limitations

### ❌ Idempotence Works Per Producer, Not Across Producers

```
┌─────────────────────────────────────────────────────────────────────┐
│  Multiple Producers = No Cross-Producer Deduplication            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Producer A (PID=12345) → Sends Order #5001                      │
│  Producer B (PID=67890) → Sends Order #5001 (DUPLICATE!)        │
│                                                                     │
│  ❌ Idempotence doesn't detect duplicates from different producers │
│  ✅ For global deduplication, use a unique key in the message     │
└─────────────────────────────────────────────────────────────────────┘
```

### ❌ Idempotence Doesn't Prevent Duplicates in Different Partitions

```
Message with Key "user-123" goes to Partition 0
→ Retry with same key still goes to Partition 0 ✅ Safe

Different key "user-456" goes to Partition 1
→ Different partition, different sequence number ✅ Safe
```

---

## 10. Monitoring Idempotent Producers

### Key Metrics to Watch:

```yaml
# Kafka metrics to monitor:
- producer.idempotent-produce-requests  # Total requests
- producer.idempotent-produce-errors    # Errors (should be 0)
- producer.record-send-rate             # Success rate
- producer.record-retry-rate            # Retry rate
- producer.record-error-rate            # Error rate
```

### Example Health Check:

```java
@Component
public class KafkaHealthCheck {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    public void checkIdempotence() {
        // Idempotence is enabled if these are set:
        Producer producer = kafkaTemplate.getProducerFactory().createProducer();
        
        // Check configuration
        boolean isIdempotent = producer.metrics()
            .values()
            .stream()
            .anyMatch(m -> m.metricName().name().contains("idempotent"));
        
        System.out.println("Idempotence enabled: " + isIdempotent);
    }
}
```

---

## 11. Summary: Key Takeaways

```
┌─────────────────────────────────────────────────────────────────────┐
│                    QUICK REFERENCE                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ ALWAYS enable idempotence for critical data                   │
│                                                                     │
│  ✅ Just add: enable.idempotence = true                           │
│                                                                     │
│  ✅ It automatically sets:                                        │
│     • retries = Integer.MAX_VALUE                                 │
│     • acks = all                                                  │
│     • max.in.flight.requests = 1 (0.11) or 5 (1.0+)             │
│                                                                     │
│  ✅ Guarantees no duplicates, even with retries                   │
│                                                                     │
│  ✅ Default since Kafka 3.0 - use it!                            │
│                                                                     │
│  ❌ Does NOT prevent duplicates from different producers          │
│                                                                     │
│  ❌ Does NOT fix duplicate data in different partitions           │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Final Thought

> **Idempotent producers are the foundation for exactly-once processing in Kafka.** Since Kafka 3.0, they're enabled by default because they provide such critical guarantees. Always use them for any data that matters - orders, payments, transactions, user events, etc. They're the difference between "almost correct" and "correct" data processing! 🎯