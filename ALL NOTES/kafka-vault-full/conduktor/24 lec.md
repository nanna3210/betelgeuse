---
notion_page_id: 3f5db6aa-17a8-818b-bf9d-d7af9c260a6f
---
![screenshot 2026-08-02 002410.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-002410.png)

![screenshot 2026-08-02 002621.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-002621.png)

# High Throughput Producer - Complete Explanation

These screenshots show a practical demonstration of configuring a **High Throughput Producer** and the resulting configuration. Let me break it all down.

---

## Screenshot 1: High Throughput Producer Configuration

### The Three Key Settings for High Throughput

```java
// High Throughput Producer Configuration
properties.setProperty(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
properties.setProperty(ProducerConfig.LINGER_MS_CONFIG, "20");
properties.setProperty(ProducerConfig.BATCH_SIZE_CONFIG, Integer.toString(32*1024));
```

### What Each Setting Does:

```
┌─────────────────────────────────────────────────────────────────────┐
│              HIGH THROUGHPUT PRODUCER SETTINGS                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1. COMPRESSION_TYPE = "snappy"                                   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Compresses messages before sending                     │   │
│  │  • Good balance of CPU usage vs compression ratio        │   │
│  │  • Especially effective for text (JSON, logs, XML)      │   │
│  │  • Reduces network bandwidth by 2-4x                    │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  2. LINGER_MS = "20" (20 milliseconds)                           │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Waits up to 20ms to accumulate more messages           │   │
│  │  • Creates LARGER batches                                 │   │
│  │  • Better compression (bigger batch = better ratio)      │   │
│  │  • Adds 20ms latency (acceptable for high throughput)    │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  3. BATCH_SIZE = 32KB (32 * 1024 bytes)                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Max batch size before sending                          │   │
│  │  • 32KB is double the default (16KB)                     │   │
│  │  • Larger batches = more efficient network usage         │   │
│  │  • Better for high throughput scenarios                  │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 2: Complete Producer Configuration

This shows the full configuration from the IDE, including all default settings and the custom ones we set.

### Complete Configuration Breakdown:

```java
// ============================================
// COMPLETE PRODUCER CONFIGURATION
// ============================================

// BASIC SETTINGS
key.serializer = classOf.kafka.common.serialization.StringSerializer
// ↑ Serializes message keys as Strings

// ============================================
// BATCHING & THROUGHPUT (Custom Settings) ⭐
// ============================================
compression.type = snappy              // ⭐ Custom: Text compression
linger.ms = 20                         // ⭐ Custom: Wait 20ms
batch.size = 32768                     // ⭐ Custom: 32KB (32*1024)

// ============================================
// OTHER IMPORTANT SETTINGS
// ============================================
max.in.flight.requests.per.connection = 5  // Up to 5 concurrent requests
max.request.size = 1048576                 // 1MB max request size
max.block.ms = 60000                       // 60 seconds max block time
receive.buffer.bytes = 32768               // 32KB receive buffer

// ============================================
// PARTITIONING
// ============================================
partitioner.class = DefaultPartitioner     // Default partitioning strategy

// ============================================
// METADATA & RECONNECTION
// ============================================
metadata.max.age.ms = 300000               // 5 minutes metadata refresh
metadata.max.idle.ms = 300000              // 5 minutes idle timeout
reconnect.backoff.ms = 50                  // 50ms reconnect backoff
reconnect.backoff.max.ms = 1000            // 1 second max backoff

// ============================================
// METRICS
// ============================================
metric.reporters = []                      // No custom reporters
metrics.num.samples = 2                    // 2 samples for metrics
metrics.recording.level = INFO             // INFO level logging
metrics.sample.window.ms = 30000           // 30 second sample window
```

---

## Visual: High Throughput Producer Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              HIGH THROUGHPUT PRODUCER FLOW                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  PRODUCER START                                                    │
│     │                                                              │
│     ▼                                                              │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Message 1 arrives → Wait (linger.ms timer starts 20ms)   │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                              │
│     ▼                                                              │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  Message 2 arrives → Wait                                  │  │
│  │  Message 3 arrives → Wait                                  │  │
│  │  Message 4 arrives → Wait                                  │  │
│  │  Message 5 arrives → Wait                                  │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                              │
│     ▼                                                              │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  20ms elapsed!                                             │  │
│  │                                                             │  │
│  │  Create BATCH with all waiting messages                   │  │
│  │  ┌──────────────────────────────────────────────────┐     │  │
│  │  │  Message 1 │ Message 2 │ Message 3 │ Message 4 │     │  │
│  │  │  Message 5 │ Message 6 │ Message 7 │ Message 8 │     │  │
│  │  └──────────────────────────────────────────────────┘     │  │
│  │                                                             │  │
│  │  Check: Is batch.size (32KB) reached?                     │  │
│  │  → If yes: Send now (even if linger.ms not expired)      │  │
│  │  → If no: Wait for linger.ms to expire                    │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                              │
│     ▼                                                              │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  COMPRESS batch with Snappy                                │  │
│  │  Size before: 100KB                                        │  │
│  │  Size after:  25KB ✅ 75% reduction!                      │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                              │
│     ▼                                                              │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  SEND to Kafka (Single request, much faster!)              │  │
│  └─────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Comparison: Low Latency vs High Throughput

```
┌─────────────────────────────────────────────────────────────────────┐
│           LOW LATENCY vs HIGH THROUGHPUT CONFIGURATION            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  SETTING              LOW LATENCY      HIGH THROUGHPUT            │
│  ────────────────────────────────────────────────────────────────  │
│  compression.type    none or lz4      snappy or zstd             │
│  linger.ms           0                20                          │
│  batch.size          16KB             32KB                        │
│  max.in.flight       5                5                           │
│                                                                     │
│  RESULT:                                                           │
│                                                                     │
│  Low Latency:                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  ✅ Fastest message delivery                              │   │
│  │  ❌ More network requests                                 │   │
│  │  ❌ Lower throughput                                      │   │
│  │  ❌ Less efficient compression                            │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  High Throughput:                                                 │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  ✅ Fewer network requests                                │   │
│  │  ✅ Higher throughput                                      │   │
│  │  ✅ Better compression                                     │   │
│  │  ❌ 20ms extra latency                                    │   │
│  │  ❌ Higher CPU usage                                      │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## When to Use High Throughput Configuration

```
┌─────────────────────────────────────────────────────────────────────┐
│           USE CASE DECISION MATRIX                                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ USE HIGH THROUGHPUT PRODUCER WHEN:                            │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Sending large volumes of data (logs, metrics)         │   │
│  │  • Text-based messages (JSON, XML, plain text)           │   │
│  │  • Batch processing jobs                                  │   │
│  │  • 20ms latency is acceptable                             │   │
│  │  • Network bandwidth is limited                           │   │
│  │  • Disk space is limited (compression helps)             │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ❌ AVOID HIGH THROUGHPUT PRODUCER WHEN:                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Real-time alerts (sub-10ms latency needed)            │   │
│  │  • Financial trading systems                              │   │
│  │  • Interactive user requests                              │   │
│  │  • Already small messages (< 100 bytes)                  │   │
│  │  • CPU-constrained environments                          │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Complete Code Example

### Java Configuration:

```java
@Configuration
public class KafkaHighThroughputConfig {
    
    @Bean
    public ProducerFactory<String, Object> highThroughputProducerFactory() {
        Map<String, Object> config = new HashMap<>();
        
        // ============================================
        // 1. BASIC CONFIGURATION
        // ============================================
        config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        config.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, 
                   StringSerializer.class.getName());
        config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, 
                   JsonSerializer.class.getName());
        
        // ============================================
        // 2. HIGH THROUGHPUT CONFIGURATION ⭐
        // ============================================
        
        // ✅ Compression: Snappy (good balance)
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
        
        // ✅ Linger: 20ms (wait to accumulate more messages)
        config.put(ProducerConfig.LINGER_MS_CONFIG, 20);
        
        // ✅ Batch size: 32KB (double the default)
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 32768);
        
        // ============================================
        // 3. ADDITIONAL OPTIMIZATIONS
        // ============================================
        
        // Max in-flight requests (for ordering with idempotence)
        config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // Buffer memory (more space for batching)
        config.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 33554432); // 32MB
        
        // Request timeout
        config.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        
        return new DefaultKafkaProducerFactory<>(config);
    }
    
    @Bean
    public KafkaTemplate<String, Object> highThroughputKafkaTemplate() {
        return new KafkaTemplate<>(highThroughputProducerFactory());
    }
}
```

### Application.yml Configuration:

```yaml
spring:
  kafka:
    producer:
      bootstrap-servers: localhost:9092
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
      
      # ============================================
      # HIGH THROUGHPUT SETTINGS ⭐
      # ============================================
      properties:
        # Compression
        compression.type: snappy
        
        # Batching
        linger.ms: 20
        batch.size: 32768  # 32KB
        
        # Buffer
        buffer.memory: 33554432  # 32MB
        
        # Max in-flight requests
        max.in.flight.requests.per.connection: 5
```

---

## Performance Impact Analysis

### Test Scenario: Sending 10,000 Messages (1KB each)

```
┌─────────────────────────────────────────────────────────────────────┐
│              PERFORMANCE COMPARISON                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  DEFAULT PRODUCER (linger.ms=0, batch.size=16KB, no compression) │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network Requests: 10,000                               │   │
│  │  Data Sent: 10MB                                         │   │
│  │  Time: 8 seconds                                         │   │
│  │  CPU: Low                                                │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  HIGH THROUGHPUT (linger.ms=20, batch.size=32KB, snappy)         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network Requests: 400 (25x fewer!)                     │   │
│  │  Data Sent: 2.5MB (75% less! - compression)            │   │
│  │  Time: 0.5 seconds (16x faster!)                      │   │
│  │  CPU: Medium (compression overhead)                     │   │
│  │  Latency: +20ms per batch (acceptable for bulk)       │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  RESULT:                                                           │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  ✅ 16x faster throughput                                │   │
│  │  ✅ 25x fewer network requests                           │   │
│  │  ✅ 75% less network bandwidth                          │   │
│  │  ✅ 75% less disk space on brokers                      │   │
│  │  ❌ 20ms additional latency                             │   │
│  │  ❌ Slightly higher CPU usage                           │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## The DefaultPartitioner (Partitioning Strategy)

The screenshot shows `partitioner.class = DefaultPartitioner`, which is the default partitioning strategy:

```
┌─────────────────────────────────────────────────────────────────────┐
│              DEFAULT PARTITIONER BEHAVIOR                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  When sending a message:                                          │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Does message have a KEY?                                  │   │
│  │                                                             │   │
│  │  ✅ YES → Partition = hash(key) % numPartitions           │   │
│  │     • Same key always goes to same partition              │   │
│  │     • Guarantees message ordering per key                 │   │
│  │                                                             │   │
│  │  ❌ NO  → Partition = round-robin or sticky              │   │
│  │     • Messages distributed evenly across partitions       │   │
│  │     • No ordering guarantee                               │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Example:                                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Message with Key "user-123" → Always goes to Partition 2 │   │
│  │  Message with Key "user-456" → Always goes to Partition 5 │   │
│  │  Message with NO Key       → Round-robin across all      │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Summary: High Throughput Producer Checklist

```
┌─────────────────────────────────────────────────────────────────────┐
│           ✅ HIGH THROUGHPUT PRODUCER CHECKLIST                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  □ Set compression.type to snappy (or lz4 for even faster)       │
│                                                                     │
│  □ Set linger.ms to 20ms (or 10-50ms depending on latency        │
│    tolerance)                                                     │
│                                                                     │
│  □ Set batch.size to 32KB or 64KB (larger = better throughput)   │
│                                                                     │
│  □ Increase buffer.memory to 32MB or 64MB                        │
│                                                                     │
│  □ Keep max.in.flight.requests=5 for performance with ordering   │
│                                                                     │
│  □ Monitor CPU usage (compression overhead)                      │
│                                                                     │
│  □ Monitor latency (linger.ms adds delay)                        │
│                                                                     │
│  □ Use for text-based messages (JSON, XML, logs) for best        │
│    compression                                                    │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **The High Throughput Producer configuration is a trade-off**: you sacrifice a small amount of latency (+20ms) and CPU usage (compression) to achieve dramatically better throughput, fewer network requests, and reduced storage usage.
>
> **Use this configuration when:**
> - Sending large volumes of text-based data (logs, metrics, events)
> - 20-50ms latency is acceptable
> - Network bandwidth is limited
> - You want to reduce storage costs
>
> **The three magic settings:**
> ```java
> compression.type = snappy   // Reduce data size
> linger.ms = 20              // Accumulate messages
> batch.size = 32KB           // Batch more messages
> ```
>
> This combination is the **secret sauce** for high-performance Kafka producers! 🚀