# 📚 **MODULE 2: KAFKA ARCHITECTURE DEEP DIVE**

---

## 🎯 **Module 2 Learning Objectives**

By the end of this module, you'll understand:
- How Kafka works under the hood
- Partition replication and leader-follower architecture
- ISR (In-Sync Replicas) and their importance
- **Banking-specific architectural decisions**
- Zookeeper vs KRaft
- Data retention strategies for compliance

---

## 🏗️ **2.1 KAFKA CLUSTER ARCHITECTURE**

### Complete Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         KAFKA CLUSTER                              │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────┐     │
│  │                     ZOOKEEPER/KRaft                      │     │
│  │              (Cluster Coordination & Metadata)          │     │
│  └──────────────────────────────────────────────────────────┘     │
│                              ▼                                     │
│  ┌────────────┐    ┌────────────┐    ┌────────────┐              │
│  │  Broker 1  │    │  Broker 2  │    │  Broker 3  │              │
│  │  (Leader)  │    │  (Leader)  │    │  (Leader)  │              │
│  │            │    │            │    │            │              │
│  │ Partition │    │ Partition │    │ Partition │              │
│  │  0 (Leader)│    │  1 (Leader)│    │  2 (Leader)│              │
│  │  Partition│    │  Partition│    │  Partition│              │
│  │  2 (Follower)│  │  0 (Follower)│  │  1 (Follower)│              │
│  │            │    │            │    │            │              │
│  │ Topic A    │    │ Topic A    │    │ Topic A    │              │
│  │ Topic B    │    │ Topic B    │    │ Topic B    │              │
│  └────────────┘    └────────────┘    └────────────┘              │
│         ▲                  ▲                  ▲                    │
│         │                  │                  │                    │
└─────────┼──────────────────┼──────────────────┼────────────────────┘
          │                  │                  │
    ┌─────┴─────┐    ┌──────┴──────┐    ┌──────┴──────┐
    │ Producer  │    │  Consumer  │    │  Consumer  │
    │  Service  │    │   Group 1  │    │   Group 2  │
    └───────────┘    └─────────────┘    └─────────────┘
```

---

## 📊 **2.2 TOPIC PARTITIONING & REPLICATION**

### Understanding Partitions

**Banking Example**: Transaction Topic with 6 Partitions

```
TOPIC: banking-transactions.transfers
├── Partition 0 (Leader: Broker 1)
│   ├── Customers: ID ending in 0, 1, 2
│   └── Messages: [TX-001] [TX-004] [TX-007] ...
│
├── Partition 1 (Leader: Broker 2)
│   ├── Customers: ID ending in 3, 4, 5
│   └── Messages: [TX-002] [TX-005] [TX-008] ...
│
├── Partition 2 (Leader: Broker 3)
│   ├── Customers: ID ending in 6, 7, 8
│   └── Messages: [TX-003] [TX-006] [TX-009] ...
│
├── Partition 3 (Leader: Broker 1)
│   ├── Customers: ID ending in 9, 0 (premium)
│   └── Messages: [TX-010] [TX-013] [TX-016] ...
│
├── Partition 4 (Leader: Broker 2)
│   ├── Corporate Customers
│   └── Messages: [TX-011] [TX-014] [TX-017] ...
│
└── Partition 5 (Leader: Broker 3)
    ├── International Transactions
    └── Messages: [TX-012] [TX-015] [TX-018] ...
```

### Replication Factor

**Banking Standard**: Replication Factor = 3 (For high availability)

```
Partition 0 (Replication Factor = 3)
├── Leader (Broker 1): Handles all writes/reads
├── Follower 1 (Broker 2): Sync replica
└── Follower 2 (Broker 3): Sync replica

If Broker 1 fails:
  └── Broker 2 becomes leader (automatic failover)
       → Zero data loss (if ISR = 3)
```

---

## 🔄 **2.3 ISR (IN-SYNC REPLICAS)**

### What is ISR?

**Definition**: ISR is the set of replicas that are fully caught up with the leader.

```
Partition 0
├── Leader: Broker 1 (Always in ISR)
├── Broker 2: Lag = 0ms (In ISR) ✅
├── Broker 3: Lag = 5ms (In ISR) ✅
└── Broker 4: Lag = 30s (Out of ISR) ❌

ISR = [Broker 1, Broker 2, Broker 3]
```

### Banking Example: ISR in Action

**Scenario**: Transaction processing during peak hours

```
Time: 10:00 AM - Peak Transaction Hours

Partition: transactions.transfers (Partition 0)
├── Leader: Broker 1 (ISR)
├── Replica 1: Broker 2 (ISR - Lag: 10ms) ✅
├── Replica 2: Broker 3 (ISR - Lag: 15ms) ✅
└── Replica 3: Broker 4 (Out of ISR - Lag: 500ms) ❌

Why Replica 3 is out of ISR:
  - Network latency
  - Disk I/O bottleneck
  - Garbage collection pause
```

### ISR Configuration for Banking

```properties
# Broker Configuration
min.insync.replicas=2          # At least 2 replicas must acknowledge
unclean.leader.election.enable=false  # Prevent data loss
replica.lag.time.max.ms=10000   # 10 seconds max lag
```

**Banking Impact**:
- `min.insync.replicas=2`: Ensures at least 2 copies of data
- `unclean.leader.election.enable=false`: Never elect out-of-sync replica
- **Trade-off**: Slightly lower availability for data safety

---

## 🎯 **2.4 LEADER-FOLLOWER ARCHITECTURE**

### How Leaders Work

```
┌─────────────────────────────────────────────────────────────┐
│                    PRODUCER WRITES                          │
│                         ▼                                   │
│  ┌──────────────────────────────────────────────┐          │
│  │              PARTITION LEADER               │          │
│  │              (Broker 1)                     │          │
│  │                                              │          │
│  │  ┌─────────┐   ┌─────────┐   ┌─────────┐  │          │
│  │  │ Message │   │ Message │   │ Message │  │          │
│  │  │   1     │   │   2     │   │   3     │  │          │
│  │  └─────────┘   └─────────┘   └─────────┘  │          │
│  └──────────────────────────────────────────────┘          │
│                         │                                   │
│         ┌───────────────┼───────────────┐                   │
│         ▼               ▼               ▼                   │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐              │
│  │FOLLOWER 1│    │FOLLOWER 2│    │FOLLOWER 3│              │
│  │Broker 2  │    │Broker 3  │    │Broker 4  │              │
│  │          │    │          │    │          │              │
│  │Message 1 │    │Message 1 │    │Message 1 │              │
│  │Message 2 │    │Message 2 │    │Message 2 │              │
│  │Message 3 │    │Message 3 │    │Message 3 │              │
│  └──────────┘    └──────────┘    └──────────┘              │
│         ▲               ▲               ▲                   │
│         └───────────────┴───────────────┘                   │
│                 FETCH REQUESTS                               │
│                 (Pull from leader)                          │
└─────────────────────────────────────────────────────────────┘
```

### Leader Election Process

```java
// Simplified Leader Election Flow (Banking Scenario)

class PartitionLeaderElection {
    
    public Broker electLeader(Partition partition) {
        // 1. Get all in-sync replicas
        List<Broker> isrList = partition.getISR();
        
        // 2. If ISR has replicas, elect from ISR
        if (!isrList.isEmpty()) {
            // 3. Choose the first in ISR (usually the leader)
            Broker preferredLeader = isrList.get(0);
            
            // 4. If preferred leader is alive
            if (preferredLeader.isAlive()) {
                return preferredLeader;
            }
            
            // 5. Choose next alive broker from ISR
            for (Broker broker : isrList) {
                if (broker.isAlive()) {
                    return broker;
                }
            }
        }
        
        // 6. If ISR empty AND unclean election enabled
        if (isUncleanElectionEnabled()) {
            // ⚠️ Risk: May lose data
            // Bank decision: Usually DISABLED for financial data
            return getOutOfSyncReplica();
        }
        
        // 7. No leader available
        throw new NoLeaderException("Partition unavailable");
    }
}
```

---

## 🔐 **2.5 ZOOKEEPER VS KRaft**

### Zookeeper Architecture (Legacy)

```
┌──────────────────────────────────────────────────┐
│                    KAFKA                         │
│   ┌────────┐  ┌────────┐  ┌────────┐          │
│   │Broker 1│  │Broker 2│  │Broker 3│          │
│   └────────┘  └────────┘  └────────┘          │
│       │           │           │                  │
│       └───────────┼───────────┘                  │
│                   ▼                              │
│         ┌─────────────────┐                     │
│         │   ZOOKEEPER     │                     │
│         │ (External)      │                     │
│         ├─────────────────┤                     │
│         │ • Metadata      │                     │
│         │ • Controller    │                     │
│         │ • Configuration │                     │
│         │ • Leader/ISR    │                     │
│         └─────────────────┘                     │
└──────────────────────────────────────────────────┘

Problems with Zookeeper:
❌ External dependency
❌ Scaling limitations (100K+ partitions)
❌ Separate cluster to manage
❌ Complex operations
```

### KRaft Architecture (Modern)

```
┌──────────────────────────────────────────────────┐
│                    KAFKA                         │
│   ┌────────┐  ┌────────┐  ┌────────┐          │
│   │Broker 1│  │Broker 2│  │Broker 3│          │
│   │+ Kraft │  │+ Kraft │  │+ Kraft │          │
│   │(Active)│  │(Active)│  │(Active)│          │
│   └────────┘  └────────┘  └────────┘          │
│       │           │           │                  │
│       └───────────┼───────────┘                  │
│                   ▼                              │
│         ┌─────────────────┐                     │
│         │    KRaft        │                     │
│         │ (Built-in)      │                     │
│         ├─────────────────┤                     │
│         │ • Raft protocol │                     │
│         │ • Controller    │                     │
│         │ • Metadata      │                     │
│         │ • Event-driven  │                     │
│         └─────────────────┘                     │
└──────────────────────────────────────────────────┘

Benefits of KRaft:
✅ No external dependency
✅ Supports 1M+ partitions
✅ Faster leader election
✅ Simpler operations
✅ Event-driven metadata
```

### Banking Migration Strategy

```yaml
# Migration from Zookeeper to KRaft

# Step 1: Test Environment (3 months)
kafka_version: 3.4.0
kraft_config:
  mode: combined  # Both Zookeeper and KRaft
  controller: enabled
  metadata_quorum:
    nodes: [broker1, broker2, broker3]

# Step 2: Production KRaft
kafka_version: 3.5.0
kraft_config:
  mode: dedicated  # Pure KRaft
  controller:
    nodes: 3  # 3 controllers for quorum
  metadata_log:
    retention: 7d  # Metadata retention
    snapshot_interval: 10000
```

---

## 🗄️ **2.6 DATA RETENTION POLICIES**

### Retention Configuration

```properties
# Topic Configuration (Banking)
log.retention.hours=168          # 7 days default
log.retention.bytes=-1           # No size limit
log.segment.bytes=1073741824     # 1GB segments
log.retention.check.interval.ms=300000  # Check every 5 min
log.cleaner.enable=true

# Banking Specific (By Topic)
# transactions.* - 7 years (Regulatory)
# fraud.* - 5 years
# notifications.* - 30 days
# audit.* - 10 years
# metrics.* - 30 days
```

### Banking Retention Policy Examples

```java
@Configuration
public class KafkaTopicConfig {
    
    @Bean
    public NewTopic transactionTopic() {
        return TopicBuilder.name("banking-transactions.transfers")
            .partitions(6)
            .replicas(3)
            .config(TopicConfig.RETENTION_MS_CONFIG, "220898880000") // 7 years in ms
            .config(TopicConfig.SEGMENT_BYTES_CONFIG, "2147483648") // 2GB
            .config(TopicConfig.MAX_MESSAGE_BYTES_CONFIG, "10485760") // 10MB
            .build();
    }
    
    @Bean
    public NewTopic fraudDetectionTopic() {
        return TopicBuilder.name("banking-fraud.suspected")
            .partitions(3)
            .replicas(3)
            .config(TopicConfig.RETENTION_MS_CONFIG, "157680000000") // 5 years
            .build();
    }
    
    @Bean
    public NewTopic notificationTopic() {
        return TopicBuilder.name("banking-notifications.sms")
            .partitions(5)
            .replicas(2) // Lower replication for non-critical
            .config(TopicConfig.RETENTION_MS_CONFIG, "2592000000") // 30 days
            .build();
    }
}
```

---

## 🏦 **2.7 BANKING ARCHITECTURE DECISIONS**

### Decision 1: Partition Count

**Banking Formula**:
```
Partitions = max(
    expectedTPS / partitionThroughput,
    number of consumers needed
)

Example:
Expected TPS = 100,000 transactions/sec
Per partition throughput = 20,000 TPS
Consumers needed = 10 for parallel processing

Partitions = max(100000/20000, 10) = max(5, 10) = 10 partitions
```

### Decision 2: Replication Factor

```
Critical Data (Transactions, Accounts):
    Replication Factor = 3
    min.insync.replicas = 2
    
Semi-Critical (Notifications, Logs):
    Replication Factor = 2
    min.insync.replicas = 1
    
Non-Critical (Metrics, Debug):
    Replication Factor = 1
    min.insync.replicas = 1
```

### Decision 3: Compression

```properties
# Banking Compression Strategy
compression.type = lz4  # Balance between CPU and space

Benefits:
  ✅ 70-80% space reduction (Transfers: 1TB → 300GB)
  ✅ Reduced network bandwidth
  ⚠️ Slight CPU overhead (5-10%)
```

### Decision 4: Retention Strategy

```
┌─────────────────────────────────────────────────────┐
│          BANKING DATA RETENTION HIERARCHY          │
├─────────────────────────────────────────────────────┤
│ Tier 1: Regulatory (7-10 Years)                    │
│   ├── Transactions                                │
│   ├── Audits                                      │
│   └── KYC Events                                 │
├─────────────────────────────────────────────────────┤
│ Tier 2: Operational (1-5 Years)                   │
│   ├── Fraud Detection                            │
│   ├── Account Changes                            │
│   └── Customer Interactions                      │
├─────────────────────────────────────────────────────┤
│ Tier 3: Temporary (30-90 Days)                    │
│   ├── Notifications                              │
│   ├── Session Events                             │
│   └── Debug Logs                                 │
├─────────────────────────────────────────────────────┤
│ Tier 4: Near-real-time (1-7 Days)                 │
│   ├── Real-time Metrics                          │
│   ├── Monitoring Data                            │
│   └── Cache Updates                              │
└─────────────────────────────────────────────────────┘
```

---

## 🎯 **2.8 PRACTICAL BANKING SCENARIO**

### Scenario: Transaction Processing Architecture

```java
// Banking Transaction Pipeline Architecture

@Configuration
public class BankingKafkaConfig {
    
    @Bean
    public KafkaAdmin kafkaAdmin() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(AdminClientConfig.BOOTSTRAP_SERVERS_CONFIG, 
                   "broker1:9092,broker2:9092,broker3:9092");
        configs.put(AdminClientConfig.SECURITY_PROTOCOL_CONFIG, "SSL");
        return new KafkaAdmin(configs);
    }
    
    @Bean
    public NewTopic createTransactionTopic() {
        return NewTopic.builder()
            .name("banking-transactions")
            .partitions(12)  // For 3 AZs with 4 partitions each
            .replicas(3)     // 3 replicas for HA
            .configs(Map.of(
                "retention.ms", "220898880000",  // 7 years
                "segment.bytes", "2147483648",   // 2GB
                "min.insync.replicas", "2",
                "unclean.leader.election.enable", "false"
            ))
            .build();
    }
}

@Component
public class TransactionPartitioner implements Partitioner {
    
    @Override
    public int partition(String topic, Object key, byte[] keyBytes,
                         Object value, byte[] valueBytes, Cluster cluster) {
        // Banking: Partition by customer ID for ordering
        String customerId = (String) key;
        int numPartitions = cluster.partitionsForTopic(topic).size();
        
        // Consistent hashing for even distribution
        return Math.abs(customerId.hashCode()) % numPartitions;
    }
}

@Service
public class TransactionProducer {
    
    private final KafkaTemplate<String, Transaction> kafkaTemplate;
    private final TransactionPartitioner partitioner;
    
    public void sendTransaction(Transaction tx) {
        // 1. Determine partition key
        String partitionKey = tx.getCustomerId();
        
        // 2. Send with exactly-once semantics
        ProducerRecord<String, Transaction> record = 
            new ProducerRecord<>("banking-transactions", 
                                partitionKey, 
                                tx);
        
        // 3. Add headers for tracking
        record.headers()
            .add("transactionId", tx.getId().getBytes())
            .add("timestamp", Instant.now().toString().getBytes())
            .add("source", "mobile-banking".getBytes());
        
        // 4. Send asynchronously with callback
        kafkaTemplate.send(record)
            .whenComplete((result, ex) -> {
                if (ex == null) {
                    log.info("Transaction sent: {}", tx.getId());
                } else {
                    log.error("Failed to send transaction", ex);
                    // Handle failure (retry or DLQ)
                }
            });
    }
}
```

### Monitoring Banking Kafka Cluster

```java
@Component
@Slf4j
public class KafkaHealthChecker {
    
    @Scheduled(fixedDelay = 60000) // Every minute
    public void checkClusterHealth() {
        // 1. Check broker health
        Map<String, Boolean> brokerStatus = checkBrokers();
        
        // 2. Check ISR consistency
        Map<String, Integer> isrCounts = checkISR();
        
        // 3. Check partition leaders
        Map<String, String> leaderStatus = checkLeaders();
        
        // 4. Check consumer lag
        Map<String, Long> consumerLag = checkConsumerLag();
        
        // 5. Alert if issues
        if (hasIssues(brokerStatus, isrCounts, leaderStatus, consumerLag)) {
            alertOperations("Kafka cluster health degraded");
        }
        
        // 6. Send metrics to monitoring
        sendMetricsToPrometheus(brokerStatus, isrCounts, consumerLag);
    }
    
    private boolean hasIssues(...) {
        // Banking: Zero tolerance for data loss
        return isrCounts.values().stream().anyMatch(count -> count < 2)
                || consumerLag.values().stream().anyMatch(lag -> lag > 10000);
    }
}
```

---

## 📝 **2.9 EXERCISES & PRACTICE**

### Exercise 1: Design Partition Strategy

<details>
<summary><b>Click to expand</b></summary>

**Scenario**: A bank has 50 million customers, 5 million daily transactions.

**Requirements**:
- Transaction order must be preserved per customer
- Need at least 10 consumer instances for parallel processing
- Consider disaster recovery (3 AZs)

**Design Answer**:
```
Partitions = 15 (5 per AZ, spread across 3 AZs)
Partition Key = customerId hash modulo 15
Replication Factor = 3 (1 per AZ)
min.insync.replicas = 2

Benefits:
✅ Customer ordering guaranteed
✅ Even distribution
✅ High availability across AZs
✅ Can scale consumers up to 15
```
</details>

### Exercise 2: ISR Scenario

<details>
<summary><b>Click to expand</b></summary>

**Scenario**: Broker 2 loses network connectivity for 2 minutes.

**Question**: 
1. What happens to ISR?
2. How does this affect producers?
3. What's the banking impact?

**Answer**:
1. Broker 2 removed from ISR after `replica.lag.time.max.ms`
2. Producers with `acks=all` wait for ISR=2 (Broker 1 & 3)
3. No data loss, transactions continue with reduced availability
4. When Broker 2 rejoins, it catches up from leader
</details>

### Exercise 3: Retention Strategy

<details>
<summary><b>Click to expand</b></summary>

**Scenario**: Regulatory requirement: Keep transaction data for 7 years.

**Challenge**: Storing 7 years of data in Kafka is expensive.

**Solution**: Tiered Storage
```
Hot Tier (Recent 30 days): Kafka
Warm Tier (31-365 days): Kafka with compression (lz4)
Cold Tier (1-7 years): Kafka to S3 via Kafka Connect
Archive Tier (7+ years): AWS Glacier/Deep Archive
```

**Implementation**:
```java
@Bean
public NewTopic transactionTopic() {
    return TopicBuilder.name("banking-transactions")
        .config(TopicConfig.RETENTION_MS_CONFIG, "220898880000") // 7 years
        .config(TopicConfig.SEGMENT_BYTES_CONFIG, "5368709120") // 5GB
        .config("confluent.tier.enable", "true")
        .config("confluent.tier.local.hotset.ms", "2592000000") // 30 days
        .build();
}
```
</details>

---

## 🔍 **2.10 TROUBLESHOOTING BANKING KAFKA**

### Common Issues & Solutions

| Issue | Banking Impact | Solution |
|-------|---------------|----------|
| **Leader Not Available** | Transactions blocked | Check broker health, restart failed broker |
| **ISR < min.insync** | Producers failing | Increase timeout, fix network issues |
| **High Consumer Lag** | Fraud detection delayed | Scale up consumers, optimize processing |
| **Disk Full** | Broker crashes | Increase disk, implement retention policy |
| **Network Partition** | Split-brain risk | Use proper AZ configuration, avoid `unclean.leader.election` |

### Emergency Response Plan

```yaml
# Banking Kafka Emergency Protocol

Level 1 - Minor Issues:
  - Consumer lag > 100k messages
  - Action: Scale consumers, check DB

Level 2 - Major Issues:
  - Broker failure
  - Action: Auto-recovery via ISR, manual check

Level 3 - Critical Issues:
  - Data loss possible
  - Action: Emergency leader election (manual), notify compliance

Level 4 - Disaster:
  - Multi-broker failure in AZ
  - Action: Disaster recovery, switch to backup cluster
```

---

## 🎯 **MODULE 2 COMPLETE!**

### Key Takeaways:
1. ✅ **Partitions** enable parallelism and ordering in banking
2. ✅ **Replication** ensures high availability (RF=3 standard)
3. ✅ **ISR** prevents data loss (min.insync=2)
4. ✅ **KRaft** simplifies operations vs Zookeeper
5. ✅ **Retention** policies must meet regulatory requirements
6. ✅ **Monitoring** critical for banking SLA compliance

---

## 📚 **NEXT: MODULE 3 - PRODUCER API**

In Module 3, we'll cover:
- Producer configurations in depth
- Various acknowledgments (acks=0,1,all)
- Idempotent producers
- Banking-specific producer patterns
- Error handling and retries
- Performance optimization

**Ready to proceed to Module 3, or do you have questions about this module?** 🤔