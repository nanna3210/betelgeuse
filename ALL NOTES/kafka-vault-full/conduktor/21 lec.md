---
notion_page_id: 3f5db6aa-17a8-810a-971f-c458b8a62705
---
![screenshot 2026-08-01 215642.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-215642.png)

![screenshot 2026-08-01 215453.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-215453.png)
# Kafka Producer Defaults & Safe Producer Configuration

These two screenshots explain the evolution of Kafka producer defaults and how to configure a **"Safe Producer"** for production use. Let me break it all down.

---

## Screenshot 1: Kafka Producer Defaults Evolution

### The Big Change in Kafka 3.0

```
┌─────────────────────────────────────────────────────────────────────┐
│                    KAFKA VERSION COMPARISON                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  📦 KAFKA 2.8 AND LOWER (OLD - UNSAFE)                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  acks = 1                      ❌ Less durable            │   │
│  │  enable.idempotence = false    ❌ Can have duplicates     │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  📦 KAFKA 3.0+ (NEW - SAFE BY DEFAULT)                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  acks = all (-1)              ✅ Maximum durability       │   │
│  │  enable.idempotence = true    ✅ No duplicates            │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ⚠️  UPGRADE YOUR KAFKA CLIENTS TO 3.0+ FOR SAFETY!             │
└─────────────────────────────────────────────────────────────────────┘
```

### Why This Matters:

| Aspect | Old Default (2.8-) | New Default (3.0+) | Impact |
|--------|-------------------|-------------------|--------|
| **Data Safety** | ❌ Acks=1 (leader only) | ✅ Acks=all (all replicas) | No data loss on broker failure |
| **Duplicates** | ❌ No idempotence | ✅ Idempotence enabled | No duplicate messages |
| **Production Readiness** | ⚠️ Needed manual config | ✅ Safe out-of-the-box | Less configuration needed |
| **Best Practice** | ❌ Not recommended | ✅ Recommended | Always use safe producer |

---

## Screenshot 2: Safe Kafka Producer - Complete Configuration

### The 6 Essential Settings:

```
┌─────────────────────────────────────────────────────────────────────┐
│                SAFE PRODUCER CONFIGURATION                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1.  acks = all                                                  │
│      → All ISR must acknowledge                                  │
│                                                                     │
│  2.  min.insync.replicas = 2 (broker/topic level)                │
│      → At least 2 brokers in ISR must have data                  │
│                                                                     │
│  3.  enable.idempotence = true                                   │
│      → No duplicates on network retries                          │
│                                                                     │
│  4.  retries = Integer.MAX_VALUE (2147483647)                    │
│      → Retry until delivery.timeout.ms is reached                │
│                                                                     │
│  5.  delivery.timeout.ms = 120000 (2 minutes)                    │
│      → Fail after 2 minutes of retrying                          │
│                                                                     │
│  6.  max.in.flight.requests.per.connection = 5                   │
│      → High performance + message ordering                       │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Complete Configuration Code Examples

### 1. Java Configuration (Spring Boot)

```java
@Configuration
public class KafkaSafeProducerConfig {
    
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
        // 2. SAFETY CONFIGURATION (The Important Part!)
        // ============================================
        
        // ✅ Setting 1: All replicas must acknowledge
        config.put(ProducerConfig.ACKS_CONFIG, "all");
        
        // ✅ Setting 3: Enable idempotence (no duplicates)
        config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        
        // ✅ Setting 4: Retry indefinitely (bounded by timeout)
        config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
        
        // ✅ Setting 5: Total time budget for delivery
        config.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
        
        // ✅ Setting 6: Max concurrent requests (ordering + performance)
        config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // ============================================
        // 3. ADDITIONAL RECOMMENDED SETTINGS
        // ============================================
        
        // Request timeout (must be less than delivery.timeout.ms)
        config.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        
        // Wait between retries
        config.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 100);
        
        // Compression for better throughput
        config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");
        
        // Batch size
        config.put(ProducerConfig.BATCH_SIZE_CONFIG, 16384);
        
        // Linger time for batching
        config.put(ProducerConfig.LINGER_MS_CONFIG, 5);
        
        return new DefaultKafkaProducerFactory<>(config);
    }
    
    @Bean
    public KafkaTemplate<String, Object> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }
}
```

### 2. Application.yml Configuration

```yaml
spring:
  kafka:
    producer:
      bootstrap-servers: localhost:9092
      
      # ✅ Setting 1: All replicas must acknowledge
      acks: all
      
      # ✅ Setting 3: Enable idempotence
      properties:
        enable.idempotence: true
        
        # ✅ Setting 4: Retry indefinitely
        retries: 2147483647  # Integer.MAX_VALUE
        
        # ✅ Setting 5: Total delivery timeout
        delivery.timeout.ms: 120000
        
        # ✅ Setting 6: Max in-flight requests
        max.in.flight.requests.per.connection: 5
        
        # Additional recommended settings
        request.timeout.ms: 30000
        retry.backoff.ms: 100
        linger.ms: 5
        compression.type: snappy
```

### 3. Topic Configuration (min.insync.replicas)

```java
@Configuration
public class KafkaTopicConfig {
    
    @Bean
    public NewTopic createSafeTopic() {
        return TopicBuilder
            .name("orders-topic")
            .partitions(3)
            // ✅ Setting 2: min.insync.replicas = 2
            .replicas(3)  // Total replicas = 3
            .configs(Map.of(
                "min.insync.replicas", "2",  // At least 2 must confirm
                "retention.ms", "604800000", // 7 days
                "segment.bytes", "1073741824" // 1GB
            ))
            .build();
    }
}
```

---

## The Complete Safe Producer Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                    SAFE PRODUCER FLOW                             │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  PRODUCER                                                          │
│     │                                                              │
│     │  Sends message with:                                        │
│     │  • PID (Producer ID)                                        │
│     │  • Sequence Number                                          │
│     │  • acks=all                                                │
│     │  • idempotence=true                                        │
│     ▼                                                             │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │  LEADER BROKER receives message                           │  │
│  │                                                             │  │
│  │  1. Checks: Is this a duplicate?                           │  │
│  │     → Yes: Skip write, send ACK                            │  │
│  │     → No: Proceed                                          │  │
│  │                                                             │  │
│  │  2. Writes to local log                                    │  │
│  │                                                             │  │
│  │  3. Checks: min.insync.replicas=2?                        │  │
│  │     → Are at least 2 replicas available?                  │  │
│  │                                                             │  │
│  │  4. Waits for replicas to confirm                          │  │
│  │     → Replica 1 ✅                                        │  │
│  │     → Replica 2 ✅                                        │  │
│  │                                                             │  │
│  │  5. Sends ACK back to producer                             │  │
│  └─────────────────────────────────────────────────────────────┘  │
│     │                                                              │
│     │  If ACK is lost (network error):                           │
│     │                                                             │
│     │  1. Producer retries with same PID + Sequence #            │
│     │  2. Broker detects duplicate → Skips write                │
│     │  3. Sends ACK to producer                                 │
│     │                                                             │
│     ▼                                                             │
│  ✅ MESSAGE DELIVERED EXACTLY-ONCE (No duplicates, no data loss) │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Comparison: Safe vs Unsafe Producer

| Configuration | Unsafe Producer (Old) | Safe Producer (Recommended) |
|---------------|----------------------|----------------------------|
| `acks` | `1` | `all` (-1) |
| `enable.idempotence` | `false` | `true` |
| `retries` | `0` or `3` | `Integer.MAX_VALUE` |
| `max.in.flight.requests` | `1` | `5` (with idempotence) |
| `delivery.timeout.ms` | Not set | `120000` |
| **Data Loss Risk** | ❌ High (if leader fails) | ✅ None |
| **Duplicate Risk** | ❌ High (on retries) | ✅ None |
| **Performance** | ⚡ Faster | 🚀 Slightly slower |
| **Production Ready** | ❌ No | ✅ Yes |

---

## What Each Setting Protects Against

```
┌─────────────────────────────────────────────────────────────────────┐
│                    PROTECTION MATRIX                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Setting                    Protects Against                      │
│  ────────────────────────────────────────────────────────────────  │
│  acks=all                   Broker failure during write          │
│                              (Data not lost if leader fails)      │
│                                                                     │
│  min.insync.replicas=2      Multiple broker failures             │
│                              (Data replicated to at least 2)      │
│                                                                     │
│  enable.idempotence=true    Network retries causing duplicates   │
│                              (No duplicate messages)              │
│                                                                     │
│  retries=MAX_INT            Temporary network issues             │
│                              (Retry until success or timeout)     │
│                                                                     │
│  delivery.timeout.ms        Infinite retries hang                │
│                              (Fail predictably after 2 min)       │
│                                                                     │
│  max.in.flight.requests=5   Performance while maintaining       │
│                              message ordering                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Important: Version-Specific Behavior

### If Using Kafka 2.8 or Lower:

```java
// You must manually configure safety
@Bean
public ProducerFactory<String, Object> producerFactory() {
    Map<String, Object> config = new HashMap<>();
    
    // Must set these explicitly
    config.put(ProducerConfig.ACKS_CONFIG, "all");
    config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
    config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
    
    // ⚠️ With old Kafka, max.in.flight.requests must be 1
    config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 1);
    
    // ... rest of config
}
```

### If Using Kafka 3.0+:

```java
// These are now default! You only need to set if overriding
@Bean
public ProducerFactory<String, Object> producerFactory() {
    Map<String, Object> config = new HashMap<>();
    
    // ✅ Already set to "all" by default
    // config.put(ProducerConfig.ACKS_CONFIG, "all");  // Optional
    
    // ✅ Already set to "true" by default
    // config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);  // Optional
    
    // But you still might want to set:
    config.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
    config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
    
    // ... rest of config
}
```

---

## Monitoring Safe Producers

### Key Metrics to Track:

```java
@Component
public class ProducerHealthMonitor {
    
    private final MeterRegistry meterRegistry;
    
    public void monitorProducer(KafkaTemplate<String, Object> template) {
        Producer<String, Object> producer = template.getProducerFactory()
            .createProducer();
        
        // Check if safety features are enabled
        boolean isIdempotent = producer.metrics().values().stream()
            .anyMatch(m -> m.metricName().name().contains("idempotent"));
        
        System.out.println("✅ Idempotence enabled: " + isIdempotent);
        
        // Monitor retry count
        Metric retryMetric = producer.metrics().values().stream()
            .filter(m -> m.metricName().name().equals("record-retry-total"))
            .findFirst()
            .orElse(null);
        
        if (retryMetric != null) {
            double retries = (double) retryMetric.metricValue();
            if (retries > 100) {
                System.err.println("⚠️ High retry count: " + retries);
            }
        }
    }
}
```

---

## Summary Checklist for Safe Producer

```
┌─────────────────────────────────────────────────────────────────────┐
│           ✅ SAFE PRODUCER CHECKLIST                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  □ Use Kafka 3.0+ clients (or manually configure older ones)      │
│                                                                     │
│  □ Set acks=all                                                   │
│                                                                     │
│  □ Set enable.idempotence=true                                    │
│                                                                     │
│  □ Set retries=Integer.MAX_VALUE                                  │
│                                                                     │
│  □ Set delivery.timeout.ms=120000                                 │
│                                                                     │
│  □ Set max.in.flight.requests.per.connection=5                   │
│                                                                     │
│  □ Set min.insync.replicas=2 at topic level                      │
│                                                                     │
│  □ Set replication.factor=3 at topic level                       │
│                                                                     │
│  □ Monitor producer metrics for errors/retries                   │
│                                                                     │
│  □ Test failure scenarios in dev environment                    │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **Since Kafka 3.0, the producer is "safe" by default with `acks=all` and `enable.idempotence=true`.** However, you should still explicitly configure:
> 
> - **`delivery.timeout.ms=120000`** (to bound retries)
> - **`max.in.flight.requests.per.connection=5`** (for performance with ordering)
> - **Topic-level: `replication.factor=3` and `min.insync.replicas=2`**
>
> This combination gives you the **highest guarantee and highest safety** - no data loss, no duplicates, and predictable behavior. Always use safe producers for production data! 🛡️