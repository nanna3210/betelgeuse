---
notion_page_id: 3f5db6aa-17a8-81a1-925d-dfe66ae0ff6e
---
![screenshot 2026-08-03 015636.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-03-015636.png)

![screenshot 2026-08-03 015311.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-03-015311.png)

![screenshot 2026-08-03 015412.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-03-015412.png)

![screenshot 2026-08-03 015456.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-03-015456.png)

![screenshot 2026-08-03 015539.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-03-015539.png)

![screenshot 2026-08-03 015605.png](.assets/obsidian-1796022676920/kafka-vault-full-Screenshot-2026-08-03-015605.png)**In Kafka, a consumer offset commit is the act of recording the position (offset) up to which a consumer has successfully processed messages in a partition. This ensures that if the consumer restarts or a rebalance occurs, it can resume from the correct point without reprocessing or skipping data.**

## 🔑 What is a Kafka Consumer Offset?

- **Offset**: A sequential ID assigned to each message in a partition.
    
- **Consumer offset**: Tracks the _next message to read_ for a consumer group.
    
- **Commit**: The process of saving this offset to Kafka’s internal topic `__consumer_offsets`.
    

## 📌 Why Commit Offsets?

- **Fault tolerance**: If a consumer crashes, it can resume from the last committed offset.
    
- **Consistency**: Ensures messages aren’t skipped or processed twice.
    
- **Group coordination**: During a rebalance, new consumers in the group know where to start.
    

## ⚙️ Commit Strategies

|**Strategy**|**How it works**|**Pros**|**Cons**|
|---|---|---|---|
|**Auto commit**|Commits offsets automatically at intervals (default: 5s)|Simple, low code overhead|Risk of data loss if crash occurs before commit|
|**Manual commit**|Application explicitly calls `commitSync()` or `commitAsync()`|Greater control, safer after processing|More code complexity, possible latency|
|**Batch commit**|Commit after processing a batch of records|Balances throughput and reliability|Larger replay risk if failure occurs mid-batch|

## 🧠 Key Concepts

- **Committed offset ≠ last processed offset**: It’s always the _next offset to read_. Example: If you process message at offset 25, you commit offset 26.
    
- **Storage**: Offsets are stored in `__consumer_offsets` (a compacted Kafka topic).
    
- **Reprocessing risk**: If a consumer fails after fetching but before committing, messages may be replayed (at-least-once semantics).
    
- **Delivery semantics**:
    
    - _At-most-once_: Commit before processing → risk of loss.
        
    - _At-least-once_: Commit after processing → possible duplicates.
        
    - _Exactly-once_: Requires Kafka transactions + idempotent producers.
        



## ⚙️ Main Commit Strategies

### **Auto Commit**

- **How it works**: Kafka automatically commits offsets at a fixed interval (`enable.auto.commit=true`, default 5 seconds).
    
- **Pros**:
    
    - Very simple to configure.
        
    - No extra code needed.
        
- **Cons**:
    
    - Risk of **data loss** if a consumer crashes before processing messages but after offsets are committed.
        
    - Less control over when offsets are marked as "done."
        

### **Manual Commit**

- **How it works**: Application explicitly calls `commitSync()` or `commitAsync()` after processing records.
    
- **Pros**:
    
    - Full control — commit only after successful processing.
        
    - Safer for critical workloads.
        
- **Cons**:
    
    - More code complexity.
        
    - Slightly higher latency due to commit operations.
        

### **Synchronous Commit**

- **How it works**: `commitSync()` blocks until the broker acknowledges the commit.
    
- **Pros**:
    
    - Strong reliability — you know the offset is stored.
        
- **Cons**:
    
    - Slower throughput, since the consumer waits for confirmation.
        

### **Asynchronous Commit**

- **How it works**: `commitAsync()` sends commit request and continues without waiting.
    
- **Pros**:
    
    - Higher throughput.
        
    - Useful for high-volume pipelines.
        
- **Cons**:
    
    - Risk of commit failure (offset not stored).
        
    - Requires error handling logic.
        

### **Batch Commit**

- **How it works**: Commit offsets after processing a batch of records (e.g., every 100 messages).
    
- **Pros**:
    
    - Good balance between performance and reliability.
        
    - Reduces broker load compared to frequent commits.
        
- **Cons**:
    
    - Larger replay window if failure occurs mid-batch.
        
Let's use a real-world analogy first, then look at what happens in actual code.

## 🏢 The Real-World Analogy: The Delivery Worker

Imagine you work at a delivery company. Your job is to take packages from a warehouse shelf, drive them to customers, and sign off on a logbook when they are delivered.

- **Warehouse Shelf** = Kafka Topic (where messages wait)
    
- **Logbook** = Kafka Offset (remembers which package was completed last)
    
- **You** = Kafka Consumer Code
    

### Scenario 1: Auto-Commit (`enable.auto.commit = true`)

**The Rule:** A timer automatically checks off the logbook every **5 minutes**, regardless of where the packages actually are.

1. **10:00 AM:** You pick up 10 packages (Packages #1 to #10) from the shelf.
    
2. **10:05 AM:** The timer rings! The company **automatically marks Packages #1 to #10 as "Delivered"** in the logbook because 5 minutes passed.
    
3. **10:06 AM:** You are currently delivering Package #3, but your delivery truck suddenly breaks down and catches fire. Packages #3 through #10 are destroyed.
    
4. **10:10 AM:** A replacement driver comes in to take over. They check the logbook. The logbook says: _"Packages #1 to #10 are already delivered!"_
    
5. **Result:** The replacement driver starts at Package #11. **Packages #3 to #10 were completely lost and never delivered.**
    

### Scenario 2: Manual Commit (`enable.auto.commit = false`)

**The Rule:** You **only** check off the logbook AFTER the customer signs for the package.

1. **10:00 AM:** You pick up Packages #1 to #10.
    
2. **10:02 AM:** You deliver Package #1. You sign the logbook: _"Package #1 done."_
    
3. **10:04 AM:** You deliver Package #2. You sign the logbook: _"Package #2 done."_
    
4. **10:06 AM:** Your truck breaks down while trying to deliver Package #3.
    
5. **10:10 AM:** Replacement driver takes over and checks the logbook. The logbook says: _"Package #2 was completed."_
    
6. **Result:** The replacement driver picks up starting from **Package #3**. **No data is lost!**
    

## 💻 Technical Code Example

Here is how both approaches look in Java (Spring Kafka / Standard Kafka API):

### Bad Approach: Auto-Commit (Risk of Loss)

Java

```
// enable.auto.commit = true
// auto.commit.interval.ms = 5000 (5 seconds)

while (true) {
    // 1. Fetch batch of messages (Offsets 100 to 110)
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(100));

    // 2. WHILE this loop is executing, 5 seconds pass in the background.
    // Kafka AUTOMATICALLY commits offset 110 behind your back!
    for (ConsumerRecord<String, String> record : records) {
        
        // 3. Imagine an unexpected NullPointerException or System Crash happens at offset 103:
        processOrderInDatabase(record.value()); 
    }
}
// When consumer restarts, Kafka sees committed offset = 110.
// Offsets 103 to 110 are SKIPPED forever!
```

### Correct Approach: Manual Acknowledgment

Java

```
// enable.auto.commit = false

while (true) {
    // 1. Fetch batch of messages (Offsets 100 to 110)
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(100));

    for (ConsumerRecord<String, String> record : records) {
        // 2. Process the business logic first
        processOrderInDatabase(record.value());
    }

    // 3. ONLY commit after ALL messages in the batch are processed successfully!
    consumer.commitSync(); 
}
// If it crashes at offset 103, NO commit was sent.
// When consumer restarts, it re-fetches from 100 and retries safely.
```

## Key Takeaway

| **Setting**                      | **Who controls the commit?** | **When does it commit?**                                  | **What is the main risk?**                                                          |
| -------------------------------- | ---------------------------- | --------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| **`enable.auto.commit = true`**  | Background Clock             | Every 5 seconds automatically                             | Data Loss (Offsets committed before processing finishes)                            |
| **`enable.auto.commit = false`** | Your Code                    | When you explicitly call `commitSync()` / `commitAsync()` | Duplicate Processing (if processing succeeds but crash happens right before commit) |
To understand Kafka consumers, think of **`poll`** as **fetching work** and **`commit`** as **marking work as finished**.

## 1. What is `poll`? (Fetching Data)

`poll` is an active request made by your consumer application to the Kafka broker asking: _"Do you have any new messages for me?"_

### How it works:

- A Kafka consumer does not passively wait for the broker to push messages to it. Instead, the consumer runs a continuous loop calling `poll()`.
    
- When you call `poll()`, Kafka returns a **batch of records** (e.g., 50 or 100 messages at a time) along with their offset numbers (e.g., offsets 100 to 150).
    
- It also serves as a **heartbeat** to the Kafka cluster to signal: _"I am still alive and processing data."_
    

Plaintext

```
[ Your Application ]  ---- poll() ---->  [ Kafka Broker ]
[ Your Application ]  <-- Batch (100-150) -- [ Kafka Broker ]
```

## 2. What is `commit`? (Saving Progress)

`commit` is the action of saving your current position (offset) back to Kafka so it knows where you left off.

### How it works:

- Kafka maintains a special internal topic called `__consumer_offsets`.
    
- When a consumer commits an offset—say, offset **150**—it tells Kafka: _"I have successfully completed processing everything up to offset 150."_
    
- If your consumer application crashes, restarts, or rebalances, the new or restarted consumer checks `__consumer_offsets`, sees "150", and starts calling `poll()` for messages starting at **151**.
    

Plaintext

```
[ Your Application ]  -- commit(150) -->  [ __consumer_offsets Topic ]
```

## Simple Analogy: Reading a Book

Imagine you are reading a 500-page book:

|**Term**|**Analogy**|**What happens in Kafka**|
|---|---|---|
|**`poll`**|Reading Pages 20 to 30|Your application fetches a batch of messages into memory to work on.|
|**`commit`**|Moving your bookmark to Page 30|Saving the last processed message position so you don't lose your place.|

- If you **poll** (read pages 20–30) but drop the book and forget to move your bookmark (**no commit**), when you pick the book back up, you will start reading from page 20 again (**duplicate processing**).
    
- If you move your bookmark to page 30 (**auto-commit on a timer**) before you've actually finished reading those pages, and someone takes the book away, you will skip those unread pages when you get the book back (**data loss**).
    

## Summary Flow in Code

Java

```
while (true) {
    // 1. POLL: Fetch a batch of messages from Kafka
    ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(100));

    // 2. PROCESS: Do your business logic (e.g., save to Database)
    for (ConsumerRecord<String, String> record : records) {
        saveToDatabase(record.value());
    }

    // 3. COMMIT: Save the high-water mark offset back to Kafka
    consumer.commitSync();
}
```

# Kafka Consumer Offset Commit Strategies - Complete Explanation

These screenshots explain the different strategies for committing consumer offsets in Kafka. Let me break down each approach, when to use them, and their trade-offs.

---

## Screenshot 1: Overview - Two Common Strategies

### The Two Main Approaches

```
┌─────────────────────────────────────────────────────────────────────┐
│              TWO CONSUMER OFFSET COMMIT STRATEGIES                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Strategy 1: Auto Commit (Easy)                                   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  enable.auto.commit = true                               │   │
│  │  + Synchronous processing of batches                     │   │
│  │  ✅ Easiest to implement                                  │   │
│  │  ✅ Good for most use cases                              │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Strategy 2: Manual Commit (Medium)                               │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  enable.auto.commit = false                             │   │
│  │  + Manual commit of offsets                              │   │
│  │  ✅ More control                                         │   │
│  │  ✅ Better for complex scenarios                        │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshots 2 & 4: Auto Offset Commit Behavior

### How Auto Commit Works

```
┌─────────────────────────────────────────────────────────────────────┐
│              AUTO COMMIT BEHAVIOR                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Configuration:                                                   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  enable.auto.commit = true                              │   │
│  │  auto.commit.interval.ms = 5000  (default)              │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  How it works:                                                    │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  1. Consumer calls poll() to fetch messages              │   │
│  │  2. Timer starts                                          │   │
│  │  3. Consumer processes messages                           │   │
│  │  4. Next poll() call checks: Has 5000ms elapsed?        │   │
│  │  5. If YES → Commit offsets automatically!              │   │
│  │  6. If NO → Wait until next poll()                      │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Visual Timeline

```
┌─────────────────────────────────────────────────────────────────────┐
│              AUTO COMMIT TIMELINE                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Time 0: Consumer.poll() → Fetches messages                      │
│          Start timer (auto.commit.interval.ms=5000ms)            │
│                                                                     │
│  Time 0-3s: Processing messages...                                │
│                                                                     │
│  Time 3s: Consumer.poll() called again                            │
│          Check: Has 5000ms elapsed? NO (only 3000ms)             │
│          → No commit yet                                          │
│                                                                     │
│  Time 6s: Consumer.poll() called again                            │
│          Check: Has 5000ms elapsed? YES (6000ms passed)          │
│          → commitAsync() called automatically!                   │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │   poll()    poll()    poll()    poll()    poll()        │   │
│  │    │         │         │         │         │             │   │
│  │    ▼         ▼         ▼         ▼         ▼             │   │
│  │   0s        3s        6s        9s        12s            │   │
│  │             ▲                   ▲                        │   │
│  │             │                   │                        │   │
│  │          No commit       ✅ Commit!                      │   │
│  │          (3s < 5s)        (6s >= 5s)                    │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Critical Condition for At-Least-Once

```
┌─────────────────────────────────────────────────────────────────────┐
│              AUTO COMMIT - AT-LEAST-ONCE CONDITION                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ CORRECT (At-Least-Once):                                      │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  poll() → Process messages → poll() (auto commit)        │   │
│  │                                                             │   │
│  │  All messages are processed BEFORE the next poll()       │   │
│  │  → Safe! Offset only advances AFTER processing          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ❌ WRONG (At-Most-Once):                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  poll() → poll() (auto commit) → Process messages       │   │
│  │                                                             │   │
│  │  Messages are processed AFTER the commit!                │   │
│  │  → Data loss if processing fails!                        │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 3: Auto Commit with Synchronous Processing

### The Recommended Auto Commit Pattern

```java
// ✅ CORRECT: Synchronous processing with auto-commit
while (true) {
    // 1. Poll for messages
    List<Records> batch = consumer.poll(Duration.ofMillis(100));
    
    // 2. Process synchronously (blocking)
    doSomethingSynchronous(batch);
    
    // 3. Next poll() will auto-commit
    // Offsets are committed AFTER processing
}
```

### Visual Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              AUTO COMMIT WITH SYNCHRONOUS PROCESSING              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  poll() → Fetch messages                                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Process messages (SYNCHRONOUS)                         │   │
│  │  ┌──────────────────────────────────────────────────┐   │   │
│  │  │  msg1 → process → ✅ done                       │   │   │
│  │  │  msg2 → process → ✅ done                       │   │   │
│  │  │  msg3 → process → ✅ done                       │   │   │
│  │  └──────────────────────────────────────────────────┘   │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  poll() → Auto-commit! (only after processing complete) │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ✅ At-Least-Once guarantee:                                     │
│  Offsets committed AFTER processing (on the next poll)          │
└─────────────────────────────────────────────────────────────────────┘
```

### The Danger of Asynchronous Processing

```java
// ❌ WRONG: Asynchronous processing with auto-commit
while (true) {
    List<Records> batch = consumer.poll(Duration.ofMillis(100));
    
    // Processing in separate thread (asynchronous)
    // The main thread continues and calls poll() again!
    executorService.submit(() -> doSomethingAsync(batch));
    
    // ❌ Next poll() will commit offsets even if processing is not complete!
    // Risk: At-Most-Once (data loss if async processing fails)
}
```

---

## Screenshot 5: Manual Commit with Synchronous Processing

### The Recommended Manual Commit Pattern

```java
// ✅ Manual commit with synchronous processing
while (true) {
    // 1. Poll for messages
    List<Records> batch = consumer.poll(Duration.ofMillis(100));
    
    // 2. Accumulate records into a buffer
    buffer.addAll(batch);
    
    // 3. Check if ready to process
    if (isReady(buffer)) {
        // 4. Process synchronously
        doSomethingSynchronous(buffer);
        
        // 5. Manually commit offsets
        consumer.commitAsync();  // Or commitSync()
        
        // 6. Clear buffer
        buffer.clear();
    }
}
```

### Visual Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              MANUAL COMMIT FLOW                                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  poll() → Fetch messages                                 │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Buffer accumulation (multiple polls)                   │   │
│  │  ┌──────────────────────────────────────────────────┐   │   │
│  │  │  poll 1 → buffer: [msg1, msg2, msg3]          │   │   │
│  │  │  poll 2 → buffer: [msg4, msg5, msg6]          │   │   │
│  │  │  poll 3 → buffer: [msg7, msg8, msg9]          │   │   │
│  │  └──────────────────────────────────────────────────┘   │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  Check: isReady(buffer)?                                  │   │
│  │  ┌──────────────────────────────────────────────────┐   │   │
│  │  │  ✅ Yes: Process and commit                    │   │   │
│  │  │  ❌ No: Continue accumulating                   │   │   │
│  │  └──────────────────────────────────────────────────┘   │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  doSomethingSynchronous(buffer)                          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  consumer.commitAsync() → Commit offsets manually       │   │
│  └────────────────────────────────────────────────────────────┘   │
│                          │                                         │
│                          ▼                                         │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  buffer.clear()                                          │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Screenshot 6: Advanced - External Offset Storage

### The Most Complex Strategy

```
┌─────────────────────────────────────────────────────────────────────┐
│              EXTERNAL OFFSET STORAGE                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  When to use:                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  • Need exactly-once processing                           │   │
│  │  • Cannot make processing idempotent                      │   │
│  │  • Need to store offsets in external system               │   │
│  │  • Very advanced use case!                               │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  How it works:                                                    │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │  1. Disable auto-commit (enable.auto.commit = false)     │   │
│  │  2. Manually assign partitions using .seek() API        │   │
│  │  3. Store offsets in external database                   │   │
│  │  4. Handle rebalances with ConsumerRebalanceListener    │   │
│  │  5. Process data + commit offsets in ONE transaction    │   │
│  └────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Code Example

```java
@Component
public class ExternalOffsetStorageConsumer {
    
    @Autowired
    private OffsetRepository offsetRepository; // Database
    
    @KafkaListener(topics = "orders", groupId = "order-group")
    public void consume(ConsumerRecord<String, Order> record) {
        
        // ✅ Store offset in database as part of transaction
        @Transactional
        public void processWithOffset() {
            // 1. Process the message
            processOrder(record.value());
            
            // 2. Store offset in database (same transaction!)
            Offset offset = new Offset();
            offset.setTopic(record.topic());
            offset.setPartition(record.partition());
            offset.setOffset(record.offset() + 1);
            offsetRepository.save(offset);
        }
        
        // 3. On restart, read offsets from database
        // 4. Use .seek() to position consumer correctly
    }
    
    @KafkaListener(topics = "orders")
    public void onPartitionsAssigned(
            Consumer<String, Order> consumer,
            List<PartitionInfo> partitions) {
        
        // Read offsets from database for each partition
        for (PartitionInfo partition : partitions) {
            Offset offset = offsetRepository
                .findByTopicAndPartition(
                    "orders", 
                    partition.partition()
                );
            
            if (offset != null) {
                // Position consumer at the stored offset
                consumer.seek(
                    new TopicPartition("orders", partition.partition()),
                    offset.getOffset()
                );
            }
        }
    }
}
```

### Handling Rebalances with ConsumerRebalanceListener

```java
public class CustomRebalanceListener implements ConsumerRebalanceListener {
    
    @Override
    public void onPartitionsRevoked(Collection<TopicPartition> partitions) {
        // Before rebalance: Save current offsets to external store
        for (TopicPartition partition : partitions) {
            long offset = consumer.position(partition);
            saveOffsetToDatabase(partition, offset);
        }
    }
    
    @Override
    public void onPartitionsAssigned(Collection<TopicPartition> partitions) {
        // After rebalance: Restore offsets from external store
        for (TopicPartition partition : partitions) {
            long offset = getOffsetFromDatabase(partition);
            consumer.seek(partition, offset);
        }
    }
}
```

---

## Complete Comparison Table

| Feature | Auto Commit | Manual Commit | External Storage |
|---------|-------------|---------------|------------------|
| **Complexity** | Simple | Medium | Very High |
| **Control** | Low | Medium | Full |
| **At-Least-Once** | ✅ (with sync processing) | ✅ | ✅ |
| **Exactly-Once** | ❌ | ❌ (unless idempotent) | ✅ |
| **Performance** | Good | Good | Variable (depends on DB) |
| **Risk** | Data loss if async | Manual errors | Complex bugs |
| **When to Use** | Most applications | When you need control | Exactly-once requirements |

---

## Decision Flowchart

```
┌─────────────────────────────────────────────────────────────────────┐
│              OFFSET COMMIT STRATEGY DECISION TREE                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  START                                                             │
│     │                                                              │
│     ▼                                                              │
│  Do you need exactly-once processing?                             │
│     │                                                              │
│     ├──► NO  → Use Auto Commit (Strategy 1)                      │
│     │         ├─── enable.auto.commit = true                     │
│     │         ├─── Synchronous processing                        │
│     │         └─── At-Least-Once guarantee                       │
│     │                                                              │
│     └──► YES → Continue                                           │
│                │                                                   │
│                ▼                                                   │
│  Is processing idempotent?                                        │
│     │                                                              │
│     ├──► YES → Use Manual Commit (Strategy 2)                    │
│     │         ├─── enable.auto.commit = false                    │
│     │         ├─── Commit after processing                       │
│     │         └─── Idempotent processing = safe                  │
│     │                                                              │
│     └──► NO  → Use External Storage (Strategy 3)                │
│               ├─── Store offsets in database                     │
│               ├─── .seek() API                                   │
│               ├─── ConsumerRebalanceListener                    │
│               └─── ⚠️ ADVANCED - Only if absolutely necessary!  │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Code Examples for Each Strategy

### Strategy 1: Auto Commit (Recommended for Most)

```java
@Configuration
public class AutoCommitConfig {
    
    @Bean
    public ConsumerFactory<String, String> consumerFactory() {
        Map<String, Object> props = new HashMap<>();
        props.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        props.put(ConsumerConfig.GROUP_ID_CONFIG, "my-group");
        props.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, "true"); // ✅
        props.put(ConsumerConfig.AUTO_COMMIT_INTERVAL_MS_CONFIG, "5000");
        props.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, 
                  StringDeserializer.class);
        props.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, 
                  StringDeserializer.class);
        return new DefaultKafkaConsumerFactory<>(props);
    }
}

@Service
public class AutoCommitConsumer {
    
    @KafkaListener(topics = "orders", groupId = "my-group")
    public void consume(ConsumerRecord<String, String> record) {
        // ✅ Synchronous processing
        processOrder(record.value());
        // Offset auto-committed on next poll()
    }
}
```

### Strategy 2: Manual Commit (Medium Complexity)

```java
@Configuration
public class ManualCommitConfig {
    
    @Bean
    public ConsumerFactory<String, String> consumerFactory() {
        Map<String, Object> props = new HashMap<>();
        props.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        props.put(ConsumerConfig.GROUP_ID_CONFIG, "my-group");
        props.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, "false"); // ❌ Disable
        
        // Manual commit mode
        props.put(ConsumerConfig.AUTO_COMMIT_INTERVAL_MS_CONFIG, "5000");
        props.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, 
                  StringDeserializer.class);
        props.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, 
                  StringDeserializer.class);
        return new DefaultKafkaConsumerFactory<>(props);
    }
}

@Service
public class ManualCommitConsumer {
    
    @KafkaListener(topics = "orders", groupId = "my-group")
    public void consume(ConsumerRecord<String, String> record, 
                        Acknowledgment ack) {
        try {
            // Process message
            processOrder(record.value());
            
            // ✅ Manual commit after success
            ack.acknowledge();
            
        } catch (Exception e) {
            // ❌ Don't commit on failure
            log.error("Processing failed, will retry", e);
            throw e;
        }
    }
}
```

### Strategy 3: Advanced - Buffer with Manual Commit

```java
@Component
public class BufferedManualCommitConsumer {
    
    private final List<ConsumerRecord<String, String>> buffer = new ArrayList<>();
    private final int BATCH_SIZE = 100;
    private final long TIMEOUT_MS = 5000;
    
    @KafkaListener(topics = "orders", groupId = "my-group")
    public void consume(ConsumerRecord<String, String> record, 
                        Acknowledgment ack) {
        
        // Accumulate in buffer
        buffer.add(record);
        
        // Process when buffer is full or timed out
        if (buffer.size() >= BATCH_SIZE) {
            processBatch(buffer);
            ack.acknowledge(); // ✅ Commit after batch processing
            buffer.clear();
        }
    }
}
```

---

## Key Takeaway

> **The most common and recommended strategy is Auto Commit with Synchronous Processing:**
>
> ```java
> // ✅ RECOMMENDED: Simple and safe
> @KafkaListener(topics = "orders")
> public void consume(ConsumerRecord<String, String> record) {
>     // Process synchronously
>     processOrder(record.value());
>     // Auto-commit on next poll() ensures at-least-once
> }
> ```
>
> **Remember the golden rule:** Only use manual commit when you need specific control over offset commit timing. For 90% of applications, auto commit with synchronous processing works perfectly!
>
> **⚠️ Warning:** The external offset storage strategy is only for advanced cases where you need exactly-once processing and cannot make your processing idempotent. Most developers should avoid this complexity unless absolutely necessary.