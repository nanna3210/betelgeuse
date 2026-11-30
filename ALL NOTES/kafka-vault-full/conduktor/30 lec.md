---
notion_page_id: 3f5db6aa-17a8-81a3-9ada-e0d0013f7fa6
---
![screenshot 2026-08-04 023552.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-04-023552.png)

![screenshot 2026-08-04 023735.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-04-023735.png)

# Choosing Partitions Count & Replication Factor - Complete Explanation

These screenshots explain two critical decisions when creating Kafka topics: **how many partitions** and **what replication factor** to use. Let me break it all down.

---

## Screenshot 1: Choosing the Partitions Count

### Why Partitions Matter

```
┌─────────────────────────────────────────────────────────────────────┐
│              PARTITIONS - THE PARALLELISM UNIT                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Each partition is a separate "lane" for data:                    │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Topic: "orders"                                          │   │
│  │                                                             │   │
│  │  Partition 0: [msg1] [msg2] [msg3] [msg4] [msg5]        │   │
│  │  Partition 1: [msg6] [msg7] [msg8] [msg9] [msg10]       │   │
│  │  Partition 2: [msg11][msg12][msg13][msg14][msg15]       │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  More partitions = More parallel processing = Higher throughput  │
│  BUT comes with costs!                                            │
└─────────────────────────────────────────────────────────────────────┘
```

### Benefits of More Partitions

```
┌─────────────────────────────────────────────────────────────────────┐
│              BENEFITS OF MORE PARTITIONS                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ Better Parallelism                                            │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  3 partitions → 3 consumers can read in parallel         │   │
│  │  10 partitions → 10 consumers can read in parallel       │   │
│  │  Throughput scales linearly with partitions!             │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ✅ Better Throughput                                             │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Each partition can handle ~1-10 MB/s                    │   │
│  │  More partitions = More total throughput                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ✅ More Consumers                                               │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Max consumers in a group = Number of partitions         │   │
│  │  If you need 10 consumers, you need ≥10 partitions       │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ✅ Better Load Distribution                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  More partitions = Data spread across more brokers      │   │
│  │  Better utilization of large clusters                    │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Costs of More Partitions

```
┌─────────────────────────────────────────────────────────────────────┐
│              COSTS OF MORE PARTITIONS                             │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ❌ More Zookeeper Elections (if using Zookeeper)                │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Each partition has a leader                           │   │
│  │  • More partitions = More leader elections               │   │
│  │  • Slower recovery when brokers fail                     │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ❌ More Open Files                                              │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Each partition = Files on disk                         │   │
│  │  • 1000 partitions = 1000+ files open                     │   │
│  │  • Can hit OS file handle limits!                         │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ❌ More Memory Usage                                            │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Each partition uses memory on brokers                  │   │
│  │  • Replication increases memory usage                     │   │
│  │  • More partitions = More memory pressure                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ❌ Longer Startup Time                                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • More partitions to load on startup                     │   │
│  │  • Controller needs to manage all partitions              │   │
│  │  • Slower cluster startup                                 │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Guidelines: How Many Partitions?

```
┌─────────────────────────────────────────────────────────────────────┐
│              PARTITION COUNT GUIDELINES                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  📏 Intuition Formula:                                            │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Small Cluster (< 6 brokers):                              │   │
│  │  Partitions = 3 × (# of brokers)                          │   │
│  │  Example: 3 brokers → 9 partitions                        │   │
│  │                                                             │   │
│  │  Large Cluster (> 12 brokers):                             │   │
│  │  Partitions = 2 × (# of brokers)                          │   │
│  │  Example: 12 brokers → 24 partitions                      │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  🎯 Adjust For:                                                   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  1. Number of consumers needed at peak throughput         │   │
│  │     → Need at least as many partitions as consumers       │   │
│  │                                                             │   │
│  │  2. Producer throughput (current + future growth)         │   │
│  │     → If high throughput, increase partitions             │   │
│  │                                                             │   │
│  │  3. Future growth (next 2 years)                          │   │
│  │     → Plan for growth, but don't over-provision           │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ⚠️  WARNING:                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  "Don't systematically create topics with 1000 partitions!"│   │
│  │                                                             │   │
│  │  ❌ 1000 partitions = Overkill for most applications      │   │
│  │  ✅ Start small and scale up if needed                    │   │
│  │  💡 You can increase partitions later (but not decrease)  │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Real-World Examples

```
┌─────────────────────────────────────────────────────────────────────┐
│              REAL-WORLD PARTITION EXAMPLES                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Example 1: Small E-commerce App                                  │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Brokers: 3                                                │   │
│  │  Consumers: 2                                              │   │
│  │  Throughput: 100 msg/sec                                  │   │
│  │  Partitions: 6 (3 × 2)                                    │   │
│  │  Reason: Enough for consumers, room to grow              │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Example 2: High-Throughput Event Streaming                      │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Brokers: 6                                                │   │
│  │  Consumers: 8 (planned)                                    │   │
│  │  Throughput: 10,000 msg/sec                               │   │
│  │  Partitions: 12 (2 × 6, but need ≥8 for consumers)      │   │
│  │  Reason: Matches consumers, good throughput              │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Example 3: Large Data Pipeline                                  │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Brokers: 12                                               │   │
│  │  Consumers: 20                                             │   │
│  │  Throughput: 100,000 msg/sec                              │   │
│  │  Partitions: 30 (2 × 12 = 24, adjusted for consumers)    │   │
│  │  Reason: Enough for consumers, high throughput           │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 2: Choosing the Replication Factor

### What is Replication Factor?

```
┌─────────────────────────────────────────────────────────────────────┐
│              REPLICATION FACTOR EXPLAINED                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Replication Factor (RF) = Number of copies of data               │
│                                                                     │
│  RF=3 (Each partition has 3 copies):                              │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Partition 0:                                             │   │
│  │    Leader:  [msg1] [msg2] [msg3]  (Broker 101)          │   │
│  │    Replica: [msg1] [msg2] [msg3]  (Broker 102)          │   │
│  │    Replica: [msg1] [msg2] [msg3]  (Broker 103)          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Can tolerate N-1 broker failures:                                │
│  RF=3 → Can tolerate 2 brokers down                              │
│  RF=2 → Can tolerate 1 broker down                               │
└─────────────────────────────────────────────────────────────────────┘
```

### Benefits vs Costs

```
┌─────────────────────────────────────────────────────────────────────┐
│              REPLICATION FACTOR TRADE-OFFS                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ BENEFITS of Higher RF:                                        │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Better Durability                                         │   │
│  │  ┌──────────────────────────────────────────────────┐     │   │
│  │  │  RF=3 → 2 brokers can fail, data still safe    │     │   │
│  │  │  RF=2 → 1 broker can fail, data still safe    │     │   │
│  │  └──────────────────────────────────────────────────┘     │   │
│  │                                                             │   │
│  │  Better Availability                                       │   │
│  │  ┌──────────────────────────────────────────────────┐     │   │
│  │  │  With RF=3 and min.insync=2:                    │     │   │
│  │  │  Can tolerate 1 broker down and still write    │     │   │
│  │  └──────────────────────────────────────────────────┘     │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ❌ COSTS of Higher RF:                                           │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  Higher Latency (with acks=all)                           │   │
│  │  ┌──────────────────────────────────────────────────┐     │   │
│  │  │  RF=2 → Wait for 2 replicas                      │     │   │
│  │  │  RF=3 → Wait for 3 replicas (slower)            │     │   │
│  │  └──────────────────────────────────────────────────┘     │   │
│  │                                                             │   │
│  │  More Disk Space                                          │   │
│  │  ┌──────────────────────────────────────────────────┐     │   │
│  │  │  RF=2 → 2× storage usage                        │     │   │
│  │  │  RF=3 → 3× storage usage (50% more than RF=2!) │     │   │
│  │  └──────────────────────────────────────────────────┘     │   │
│  │                                                             │   │
│  │  More Network Traffic                                     │   │
│  │  ┌──────────────────────────────────────────────────┐     │   │
│  │  │  Data must be replicated to more brokers        │     │   │
│  │  │  Higher network usage                           │     │   │
│  │  └──────────────────────────────────────────────────┘     │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Guidelines: What Replication Factor to Choose?

```
┌─────────────────────────────────────────────────────────────────────┐
│              REPLICATION FACTOR RECOMMENDATIONS                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ Recommended Values:                                            │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  RF = 2  → Minimum for production                        │   │
│  │  RF = 3  → MOST COMMON and RECOMMENDED for production    │   │
│  │  RF = 4  → For critical financial/medical data           │   │
│  │                                                             │   │
│  │  ⚠️  RF should NOT exceed 4 (diminishing returns)        │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  🎯 "Set it to 3 to get started"                                 │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │                                                             │   │
│  │  • RF=3 is the gold standard                               │   │
│  │  • Balances durability, availability, and cost             │   │
│  │  • Requires at least 3 brokers                            │   │
│  │  • If you only have 2 brokers, use RF=2                   │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  💡 If replication performance is an issue:                      │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  "Get a better broker instead of less RF"                 │   │
│  │                                                             │   │
│  │  • Better hardware > Lower RF                             │   │
│  │  • Use faster disks/network                              │   │
│  │  • Don't sacrifice durability for performance             │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Comparison Table: RF Options

| RF | Brokers Needed | Can Tolerate | Storage Cost | Latency | When to Use |
|----|---------------|--------------|--------------|---------|-------------|
| **1** | 1 | 0 failures | 1× | Lowest | ❌ Development only |
| **2** | 2 | 1 failure | 2× | Low | ⚠️ Small production, 2 brokers |
| **3** | 3 | 2 failures | 3× | Medium | ✅ **MOST COMMON** |
| **4** | 4 | 3 failures | 4× | Higher | 🔒 Critical financial data |

---

## Combined Example: Creating a Topic

```java
@Configuration
public class KafkaTopicConfig {
    
    @Bean
    public NewTopic createOrdersTopic() {
        return TopicBuilder
            .name("orders-topic")
            
            // ============================================
            // PARTITIONS: 3 × Brokers = 9
            // ============================================
            .partitions(9)
            
            // ============================================
            // REPLICATION FACTOR: 3 (Recommended)
            // ============================================
            .replicas(3)
            
            // ============================================
            // ADDITIONAL CONFIGURATIONS
            // ============================================
            .configs(Map.of(
                // With RF=3, min.insync=2 is the sweet spot
                "min.insync.replicas", "2",
                
                // Retention: 7 days
                "retention.ms", "604800000",
                
                // Segment size: 1GB
                "segment.bytes", "1073741824"
            ))
            .build();
    }
}
```

---

## Complete Decision Matrix

```
┌─────────────────────────────────────────────────────────────────────┐
│              DECISION MATRIX - PARTITIONS & RF                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  FACTOR              LOW        MEDIUM        HIGH                │
│  ────────────────────────────────────────────────────────────────  │
│  Throughput          <1 MB/s    1-10 MB/s    >10 MB/s            │
│  Partitions          3-6        6-12         12-30+              │
│                                                                     │
│  Consumers           1-2        3-5          6-20+               │
│  Partitions          ≥2         ≥5           ≥20                 │
│                                                                     │
│  Importance         Logs       Business     Financial            │
│  RF                  2          3            4                   │
│                                                                     │
│  Budget             Low        Medium       High                 │
│  RF                  2          3            3-4                 │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Real-World Configuration Example

```yaml
# application.yml
spring:
  kafka:
    admin:
      # Topic configuration
      properties:
        # ============================================
        # PARTITIONS
        # ============================================
        # 3 brokers × 3 = 9 partitions
        num.partitions: 9
        
        # ============================================
        # REPLICATION FACTOR
        # ============================================
        # RF=3 (requires 3 brokers)
        replication.factor: 3
        
        # ============================================
        # TOPIC-LEVEL CONFIGURATIONS
        # ============================================
        config:
          min.insync.replicas: 2
          retention.ms: 604800000
          segment.bytes: 1073741824
          compression.type: producer
```

---

## Monitoring & Tuning

### Key Metrics to Watch

```java
@Component
public class PartitionMonitoring {
    
    public void monitorPartitionHealth(KafkaAdmin admin) {
        // Monitor metrics
        // 1. Under-replicated partitions → Should be 0
        // 2. Partition count → Should match expected
        // 3. Leader election rate → Should be low
        // 4. ISR shrink rate → Should be 0 or near 0
        
        // Alert if:
        // - Under-replicated partitions > 0 for 5 minutes
        // - Leader elections > 10 per minute
        // - ISR shrink rate > 0
    }
}
```

### When to Increase Partitions

```
┌─────────────────────────────────────────────────────────────────────┐
│              SIGNS YOU NEED MORE PARTITIONS                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ Consumer Lag is High (but consumers are not catching up)      │
│  ✅ Producer Throughput is Limited                               │
│  ✅ More Consumers Need to Join the Group                        │
│  ✅ Future Growth is Expected                                    │
│                                                                     │
│  ⚠️  REMEMBER:                                                   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • You CAN increase partitions later                      │   │
│  │  • You CANNOT decrease partitions later                   │   │
│  │  • Start with a reasonable number and monitor             │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **Partitions Count:**
> - **Formula:** Start with `3 × brokers` (small cluster) or `2 × brokers` (large cluster)
> - **Adjust for:** Consumer count, throughput needs, future growth
> - **Don't overdo it:** 1000 partitions is almost always too many!
> - **Remember:** You can increase but never decrease
>
> **Replication Factor:**
> - **Standard:** Use **RF=3** for production (requires 3 brokers)
> - **Minimum:** RF=2 for small setups
> - **Maximum:** RF=4 for critical data
> - **Cost:** RF=3 uses 50% more storage than RF=2
>
> **The Golden Rule:**
> ```java
> // For most production applications:
> partitions = 3 × brokers;  // Adjust based on needs
> replication.factor = 3;     // Gold standard
> min.insync.replicas = 2;    // With RF=3
> ```
>
> **Test your setup!** Every Kafka cluster has different performance characteristics. Monitor and adjust accordingly! 🚀