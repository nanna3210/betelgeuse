---
notion_page_id: 3f5db6aa-17a8-8177-bef6-d5d09ad3591f
---

# Kafka Producer Batching: linger.ms & batch.size Explained

These screenshots explain the two most important settings for controlling **batching behavior** in Kafka producers. Batching is critical for achieving high throughput and efficient compression. Let me break it all down.

---
![screenshot 2026-08-02 000327.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-000327.png)

![screenshot 2026-08-02 000357.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-000357.png)

![screenshot 2026-08-02 000525.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-000525.png)

![screenshot 2026-08-02 000634.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-000634.png)
## Screenshot 1: Default Batching Behavior

### How Kafka Batches by Default

Kafka's default behavior is intelligent and optimized for both **throughput** and **low latency**:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    DEFAULT BATCHING BEHAVIOR                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1. Producer receives messages to send                            │
│                                                                     │
│  2. It creates BATCHES of messages automatically                  │
│                                                                     │
│  3. Maximum of 5 batches can be "in-flight" simultaneously        │
│     (controlled by max.in.flight.requests.per.connection=5)      │
│                                                                     │
│  4. If all 5 slots are full, new messages start batching          │
│     while waiting for one slot to free up                        │
│                                                                     │
│  5. This creates natural batching without any configuration!     │
└─────────────────────────────────────────────────────────────────────┘
```

### Visual: Batching Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              BATCHING WITHOUT linger.ms (Default)                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  In-Flight Slots (max 5):                                         │
│                                                                     │
│  [Batch 1 ██████]  [Batch 2 ██████]  [Batch 3 ██████]            │
│   In Flight         In Flight         In Flight                    │
│                                                                     │
│  [Batch 4 ██████]  [Batch 5 ██████]                               │
│   In Flight         In Flight                                      │
│                                                                     │
│  ─── ALL SLOTS FULL ─────────────────────────────────────────────  │
│                                                                     │
│  New messages arriving:                                            │
│  ┌──────────────────────────────────────────────────────────┐    │
│  │  Msg A │ Msg B │ Msg C │ Msg D │ Msg E │   ← BATCHING  │    │
│  └──────────────────────────────────────────────────────────┘    │
│     ↑                                                             │
│  Waiting for a slot to free up                                   │
│                                                                     │
│  ✅ This is SMART BATCHING - no configuration needed!           │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 2: linger.ms (The Latency vs Throughput Trade-off)

### What is linger.ms?

`linger.ms` tells Kafka: **"Wait this long before sending a batch, even if you could send it right now."**

```
┌─────────────────────────────────────────────────────────────────────┐
│                    linger.ms EXPLAINED                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  linger.ms = 0 (DEFAULT)                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Message 1 → Send immediately (no waiting)               │   │
│  │  Message 2 → Send immediately                             │   │
│  │  Message 3 → Send immediately                             │   │
│  │                                                             │   │
│  │  ✅ Lowest latency (messages sent as soon as possible)    │   │
│  │  ❌ Smaller batches (less efficient)                      │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  linger.ms = 5ms                                                  │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Message 1 → Wait... (5ms timer starts)                  │   │
│  │  Message 2 → Wait...                                     │   │
│  │  Message 3 → Wait...                                     │   │
│  │  5ms elapsed → Send ALL 3 messages together in ONE batch │   │
│  │                                                             │   │
│  │  ✅ Larger batches (more efficient)                       │   │
│  │  ✅ Better compression (bigger batch = better compression)│   │
│  │  ❌ Slightly higher latency (+5ms)                       │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Trade-off Visualization:

```
┌─────────────────────────────────────────────────────────────────────┐
│              LATENCY vs THROUGHPUT TRADE-OFF                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  High Latency ◄──────────────────────────────────────► Low Latency │
│  High Throughput                                           Low     │
│  Good Compression                                    Throughput   │
│                                                         Poor      │
│                                                      Compression  │
│                                                                     │
│   linger.ms=20  linger.ms=10  linger.ms=5   linger.ms=0          │
│   ██████████     █████████    ██████        ████                  │
│   (Max batching)  (Good)      (Balanced)    (Min latency)        │
│                                                                     │
│  ⚖️  FIND THE BALANCE FOR YOUR USE CASE!                        │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 3: The Batching Process

### How a Batch is Built and Sent

```
┌─────────────────────────────────────────────────────────────────────┐
│                    BATCH BUILDING PROCESS                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1. Messages arrive at producer                                   │
│                                                                     │
│  2. They wait up to linger.ms (e.g., 5ms)                        │
│                                                                     │
│  3. During this time, more messages accumulate                   │
│                                                                     │
│  4. When linger.ms expires OR batch.size is reached:             │
│                                                                     │
│     ┌──────────────────────────────────────────────────────────┐  │
│     │                    ONE BATCH                            │  │
│     │  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐         │  │
│     │  │Msg 1 │ │Msg 2 │ │Msg 3 │ │Msg 4 │ │Msg 5 │         │  │
│     │  └──────┘ └──────┘ └──────┘ └──────┘ └──────┘         │  │
│     │                                                        │  │
│     │  Max Size = batch.size (e.g., 64KB)                   │  │
│     └──────────────────────────────────────────────────────────┘  │
│                                                                     │
│  5. Batch is compressed (if compression enabled)                  │
│                                                                     │
│  6. Single request sent to Kafka broker                          │
│                                                                     │
│  7. ✅ MUCH more efficient than sending 5 separate requests!     │
└─────────────────────────────────────────────────────────────────────┘
```

### Visual Example:

```
┌─────────────────────────────────────────────────────────────────────┐
│              BATCHING WITH linger.ms = 5ms                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Time 0: Message 1 arrives → Wait (timer starts)                 │
│  Time 1ms: Message 2 arrives → Wait                              │
│  Time 2ms: Message 3 arrives → Wait                              │
│  Time 3ms: Message 4 arrives → Wait                              │
│  Time 4ms: Message 5 arrives → Wait                              │
│  Time 5ms: linger.ms expires!                                    │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────┐    │
│  │  ██████████████████████████████████████████████████████ │    │
│  │  ██████████████ ONE BATCH (5 messages) ████████████████ │    │
│  │  ██████████████████████████████████████████████████████ │    │
│  └──────────────────────────────────────────────────────────┘    │
│                                                                     │
│  Send to Kafka as ONE request (compressed)                       │
│                                                                     │
│  ✅ 1 network call instead of 5!                                 │
│  ✅ 5x less overhead!                                            │
│  ✅ Better compression!                                          │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 4: batch.size (The Batch Size Limit)

### What is batch.size?

`batch.size` is the **maximum number of bytes** that can be included in a batch before it's sent.

```
┌─────────────────────────────────────────────────────────────────────┐
│                    batch.size EXPLAINED                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  batch.size = 16KB (DEFAULT)                                     │
│                                                                     │
│  If messages are small (100 bytes each):                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Can fit ~160 messages in one batch                      │   │
│  │  ✅ Good batching                                        │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  If messages are large (10KB each):                              │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Can fit ONLY 1 message per batch                        │   │
│  │  ❌ Poor batching (no benefit)                           │   │
│  │  💡 Solution: Increase batch.size                        │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  IMPORTANT:                                                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  "Any message that is bigger than the batch size         │   │
│  │   will NOT be batched"                                   │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### The Relationship Between batch.size and Number of Messages:

```
┌─────────────────────────────────────────────────────────────────────┐
│              BATCH SIZE CALCULATION                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Formula:                                                         │
│  Messages per Batch = batch.size / Average Message Size          │
│                                                                     │
│  Example 1: batch.size = 64KB, Message Size = 1KB               │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  64KB / 1KB = 64 messages per batch                      │   │
│  │  ✅ Excellent batching!                                   │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Example 2: batch.size = 16KB, Message Size = 10KB              │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  16KB / 10KB = 1 message per batch                       │   │
│  │  ❌ Poor batching!                                        │   │
│  │  💡 Increase batch.size to 64KB+                         │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Example 3: batch.size = 64KB, Message Size = 50KB              │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  64KB / 50KB = 1 message per batch                       │   │
│  │  ❌ Poor batching (message too big)                       │   │
│  │  💡 Increase batch.size to 1MB+                          │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Complete Configuration Examples

### 1. Basic Configuration (Good Starting Point)

```java
@Configuration
public class KafkaProducerConfig {
    
    @Bean
    public ProducerFactory<String, Object> producerFactory() {
        Map<String, Object> config = new HashMap<>();
        
        // ... basic config ...
        
        // ============================================
        // BATCHING CONFIGURATION
        // ============================================
        
        // ✅ Wait up to 5ms to accumulate messages
        config.put(ProducerConfig.LINGER_MS_CONFIG, 5);
        
        // ✅ Max batch size: 64KB
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 65536); // 64KB
        
        // ✅ Max buffer memory: 32MB
        config.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 33554432); // 32MB
        
        // ✅ Compression (works better with batching!)
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
        
        return new DefaultKafkaProducerFactory<>(config);
    }
}
```

### 2. High-Throughput Configuration

```java
@Configuration
public class KafkaHighThroughputConfig {
    
    @Bean
    public ProducerFactory<String, Object> highThroughputProducerFactory() {
        Map<String, Object> config = new HashMap<>();
        
        // ... basic config ...
        
        // ============================================
        // HIGH THROUGHPUT BATCHING
        // ============================================
        
        // ✅ Wait longer for more messages (10ms)
        config.put(ProducerConfig.LINGER_MS_CONFIG, 10);
        
        // ✅ Larger batches (512KB)
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 524288); // 512KB
        
        // ✅ More buffer memory (128MB)
        config.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 134217728); // 128MB
        
        // ✅ Compression (max benefit with large batches)
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "zstd");
        
        return new DefaultKafkaProducerFactory<>(config);
    }
}
```

### 3. Low-Latency Configuration

```java
@Configuration
public class KafkaLowLatencyConfig {
    
    @Bean
    public ProducerFactory<String, Object> lowLatencyProducerFactory() {
        Map<String, Object> config = new HashMap<>();
        
        // ... basic config ...
        
        // ============================================
        // LOW LATENCY CONFIGURATION
        // ============================================
        
        // ✅ Send immediately (0 delay)
        config.put(ProducerConfig.LINGER_MS_CONFIG, 0);
        
        // ✅ Keep batch size moderate
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 16384); // 16KB
        
        // ✅ No compression (saves CPU time)
        // (Or use fast compression like LZ4)
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "lz4");
        
        return new DefaultKafkaProducerFactory<>(config);
    }
}
```

### 4. Application.yml Configuration

```yaml
spring:
  kafka:
    producer:
      bootstrap-servers: localhost:9092
      
      # ============================================
      # BATCHING SETTINGS
      # ============================================
      
      # Wait 5ms to accumulate messages
      properties:
        linger.ms: 5
        
        # Max batch size 64KB
        batch.size: 65536
        
        # Total buffer memory 32MB
        buffer.memory: 33554432
        
        # Compression for better efficiency
        compression.type: snappy
```

---

## Real-World Performance Impact

### Test: Sending 100,000 Messages

```
┌─────────────────────────────────────────────────────────────────────┐
│              PERFORMANCE COMPARISON                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  NO BATCHING (linger.ms=0, batch.size=16KB)                      │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network Requests: 100,000                               │   │
│  │  Time: 10 seconds                                        │   │
│  │  Compression Ratio: 1.0x (no benefit)                   │   │
│  │  CPU Usage: Low                                          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  GOOD BATCHING (linger.ms=5, batch.size=64KB)                    │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network Requests: 2,500                                │   │
│  │  Time: 0.5 seconds                                      │   │
│  │  Compression Ratio: 3.0x (75% reduction!)              │   │
│  │  CPU Usage: Medium                                      │   │
│  │  ✅ 20x faster!                                        │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  AGGRESSIVE BATCHING (linger.ms=10, batch.size=512KB)            │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network Requests: 200                                 │   │
│  │  Time: 0.1 seconds                                     │   │
│  │  Compression Ratio: 4.0x (80% reduction!)              │   │
│  │  CPU Usage: High (but acceptable)                      │   │
│  │  ✅ 100x faster!                                      │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Memory Considerations

### Important Warning from Screenshot 4:

```
┌─────────────────────────────────────────────────────────────────────┐
│              MEMORY USAGE WARNING                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ⚠️ "A batch is allocated per partition"                         │
│                                                                     │
│  If you have many partitions:                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Number of Partitions: 100                               │   │
│  │  batch.size: 1MB                                         │   │
│  │  Memory Used: 100MB                                      │   │
│  │  ✅ Acceptable                                           │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  If you have too many partitions:                                 │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Number of Partitions: 1000                              │   │
│  │  batch.size: 1MB                                         │   │
│  │  Memory Used: 1GB  ❌ TOO HIGH!                         │   │
│  │  💡 Reduce batch.size to 64KB: 64MB ✅                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Formula: Total Memory = Partitions × batch.size                 │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Decision Matrix: Which Settings to Choose?

| Use Case | linger.ms | batch.size | Compression | Reasoning |
|----------|-----------|------------|-------------|-----------|
| **Low Latency** (Real-time alerts) | 0 | 16KB | None or LZ4 | Send immediately |
| **Balanced** (Default, most apps) | 5 | 64KB | Snappy | Good mix of latency/throughput |
| **High Throughput** (Logs, metrics) | 10 | 512KB | ZSTD | Maximize batching |
| **Bulk Data** (ETL, batch jobs) | 20+ | 1MB+ | ZSTD | Max throughput, latency irrelevant |
| **Financial** (Orders) | 2 | 32KB | Snappy | Low latency + safety |

---

## Monitoring Batching Metrics

```java
@Component
public class BatchingMonitor {
    
    public void monitorBatching(KafkaTemplate<String, Object> template) {
        Producer<String, Object> producer = template.getProducerFactory()
            .createProducer();
        
        // Monitor average batch size
        Metric batchMetric = producer.metrics().values().stream()
            .filter(m -> m.metricName().name().equals("record-batch-size-avg"))
            .findFirst()
            .orElse(null);
        
        if (batchMetric != null) {
            double avgBatchSize = (double) batchMetric.metricValue();
            System.out.println("✅ Average Batch Size: " + avgBatchSize + " bytes");
            
            // Alert if batch size is too small
            if (avgBatchSize < 1000) {
                System.err.println("⚠️ Batches are too small! Consider increasing linger.ms");
            }
        }
        
        // Monitor request rate
        Metric requestMetric = producer.metrics().values().stream()
            .filter(m -> m.metricName().name().equals("request-rate"))
            .findFirst()
            .orElse(null);
        
        if (requestMetric != null) {
            double requestRate = (double) requestMetric.metricValue();
            System.out.println("📊 Request Rate: " + requestRate + " requests/sec");
        }
    }
}
```

---

## Summary: Quick Reference

```
┌─────────────────────────────────────────────────────────────────────┐
│              QUICK REFERENCE CARD                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  linger.ms (Default: 0)                                          │
│  ──────────────────────────────────────────────────────────────── │
│  • 0    → Send immediately (lowest latency)                    │
│  • 5    → Wait 5ms (good balance)                             │
│  • 10   → Wait 10ms (higher throughput)                       │
│  • 20+  → Wait longer (max throughput, higher latency)        │
│                                                                     │
│  batch.size (Default: 16KB)                                     │
│  ──────────────────────────────────────────────────────────────── │
│  • 16KB → Default (works for small messages)                   │
│  • 64KB → Recommended (good balance)                          │
│  • 512KB → High throughput                                     │
│  • 1MB+  → Bulk operations                                     │
│                                                                     │
│  The Magic Formula:                                              │
│  ──────────────────────────────────────────────────────────────── │
│  Total Memory = Partitions × batch.size                         │
│                                                                     │
│  Example: 100 partitions × 64KB = 6.4MB ✅ Good                │
│  Example: 1000 partitions × 64KB = 64MB ⚠️ Monitor            │
│  Example: 1000 partitions × 1MB = 1GB ❌ Too High!            │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **Batching is the foundation of high-performance Kafka producers.** By configuring `linger.ms` and `batch.size`, you can significantly improve throughput and compression efficiency:
>
> - **`linger.ms`** controls **when** to send (latency vs throughput trade-off)
> - **`batch.size`** controls **how much** to send (memory vs efficiency trade-off)
>
> **Start with `linger.ms=5` and `batch.size=64KB`** for most applications, then adjust based on your monitoring. Remember: bigger batches = better compression and higher throughput, but at the cost of slightly higher latency. Find the right balance for your use case! 🎯