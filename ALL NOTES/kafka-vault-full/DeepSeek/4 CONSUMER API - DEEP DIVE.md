# 📚 **MODULE 4: CONSUMER API - DEEP DIVE**

---

## 🎯 **Module 4 Learning Objectives**

By the end of this module, you'll understand:
- Consumer groups and group coordination
- Partition assignment strategies
- Offset management (auto-commit, manual commit)
- **Banking-specific consumer patterns**
- Consumer rebalancing and its impact
- Exactly-once consumption
- Error handling and dead letter queues

---

## 🏗️ **4.1 CONSUMER ARCHITECTURE**

### Consumer Internal Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         CONSUMER APPLICATION                       │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │              CONSUMER GROUP: transaction-processor          │   │
│  │                                                              │   │
│  │  ┌──────────────────────────────────────────────────────┐   │   │
│  │  │              PARTITION ASSIGNOR                    │   │   │
│  │  │        (Assigns partitions to consumers)           │   │   │
│  │  └──────────────────────────────────────────────────────┘   │   │
│  │                         │                                    │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐                 │   │
│  │  │Consumer 1│  │Consumer 2│  │Consumer 3│                 │   │
│  │  │Part 0,2  │  │Part 1,3  │  │Part 4,5  │                 │   │
│  │  └──────────┘  └──────────┘  └──────────┘                 │   │
│  │       │              │              │                       │   │
│  │       ▼              ▼              ▼                       │   │
│  │  ┌───────────────────────────────────────────┐             │   │
│  │  │         OFFSET MANAGER                   │             │   │
│  │  │    (Tracks processed offsets)            │             │   │
│  │  └───────────────────────────────────────────┘             │   │
│  │                                                              │   │
│  │  ┌───────────────────────────────────────────┐             │   │
│  │  │      DESERIALIZATION & PROCESSING        │             │   │
│  │  │    (Convert bytes to objects)            │             │   │
│  │  └───────────────────────────────────────────┘             │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                              │                                     │
│                              ▼                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    NETWORK LAYER                           │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘

Key Components:
1. Consumer Group: Group of consumers working together
2. Partition Assignor: Decides which consumer gets which partition
3. Offset Manager: Tracks processed message offsets
4. Fetcher: Pulls messages from brokers
5. Heartbeat: Maintains consumer group membership
6. Rebalance: Reassigns partitions on consumer changes
```

---

## ⚙️ **4.2 CONSUMER CONFIGURATIONS - COMPLETE REFERENCE**

### Essential Configuration Parameters

```java
@Configuration
public class BankingConsumerConfig {
    
    @Value("${kafka.bootstrap.servers}")
    private String bootstrapServers;
    
    @Bean
    public ConsumerFactory<String, TransactionEvent> consumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // ========== 1. BASIC CONFIGURATION ==========
        configs.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, 
                    "broker1:9092,broker2:9092,broker3:9092");
        configs.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG,
                    StringDeserializer.class);
        configs.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG,
                    JsonDeserializer.class);
        
        // ========== 2. CONSUMER GROUP ==========
        configs.put(ConsumerConfig.GROUP_ID_CONFIG, "banking-transaction-processor");
        
        // ========== 3. OFFSET MANAGEMENT ==========
        // Banking: Start from earliest if no offset
        configs.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        // Don't auto-commit for banking (manual commit)
        configs.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        
        // ========== 4. FETCH CONFIGURATION ==========
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 100);
        configs.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 16384); // 16KB
        configs.put(ConsumerConfig.FETCH_MAX_WAIT_MS_CONFIG, 500);
        configs.put(ConsumerConfig.MAX_PARTITION_FETCH_BYTES_CONFIG, 1048576); // 1MB
        
        // ========== 5. HEARTBEAT & SESSION ==========
        configs.put(ConsumerConfig.HEARTBEAT_INTERVAL_MS_CONFIG, 3000);
        configs.put(ConsumerConfig.SESSION_TIMEOUT_MS_CONFIG, 45000);
        configs.put(ConsumerConfig.MAX_POLL_INTERVAL_MS_CONFIG, 300000); // 5min
        
        // ========== 6. IDEMPOTENT CONSUMER ==========
        configs.put(ConsumerConfig.ISOLATION_LEVEL_CONFIG, "read_committed");
        
        // ========== 7. REBALANCE ==========
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.RoundRobinAssignor");
        
        // ========== 8. SECURITY (Banking) ==========
        configs.put(CommonClientConfigs.SECURITY_PROTOCOL_CONFIG, "SSL");
        configs.put(SslConfigs.SSL_TRUSTSTORE_LOCATION_CONFIG,
                    "/etc/ssl/kafka.client.truststore.jks");
        configs.put(SslConfigs.SSL_TRUSTSTORE_PASSWORD_CONFIG,
                    "${KAFKA_TRUSTSTORE_PASSWORD}");
        configs.put(SslConfigs.SSL_KEYSTORE_LOCATION_CONFIG,
                    "/etc/ssl/kafka.client.keystore.jks");
        configs.put(SslConfigs.SSL_KEYSTORE_PASSWORD_CONFIG,
                    "${KAFKA_KEYSTORE_PASSWORD}");
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, TransactionEvent>
            kafkaListenerContainerFactory() {
        ConcurrentKafkaListenerContainerFactory<String, TransactionEvent> factory =
            new ConcurrentKafkaListenerContainerFactory<>();
        
        factory.setConsumerFactory(consumerFactory());
        
        // ========== Parallel Processing ==========
        factory.setConcurrency(3); // Number of consumers in group
        
        // ========== Error Handling ==========
        factory.setCommonErrorHandler(new KafkaErrorHandler());
        
        // ========== Batch Processing ==========
        factory.setBatchListener(false); // Process one at a time
        
        // ========== Acknowledgment ==========
        factory.getContainerProperties().setAckMode(
            ContainerProperties.AckMode.MANUAL_IMMEDIATE
        );
        
        return factory;
    }
}
```

### Configuration Decision Matrix

| Configuration | Banking Recommendation | Reason |
|---------------|----------------------|---------|
| `enable.auto.commit=false` | ✅ **MANDATORY** | Control offset commits after processing |
| `auto.offset.reset=earliest` | ✅ **Critical** | Don't miss transactions on restart |
| `max.poll.records=100` | ⚠️ **Tune** | Balance throughput and processing time |
| `isolation.level=read_committed` | ✅ **MANDATORY** | Only read committed transactions |
| `heartbeat.interval=3s` | ✅ **Recommended** | Quick failure detection |
| `session.timeout=45s` | ✅ **Recommended** | Allow processing time |
| `partition.assignment.strategy` | ✅ **Choose wisely** | Affects rebalancing behavior |

---

## 🔄 **4.3 CONSUMER GROUPS & OFFSET MANAGEMENT**

### Offset Management Strategies

```java
@Component
@Slf4j
public class BankingTransactionConsumer {
    
    // ========== 1. MANUAL COMMIT (Banking Standard) ==========
    
    @KafkaListener(
        topics = "banking-transactions.transfers",
        groupId = "transaction-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void consumeTransactionManually(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        try {
            // 1. Process transaction (database update)
            processTransaction(event);
            
            // 2. Store in audit log
            auditService.logProcessedTransaction(event);
            
            // 3. Send notification
            notificationService.sendTransactionAlert(event);
            
            // 4. ONLY commit after successful processing
            acknowledgment.acknowledge();
            
            log.info("Transaction processed and committed: {}", 
                     event.getTransactionId());
                     
        } catch (RetryableException e) {
            // 1. DON'T commit offset
            // 2. Let consumer group rebalance or retry
            log.warn("Retryable error, not committing: {}", 
                     event.getTransactionId(), e);
            throw e; // Re-throw for retry
            
        } catch (NonRetryableException e) {
            // 1. Send to Dead Letter Queue
            dlqService.sendToDLQ(event, e);
            
            // 2. BUT commit offset (message is handled, but failed)
            acknowledgment.acknowledge();
            
            // 3. Alert operations
            alertOperations("Non-retryable error", event, e);
            
            log.error("Non-retryable error, sent to DLQ and committed: {}", 
                      event.getTransactionId(), e);
        }
    }
    
    // ========== 2. BATCH PROCESSING WITH MANUAL COMMIT ==========
    
    @KafkaListener(
        topics = "banking-transactions.transfers",
        groupId = "batch-transaction-processor",
        containerFactory = "batchKafkaListenerContainerFactory"
    )
    public void consumeBatch(
            @Payload List<TransactionEvent> events,
            Acknowledgment acknowledgment) {
        
        try {
            // 1. Process batch
            List<TransactionEvent> processed = new ArrayList<>();
            List<TransactionEvent> failed = new ArrayList<>();
            
            for (TransactionEvent event : events) {
                try {
                    processTransaction(event);
                    processed.add(event);
                } catch (Exception e) {
                    failed.add(event);
                    log.error("Failed to process: {}", event.getTransactionId(), e);
                }
            }
            
            // 2. Handle failed transactions
            if (!failed.isEmpty()) {
                // Send failed to DLQ
                failed.forEach(event -> dlqService.sendToDLQ(event, 
                    new Exception("Batch processing failed")));
            }
            
            // 3. Commit ALL offsets (processed + failed to DLQ)
            acknowledgment.acknowledge();
            
            log.info("Batch processed: {} success, {} failed", 
                     processed.size(), failed.size());
                     
        } catch (Exception e) {
            // 4. If batch failed completely, don't commit
            log.error("Batch processing failed, not committing", e);
            throw e;
        }
    }
    
    // ========== 3. SEEK - Manual Offset Control ==========
    
    @EventListener
    public void handleRecoveryRequest(RecoveryRequest request) {
        // Reprocess from specific offset
        kafkaTemplate.execute(consumer -> {
            // 1. Seek to specific offset
            consumer.seek(
                new TopicPartition("banking-transactions.transfers", 
                                  request.getPartition()),
                request.getOffset()
            );
            
            // 2. Poll and process
            ConsumerRecords<String, TransactionEvent> records = 
                consumer.poll(Duration.ofMillis(1000));
            
            // 3. Process records
            for (ConsumerRecord<String, TransactionEvent> record : records) {
                processTransaction(record.value());
            }
            
            // 4. Commit offset after reprocessing
            consumer.commitSync();
            
            return null;
        });
    }
}
```

### Offset Storage

```
┌─────────────────────────────────────────────────────────────────────┐
│                OFFSET MANAGEMENT COMPARISON                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Auto-Commit (Not Recommended for Banking):                        │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Poll → Process → Commit (automatic)                       │   │
│  │  ⚠️ Risk: Process fails after commit = Data loss           │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Manual Commit (Banking Standard):                                 │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Poll → Process → Commit (after success)                   │   │
│  │  ✅ Guarantee: No data loss on processing failure         │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Batch Commit (High Throughput):                                   │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Poll (100 messages) → Process batch → Commit once         │   │
│  │  ⚠️ Risk: Partial failure = Reprocess all                  │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  Exactly-Once (Transactional):                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Poll → Process → Commit offset + DB in transaction       │   │
│  │  ✅ Guarantee: Both Kafka and DB update together          │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🎯 **4.4 PARTITION ASSIGNMENT STRATEGIES**

### Assignment Strategies Comparison

```java
@Configuration
public class PartitionAssignmentConfig {
    
    // ========== Strategy 1: RoundRobinAssignor ==========
    @Bean
    public ConsumerFactory<String, TransactionEvent> 
            roundRobinConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.RoundRobinAssignor");
        // ✅ Best for even distribution
        // ❌ May cause more rebalancing
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    // ========== Strategy 2: RangeAssignor (Default) ==========
    @Bean
    public ConsumerFactory<String, TransactionEvent> 
            rangeConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.RangeAssignor");
        // ✅ Minimal rebalancing
        // ❌ Can be skewed if topics have different partition counts
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    // ========== Strategy 3: StickyAssignor ==========
    @Bean
    public ConsumerFactory<String, TransactionEvent> 
            stickyConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.StickyAssignor");
        // ✅ Minimizes partition movement during rebalance
        // ✅ Good for stateful processing
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    // ========== Strategy 4: Cooperative Sticky ==========
    @Bean
    public ConsumerFactory<String, TransactionEvent> 
            cooperativeStickyConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.CooperativeStickyAssignor");
        // ✅ Incremental rebalancing (no stop-the-world)
        // ✅ Best for banking production
        return new DefaultKafkaConsumerFactory<>(configs);
    }
}
```

### Banking Scenario: Assignment Strategy Selection

```java
@Service
@Slf4j
public class AssignmentStrategySelector {
    
    @PostConstruct
    public void setupConsumerStrategy() {
        // ========== Banking Decision Matrix ==========
        
        // 1. For Transaction Processing (Stateful)
        //    - Use StickyAssignor
        //    - Minimizes partition movement
        //    - Important for maintaining local caches
        
        // 2. For Notification Service (Stateless)
        //    - Use RoundRobinAssignor
        //    - Even distribution, no state
        
        // 3. For Fraud Detection (Stateful with ML models)
        //    - Use CooperativeStickyAssignor
        //    - Avoids full rebalance
        //    - Maintains model state per partition
        
        // 4. For Audit Logging (Stateless)
        //    - Use RangeAssignor
        //    - Minimal overhead
        //    - Simple assignment
    }
}
```

---

## 🔄 **4.5 CONSUMER REBALANCING**

### Understanding Rebalancing

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CONSUMER REBALANCING FLOW                       │
│                                                                     │
│  Initial State (4 partitions, 2 consumers):                        │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  Partition 0 ← Consumer 1                                   │   │
│  │  Partition 1 ← Consumer 1                                   │   │
│  │  Partition 2 ← Consumer 2                                   │   │
│  │  Partition 3 ← Consumer 2                                   │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  New Consumer Joins (3 consumers):                                  │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  1. Consumer 3 starts                                      │   │
│  │  2. Rebalance triggered                                    │   │
│  │  3. All consumers stop processing                          │   │
│  │  4. New assignment:                                       │   │
│  │     Partition 0,1 ← Consumer 1                            │   │
│  │     Partition 2   ← Consumer 2                            │   │
│  │     Partition 3   ← Consumer 3                            │   │
│  │  5. Consumers resume processing                           │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
│  ⚠️ Impact: Service disruption during rebalance                    │
│  ✅ Solution: Cooperative rebalancing (incremental)                │
└─────────────────────────────────────────────────────────────────────┘
```

### Rebalance Listener for Banking

```java
@Component
@Slf4j
public class BankingRebalanceListener implements ConsumerRebalanceListener {
    
    private final Map<TopicPartition, Long> currentOffsets = new ConcurrentHashMap<>();
    private final TransactionRepository transactionRepository;
    private final CacheManager cacheManager;
    
    @Autowired
    public BankingRebalanceListener(TransactionRepository transactionRepository,
                                   CacheManager cacheManager) {
        this.transactionRepository = transactionRepository;
        this.cacheManager = cacheManager;
    }
    
    @Override
    public void onPartitionsRevoked(Collection<TopicPartition> partitions) {
        // ========== PREPARE FOR REBALANCE ==========
        log.warn("Partitions revoked: {}", partitions);
        
        // 1. Flush any pending transactions
        for (TopicPartition partition : partitions) {
            // Get last processed offset
            Long lastOffset = currentOffsets.get(partition);
            if (lastOffset != null) {
                // Store in database for recovery
                transactionRepository.saveRebalanceState(partition, lastOffset);
                log.info("Saved rebalance state: {} -> {}", 
                         partition, lastOffset);
            }
        }
        
        // 2. Clear local caches
        cacheManager.clearCaches();
        
        // 3. Close any open resources
        closeResources();
    }
    
    @Override
    public void onPartitionsAssigned(Collection<TopicPartition> partitions) {
        // ========== HANDLE NEW ASSIGNMENT ==========
        log.info("Partitions assigned: {}", partitions);
        
        // 1. Restore state for each partition
        for (TopicPartition partition : partitions) {
            // Get last processed offset from database
            Long lastProcessedOffset = transactionRepository
                .getLastProcessedOffset(partition);
            
            if (lastProcessedOffset != null) {
                // 2. Seek to last processed offset + 1
                kafkaTemplate.execute(consumer -> {
                    consumer.seek(partition, lastProcessedOffset + 1);
                    log.info("Seeked partition {} to offset {}", 
                             partition, lastProcessedOffset + 1);
                    return null;
                });
            }
            
            // 3. Initialize local cache for this partition
            initializeCache(partition);
        }
        
        // 4. Mark rebalance complete
        rebalancingComplete();
    }
    
    @Override
    public void onPartitionsLost(Collection<TopicPartition> partitions) {
        // ========== HANDLE PARTITION LOSS (Cooperative Rebalance) ==========
        log.warn("Partitions lost: {}", partitions);
        
        // 1. No need to commit offsets (still in progress)
        // 2. Just clean up resources
        for (TopicPartition partition : partitions) {
            cleanUpResources(partition);
        }
    }
}
```

### Consumer State Management During Rebalance

```java
@Component
@Slf4j
public class StatefulBankingConsumer {
    
    private final Map<String, AccountState> accountStates = new ConcurrentHashMap<>();
    private final ReentrantLock stateLock = new ReentrantLock();
    
    @KafkaListener(
        topics = "banking-transactions",
        groupId = "stateful-processor"
    )
    public void consumeTransaction(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        stateLock.lock();
        try {
            // 1. Get current account state
            AccountState state = accountStates.computeIfAbsent(
                event.getAccountId(),
                k -> new AccountState()
            );
            
            // 2. Process transaction with state
            state.processTransaction(event);
            
            // 3. Store updated state
            accountStates.put(event.getAccountId(), state);
            
            // 4. Commit only if state updated successfully
            acknowledgment.acknowledge();
            
            log.info("Processed {} with state: balance={}", 
                     event.getTransactionId(), state.getBalance());
                     
        } finally {
            stateLock.unlock();
        }
    }
    
    @EventListener
    public void handleRebalance(RebalanceEvent event) {
        if (event.isRevoked()) {
            // 1. Before rebalance, commit state to database
            stateLock.lock();
            try {
                for (Map.Entry<String, AccountState> entry : 
                     accountStates.entrySet()) {
                    accountStateRepository.save(entry.getKey(), entry.getValue());
                }
                accountStates.clear();
                log.info("State committed to DB for rebalance");
            } finally {
                stateLock.unlock();
            }
        }
        
        if (event.isAssigned()) {
            // 2. After rebalance, restore state from database
            List<AccountState> states = accountStateRepository
                .findAllForPartitions(event.getPartitions());
            
            for (AccountState state : states) {
                accountStates.put(state.getAccountId(), state);
            }
            log.info("Restored {} account states after rebalance", 
                     states.size());
        }
    }
}
```

---

## 🔐 **4.6 EXACTLY-ONCE CONSUMPTION**

### Exactly-Once Pattern with Transactional Consumer

```java
@Service
@Slf4j
public class ExactlyOnceBankingConsumer {
    
    @Autowired
    private KafkaTemplate<String, TransactionEvent> kafkaTemplate;
    
    @Autowired
    private TransactionalOperator transactionalOperator;
    
    @Autowired
    private AccountRepository accountRepository;
    
    @KafkaListener(
        topics = "banking-transactions.transfers",
        groupId = "exactly-once-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    @Transactional
    public void consumeTransaction(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        // ========== EXACTLY-ONCE PROCESSING ==========
        
        // 1. Check if already processed (idempotency)
        if (isAlreadyProcessed(event.getTransactionId())) {
            log.warn("Transaction already processed: {}", 
                     event.getTransactionId());
            // Commit offset (skip processing)
            acknowledgment.acknowledge();
            return;
        }
        
        try {
            // 2. Process in database transaction
            transactionalOperator.execute(status -> {
                
                // a. Update account balances
                accountRepository.debitAccount(
                    event.getFromAccount(), 
                    event.getAmount()
                );
                accountRepository.creditAccount(
                    event.getToAccount(), 
                    event.getAmount()
                );
                
                // b. Store transaction record
                transactionRepository.save(
                    TransactionRecord.builder()
                        .transactionId(event.getTransactionId())
                        .fromAccount(event.getFromAccount())
                        .toAccount(event.getToAccount())
                        .amount(event.getAmount())
                        .status("COMPLETED")
                        .timestamp(event.getTimestamp())
                        .build()
                );
                
                // c. Store processed marker for idempotency
                processedTransactionRepository.save(
                    ProcessedTransaction.builder()
                        .transactionId(event.getTransactionId())
                        .processedAt(Instant.now())
                        .build()
                );
                
                return null;
            });
            
            // 3. Commit Kafka offset (atomic with DB)
            acknowledgment.acknowledge();
            
            log.info("Transaction processed exactly-once: {}", 
                     event.getTransactionId());
                     
        } catch (DuplicateKeyException e) {
            // Already processed (another consumer)
            log.warn("Duplicate transaction detected: {}", 
                     event.getTransactionId());
            acknowledgment.acknowledge();
            
        } catch (Exception e) {
            // 4. DON'T commit offset (retry)
            log.error("Failed to process transaction: {}", 
                      event.getTransactionId(), e);
            throw e;
        }
    }
    
    // ========== Idempotency Check ==========
    private boolean isAlreadyProcessed(String transactionId) {
        return processedTransactionRepository.existsById(transactionId);
    }
}
```

### Multi-Phase Commit Pattern

```java
@Component
@Slf4j
public class MultiPhaseBankingConsumer {
    
    @Autowired
    private KafkaTemplate<String, TransactionEvent> kafkaTemplate;
    
    @Autowired
    private PlatformTransactionManager transactionManager;
    
    @KafkaListener(
        topics = "banking-transactions.transfers",
        groupId = "multi-phase-processor"
    )
    @Transactional
    public void consumeMultiPhase(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        // ========== PHASE 1: Reserve Funds ==========
        TransactionStatus status1 = transactionManager.getTransaction(
            new DefaultTransactionDefinition()
        );
        
        try {
            // Reserve funds (pre-debit)
            accountRepository.reserveFunds(
                event.getFromAccount(), 
                event.getAmount()
            );
            
            transactionManager.commit(status1);
            log.info("Phase 1 complete: Funds reserved");
            
        } catch (Exception e) {
            transactionManager.rollback(status1);
            throw new RuntimeException("Phase 1 failed", e);
        }
        
        // ========== PHASE 2: Process Transfer ==========
        TransactionStatus status2 = transactionManager.getTransaction(
            new DefaultTransactionDefinition()
        );
        
        try {
            // 1. Deduct from account
            accountRepository.debitAccount(
                event.getFromAccount(), 
                event.getAmount()
            );
            
            // 2. Credit to account
            accountRepository.creditAccount(
                event.getToAccount(), 
                event.getAmount()
            );
            
            // 3. Clear reservation
            accountRepository.clearReservation(
                event.getFromAccount()
            );
            
            // 4. Store transaction record
            transactionRepository.save(
                TransactionRecord.builder()
                    .transactionId(event.getTransactionId())
                    .status("COMPLETED")
                    .build()
            );
            
            transactionManager.commit(status2);
            log.info("Phase 2 complete: Transfer processed");
            
        } catch (Exception e) {
            transactionManager.rollback(status2);
            // Compensate: Reverse reservation
            compensateReservation(event);
            throw new RuntimeException("Phase 2 failed", e);
        }
        
        // ========== PHASE 3: Complete ==========
        try {
            // Finalize Kafka offset
            acknowledgment.acknowledge();
            
            // Send completion event
            kafkaTemplate.send("banking-events.completed", 
                              event.getTransactionId(), event);
            
            log.info("Phase 3 complete: Transfer finalized");
            
        } catch (Exception e) {
            // If Kafka commit fails, we have a problem
            // Log and alert for manual intervention
            log.error("Phase 3 failed: {}", event.getTransactionId(), e);
            alertManualIntervention(event);
        }
    }
    
    private void compensateReservation(TransactionEvent event) {
        log.warn("Compensating reservation: {}", event.getTransactionId());
        accountRepository.releaseReservation(event.getFromAccount(), 
                                            event.getAmount());
    }
}
```

---

## 🎯 **4.7 ERROR HANDLING & DEAD LETTER QUEUE**

### Complete Error Handling Framework

```java
@Component
@Slf4j
public class BankingConsumerErrorHandler {
    
    private final DeadLetterQueueService dlqService;
    private final RetryTemplate retryTemplate;
    private final AlertService alertService;
    private final MeterRegistry meterRegistry;
    
    @Autowired
    public BankingConsumerErrorHandler(DeadLetterQueueService dlqService,
                                     RetryTemplate retryTemplate,
                                     AlertService alertService,
                                     MeterRegistry meterRegistry) {
        this.dlqService = dlqService;
        this.retryTemplate = retryTemplate;
        this.alertService = alertService;
        this.meterRegistry = meterRegistry;
    }
    
    @KafkaListener(
        topics = "banking-transactions.transfers",
        groupId = "error-handling-processor",
        errorHandler = "kafkaErrorHandler"
    )
    @Retryable(
        value = {RetryableException.class},
        maxAttempts = 3,
        backoff = @Backoff(delay = 1000, multiplier = 2)
    )
    public void consumeWithRetry(
            @Payload TransactionEvent event,
            @Headers Map<String, Object> headers,
            Acknowledgment acknowledgment) {
        
        try {
            // 1. Process transaction
            processTransaction(event);
            
            // 2. Commit offset
            acknowledgment.acknowledge();
            
            log.info("Transaction processed successfully: {}", 
                     event.getTransactionId());
                     
        } catch (Exception e) {
            // 3. Determine error type
            ErrorType errorType = classifyError(e);
            
            switch (errorType) {
                case RETRYABLE:
                    // 4. Retry (handled by @Retryable)
                    throw new RetryableException("Retryable error", e);
                    
                case NON_RETRYABLE:
                    // 5. Send to DLQ
                    dlqService.sendToDLQ(event, e);
                    acknowledgment.acknowledge(); // Commit offset
                    log.error("Sent to DLQ: {}", event.getTransactionId(), e);
                    break;
                    
                case BUSINESS_ERROR:
                    // 6. Business validation failed
                    handleBusinessError(event, e);
                    acknowledgment.acknowledge(); // Commit offset
                    break;
                    
                case SYSTEM_ERROR:
                    // 7. Critical system error
                    alertService.alertCritical("System error", e);
                    throw e; // Don't commit, let consumer retry
            }
        }
    }
    
    @Bean
    public KafkaListenerErrorHandler kafkaErrorHandler() {
        return (message, exception) -> {
            // ========== Global Error Handler ==========
            
            // 1. Extract event
            TransactionEvent event = (TransactionEvent) message.getPayload();
            String transactionId = event.getTransactionId();
            
            // 2. Log error
            log.error("Global error handler - Transaction: {}", 
                      transactionId, exception);
            
            // 3. Update metrics
            meterRegistry.counter("consumer.errors",
                "errorType", exception.getClass().getSimpleName()
            ).increment();
            
            // 4. Check if should retry
            if (isRetryable(exception)) {
                // 5. Schedule retry with backoff
                scheduleRetry(event, exception);
            } else {
                // 6. Send to DLQ
                dlqService.sendToDLQ(event, exception);
            }
            
            // 7. Return null (message handled)
            return null;
        };
    }
}
```

### Dead Letter Queue Implementation

```java
@Component
@Slf4j
public class DeadLetterQueueService {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    public void sendToDLQ(Object event, Exception exception) {
        // ========== Dead Letter Queue Service ==========
        
        // 1. Create DLQ message
        DLQMessage dlqMessage = DLQMessage.builder()
            .originalEvent(event)
            .errorMessage(exception.getMessage())
            .errorType(exception.getClass().getSimpleName())
            .stackTrace(getStackTrace(exception))
            .timestamp(Instant.now())
            .retryCount(getRetryCount(event))
            .build();
        
        try {
            // 2. Determine DLQ topic
            String dlqTopic = getDLQTopic(event);
            
            // 3. Send to DLQ
            kafkaTemplate.send(dlqTopic, event.toString(), dlqMessage)
                .addCallback(
                    result -> log.info("DLQ message sent: {}", dlqTopic),
                    failure -> log.error("Failed to send to DLQ", failure)
                );
            
            log.info("Sent to DLQ: {}", dlqTopic);
            
        } catch (Exception e) {
            log.error("Failed to send to DLQ", e);
            // 4. Fallback: Send to file or database
            fallbackStorage(dlqMessage);
        }
    }
    
    @KafkaListener(
        topics = "banking-dlq.transactions",
        groupId = "dlq-processor"
    )
    public void consumeDLQ(DLQMessage dlqMessage) {
        // ========== DLQ Consumer (Manual Review) ==========
        
        log.info("Processing DLQ message: {}", dlqMessage);
        
        // 1. Log for investigation
        dlqRepository.save(dlqMessage);
        
        // 2. Notify operations team
        notificationService.notifyDLQMessage(dlqMessage);
        
        // 3. Attempt automatic recovery if possible
        if (isRecoverable(dlqMessage)) {
            try {
                // 4. Reprocess with compensation
                reprocessWithCompensation(dlqMessage);
            } catch (Exception e) {
                log.error("Failed to reprocess DLQ", e);
                // 5. Manual intervention required
                manualReviewRequired(dlqMessage);
            }
        } else {
            // 6. Manual intervention required
            manualReviewRequired(dlqMessage);
        }
    }
}
```

---

## 📊 **4.8 CONSUMER PERFORMANCE OPTIMIZATION**

### Performance Tuning

```java
@Configuration
public class ConsumerPerformanceConfig {
    
    // ========== High Throughput Consumer ==========
    @Bean
    public ConsumerFactory<String, TransactionEvent> 
            highThroughputConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // 1. Increase fetch size
        configs.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 1048576); // 1MB
        configs.put(ConsumerConfig.FETCH_MAX_WAIT_MS_CONFIG, 500);
        configs.put(ConsumerConfig.MAX_PARTITION_FETCH_BYTES_CONFIG, 
                    10485760); // 10MB
        
        // 2. Batch processing
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 500);
        
        // 3. Increase buffer
        configs.put(ConsumerConfig.RECEIVE_BUFFER_CONFIG, 1048576); // 1MB
        
        // 4. Handle large messages
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 100);
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    // ========== Low Latency Consumer ==========
    @Bean
    public ConsumerFactory<String, TransactionEvent> 
            lowLatencyConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // 1. Small fetch size (low latency)
        configs.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 1);
        configs.put(ConsumerConfig.FETCH_MAX_WAIT_MS_CONFIG, 10);
        
        // 2. Small batch
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 10);
        
        // 3. Process one at a time
        // Use single-threaded consumer
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
}
```

### Consumer Pool Implementation

```java
@Component
@Slf4j
public class ConsumerPoolService {
    
    private final List<KafkaMessageListenerContainer<String, TransactionEvent>> 
        containers = new ArrayList<>();
    
    private final ExecutorService executorService = 
        Executors.newFixedThreadPool(10);
    
    @PostConstruct
    public void initConsumerPool() {
        // ========== Create Consumer Pool ==========
        
        for (int i = 0; i < 10; i++) {
            // 1. Create consumer factory
            ConsumerFactory<String, TransactionEvent> factory = 
                createConsumerFactory(i);
            
            // 2. Create container
            ContainerProperties containerProps = 
                new ContainerProperties("banking-transactions.transfers");
            containerProps.setAckMode(ContainerProperties.AckMode.MANUAL);
            containerProps.setPollTimeout(1000);
            
            KafkaMessageListenerContainer<String, TransactionEvent> container =
                new KafkaMessageListenerContainer<>(factory, containerProps);
            
            // 3. Set custom message listener
            container.setupMessageListener(
                new BankingMessageListener()
            );
            
            // 4. Start container
            container.start();
            containers.add(container);
            
            log.info("Consumer {} started", i);
        }
    }
    
    private ConsumerFactory<String, TransactionEvent> createConsumerFactory(
            int consumerId) {
        Map<String, Object> configs = new HashMap<>();
        
        // Consumer-specific configuration
        configs.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, 
                    "broker1:9092,broker2:9092,broker3:9092");
        configs.put(ConsumerConfig.GROUP_ID_CONFIG, 
                    "pool-consumer-group-" + consumerId);
        configs.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG,
                    StringDeserializer.class);
        configs.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG,
                    JsonDeserializer.class);
        configs.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        configs.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 100);
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    @PreDestroy
    public void shutdown() {
        // ========== Graceful Shutdown ==========
        containers.forEach(container -> {
            try {
                container.stop();
                log.info("Consumer stopped");
            } catch (Exception e) {
                log.error("Failed to stop consumer", e);
            }
        });
        executorService.shutdown();
    }
}
```

---

## 📝 **4.9 PRACTICE EXERCISES**

### Exercise 1: Consumer Configuration

<details>
<summary><b>Scenario: Fraud Detection Consumer</b></summary>

**Requirement**: 
- Real-time fraud detection
- Must process within 100ms
- No data loss allowed
- Stateful (maintains user patterns)

**Solution**:
```java
@Configuration
public class FraudDetectionConsumerConfig {
    
    @Bean
    public ConsumerFactory<String, FraudEvent> fraudConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // ✅ Low latency
        configs.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 1);
        configs.put(ConsumerConfig.FETCH_MAX_WAIT_MS_CONFIG, 10);
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 10);
        
        // ✅ No data loss
        configs.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        configs.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        
        // ✅ Stateful with sticky assignment
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.StickyAssignor");
        
        // ✅ Exactly-once for fraud detection
        configs.put(ConsumerConfig.ISOLATION_LEVEL_CONFIG, "read_committed");
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
}
```
</details>

### Exercise 2: Consumer Rebalance Handling

<details>
<summary><b>Scenario: Account Balance Consumer with Cache</b></summary>

**Requirement**:
- Maintains account balances in local cache
- Rebalance must not lose state
- Must handle failover gracefully

**Solution**:
```java
@Component
public class AccountBalanceConsumer {
    
    private final Map<String, BigDecimal> balanceCache = 
        new ConcurrentHashMap<>();
    
    @KafkaListener(topics = "account-balance-updates")
    public void consumeBalanceUpdate(BalanceUpdateEvent event) {
        // Update local cache
        balanceCache.put(event.getAccountId(), event.getNewBalance());
        
        // Process business logic
        processBalanceUpdate(event);
    }
    
    @EventListener
    public void handleRebalance(RebalanceEvent event) {
        if (event.getState().equals(RebalanceState.BEFORE_REBALANCE)) {
            // Save cache to persistent storage
            balanceCache.entrySet().forEach(entry ->
                cacheRepository.save(entry.getKey(), entry.getValue())
            );
            log.info("Cache persisted before rebalance");
        }
    }
}
```
</details>

### Exercise 3: Error Handling Strategy

<details>
<summary><b>Scenario: Payment Processing Consumer</b></summary>

**Requirement**:
- Handle payment requests
- Must retry on network errors
- Must not retry on validation errors
- Must alert on critical errors

**Solution**:
```java
@Service
public class PaymentConsumer {
    
    @KafkaListener(topics = "payments")
    @Retryable(value = {NetworkException.class}, maxAttempts = 5)
    public void consumePayment(PaymentEvent payment) {
        try {
            // Validate payment
            if (!isValid(payment)) {
                throw new ValidationException("Invalid payment");
            }
            
            // Process payment
            paymentService.process(payment);
            
        } catch (ValidationException e) {
            // ❌ Don't retry, send to DLQ
            dlqService.sendToDLQ(payment, e);
            throw e; // Will not retry
            
        } catch (NetworkException e) {
            // ✅ Retry on network errors
            throw e; // Will retry
        }
    }
}
```
</details>

---

## 🎯 **MODULE 4 COMPLETE!**

### Key Takeaways:
1. ✅ **Manual offset management** is critical for banking
2. ✅ **Consumer groups** enable parallel processing
3. ✅ **Rebalance listeners** maintain state during rebalancing
4. ✅ **Exactly-once** requires both DB and Kafka transactions
5. ✅ **DLQ** handles unrecoverable errors
6. ✅ **Partition assignment** affects performance and state management

---

## 📚 **NEXT: MODULE 5 - SPRING BOOT INTEGRATION**

In Module 5, we'll cover:
- Spring Kafka setup and configuration
- KafkaTemplate usage
- @KafkaListener annotation in depth
- Consumer/producer factories
- Error handling with Spring Kafka
- Testing with Embedded Kafka

**Ready to proceed to Module 5, or do you have questions about this module?** 🤔