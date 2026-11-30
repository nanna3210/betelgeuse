---
notion_page_id: 3f5db6aa-17a8-81c9-8e79-eeafd25fb8ed
---
![screenshot 2026-08-01 193600.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-193600.png)

![screenshot 2026-08-01 193837.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-193837.png)

![screenshot 2026-08-01 194341.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-01-194341.png)


# Kafka Producer Acks and Durability Explained

These three screenshots explain the most important configuration for Kafka producers: **`acks`** and **`min.insync.replicas`**. Let me break everything down in detail.

---

## Screenshot 1: Producer acks=all (acks=-1)

### What Does `acks=all` Mean?

```
┌─────────────────────────────────────────────────────────────┐
│                     PRODUCER                               │
│  Sends message → "Hello Kafka"                            │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│              BROKER 101 (LEADER Partition 0)              │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ Messages: [1, 2, 3, 4, 5, 6] → new message 7      │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                           │
│  Wait for replicas to confirm...                         │
└─────────────────────────────────────────────────────────────┘
              │                           │
              ▼                           ▼
┌─────────────────────────┐ ┌─────────────────────────┐
│  BROKER 102 (Replica)   │ │  BROKER 103 (Replica)   │
│  Partition 0            │ │  Partition 0            │
│  [1, 2, 3, 4, 5, 6]    │ │  [1, 2, 3, 4, 5, 6]    │
│  ↑ Now has message 7   │ │  ↑ Now has message 7   │
└─────────────────────────┘ └─────────────────────────┘
              │                           │
              └───────────┬───────────────┘
                          ▼
┌─────────────────────────────────────────────────────────────┐
│              BROKER 101 (LEADER)                          │
│  ✅ All ISR have confirmed!                              │
│  Send ACK back to Producer                               │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                     PRODUCER                               │
│  ✅ Message "written successfully"                        │
└─────────────────────────────────────────────────────────────┘
```

### Key Points:
| Concept | Explanation |
|---------|-------------|
| **acks=all (or -1)** | Producer waits for ALL in-sync replicas (ISR) to acknowledge |
| **ISR** | In-Sync Replicas = replicas that are fully caught up with the leader |
| **Success** | Only when **all** ISR have the data |
| **Default** | `acks=all` is the default in Kafka 3.0+ |
| **Risk** | Slower than acks=1 (more network calls) but **no data loss** |

---

## Screenshot 2: acks=all & min.insync.replicas

### What is `min.insync.replicas`?

This is a **broker-level** setting that defines the **minimum number of replicas** that must acknowledge a write.

```
┌─────────────────────────────────────────────────────────────┐
│              Topic Configuration                          │
├─────────────────────────────────────────────────────────────┤
│ replication.factor = 3                                    │
│ min.insync.replicas = 2  ← This is what we configure     │
└─────────────────────────────────────────────────────────────┘
```

### How It Works:

```
┌─────────────────────────────────────────────────────────────────┐
│                    SCENARIO 1: SUCCESS                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  Producer → Sends message to Leader                            │
│                                                                 │
│  Leader (Broker 101) ──┬──► Replica 1 (Broker 102) ✅ ACK     │
│                        └──► Replica 2 (Broker 103) ✅ ACK     │
│                                                                 │
│  ✓ 3 replicas available, 2 acknowledged                        │
│  ✓ min.insync.replicas=2 satisfied                            │
│  ✓ Producer receives SUCCESS                                  │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                    SCENARIO 2: FAILURE                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  Producer → Sends message to Leader                            │
│                                                                 │
│  Leader (Broker 101) ──┬──► Replica 1 (Broker 102) ❌ DOWN    │
│                        └──► Replica 2 (Broker 103) ❌ DOWN    │
│                                                                 │
│  ✗ Only 1 replica available (the leader itself)                │
│  ✗ min.insync.replicas=2 NOT satisfied                        │
│  ✗ Producer receives NOT_ENOUGH_REPLICAS error               │
└─────────────────────────────────────────────────────────────────┘
```

### Configuration Matrix:

| `min.insync.replicas` | Requirement | Can Tolerate | Risk |
|----------------------|-------------|--------------|------|
| **1** (Default) | Only leader needs to ack | 2 brokers down (with RF=3) | Some data loss risk if leader fails |
| **2** (Most Popular) | Leader + 1 replica must ack | 1 broker down (with RF=3) | ✅ No data loss, good availability |
| **3** | All 3 replicas must ack | 0 brokers down | ❌ No broker can fail → not practical |

---

## Screenshot 3: Kafka Topic Availability

### The Trade-off: Durability vs Availability

```
┌─────────────────────────────────────────────────────────────────┐
│                    DURABILITY vs AVAILABILITY                  │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   HIGH AVAILABILITY                                          │
│   (Topic always writable)                                    │
│            ▲                                                   │
│            │                                                   │
│            │      acks=0 / acks=1                             │
│            │      min.insync.replicas=1                      │
│            │                                                   │
│            │         ════════════════════                     │
│            │        /   BEST BALANCE    \                    │
│            │       /  acks=all           \                   │
│            │      /   min.insync=2       \                  │
│            │     /    RF=3               \                 │
│            │    /                         \                │
│            │   /                           \               │
│            │  /                             \              │
│            │ /    acks=all                   \             │
│            │/     min.insync=3               \            │
│   LOW      └───────────────────────────────────┘           │
│   AVAILABILITY                                       HIGH  │
│   (Topic may be unwritable)                         DURABILITY│
└─────────────────────────────────────────────────────────────────┘
```

### Availability Formula:

> **With `replication.factor = N` and `min.insync.replicas = M`, we can tolerate `N - M` brokers going down**

| Configuration | Brokers That Can Go Down | Topic Availability |
|---------------|--------------------------|-------------------|
| **RF=3, min.insync=1** | 2 brokers can die | ✅ Topic still writable |
| **RF=3, min.insync=2** | 1 broker can die | ✅ Topic still writable |
| **RF=3, min.insync=3** | 0 brokers can die | ❌ Any broker death = topic unavailable |

---

## Complete Comparison: All Acks Levels

| Setting | What It Means | Durability | Performance | Use Case |
|---------|---------------|------------|-------------|----------|
| **acks=0** | Fire and forget | ❌ None | ⚡ Fastest | Logs, metrics, non-critical data |
| **acks=1** | Leader only | ⚠️ Low | 🚀 Fast | Some data loss acceptable |
| **acks=all (-1)** | All ISR | ✅ High | 🐢 Slower | Financial, orders, critical data |

---

## Real-World Configuration Examples

### 1. Most Popular Combination (Recommended)
```yaml
# Producer configuration
spring.kafka.producer.acks: all
spring.kafka.producer.enable.idempotence: true

# Topic configuration
replication.factor: 3
min.insync.replicas: 2
```
**Result:** Can tolerate 1 broker failure, no data loss, good performance.

### 2. Maximum Durability (Banking/Finance)
```yaml
spring.kafka.producer.acks: all
spring.kafka.producer.enable.idempotence: true

# Topic configuration
replication.factor: 5
min.insync.replicas: 4
```
**Result:** Can tolerate 1 broker failure, very high durability.

### 3. Maximum Throughput (Logs/Metrics)
```yaml
spring.kafka.producer.acks: 0
spring.kafka.producer.enable.idempotence: false

# Topic configuration
replication.factor: 1  # Only for non-critical data
min.insync.replicas: 1
```
**Result:** Fastest, but risk of data loss.

---

## Visual Summary: The Complete Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│ 1. PRODUCER sends message                                         │
│    acks=all, enable.idempotence=true                              │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│ 2. LEADER BROKER receives message                                │
│    - Writes to local log                                         │
│    - Checks: Is min.insync.replicas satisfied?                   │
│      (At least 2 replicas must be available)                    │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│ 3. LEADER waits for REPLICAS to acknowledge                     │
│                                                                   │
│    ✅ All replicas responded? → Send SUCCESS to Producer        │
│    ❌ Not enough replicas? → Send NOT_ENOUGH_REPLICAS error     │
│    ❌ Timeout? → Producer retries (if idempotence enabled)      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Common Mistakes to Avoid

| Mistake | Why It's Wrong | Correct Approach |
|---------|---------------|------------------|
| `min.insync.replicas=1` with `acks=all` | No durability benefit | Set to 2 or more |
| `min.insync.replicas=3` with `RF=3` | No broker can fail | Set to 2 (can tolerate 1 failure) |
| `min.insync.replicas > replication.factor` | Impossible to satisfy | Always <= replication.factor |
| Using `acks=all` without enabling idempotence | Can have duplicates | Enable `idempotence=true` |

---

## Best Practices Summary

```java
// In your KafkaConfig.java
@Bean
public ProducerFactory<String, Object> producerFactory() {
    Map<String, Object> config = new HashMap<>();
    
    // ✅ Use acks=all for critical data
    config.put(ProducerConfig.ACKS_CONFIG, "all");
    
    // ✅ Enable idempotence to prevent duplicates
    config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
    
    // ✅ Set max.in.flight.requests=1 for ordering (required with idempotence)
    config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 1);
    
    // ✅ Set retries to max (with idempotence)
    config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
    
    return new DefaultKafkaProducerFactory<>(config);
}
```

### Topic Creation:
```java
@Bean
public NewTopic createTopic() {
    return TopicBuilder.name("my-topic")
            .partitions(3)
            .replicas(3)                    // 👈 RF=3
            .configs(Map.of(
                "min.insync.replicas", "2"  // 👈 Most popular setting
            ))
            .build();
}
```

---

## Key Takeaway

> **The most popular and recommended combination for production is:**
> - **`acks=all`** (or `acks=-1`) on the producer
> - **`replication.factor=3`** on the topic
> - **`min.insync.replicas=2`** on the topic
> 
> This gives you:
> - ✅ **No data loss** (even if 1 broker fails)
> - ✅ **High availability** (topic remains writable if 1 broker fails)
> - ✅ **Good performance** (only waiting for 2 out of 3 replicas)
> 
> Always use this combination for **critical business data** like orders, payments, and user events!