---
notion_page_id: 3f5db6aa-17a8-8161-b1c3-e3aaf2623bc3
---
# Kafka Consumers Replica Fetching (Kafka v2.4+)

## What is Replica Fetching?

**Replica Fetching** (introduced in Kafka 2.4) allows consumers to read data from the **closest replica** of a partition instead of always reading from the **leader replica**. This is also known as **"Rack Awareness"** or **"Follower Fetching"**.

---
![screenshot 2026-07-30 175823.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-07-30-175823.png)
## The Traditional Approach (Before Kafka 2.4)

Before version 2.4, all consumer reads had to go through the **leader broker**:

```text
                        PRODUCER
                           │
                           │ Writes data
                           ▼
                ┌─────────────────────┐
                │   Broker 101 (US)   │
                │                     │
                │  Topic-A Partition  │
                │  0 (LEADER)         │◄─── All reads go to leader
                └──────────┬──────────┘
                           │
                           │ Replication
                           ▼
                ┌─────────────────────┐
                │   Broker 102 (EU)   │
                │                     │
                │  Topic-A Partition  │
                │  0 (FOLLOWER/ISR)   │
                └─────────────────────┘
                           │
                           │
                           ▼
                ┌─────────────────────┐
                │     CONSUMER        │
                │   (in Europe)       │
                └─────────────────────┘

    PROBLEM: Consumer in Europe must read data from US leader
             = High latency, slow reads, cross-region network costs
```

---

## The New Approach (Kafka 2.4+)

With Replica Fetching, consumers can read from the **nearest replica**:

```text
                        PRODUCER
                           │
                           │ Writes data
                           ▼
                ┌─────────────────────┐
                │   Broker 101 (US)   │
                │                     │
                │  Topic-A Partition  │
                │  0 (LEADER)         │
                └──────────┬──────────┘
                           │
                           │ Replication
                           │ (Background)
                           ▼
                ┌─────────────────────┐
                │   Broker 102 (EU)   │
                │                     │
                │  Topic-A Partition  │
                │  0 (ISR/FOLLOWER)   │◄─── Consumer reads from closest replica
                └─────────────────────┘
                           ▲
                           │
                           │ Direct read (low latency)
                           │
                ┌─────────────────────┐
                │     CONSUMER        │
                │   (in Europe)       │
                └─────────────────────┘

    BENEFIT: Consumer in Europe reads from EU replica
             = Lower latency, reduced cross-region traffic
```

---

## Detailed Architecture Diagram

```text
┌────────────────────────────────────────────────────────────────────────────┐
│                          PRODUCER (US East)                                │
│                                                                             │
│                             │                                               │
│                             │ Produce messages                             │
│                             ▼                                               │
│  ┌────────────────────────────────────────────────────────────────────┐   │
│  │                    US-East Data Center                              │   │
│  │  ┌─────────────────────────────────────────────────────────────┐  │   │
│  │  │  Broker 101                                                 │  │   │
│  │  │  ┌───────────────────────────────────────────────────────┐ │  │   │
│  │  │  │  Topic-A - Partition 0 (LEADER)                      │ │  │   │
│  │  │  │  [Msg 0] [Msg 1] [Msg 2] [Msg 3] [Msg 4]           │ │  │   │
│  │  │  │  High Watermark: 5                                   │ │  │   │
│  │  │  └───────────────────────────────────────────────────────┘ │  │   │
│  │  └─────────────────────────────────────────────────────────────┘  │   │
│  └──────────────────────────────┬─────────────────────────────────────┘   │
│                                 │                                          │
│                                 │ Replication (async)                     │
│                                 │ (Low bandwidth, high latency)          │
│                                 ▼                                          │
│  ┌────────────────────────────────────────────────────────────────────┐   │
│  │                  Europe Data Center                                │   │
│  │  ┌─────────────────────────────────────────────────────────────┐  │   │
│  │  │  Broker 102                                                 │  │   │
│  │  │  ┌───────────────────────────────────────────────────────┐ │  │   │
│  │  │  │  Topic-A - Partition 0 (ISR / FOLLOWER)              │ │  │   │
│  │  │  │  [Msg 0] [Msg 1] [Msg 2] [Msg 3] [Msg 4]           │ │  │   │
│  │  │  │  HW: 5  │  Log End Offset: 5                        │ │  │   │
│  │  │  └───────────────────────────────────────────────────────┘ │  │   │
│  │  └─────────────────────────────────────────────────────────────┘  │   │
│  │                              ▲                                     │   │
│  └──────────────────────────────┼─────────────────────────────────────┘   │
│                                 │                                          │
│                                 │ Config: "client.rack"="eu-west"        │
│                                 │ Read from closest replica              │
│                                 │                                          │
│  ┌────────────────────────────────────────────────────────────────────┐   │
│  │  ┌─────────────────────────────────────────────────────────────┐  │   │
│  │  │  CONSUMER (Europe)                                           │  │   │
│  │  │  - Group ID: analytics-group                                 │  │   │
│  │  │  - Rack ID: eu-west                                         │  │   │
│  │  │  - Reads from: Broker 102 (FOLLOWER)  ✅ LOW LATENCY        │  │   │
│  │  └─────────────────────────────────────────────────────────────┘  │   │
│  └────────────────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────────────┘
```

---

## How It Works - Step by Step

### 1. Configuration

```java
// Consumer configuration for replica fetching
Properties props = new Properties();
props.put("bootstrap.servers", "broker101:9092,broker102:9092,broker103:9092");
props.put("group.id", "my-consumer-group");

// NEW: Specify the rack/zone where this consumer resides
props.put("client.rack", "eu-west-1a");  // Critical for replica fetching

// Broker must also have rack information
// broker.properties on each broker:
// broker.rack=us-east-1a (for Broker 101)
// broker.rack=eu-west-1a (for Broker 102)

KafkaConsumer<String, String> consumer = new KafkaConsumer<>(props);
```

### 2. The Fetch Process

```text
STEP 1: Consumer requests metadata
┌──────────────────────────────────────────────────────────────────┐
│  Consumer → Broker: "I need metadata for Topic-A"              │
│           "My rack is: eu-west-1a"                             │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────┐
│  Broker → Consumer: "Here are the replicas:                    │
│                      - Partition 0:                             │
│                        * Leader: Broker 101 (us-east-1)       │
│                        * Follower: Broker 102 (eu-west-1) ✅   │
│                        * Follower: Broker 103 (ap-south-1)    │"
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
STEP 2: Consumer selects closest replica
┌──────────────────────────────────────────────────────────────────┐
│  Consumer logic: "I'm in eu-west-1a.                           │
│                   Broker 102 is in the same rack ✅            │
│                   I'll read from Broker 102 (follower)"       │
└──────────────────────────────────────────────────────────────────┘
                              │
                              ▼
STEP 3: Consumer fetches from follower
┌──────────────────────────────────────────────────────────────────┐
│  Consumer → Broker 102: "Fetch messages from offset 5"        │
└──────────────────────────────────────────────────────────────────┘
```

---

## Key Concepts

### 1. In-Sync Replica (ISR)

A replica that is **fully caught up** with the leader. Consumers can only read from replicas that are in the ISR:

```text
┌─────────────────────────────────────────────────────────────────┐
│  ISR (In-Sync Replicas)                                        │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │  Condition: Follower must not fall behind leader       │  │
│  │             beyond a configured threshold               │  │
│  │                                                         │  │
│  │  Broker 101 (Leader) - ISR                             │  │
│  │  Broker 102 (Follower) - ISR ✅ (Can serve reads)     │  │
│  │  Broker 103 (Follower) - NOT IN ISR ❌ (Too slow)     │  │
│  └─────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### 2. Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `client.rack` | Physical location of consumer | None |
| `broker.rack` | Physical location of broker | None |
| `replica.selector.class` | Class for replica selection | `LeaderSelector` (old behavior) |
| `fetch.min.bytes` | Minimum bytes to fetch | 1 |
| `fetch.max.wait.ms` | Max wait time for fetch | 500ms |

---

## Benefits of Replica Fetching

### 1. Reduced Latency

```text
BEFORE (Reading from Leader):
┌──────────┐     ┌──────────┐     ┌──────────┐
│ Consumer │────▶│ US-East  │────▶│ Returns  │
│ (Europe) │ 150ms│ Leader   │ 150ms│ Data     │
└──────────┘     └──────────┘     └──────────┘
Total Time: 300ms

AFTER (Reading from Follower):
┌──────────┐     ┌──────────┐     ┌──────────┐
│ Consumer │────▶│ EU-West  │────▶│ Returns  │
│ (Europe) │  10ms│ Follower │  10ms│ Data     │
└──────────┘     └──────────┘     └──────────┘
Total Time: 20ms (93% improvement!)
```

### 2. Reduced Cross-Region Network Costs

```text
BEFORE:
- All reads go across the Atlantic Ocean
- High bandwidth costs
- Potential network congestion

AFTER:
- Reads stay within the same region
- Lower network costs
- Less congestion on inter-region links
```

### 3. Load Distribution

```text
PRODUCER ──► US-East Leader (Handles writes)
                │
                │ Replication
                ▼
         EU-West Follower (Handles reads) ◄── CONSUMER (EU)
                │
                │ Replication
                ▼
         AP-South Follower (Handles reads) ◄── CONSUMER (AP)

    LOAD DISTRIBUTION:
    - Leader: 100% writes + maybe some reads
    - Followers: Dedicated read capacity
    - Better overall throughput
```

---

## Important Considerations & Limitations

### 1. Stale Reads

Reading from a follower means you might read **slightly stale** data:

```text
┌─────────────────────────────────────────────────────────────────┐
│  TIME LINE:                                                     │
│                                                                 │
│  t0: Producer writes Msg 10 to Leader                          │
│  t1: Replication begins (async)                               │
│  t2: Consumer reads from Follower - Gets Msg 9 (stale!)      │
│  t3: Replication completes                                    │
│  t4: Consumer reads from Follower - Gets Msg 10              │
│                                                                 │
│  ⚠️ Default replication lag: up to replica.lag.time.max.ms    │
│                              (default: 30 seconds)             │
└─────────────────────────────────────────────────────────────────┘
```

**Solution:** Use this for read-heavy, eventually-consistent workloads.

### 2. Configuration Requirements

```java
// BOTH must be configured for rack-aware fetching

// On Consumer:
props.put("client.rack", "eu-west-1a");

// On Broker (broker.properties):
// broker.rack=eu-west-1a

// If either is missing, Kafka falls back to leader reads
```

### 3. Compatibility

```text
✅ Kafka 2.4+ supports follower fetching
✅ Works with new consumer API (KafkaConsumer)
❌ Not supported by old Scala consumers
❌ Not recommended for Kafka Streams applications (requires exactly-once)
```

---

## Real-World Use Case

### Example: Global E-commerce Platform

```text
SCENARIO: 
- Product catalog data is published to Kafka
- Multiple data centers: US, EU, AP
- Consumers in each region need low-latency access

┌─────────────────────────────────────────────────────────────────┐
│                    GLOBAL PRODUCT CATALOG                       │
│                                                                  │
│  PRODUCER (US) ──► US Broker (Leader)                          │
│                      │                                          │
│                      │ Replicate                                │
│              ┌───────┼───────┐                                 │
│              ▼       ▼       ▼                                 │
│        EU Broker  AP Broker  US Broker                         │
│        (Follower) (Follower) (Leader)                          │
│              ▲       ▲       ▲                                 │
│              │       │       │                                 │
│        EU-Web App   AP-Web App  US-Web App                    │
│              │       │       │                                 │
│              └───────┴───────┘                                 │
│                                                                  │
│  RESULT: Each region reads from its local replica               │
│          - EU consumers: 20ms latency 🚀                      │
│          - AP consumers: 25ms latency 🚀                      │
│          - US consumers: 10ms latency 🚀                      │
└─────────────────────────────────────────────────────────────────┘
```

### Configuration Example:

```java
public class RegionalConsumer {
    public static void main(String[] args) {
        String region = getRegionFromEnvironment(); // "eu-west-1"
        
        Properties props = new Properties();
        props.put("bootstrap.servers", 
            "us-broker:9092,eu-broker:9092,ap-broker:9092");
        props.put("group.id", "catalog-consumer-" + region);
        
        // CRITICAL: Set the rack
        props.put("client.rack", region);
        
        // For stale reads tolerance
        props.put("fetch.min.bytes", 1024);
        props.put("fetch.max.wait.ms", 500);
        
        KafkaConsumer<String, CatalogItem> consumer = 
            new KafkaConsumer<>(props);
        consumer.subscribe(Arrays.asList("product-catalog"));
        
        while (true) {
            ConsumerRecords<String, CatalogItem> records = 
                consumer.poll(Duration.ofMillis(1000));
            
            // This consumer will automatically read from the closest replica
            // with 90% reduced cross-region latency!
            processRecords(records);
        }
    }
}
```

---

## Summary

| Feature | Before Kafka 2.4 | After Kafka 2.4+ |
|---------|------------------|------------------|
| **Read Source** | Always Leader | Closest Replica |
| **Cross-Region Reads** | Required | Optional |
| **Latency** | High (cross-region) | Low (local) |
| **Network Cost** | High | Low |
| **Data Staleness** | None (always fresh) | Possible (lag) |
| **Configuration** | None needed | `client.rack` + `broker.rack` |

### When to Use Replica Fetching:

✅ **Global Deployments** - Multiple regions reading the same data  
✅ **Read-Heavy Workloads** - Offload reads from leaders  
✅ **Cost Optimization** - Reduce cross-region data transfer  
✅ **Latency Sensitive** - Real-time analytics, UI dashboards  

### When NOT to Use:

❌ **Exactly-Once Semantics** - Stale reads break absolute consistency  
❌ **Critical Financial Data** - Must read most up-to-date data  
❌ **Single Region** - No benefit if all resources are local  

**Key Takeaway**: Replica fetching is a powerful feature for geo-distributed Kafka deployments, dramatically improving read latency and reducing cross-region network costs - at the cost of potential data staleness. Choose based on your application's consistency requirements!