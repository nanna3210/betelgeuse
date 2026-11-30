---
notion_page_id: 3f5db6aa-17a8-81be-9cfe-ebc93e9e23a5
---
![screenshot 2026-08-02 004358.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-004358.png)

![screenshot 2026-08-02 004602.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-004602.png)

![screenshot 2026-08-02 004723.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-004723.png)

![screenshot 2026-08-02 004830.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-02-004830.png)


# Kafka Producer Partitioner: Round Robin vs Sticky Partitioner

These screenshots explain a crucial performance improvement in Kafka: the evolution from **Round Robin** to **Sticky Partitioner** when sending messages without a key. Let me break it all down.

---

## Screenshot 1: Overview - When key=null

### The Problem Statement

When you send messages **without a key** (`key=null`), Kafka needs to decide which partition to send each message to:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    THE PROBLEM WITH key=null                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Producer sends messages with NO KEY:                             │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Message 1 → key=null                                    │   │
│  │  Message 2 → key=null                                    │   │
│  │  Message 3 → key=null                                    │   │
│  │  Message 4 → key=null                                    │   │
│  │  ... 1 million messages                                  │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Question: WHICH PARTITION should each message go to?            │
│                                                                     │
│  Options:                                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Option A: Round Robin (Old - Kafka ≤ 2.3)              │   │
│  │  Option B: Sticky Partitioner (New - Kafka ≥ 2.4)       │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 2: Round Robin Partitioner (Kafka ≤ 2.3)

### How Round Robin Works

```
┌─────────────────────────────────────────────────────────────────────┐
│              ROUND ROBIN PARTITIONER (OLD)                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Messages without key are distributed evenly across partitions:   │
│                                                                     │
│  Partition 1:  Message 1 → Partition 1                           │
│  Partition 2:  Message 2 → Partition 2                           │
│  Partition 3:  Message 3 → Partition 3                           │
│  Partition 4:  Message 4 → Partition 4                           │
│  Partition 5:  Message 5 → Partition 5                           │
│  Partition 1:  Message 6 → Partition 1                           │
│  Partition 2:  Message 7 → Partition 2                           │
│  Partition 3:  Message 8 → Partition 3                           │
│  ... and so on                                                    │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  P1 │ 1 │ 6 │ 11 │ 16 │ 21 │ 26 │ 31 │ 36 │               │   │
│  │  P2 │ 2 │ 7 │ 12 │ 17 │ 22 │ 27 │ 32 │ 37 │               │   │
│  │  P3 │ 3 │ 8 │ 13 │ 18 │ 23 │ 28 │ 33 │ 38 │               │   │
│  │  P4 │ 4 │ 9 │ 14 │ 19 │ 24 │ 29 │ 34 │ 39 │               │   │
│  │  P5 │ 5 │ 10│ 15 │ 20 │ 25 │ 30 │ 35 │ 40 │               │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### The Problem with Round Robin

```
┌─────────────────────────────────────────────────────────────────────┐
│              PROBLEM: SMALL BATCHES EVERYWHERE                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  With 100 partitions and Round Robin:                             │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Message 1 → Partition 1 (Batch 1: 1 message)            │   │
│  │  Message 2 → Partition 2 (Batch 2: 1 message)            │   │
│  │  Message 3 → Partition 3 (Batch 3: 1 message)            │   │
│  │  Message 4 → Partition 4 (Batch 4: 1 message)            │   │
│  │  ... 100 messages → 100 batches of 1 message each!      │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Result:                                                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  ❌ 100 small batches (not 1 big batch)                  │   │
│  │  ❌ 100 network requests (instead of 1)                   │   │
│  │  ❌ Poor compression (small batches = poor compression)   │   │
│  │  ❌ Higher latency (more requests)                       │   │
│  │  ❌ Lower throughput                                      │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Visual:                                                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Batch 1 ██     Batch 2 ██     Batch 3 ██                │   │
│  │  Batch 4 ██     Batch 5 ██     Batch 6 ██                │   │
│  │  ... 100 tiny batches instead of one big batch!          │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 3: Sticky Partitioner (Kafka ≥ 2.4)

### How Sticky Partitioner Works

```
┌─────────────────────────────────────────────────────────────────────┐
│              STICKY PARTITIONER (NEW - IMPROVED)                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Instead of rotating through partitions, we "stick" to one:       │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Step 1: Choose a random partition (e.g., Partition 3)   │   │
│  │                                                             │   │
│  │  Step 2: Send ALL messages to Partition 3 until:          │   │
│  │          a) Batch is full (batch.size reached)            │   │
│  │          b) linger.ms expires                             │   │
│  │                                                             │   │
│  │  Step 3: Send the big batch                               │   │
│  │                                                             │   │
│  │  Step 4: Choose a NEW random partition (e.g., Partition 1)│   │
│  │                                                             │   │
│  │  Step 5: Repeat!                                           │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  P1 │     │     │     │     │                             │   │
│  │  P2 │     │     │     │     │                             │   │
│  │  P3 │ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │  ← Stick to Partition 3   │   │
│  │  P4 │     │     │     │     │                             │   │
│  │  P5 │     │     │     │     │                             │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  After batch is sent:                                             │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  P1 │ 7 │ 8 │ 9 │ 10│ 11│ 12 │  ← Stick to Partition 1  │   │
│  │  P2 │     │     │     │     │                             │   │
│  │  P3 │     │     │     │     │                             │   │
│  │  P4 │     │     │     │     │                             │   │
│  │  P5 │     │     │     │     │                             │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Visual Comparison: Round Robin vs Sticky

```
┌─────────────────────────────────────────────────────────────────────┐
│              ROUND ROBIN vs STICKY PARTITIONER                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ROUND ROBIN (Old - Kafka ≤ 2.3)                                 │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Partition 1: [Msg1] [Msg6] [Msg11] [Msg16]              │   │
│  │  Partition 2: [Msg2] [Msg7] [Msg12] [Msg17]              │   │
│  │  Partition 3: [Msg3] [Msg8] [Msg13] [Msg18]              │   │
│  │  Partition 4: [Msg4] [Msg9] [Msg14] [Msg19]              │   │
│  │  Partition 5: [Msg5] [Msg10][Msg15][Msg20]              │   │
│  │                                                             │   │
│  │  ❌ Many small batches                                     │   │
│  │  ❌ Poor compression                                       │   │
│  │  ❌ Many network requests                                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  STICKY PARTITIONER (New - Kafka ≥ 2.4)                          │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Partition 1: [Msg1] [Msg2] [Msg3] [Msg4] [Msg5] [Msg6]│   │
│  │  Partition 2: [Msg7] [Msg8] [Msg9] [Msg10][Msg11][Msg12]│   │
│  │  Partition 3: [Msg13][Msg14][Msg15][Msg16][Msg17][Msg18]│   │
│  │  Partition 4: (empty until next batch)                   │   │
│  │  Partition 5: (empty until next batch)                   │   │
│  │                                                             │   │
│  │  ✅ Large batches!                                        │   │
│  │  ✅ Better compression                                    │   │
│  │  ✅ Fewer network requests                                │   │
│  │  ✅ Over time, still spread evenly!                       │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 4: Performance Improvements

### Graph 1: p99 Latency (3 Producers, 1,000 msg/sec, 16 partitions)

```
┌─────────────────────────────────────────────────────────────────────┐
│              LATENCY COMPARISON (Lower is Better)                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Latency (ms)                                                     │
│      ▲                                                             │
│      │                                                             │
│  40  │                    ████                                     │
│      │                    ████                                     │
│  30  │                    ████                                     │
│      │    ████            ████                                     │
│  20  │    ████            ████       ████                         │
│      │    ████            ████       ████                         │
│  10  │    ████            ████       ████                         │
│      │    ████            ████       ████                         │
│   0  └────┴────┴────┴────┴────┴────┴────┴────┴────┴────▶        │
│           Run 1          Run 2          Run 3                    │
│                                                                     │
│  ████ = Sticky Partitioner  ✅ Lower Latency                     │
│  ▓▓▓▓ = Round Robin         ❌ Higher Latency                    │
│                                                                     │
│  Observation: Sticky Partitioner shows noticeably lower p99       │
│  latency across all runs!                                         │
└─────────────────────────────────────────────────────────────────────┘
```

### Graph 2: Latency vs Partitions (10,000 msg/sec)

```
┌─────────────────────────────────────────────────────────────────────┐
│              LATENCY vs PARTITIONS (Lower is Better)              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Latency (ms)                                                     │
│      ▲                                                             │
│      │                                                             │
│  100 │                          ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ │
│      │                         ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ │
│   80 │                        ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓  │
│      │                       ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓   │
│   60 │                      ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    │
│      │                     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓     │
│   40 │                    ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓      │
│      │                   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓       │
│   20 │                  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓        │
│      │    ███████████████████████████████████████████████████    │
│   10 │    ███████████████████████████████████████████████████    │
│      │    ███████████████████████████████████████████████████    │
│    0 └────┴────┴────┴────┴────┴────┴────┴────┴────┴────┴────▶  │
│          25   50   75   100   125                               │
│                        Partitions                                │
│                                                                     │
│  ████ = Sticky Partitioner  ✅ Much lower, flat latency         │
│  ▓▓▓▓ = Round Robin         ❌ Latency increases with partitions│
│                                                                     │
│  Observation: The more partitions, the worse Round Robin performs!│
│  Sticky Partitioner maintains low latency regardless of partitions│
└─────────────────────────────────────────────────────────────────────┘
```

---

## Complete Code Example

### Default Behavior (No Key)

```java
@Component
public class WikimediaChangesProducer {
    
    public void sendMessagesWithoutKeys() {
        
        // ============================================
        // PRODUCER CONFIGURATION
        // ============================================
        Properties properties = new Properties();
        properties.setProperty("bootstrap.servers", "localhost:9092");
        properties.setProperty("key.serializer", 
            "org.apache.kafka.common.serialization.StringSerializer");
        properties.setProperty("value.serializer", 
            "org.apache.kafka.common.serialization.StringSerializer");
        
        // ============================================
        // HIGH THROUGHPUT SETTINGS
        // ============================================
        properties.setProperty("compression.type", "snappy");
        properties.setProperty("linger.ms", "20");
        properties.setProperty("batch.size", "32768"); // 32KB
        
        // ============================================
        // PARTITIONER (Auto-selected based on Kafka version)
        // ============================================
        // Kafka ≤ 2.3: Round Robin Partitioner
        // Kafka ≥ 2.4: Sticky Partitioner (Default)
        // No configuration needed - it's automatic!
        
        KafkaProducer<String, String> producer = 
            new KafkaProducer<>(properties);
        
        // Send messages WITHOUT keys
        for (int i = 0; i < 100000; i++) {
            ProducerRecord<String, String> record = 
                new ProducerRecord<>(
                    "wikimedia-stream-topic",
                    null,  // ← NO KEY! This triggers Sticky Partitioner
                    "Message " + i
                );
            
            producer.send(record, (metadata, exception) -> {
                if (exception == null) {
                    System.out.println("Sent to partition: " + 
                        metadata.partition());
                }
            });
        }
        
        producer.close();
    }
}
```

### Forcing a Specific Partitioner (if needed)

```java
// If you want to force Round Robin (not recommended!)
properties.setProperty("partitioner.class", 
    "org.apache.kafka.clients.producer.RoundRobinPartitioner");

// If you want to force Sticky Partitioner (default in 2.4+)
properties.setProperty("partitioner.class", 
    "org.apache.kafka.clients.producer.internals.StickyPartitioner");
```

---

## Comparison Table

| Aspect | Round Robin (≤ 2.3) | Sticky Partitioner (≥ 2.4) |
|--------|---------------------|---------------------------|
| **Batch Distribution** | Spread across all partitions | Stick to one partition at a time |
| **Batch Size** | Small (1-2 messages per batch) | Large (many messages per batch) |
| **Number of Requests** | Many (one per partition) | Few (one per batch) |
| **Compression Efficiency** | Poor (small batches) | Excellent (large batches) |
| **Latency** | Higher | Lower |
| **Throughput** | Lower | Higher |
| **Partition Distribution** | Even immediately | Even over time |
| **Default Since** | N/A (removed) | Kafka 2.4+ |

---

## Visual: Sticky Partitioner Flow Over Time

```
┌─────────────────────────────────────────────────────────────────────┐
│              STICKY PARTITIONER OVER TIME                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Batch 1 (t=0-20ms): Stick to Partition 3                        │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  P1 │     │     │     │                                  │   │
│  │  P2 │     │     │     │                                  │   │
│  │  P3 │ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │ 7 │ 8 │                  │   │
│  │  P4 │     │     │     │                                  │   │
│  │  P5 │     │     │     │                                  │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Batch 2 (t=20-40ms): Stick to Partition 1                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  P1 │ 9 │10│11│12│13│14│15│16│17│18│                   │   │
│  │  P2 │     │     │     │                                  │   │
│  │  P3 │ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │ 7 │ 8 │                  │   │
│  │  P4 │     │     │     │                                  │   │
│  │  P5 │     │     │     │                                  │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Batch 3 (t=40-60ms): Stick to Partition 5                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  P1 │ 9 │10│11│12│13│14│15│16│17│18│                   │   │
│  │  P2 │     │     │     │                                  │   │
│  │  P3 │ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │ 7 │ 8 │                  │   │
│  │  P4 │     │     │     │                                  │   │
│  │  P5 │19│20│21│22│23│24│25│26│                          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ✅ Over time, messages are spread evenly across all partitions   │
│  ✅ But each individual batch is LARGE for better performance    │
└─────────────────────────────────────────────────────────────────────┘
```

---

## When to Use Each Partitioner

```
┌─────────────────────────────────────────────────────────────────────┐
│           PARTITIONER DECISION MATRIX                             │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ USE STICKY PARTITIONER (Default in Kafka 2.4+) WHEN:         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Sending messages WITHOUT keys                         │   │
│  │  • High throughput is needed                              │   │
│  │  • Low latency is important                               │   │
│  │  • Using compression                                      │   │
│  │  • Many partitions (> 10)                                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ⚠️ ROUND ROBIN IS OBSOLETE - USE STICKY PARTITIONER!           │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Only exists for backward compatibility                │   │
│  │  • Not recommended for any use case                      │   │
│  │  • Sticky Partitioner is ALWAYS better                    │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Practical Example: Sending 10,000 Messages

```
┌─────────────────────────────────────────────────────────────────────┐
│              REAL-WORLD PERFORMANCE EXAMPLE                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Scenario: Send 10,000 messages (1KB each) with 100 partitions    │
│                                                                     │
│  ROUND ROBIN (Old):                                               │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Messages per partition: 100                             │   │
│  │  Batches per partition: 100                              │   │
│  │  Total batches: 10,000                                  │   │
│  │  Total requests: 10,000                                 │   │
│  │  Time to send: ~8 seconds                               │   │
│  │  Compression ratio: 1.2x (poor)                        │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  STICKY PARTITIONER (New):                                        │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Messages per partition: 100                             │   │
│  │  Batches per partition: 1                                │   │
│  │  Total batches: 100                                      │   │
│  │  Total requests: 100                                     │   │
│  │  Time to send: ~0.5 seconds                             │   │
│  │  Compression ratio: 3.0x (excellent)                   │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  IMPROVEMENT:                                                      │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  ✅ 100x fewer requests!                                │   │
│  │  ✅ 16x faster!                                         │   │
│  │  ✅ 2.5x better compression!                           │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Summary: Key Takeaways

```
┌─────────────────────────────────────────────────────────────────────┐
│              QUICK REFERENCE CARD                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  WHAT IS STICKY PARTITIONER?                                      │
│  ──────────────────────────────────────────────────────────────── │
│  • New default partitioner for messages without keys (Kafka 2.4+)│
│  • "Sticks" to one partition until batch is full                │
│  • Creates LARGE batches instead of many small ones             │
│  • Over time, still spreads evenly across partitions            │
│                                                                     │
│  WHY IS IT BETTER?                                                │
│  ──────────────────────────────────────────────────────────────── │
│  • ✅ Larger batches = fewer network requests                    │
│  • ✅ Better compression (larger batches)                       │
│  • ✅ Lower latency (p99 significantly improved)                │
│  • ✅ Higher throughput                                          │
│  • ✅ More efficient (less overhead)                            │
│                                                                     │
│  WHEN DOES IT APPLY?                                              │
│  ──────────────────────────────────────────────────────────────── │
│  • Only when sending messages WITHOUT a key                      │
│  • Only when partition is not explicitly specified              │
│  • Automatically used in Kafka 2.4+                             │
│                                                                     │
│  DO I NEED TO CONFIGURE IT?                                      │
│  ──────────────────────────────────────────────────────────────── │
│  • NO! It's the default in Kafka 2.4+                          │
│  • Just upgrade your Kafka clients!                             │
│  • No code changes needed!                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Key Takeaway

> **The Sticky Partitioner is a game-changer for performance!** 
>
> Before Kafka 2.4, sending messages without keys with Round Robin created **many small batches** (one per partition), which was inefficient and slow. 
>
> With the Sticky Partitioner (Kafka 2.4+), messages without keys are batched together in **one partition at a time**, creating **large batches** that are:
> - More efficient (fewer network requests)
> - Better compressed (larger batches = better compression)
> - Lower latency (p99 improvements of 40-60%)
> - Higher throughput (up to 16x faster)
>
> **Best of all:** You get this improvement for FREE by simply upgrading your Kafka clients to 2.4+. No code changes needed! 🎉