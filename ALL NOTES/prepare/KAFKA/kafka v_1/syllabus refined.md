---
notion_page_id: 3f5db6aa-17a8-81b8-ac7f-f0c16a0ca908
---
Perfect—this is the right ask. I’ll give you a **complete, no-gap Kafka syllabus** tailored for a **Spring Boot developer**, including **every important topic** (even the ones most people miss).

This is structured so you can go from **novice → production expert (top 5%)**.

---

# 🚀 COMPLETE KAFKA MASTERY SYLLABUS (NO TOPIC MISSED)

---

# 🟢 PHASE 1: FOUNDATIONS (Kafka Basics)

## 🎯 Goal: Build mental model

### 🔹 Core Concepts

- What is **Apache Kafka**
    
- Messaging vs Event Streaming
    
- Kafka vs REST vs RabbitMQ
    
- Event-driven architecture (EDA)
    

---

### 🔹 Terminology

- Topic
    
- Partition
    
- Offset
    
- Broker
    
- Producer
    
- Consumer
    
- Consumer Group
    

---

### 🔹 Key Concepts

- Partition = scalability
    
- Offset = replay
    
- Kafka = append-only log
    

---

### 🔹 Setup

- Install Kafka (local / Docker)
    
- CLI tools (`kafka-topics`, producer, consumer)
    

---

---

# 🟡 PHASE 2: KAFKA INTERNALS (🔥 CORE)

## 🎯 Goal: Understand how Kafka works

### 🔹 Architecture

- Brokers & cluster
    
- Leader / follower
    
- ISR (In-Sync Replicas)
    
- Controller node
    

---

### 🔹 Storage

- Log segments
    
- Index files
    
- Retention policies
    
- Log compaction
    

---

### 🔹 Replication

- Replication factor
    
- Min ISR
    
- Leader election
    

---

### 🔹 Modern Kafka

- Zookeeper vs KRaft
    

---

---

# 🔵 PHASE 3: PRODUCER DEEP DIVE

## 🎯 Goal: Write data safely + fast

---

### 🔹 Basics

- Producer API
    
- Record structure (key, value, headers)
    

---

### 🔹 Reliability

- acks (0, 1, all)
    
- retries
    
- idempotent producer
    

---

### 🔹 Performance (YOU ASKED)

- **Batching**
    
    - batch.size
        
    - linger.ms
        
- **Compression**
    
    - gzip, snappy, lz4, zstd
        

---

### 🔹 Partitioning

- Default partitioner
    
- Key-based partitioning
    
- Custom partitioner
    

---

### 🔹 Advanced

- Async vs sync send
    
- Callbacks
    
- Error handling
    

---

---

# 🟣 PHASE 4: CONSUMER DEEP DIVE (🔥🔥)

## 🎯 Goal: Read data correctly

---

### 🔹 Core

- Consumer API
    
- Poll loop
    
- Offset management
    

---

### 🔹 Offset Handling

- Auto commit vs manual commit
    
- CommitSync vs CommitAsync
    

---

### 🔹 Consumer Groups

- Group coordination
    
- Partition assignment
    

---

### 🔹 Rebalancing (VERY IMPORTANT)

- Eager vs Cooperative rebalancing
    
- Sticky assignment
    
- Rebalance impact
    

---

### 🔹 Scaling (YOU ASKED)

- Max consumers = partitions
    
- Why scaling stops at partition count
    
- Parallelism design
    

---

### 🔹 Performance

- Fetch size
    
- max.poll.records
    
- consumer lag
    

---

---

# 🔴 PHASE 5: SPRING BOOT KAFKA (🔥🔥🔥)

## 🎯 Goal: Real implementation

---

### 🔹 Setup

- `spring-kafka`
    
- KafkaTemplate
    
- @KafkaListener
    

---

### 🔹 Producer

- Sync / async send
    
- Headers
    
- Partition key
    

---

### 🔹 Consumer

- Listener container
    
- Concurrency config
    

---

### 🔹 Error Handling

- Retry
    
- Dead Letter Topic (DLT)
    

---

### 🔹 Advanced

- Batch listener
    
- Manual acknowledgment
    
- Custom serializers
    

---

---

# 🟠 PHASE 6: SERIALIZATION & SCHEMA (CRITICAL)

## 🎯 Goal: Data compatibility

---

### 🔹 Formats

- JSON
    
- Avro
    
- **Protobuf (YOU ASKED)**
    

---

### 🔹 Schema Registry

- Confluent Schema Registry
    
- Versioning
    

---

### 🔹 Compatibility

- Backward
    
- Forward
    
- Full
    

---

### 🔹 Concepts

- Schema evolution
    
- Breaking changes
    

---

---

# 🟤 PHASE 7: RELIABILITY & DELIVERY GUARANTEES

## 🎯 Goal: Data correctness

---

### 🔹 Delivery Types

- At-most-once
    
- At-least-once
    
- Exactly-once (EOS)
    

---

### 🔹 YOU ASKED

## 🔥 Kafka Transactions

- Producer transactions
    
- Transaction coordinator
    
- Atomic writes
    

---

### 🔹 Idempotency

- Idempotent producer
    
- Idempotent consumer
    

---

---

# ⚫ PHASE 8: ISOLATION & CONSISTENCY

## 🎯 Goal: Correct reads

---

### 🔹 YOU ASKED

## 🔥 Isolation Levels

- read_uncommitted
    
- read_committed
    

---

### 🔹 Concepts

- Dirty reads
    
- Transaction visibility
    

---

---

# ⚪ PHASE 9: KAFKA STREAMS (🔥🔥🔥 ADVANCED)

## 🎯 Goal: Real-time processing

---

### 🔹 YOU ASKED

## 🔥 Core Types

- KStream → event stream
    
- KTable → latest state
    
- GlobalKTable → replicated state
    

---

### 🔹 Processing

- Stateless (map, filter)
    
- Stateful (aggregate, reduce)
    

---

### 🔹 Windowing

- Tumbling
    
- Hopping
    
- Session
    

---

### 🔹 Joins

- Stream-Stream
    
- Stream-Table
    
- Table-Table
    

---

### 🔹 State

- State stores
    
- Changelog topics
    

---

---

# 🔵 PHASE 10: KAFKA CONNECT

## 🎯 Goal: Data pipelines

---

### 🔹 Topics

- Source connectors
    
- Sink connectors
    
- CDC (Debezium)
    

---

### 🔹 Advanced

- SMT (Single Message Transform)
    
- Connector scaling
    

---

---

# 🟣 PHASE 11: ENTERPRISE PATTERNS (🔥🔥🔥)

---

### 🔹 Event Sourcing

- Kafka as event store
    

---

### 🔹 CQRS

- Command vs Query separation
    

---

### 🔹 Saga Pattern

- Choreography
    
- Orchestration
    

---

### 🔹 Outbox Pattern

- DB + Kafka consistency
    

---

---

# 🔵 PHASE 12: PERFORMANCE & SCALING

---

### 🔹 YOU ASKED

- Partition strategy
    
- Batching tuning
    
- Compression tuning
    
- Throughput vs latency
    

---

### 🔹 Scaling

- Add partitions
    
- Add brokers
    
- Consumer concurrency
    

---

### 🔹 Bottlenecks

- Hot partitions
    
- Network
    
- Disk I/O
    

---

---

# 🟤 PHASE 13: KAFKA SECURITY (YOU ASKED 🔥)

---

### 🔹 Authentication

- SASL
    
- SSL
    

---

### 🔹 Authorization

- ACLs
    

---

### 🔹 Encryption

- TLS (in transit)
    
- Encryption at rest
    

---

---

# 🔴 PHASE 14: TESTING (VERY IMPORTANT)

---

### 🔹 YOU ASKED

## 🔥 Integration Testing

- Embedded Kafka
    
- Testcontainers
    

---

### 🔹 Unit Testing

- Producer/consumer tests
    

---

---

# ⚫ PHASE 15: MONITORING & OBSERVABILITY

---

### 🔹 Metrics

- Consumer lag
    
- Throughput
    
- Latency
    

---

### 🔹 Tools

- Prometheus
    
- Grafana
    
- Kafka UI
    

---

---

# ⚪ PHASE 16: ADVANCED INTERNALS

---

### 🔹 Topics

- Log file structure
    
- Indexing
    
- Replication protocol
    
- Controller election
    

---

---

# 🟣 PHASE 17: DEBUGGING & TROUBLESHOOTING

---

### 🔹 Topics

- Lag spikes
    
- Rebalance issues
    
- Slow consumer
    
- Data loss debugging
    

---

---

# 🧠 FINAL MAP (ALL YOUR ASKED TOPICS INCLUDED)

|Topic|Covered|
|---|---|
|KStream|✅ Phase 9|
|KTable|✅ Phase 9|
|GlobalKTable|✅ Phase 9|
|Kafka Security|✅ Phase 13|
|Protobuf|✅ Phase 6|
|Batching|✅ Phase 3|
|Compression|✅ Phase 3|
|Scaling beyond consumers|✅ Phase 4|
|Kafka Transactions|✅ Phase 7|
|Isolation Levels|✅ Phase 8|
|Integration Testing|✅ Phase 14|

---

# 🚀 FINAL VERDICT

This syllabus is now:

👉 **Complete (no gaps)**  
👉 **Production-level**  
👉 **Interview-ready**

---

# 🔥 How to Actually Master (IMPORTANT)

Follow this loop:

```text
Learn → Implement → Break → Observe → Fix → Scale
```

---

# 🚀 Next Step

Say:

👉 **“Phase 1 deep dive”**

I’ll teach you:

- diagrams
    
- real Spring Boot examples
    
- failure scenarios
    
- interview answers
    

---

If you complete this syllabus properly →  
you reach **top 5% backend engineer level**.