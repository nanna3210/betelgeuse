---
notion_page_id: 3f5db6aa-17a8-81ee-ae74-e9d2592d9ab2
---
![screenshot 2026-08-01 215642 1.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-215642-1.png)

![screenshot 2026-08-01 220911.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-220911.png)

![screenshot 2026-08-01 220952.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-220952.png)

# Kafka Message Compression - Complete Explanation

These three screenshots explain everything about compression in Kafka - what it is, why you need it, and how to configure it properly. Let me break it all down.

---

## Screenshot 1: Safe Producer Summary (Review)

Quick recap of what makes a safe producer:

```
┌─────────────────────────────────────────────────────────────────────┐
│              SAFE PRODUCER CONFIGURATION                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ acks=all                                                      │
│  ✅ min.insync.replicas=2 (topic level)                          │
│  ✅ enable.idempotence=true                                      │
│  ✅ retries=Integer.MAX_VALUE                                    │
│  ✅ delivery.timeout.ms=120000                                   │
│  ✅ max.in.flight.requests.per.connection=5                     │
│                                                                     │
│  ALL OF THESE PROTECT AGAINST DATA LOSS & DUPLICATES            │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 2: Message Compression - Benefits & Trade-offs

### What is Compression?

Compression reduces the size of messages before they're sent to Kafka:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    COMPRESSION FLOW                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  PRODUCER                                                          │
│     │                                                              │
│     │  Original Message: "Hello Kafka, this is a large message"   │
│     │  Size: 100 KB                                              │
│     │                                                             │
│     │  ┌─────────────────────────────────────────────────────┐   │
│     │  │  COMPRESS! (snappy/lz4/gzip/zstd)                │   │
│     │  └─────────────────────────────────────────────────────┘   │
│     │                                                             │
│     │  Compressed Message: [binary data]                        │
│     │  Size: 25 KB ✅ 75% smaller!                              │
│     │                                                             │
│     ▼                                                             │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  KAFKA BROKER                                              │  │
│  │  Stores compressed data as-is (no re-compression)         │  │
│  │  Takes less disk space!                                   │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                             │
│     ▼                                                             │
│  CONSUMER                                                         │
│     │                                                             │
│     │  ┌─────────────────────────────────────────────────────┐   │
│     │  │  DECOMPRESS!                                      │   │
│     │  └─────────────────────────────────────────────────────┘   │
│     │                                                             │
│     │  Original Message: "Hello Kafka, this is a large message"  │
│     │  Size: 100 KB (restored!)                                 │
└─────────────────────────────────────────────────────────────────────┘
```

### Benefits of Compression

| Benefit | Explanation | Impact |
|---------|-------------|--------|
| **Smaller producer requests** | Less data to send over network | Up to **4x smaller**! |
| **Faster network transfer** | Less data = less time | ⚡ Lower latency |
| **Better throughput** | Send more messages in same time | 🚀 Higher TPS |
| **Less disk storage** | Smaller messages = less disk usage | 💾 Up to 75% storage reduction |

### Disadvantages of Compression

| Disadvantage | Explanation | Impact |
|--------------|-------------|--------|
| **CPU usage on Producer** | Compressing uses CPU cycles | ~5-10% CPU overhead |
| **CPU usage on Consumer** | Decompressing uses CPU cycles | ~5-10% CPU overhead |

### Compression Ratio Comparison

```
┌─────────────────────────────────────────────────────────────────────┐
│              COMPRESSION RATIO (The smaller, the better)          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  No Compression     ██████████████████████████████████████ (1x)   │
│  GZIP               ██████████████████████████████      (1.5x)    │
│  Snappy             █████████████████████████████████ (1.2x)      │
│  LZ4                ██████████████████████████████████ (1.1x)     │
│  ZSTD               ████████████████████████████       (1.8x)     │
│                                                                     │
│  ZSTD = Best compression, but highest CPU usage                   │
│  LZ4/Snappy = Good balance of compression and speed              │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 3: Compression at Broker/Topic Level

### How Compression Works Across the System

```
┌─────────────────────────────────────────────────────────────────────┐
│              COMPRESSION JOURNEY THROUGH KAFKA                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  PRODUCER                                                          │
│     │  compression.type = "snappy"                                │
│     │  (Producer compresses data)                                │
│     ▼                                                             │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  BROKER                                                     │  │
│  │                                                             │  │
│  │  ╔═══════════════════════════════════════════════════════╗ │  │
│  │  ║ compression.type = "producer" (DEFAULT)             ║ │  │
│  │  ║ → Broker leaves data as-is (no re-compression)      ║ │  │
│  │  ╚═══════════════════════════════════════════════════════╝ │  │
│  │                                                             │  │
│  │  OR                                                         │  │
│  │                                                             │  │
│  │  ╔═══════════════════════════════════════════════════════╗ │  │
│  │  ║ compression.type = "lz4" (or "gzip", "snappy")      ║ │  │
│  │  ║ → Broker decompresses and re-compresses!            ║ │  │
│  │  ║ ⚠️ Extra CPU usage!                                 ║ │  │
│  │  ╚═══════════════════════════════════════════════════════╝ │  │
│  │                                                             │  │
│  │  OR                                                         │  │
│  │                                                             │  │
│  │  ╔═══════════════════════════════════════════════════════╗ │  │
│  │  ║ compression.type = "none"                           ║ │  │
│  │  ║ → Broker decompresses (bad idea!)                  ║ │  │
│  │  ╚═══════════════════════════════════════════════════════╝ │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                             │
│     ▼                                                             │
│  CONSUMER                                                         │
│     │  Decompresses data                                        │
│     ▼                                                             │
│  ✅ Original message received                                    │
└─────────────────────────────────────────────────────────────────────┘
```

### Compression Settings at Broker/Topic Level

| Setting | What It Does | When to Use |
|---------|--------------|-------------|
| **`compression.type=producer`** (DEFAULT) | Broker writes compressed batch as-is | ✅ **Recommended** - No extra CPU usage |
| **`compression.type=none`** | Broker decompresses all batches | ❌ Avoid - Extra CPU, lost benefits |
| **`compression.type=lz4`** (or other) | Broker re-compresses to specified type | ⚠️ Only if you need consistent format |

---

## Complete Configuration Examples

### 1. Producer-Level Compression

```java
@Configuration
public class KafkaProducerConfig {
    
    @Bean
    public ProducerFactory<String, Object> producerFactory() {
        Map<String, Object> config = new HashMap<>();
        
        // ... basic config ...
        
        // ============================================
        // COMPRESSION CONFIGURATION
        // ============================================
        
        // Option 1: Snappy - Good balance
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
        
        // Option 2: LZ4 - Fast, good compression
        // config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "lz4");
        
        // Option 3: GZIP - Better compression, slower
        // config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "gzip");
        
        // Option 4: ZSTD - Best compression, highest CPU
        // config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "zstd");
        
        // ============================================
        // BATCH CONFIGURATION (Works with Compression)
        // ============================================
        
        // Larger batch size = better compression
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 65536); // 64KB
        
        // More time to accumulate batches = better compression
        config.put(ProducerConfig.LINGER_MS_CONFIG, 10); // 10ms
        
        return new DefaultKafkaProducerFactory<>(config);
    }
}
```

### 2. Application.yml Configuration

```yaml
spring:
  kafka:
    producer:
      bootstrap-servers: localhost:9092
      
      # ============================================
      # COMPRESSION SETTINGS
      # ============================================
      compression-type: snappy  # or lz4, gzip, zstd, none
      
      # ============================================
      # BATCH SETTINGS (For better compression)
      # ============================================
      properties:
        batch.size: 65536  # 64KB - larger = better compression
        linger.ms: 10      # Wait 10ms to accumulate messages
```

### 3. Topic-Level Compression

```java
@Configuration
public class KafkaTopicConfig {
    
    @Bean
    public NewTopic createTopic() {
        return TopicBuilder
            .name("orders-topic")
            .partitions(3)
            .replicas(3)
            .configs(Map.of(
                // ✅ RECOMMENDED: Use "producer" (default)
                "compression.type", "producer",
                
                // ❌ NOT RECOMMENDED: Forces specific compression
                // "compression.type", "snappy",  // Broker will re-compress!
                
                // Other topic configs
                "min.insync.replicas", "2",
                "retention.ms", "604800000",
                "segment.bytes", "1073741824"
            ))
            .build();
    }
}
```

### 4. Broker-Level Compression (server.properties)

```properties
# ============================================
# BROKER COMPRESSION (server.properties)
# ============================================

# Default compression for topics (can be overridden per topic)
compression.type=producer  # ✅ RECOMMENDED

# OR specific type (⚠️ Extra CPU!)
# compression.type=snappy

# OR none (❌ Not recommended)
# compression.type=none
```

---

## Compression Strategy Decision Tree

```
┌─────────────────────────────────────────────────────────────────────┐
│           WHICH COMPRESSION TO CHOOSE?                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Are you CPU-bound?                                               │
│     │                                                              │
│     ├──► YES → Use LZ4 or Snappy (lightweight)                   │
│     │                                                              │
│     └──► NO  → Use ZSTD or GZIP (better compression)             │
│                                                                     │
│  Is network bandwidth expensive?                                 │
│     │                                                              │
│     ├──► YES → Use ZSTD or GZIP (max compression)                │
│     │                                                              │
│     └──► NO  → Use Snappy or LZ4 (speed)                         │
│                                                                     │
│  Is message size very small (< 1KB)?                             │
│     │                                                              │
│     ├──► YES → Compression might not help (overhead)              │
│     │                                                             │
│     └──► NO  → Use compression ✅                                 │
│                                                                     │
│  Text/JSON messages?                                             │
│     │                                                              │
│     ├──► YES → Compression works GREAT (text is compressible)     │
│     │                                                             │
│     └──► NO  → Binary/Images? Compression may not help much       │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Compression Comparison Table

| Algorithm | Compression Ratio | Speed | CPU Usage | Best For |
|-----------|------------------|-------|-----------|----------|
| **None** | 1.0x | ⚡ Fastest | Low | Already small messages |
| **Snappy** | ~1.2x - 1.5x | 🚀 Very Fast | Low | **Production default (balanced)** |
| **LZ4** | ~1.1x - 1.4x | 🚀 Very Fast | Very Low | High throughput, low latency |
| **GZIP** | ~1.5x - 2.0x | 🐢 Slow | High | Historical/archival data |
| **ZSTD** | ~1.8x - 2.5x | 🚀 Fast | Medium | Best overall compression |

---

## Real-World Performance Impact

### Example: 1 Million Messages (1KB each)

```
┌─────────────────────────────────────────────────────────────────────┐
│              PERFORMANCE COMPARISON                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Without Compression:                                             │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network: 1,000 MB (1 GB)                                │   │
│  │  Time: 100 seconds                                       │   │
│  │  Disk: 1,000 MB on Kafka brokers                         │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  With Snappy Compression:                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network: 250 MB (75% reduction!)                       │   │
│  │  Time: 25 seconds (4x faster!)                          │   │
│  │  Disk: 250 MB on Kafka brokers (75% reduction!)         │   │
│  │  CPU Overhead: +5-8% on Producer/Consumer               │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  With ZSTD Compression:                                           │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Network: 180 MB (82% reduction!)                       │   │
│  │  Time: 18 seconds (5.5x faster!)                       │   │
│  │  Disk: 180 MB on Kafka brokers (82% reduction!)         │   │
│  │  CPU Overhead: +10-15% on Producer/Consumer             │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## How Compression Works with Batching

```
┌─────────────────────────────────────────────────────────────────────┐
│           COMPRESSION + BATCHING = MAXIMUM BENEFIT               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  NO BATCHING + NO COMPRESSION                                    │
│  ┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐                            │
│  │Msg1│ │Msg2│ │Msg3│ │Msg4│ │Msg5│  Many small requests       │
│  └────┘ └────┘ └────┘ └────┘ └────┘  ❌ Inefficient            │
│                                                                     │
│  NO BATCHING + COMPRESSION                                       │
│  ┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐                            │
│  │▐Msg1│ │▐Msg2│ │▐Msg3│ │▐Msg4│ │▐Msg5│  Compressed but still │
│  └────┘ └────┘ └────┘ └────┘ └────┘  individual messages      │
│                                        ⚠️ Compression overhead  │
│                                                                     │
│  WITH BATCHING + COMPRESSION (OPTIMAL)                          │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  ▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐  │   │
│  │  ▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐  │   │
│  │  ▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐  │   │
│  │  ▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐  │   │
│  │  ▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐▐  │   │
│  └──────────────────────────────────────────────────────────┘   │
│  Single large compressed batch                                  │
│  ✅ Best compression ratio                                      │
│  ✅ Fewer network requests                                      │
│  ✅ Maximum throughput                                          │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Complete Production-Ready Configuration

```java
@Configuration
public class KafkaProductionConfig {
    
    @Bean
    public ProducerFactory<String, Object> producerFactory() {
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
        // 2. SAFETY CONFIGURATION
        // ============================================
        config.put(ProducerConfig.ACKS_CONFIG, "all");
        config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
        config.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
        config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // ============================================
        // 3. COMPRESSION CONFIGURATION ⭐
        // ============================================
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
        
        // ============================================
        // 4. BATCH CONFIGURATION (For Better Compression)
        // ============================================
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 65536); // 64KB
        config.put(ProducerConfig.LINGER_MS_CONFIG, 10);     // 10ms
        config.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 33554432); // 32MB
        
        // ============================================
        // 5. ADDITIONAL OPTIMIZATIONS
        // ============================================
        config.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        config.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 100);
        
        return new DefaultKafkaProducerFactory<>(config);
    }
}
```

---

## Common Mistakes to Avoid

| Mistake | Problem | Solution |
|---------|---------|----------|
| **Not using compression** | Wasted network, slow performance | ✅ Always use compression in production |
| **Too small batch size** | Poor compression ratio | ✅ Increase `batch.size` to 64KB+ |
| **Too low linger.ms** | Small batches, poor compression | ✅ Set `linger.ms=10` or higher |
| **Broker re-compression** | Wasted CPU cycles | ✅ Use `compression.type=producer` |
| **Compressing tiny messages** | Overhead > benefit | ✅ Only compress if average message > 1KB |
| **Choosing wrong algorithm** | Poor performance | ✅ Test Snappy or LZ4 first |

---

## Summary Checklist

```
┌─────────────────────────────────────────────────────────────────────┐
│           ✅ COMPRESSION BEST PRACTICES CHECKLIST                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  □ Use compression in production (always!)                       │
│                                                                     │
│  □ Choose Snappy or LZ4 for best balance                        │
│                                                                     │
│  □ Set batch.size to 64KB or higher for better compression      │
│                                                                     │
│  □ Set linger.ms to 5-10ms to allow batching                    │
│                                                                     │
│  □ Set compression.type=producer at broker/topic level          │
│                                                                     │
│  □ Monitor CPU usage on producers and consumers                 │
│                                                                     │
│  □ Test different compression algorithms in your environment    │
│                                                                     │
│  □ Use ZSTD if CPU is not a constraint and you need max        │
│    compression                                                   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **Compression is a MUST-HAVE for production Kafka systems.** It can reduce network usage and disk storage by **up to 75%** while improving throughput. Use **Snappy or LZ4** for the best balance of compression and speed, combine with **larger batches (`batch.size`)** and **batching time (`linger.ms`)** for maximum benefit, and always set **`compression.type=producer`** at the broker level to avoid unnecessary CPU usage.

> "And you have no idea how many problems compression solves" - It's that important! 🚀