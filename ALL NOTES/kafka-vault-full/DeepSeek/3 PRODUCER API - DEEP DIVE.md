# 📚 **MODULE 3: PRODUCER API - DEEP DIVE**

---

## 🎯 **Module 3 Learning Objectives**

By the end of this module, you'll understand:
- Producer configuration parameters in depth
- Different acknowledgment strategies
- Idempotent producers and exactly-once semantics
- **Banking-specific producer patterns**
- Error handling and retry strategies
- Performance optimization for high-throughput banking systems

---

## 🏗️ **3.1 KAFKA PRODUCER ARCHITECTURE**

### Producer Internal Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                          PRODUCER APPLICATION                      │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    SEND() METHOD                            │   │
│  │                                                              │   │
│  │  ┌──────────┐     ┌──────────┐     ┌──────────────┐       │   │
│  │  │Producer  │     │Record    │     │ Serialization │       │   │
│  │  │Record    │───▶ │Accumulator│───▶ │   & Metadata │       │   │
│  │  │Builder  │     │Buffer    │     │              │       │   │
│  │  └──────────┘     └──────────┘     └──────────────┘       │   │
│  │                           │                    │           │   │
│  │                           ▼                    ▼           │   │
│  │  ┌────────────────────────────────────────────────┐       │   │
│  │  │              PARTITIONER                     │       │   │
│  │  │         (Determines target partition)        │       │   │
│  │  └────────────────────────────────────────────────┘       │   │
│  │                                                           │   │
│  │  ┌─────────────────────────────────────────────────┐      │   │
│  │  │            SENDER THREAD                       │      │   │
│  │  │                                                │      │   │
│  │  │  ┌───────────┐  ┌───────────┐  ┌──────────┐  │      │   │
│  │  │  │  Batch 1  │  │  Batch 2  │  │  Batch 3 │  │      │   │
│  │  │  │ (Part 0)  │  │ (Part 1)  │  │ (Part 2) │  │      │   │
│  │  │  └───────────┘  └───────────┘  └──────────┘  │      │   │
│  │  └─────────────────────────────────────────────────┘      │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                              │                                     │
│                              ▼                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    NETWORK LAYER                           │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘

Key Components:
1. Record Accumulator: Batches records before sending
2. Serializer: Converts objects to bytes
3. Partitioner: Decides which partition to send to
4. Sender Thread: Handles network I/O
5. Compression: Reduces network bandwidth
```

---

## ⚙️ **3.2 PRODUCER CONFIGURATIONS - COMPLETE REFERENCE**

### Essential Configuration Parameters

```java
@Configuration
public class BankingProducerConfig {
    
    @Value("${kafka.bootstrap.servers}")
    private String bootstrapServers;
    
    @Bean
    public ProducerFactory<String, TransactionEvent> producerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // ========== 1. BASIC CONFIGURATION ==========
        configs.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, 
                    "broker1:9092,broker2:9092,broker3:9092");
        configs.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG,
                    StringSerializer.class);
        configs.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG,
                    JsonSerializer.class);
        
        // ========== 2. ACKNOWLEDGMENT & DURABILITY ==========
        // Banking: Use acks=all for financial data
        configs.put(ProducerConfig.ACKS_CONFIG, "all"); 
        // Options: "0" (fire-and-forget), "1" (leader only), "all" (all replicas)
        
        // ========== 3. IDEMPOTENCE ==========
        // Critical for banking: Prevent duplicate transactions
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        configs.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // ========== 4. RETRY & ERROR HANDLING ==========
        configs.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
        configs.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 100);
        configs.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
        configs.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        
        // ========== 5. BATCHING & BUFFER ==========
        configs.put(ProducerConfig.BATCH_SIZE_CONFIG, 16384); // 16KB
        configs.put(ProducerConfig.LINGER_MS_CONFIG, 10); // 10ms
        configs.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 33554432); // 32MB
        configs.put(ProducerConfig.MAX_REQUEST_SIZE_CONFIG, 1048576); // 1MB
        
        // ========== 6. COMPRESSION ==========
        // Banking: Use LZ4 for best balance
        configs.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "lz4");
        // Options: "none", "gzip", "snappy", "lz4", "zstd"
        
        // ========== 7. PARTITIONING ==========
        configs.put(ProducerConfig.PARTITIONER_CLASS_CONFIG,
                    BankingPartitioner.class);
        
        // ========== 8. TIMEOUTS ==========
        configs.put(ProducerConfig.MAX_BLOCK_MS_CONFIG, 60000);
        configs.put(ProducerConfig.METADATA_MAX_AGE_CONFIG, 300000);
        
        // ========== 9. SECURITY (Banking) ==========
        configs.put(CommonClientConfigs.SECURITY_PROTOCOL_CONFIG, "SSL");
        configs.put(SslConfigs.SSL_TRUSTSTORE_LOCATION_CONFIG, 
                    "/etc/ssl/kafka.client.truststore.jks");
        configs.put(SslConfigs.SSL_TRUSTSTORE_PASSWORD_CONFIG, 
                    "${KAFKA_TRUSTSTORE_PASSWORD}");
        configs.put(SslConfigs.SSL_KEYSTORE_LOCATION_CONFIG,
                    "/etc/ssl/kafka.client.keystore.jks");
        configs.put(SslConfigs.SSL_KEYSTORE_PASSWORD_CONFIG,
                    "${KAFKA_KEYSTORE_PASSWORD}");
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
}
```

### Configuration Decision Matrix

| Configuration | Banking Recommendation | Reason |
|---------------|----------------------|---------|
| `acks=all` | ✅ **MANDATORY** | No data loss on broker failure |
| `enable.idempotence=true` | ✅ **MANDATORY** | Prevent duplicate transactions |
| `retries=MAX_INT` | ✅ **Critical** | Transactions must eventually succeed |
| `compression=lz4` | ✅ **Recommended** | 70% space savings with low CPU |
| `max.in.flight=5` | ✅ **Only with idempotence** | Maintains throughput |
| `batch.size=16KB` | ⚠️ **Tune based on load** | Balance latency/throughput |
| `linger.ms=10` | ⚠️ **Tune based on load** | 10ms is good for banking |
| `delivery.timeout.ms=120s` | ✅ **Critical** | Long timeouts for resilience |

---

## 🔄 **3.3 ACKNOWLEDGMENTS (acks) - DEEP DIVE**

### Understanding acks=0, 1, all

```
┌─────────────────────────────────────────────────────────────────────┐
│                     acks=0 (Fire-and-Forget)                       │
│                                                                     │
│  Producer ─────▶ Broker ────▶ Partition                            │
│     │            │                                                 │
│     └─── Success (No waiting)                                      │
│                                                                     │
│  💀 Risk: Data loss if broker fails before write                   │
│  ❌ Banking: NEVER USE - Money could disappear!                    │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                     acks=1 (Leader Acknowledgment)                 │
│                                                                     │
│  Producer ────▶ Leader ────▶ Follower1                           │
│     │           │            │                                     │
│     │           └─── ACK     │                                     │
│     │           │            └─── Follower2                       │
│     │           │                                                 │
│     └─── Success (Leader confirms)                                │
│                                                                     │
│  ⚠️ Risk: Data loss if leader fails before followers replicate     │
│  ⚠️ Banking: Use only for non-critical notifications              │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                     acks=all (All Replicas)                        │
│                                                                     │
│  Producer ────▶ Leader ────▶ Follower1 ────▶ Follower2           │
│     │           │            │            │                        │
│     │           └─── ACK (Only after all replicas)                │
│     │                                                              │
│     └─── Success (Guaranteed durability)                          │
│                                                                     │
│  ✅ Banking: MANDATORY for financial transactions                  │
│  ✅ Risk: Slight latency increase, but worth it                    │
└─────────────────────────────────────────────────────────────────────┘
```

### Banking Implementation with acks=all

```java
@Service
@Slf4j
public class BankingTransactionProducer {
    
    private final KafkaTemplate<String, TransactionEvent> kafkaTemplate;
    private final TransactionMetrics metrics;
    
    public void sendTransaction(TransactionEvent event) {
        // ========== Banking: Exactly-once with acks=all ==========
        
        ProducerRecord<String, TransactionEvent> record = 
            new ProducerRecord<>("banking-transactions.transfers",
                                event.getCustomerId(), // Partition key
                                event);
        
        // Add headers for traceability
        record.headers()
            .add("transactionId", event.getTransactionId().getBytes())
            .add("timestamp", Instant.now().toString().getBytes())
            .add("source", "transaction-service".getBytes());
        
        // Send with proper error handling
        ListenableFuture<SendResult<String, TransactionEvent>> future = 
            kafkaTemplate.send(record);
        
        future.addCallback(
            // Success callback
            result -> {
                // 1. Log successful transaction
                log.info("Transaction sent successfully: {}", 
                         event.getTransactionId());
                
                // 2. Update metrics
                metrics.recordTransactionSuccess();
                
                // 3. Store in local DB (for reconciliation)
                storeTransactionRecord(event, "SENT");
            },
            // Failure callback
            throwable -> {
                // 1. Log failure
                log.error("Failed to send transaction: {}", 
                          event.getTransactionId(), throwable);
                
                // 2. Update metrics
                metrics.recordTransactionFailure();
                
                // 3. Determine retry strategy
                if (isRetriableException(throwable)) {
                    // 4. Schedule retry with backoff
                    scheduleRetry(event);
                } else {
                    // 5. Send to DLQ or manual intervention
                    sendToDeadLetterQueue(event, throwable);
                }
            }
        );
    }
}
```

---

## 🔐 **3.4 IDEMPOTENT PRODUCER**

### What is Idempotence?

**Definition**: A producer that can send the same message multiple times without causing duplicate processing.

### Banking Scenario: Duplicate Transaction Disaster

```
Scenario: Customer transfers $1000

Without Idempotence:
  ┌─────────────────────────────────────────────────────────────┐
  │  Send #1: $1000 transfer → SUCCESS                        │
  │  Network Timeout → Producer assumes failure               │
  │  Send #2: $1000 transfer → SUCCESS                        │
  │                                                           │
  │  💀 Result: $2000 debited, Customer lost $1000           │
  └─────────────────────────────────────────────────────────────┘

With Idempotence:
  ┌─────────────────────────────────────────────────────────────┐
  │  Send #1: $1000 transfer → SUCCESS                        │
  │  Network Timeout → Producer retries with same sequence ID│
  │  Send #2: Same transaction → Broker rejects duplicate     │
  │                                                           │
  │  ✅ Result: $1000 debited exactly once                   │
  └─────────────────────────────────────────────────────────────┘
```

### Idempotent Producer Configuration

```java
@Configuration
public class IdempotentProducerConfig {
    
    @Bean
    public ProducerFactory<String, TransactionEvent> idempotentProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // ========== 1. Enable Idempotence ==========
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        // This automatically sets:
        //   - acks = all
        //   - retries = Integer.MAX_VALUE
        //   - max.in.flight.requests.per.connection = 5 (or <=5)
        
        // ========== 2. Transactional ID (For exactly-once) ==========
        configs.put(ProducerConfig.TRANSACTIONAL_ID_CONFIG, 
                    "banking-transaction-producer-" + UUID.randomUUID());
        
        // ========== 3. Transaction Timeout ==========
        configs.put(ProducerConfig.TRANSACTION_TIMEOUT_CONFIG, 60000);
        
        // ========== 4. Idempotence-specific configurations ==========
        // Maximum in-flight requests when idempotence is enabled
        configs.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // Producer ID and Epoch (managed automatically)
        // These ensure unique sequence numbers per producer
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
}
```

### How Idempotence Works

```
┌─────────────────────────────────────────────────────────────────────┐
│                     IDEMPOTENT PRODUCER FLOW                       │
│                                                                     │
│  Producer ──────────────────────────────────────▶ Broker           │
│     │                                                               │
│     ├── 1. Initialize → Gets PID (Producer ID)                    │
│     │                                                               │
│     ├── 2. Send Message #1                                        │
│     │    └── PID:123, Sequence:0, Data: TX-001                   │
│     │                                                               │
│     ├── 3. Send Message #2                                        │
│     │    └── PID:123, Sequence:1, Data: TX-002                   │
│     │                                                               │
│     ├── 4. Send Message #1 Again (Retry)                          │
│     │    └── PID:123, Sequence:0, Data: TX-001                   │
│     │    └── Broker: "Already received Sequence 0 from PID 123"  │
│     │    └── ✅ Duplicate ignored                                 │
│     │                                                               │
│     ├── 5. Send Message #3                                        │
│     │    └── PID:123, Sequence:2, Data: TX-003                   │
│     │                                                               │
│     └── ✅ All messages processed exactly-once                    │
│                                                                     │
│  Broker maintains:                                                 │
│    - PID: 123                                                      │
│    - Last Sequence: 2                                             │
│    - Batch of sequence numbers received                           │
└─────────────────────────────────────────────────────────────────────┘
```

### Transactional Producer (Exactly-Once in Banking)

```java
@Service
@Slf4j
public class TransactionalBankingProducer {
    
    private final KafkaTemplate<String, TransactionEvent> kafkaTemplate;
    
    @Transactional
    public void processTransfer(TransferRequest request) {
        // ========== Bank Transfer: Exactly-Once Transaction ==========
        
        try {
            // 1. Begin Kafka transaction
            kafkaTemplate.executeInTransaction(operations -> {
                
                // 2. Send withdrawal event
                TransactionEvent withdrawalEvent = TransactionEvent.builder()
                    .transactionId(request.getTransactionId())
                    .type(TransactionType.WITHDRAWAL)
                    .accountId(request.getFromAccount())
                    .amount(request.getAmount())
                    .build();
                
                operations.send("banking-transactions.withdrawals",
                               request.getCustomerId(), withdrawalEvent);
                
                // 3. Send deposit event
                TransactionEvent depositEvent = TransactionEvent.builder()
                    .transactionId(request.getTransactionId())
                    .type(TransactionType.DEPOSIT)
                    .accountId(request.getToAccount())
                    .amount(request.getAmount())
                    .build();
                
                operations.send("banking-transactions.deposits",
                               request.getCustomerId(), depositEvent);
                
                // 4. Send audit event
                AuditEvent auditEvent = AuditEvent.builder()
                    .transactionId(request.getTransactionId())
                    .action("TRANSFER")
                    .amount(request.getAmount())
                    .timestamp(Instant.now())
                    .build();
                
                operations.send("banking-audit.transactions",
                               auditEvent);
                
                // 5. All messages succeed together or fail together
                return true;
            });
            
            log.info("Transaction completed successfully: {}", 
                     request.getTransactionId());
                     
        } catch (Exception e) {
            log.error("Transaction failed, rolling back: {}", 
                      request.getTransactionId(), e);
            // All operations rolled back automatically
            throw new TransactionException("Failed to process transfer", e);
        }
    }
    
    // ========== 2PC (Two-Phase Commit) Implementation ==========
    
    @Bean
    public KafkaTransactionManager<String, TransactionEvent> 
            transactionManager(ProducerFactory<String, TransactionEvent> pf) {
        KafkaTransactionManager<String, TransactionEvent> tm = 
            new KafkaTransactionManager<>(pf);
        
        // Enable transactions
        tm.setTransactionSynchronization(
            AbstractPlatformTransactionManager.SYNCHRONIZATION_ON_ACTUAL_TRANSACTION
        );
        
        return tm;
    }
}
```

---

## 🎯 **3.5 PARTITIONING STRATEGIES**

### Custom Partitioner for Banking

```java
@Component
public class BankingPartitioner implements Partitioner {
    
    private AtomicInteger counter = new AtomicInteger(0);
    
    @Override
    public int partition(String topic, Object key, byte[] keyBytes,
                         Object value, byte[] valueBytes, Cluster cluster) {
        
        List<PartitionInfo> partitions = cluster.partitionsForTopic(topic);
        int numPartitions = partitions.size();
        
        // ========== 1. Bank Priority Based Partitioning ==========
        TransactionEvent event = (TransactionEvent) value;
        
        // Premium customers get priority (lower partition number)
        if (event.getCustomerTier() == CustomerTier.PLATINUM) {
            // Use dedicated partitions 0-1 for platinum customers
            return Math.abs(event.getCustomerId().hashCode()) % 2;
        }
        
        if (event.getCustomerTier() == CustomerTier.GOLD) {
            // Gold customers use partitions 2-4
            return 2 + (Math.abs(event.getCustomerId().hashCode()) % 3);
        }
        
        // ========== 2. Region-Based Partitioning ==========
        // US transactions: partitions 5-7
        // EU transactions: partitions 8-10
        // Asia transactions: partitions 11-13
        
        String region = event.getRegion();
        switch (region) {
            case "US":
                return 5 + (Math.abs(event.getCustomerId().hashCode()) % 3);
            case "EU":
                return 8 + (Math.abs(event.getCustomerId().hashCode()) % 3);
            case "ASIA":
                return 11 + (Math.abs(event.getCustomerId().hashCode()) % 3);
            default:
                // Fallback: default partitioner
                return Math.abs(event.getCustomerId().hashCode()) % numPartitions;
        }
    }
    
    @Override
    public void close() {}
    
    @Override
    public void configure(Map<String, ?> configs) {}
}
```

### Partition Key Strategies

```java
@Service
public class PartitionKeyStrategy {
    
    // ========== Strategy 1: Customer ID (Most Common in Banking) ==========
    public String getCustomerPartitionKey(TransactionEvent event) {
        // All transactions for a customer go to same partition
        // Guarantees ordering of customer's transactions
        return event.getCustomerId();
    }
    
    // ========== Strategy 2: Account ID (Account-level ordering) ==========
    public String getAccountPartitionKey(TransactionEvent event) {
        // All transactions for an account go to same partition
        // Useful for account balance consistency
        return event.getAccountId();
    }
    
    // ========== Strategy 3: Composite Key ==========
    public String getCompositePartitionKey(TransactionEvent event) {
        // Combine customer and transaction type
        // Ensures related events processed together
        return event.getCustomerId() + ":" + event.getTransactionType();
    }
    
    // ========== Strategy 4: Date-Based (For Reporting) ==========
    public String getDateBasedPartitionKey(TransactionEvent event) {
        // Transactions grouped by date for batch processing
        // Useful for end-of-day reconciliation
        return LocalDate.now().toString();
    }
}
```

---

## 🔄 **3.6 ERROR HANDLING & RETRY STRATEGIES**

### Complete Error Handling Implementation

```java
@Component
@Slf4j
public class RobustTransactionProducer {
    
    private final KafkaTemplate<String, TransactionEvent> kafkaTemplate;
    private final DeadLetterQueueService dlqService;
    private final RetryTemplate retryTemplate;
    private final MetricsCollector metrics;
    
    @PostConstruct
    public void initRetryTemplate() {
        // ========== Configure Retry Template (Banking) ==========
        this.retryTemplate = RetryTemplate.builder()
            .maxAttempts(5) // Maximum retry attempts
            .exponentialBackoff(1000, 2.0, 60000) // 1s, 2s, 4s, 8s, 16s
            .retryOn(RetryableException.class)
            .notRetryOn(NonRetryableException.class)
            .build();
    }
    
    @EventListener
    public void handleTransactionRequest(TransactionEvent event) {
        try {
            // ========== Send with Retry ==========
            retryTemplate.execute(context -> {
                SendResult<String, TransactionEvent> result = 
                    kafkaTemplate.send("banking-transactions", 
                                      event.getCustomerId(), event)
                                 .get(30, TimeUnit.SECONDS);
                
                metrics.recordSuccess(context.getRetryCount());
                return result;
            });
            
            log.info("Transaction sent successfully: {}", event.getTransactionId());
            
        } catch (Exception e) {
            // ========== Handle Different Error Types ==========
            handleError(event, e);
        }
    }
    
    private void handleError(TransactionEvent event, Exception e) {
        
        // ========== Error Classification ==========
        if (isRetryableError(e)) {
            // 1. Network issues, leader election, timeout
            log.warn("Retryable error: {}", event.getTransactionId(), e);
            
            // 2. Schedule async retry (not in same thread)
            scheduleAsyncRetry(event);
            
        } else if (isValidationError(e)) {
            // 3. Schema errors, invalid data, size too large
            log.error("Validation error, sending to DLQ: {}", 
                      event.getTransactionId(), e);
            
            // 4. Move to Dead Letter Queue
            dlqService.sendToDLQ(event, e);
            
            // 5. Alert operations team
            alertOperations(event, e);
            
        } else {
            // 6. Unknown errors
            log.error("Unknown error: {}", event.getTransactionId(), e);
            
            // 7. Manual intervention needed
            manualIntervention(event, e);
        }
    }
    
    @Async
    public void scheduleAsyncRetry(TransactionEvent event) {
        // ========== Async Retry with Exponential Backoff ==========
        int attempt = 0;
        long delay = 1000; // Start with 1 second
        
        while (attempt < 5) {
            try {
                // Send with current attempt
                kafkaTemplate.send("banking-transactions", 
                                  event.getCustomerId(), event)
                             .get(30, TimeUnit.SECONDS);
                
                log.info("Async retry succeeded: {}, attempt: {}", 
                         event.getTransactionId(), attempt + 1);
                return;
                
            } catch (Exception e) {
                attempt++;
                delay *= 2; // Exponential backoff
                
                log.warn("Async retry failed: {}, attempt: {}, delay: {}ms", 
                         event.getTransactionId(), attempt, delay);
                
                try {
                    Thread.sleep(delay);
                } catch (InterruptedException ie) {
                    Thread.currentThread().interrupt();
                    break;
                }
            }
        }
        
        // Failed all retries, send to DLQ
        log.error("All retries exhausted: {}", event.getTransactionId());
        dlqService.sendToDLQ(event, new Exception("Max retries exceeded"));
    }
}
```

### Custom Exception Handler

```java
@Component
public class BankingProducerErrorHandler {
    
    @Autowired
    private DeadLetterQueueService dlqService;
    
    @Autowired
    private NotificationService notificationService;
    
    @EventListener(ProducerErrorEvent.class)
    public void handleProducerError(ProducerErrorEvent errorEvent) {
        
        // ========== 1. Log Error with Correlation ==========
        MDC.put("transactionId", errorEvent.getTransactionId());
        MDC.put("correlationId", errorEvent.getCorrelationId());
        
        log.error("Producer error - Type: {}, Message: {}", 
                  errorEvent.getErrorType(), errorEvent.getMessage());
        
        // ========== 2. Categorize Error ==========
        ErrorCategory category = categorizeError(errorEvent);
        
        switch (category) {
            case NETWORK:
                // Network issues - Retry
                scheduleRetry(errorEvent);
                break;
                
            case DATA_VALIDATION:
                // Data validation errors - DLQ
                dlqService.sendToDLQ(errorEvent);
                notificationService.notifyError("Data validation failed");
                break;
                
            case SCHEMA:
                // Schema errors - DLQ with alert
                dlqService.sendToDLQ(errorEvent);
                notificationService.alertError("Schema mismatch", errorEvent);
                break;
                
            case BROKER:
                // Broker issues - Check cluster health
                checkClusterHealth();
                if (isClusterRecoverable()) {
                    scheduleRetry(errorEvent);
                } else {
                    notificationService.alertCritical("Broker failure", errorEvent);
                }
                break;
                
            case THROTTLING:
                // Producer throttling - Backoff
                handleThrottling(errorEvent);
                break;
        }
        
        // ========== 3. Update Metrics ==========
        updateErrorMetrics(category);
        
        // ========== 4. Clear MDC ==========
        MDC.clear();
    }
}
```

---

## 📊 **3.7 PERFORMANCE OPTIMIZATION**

### Producer Performance Tuning

```java
@Configuration
public class ProducerPerformanceConfig {
    
    @Bean
    public ProducerFactory<String, TransactionEvent> 
            highPerformanceProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // ========== High-Throughput Banking Configuration ==========
        
        // 1. Batching: Optimize for throughput
        configs.put(ProducerConfig.BATCH_SIZE_CONFIG, 65536); // 64KB
        configs.put(ProducerConfig.LINGER_MS_CONFIG, 20); // 20ms
        
        // 2. Buffer: Large enough for peak load
        configs.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 134217728); // 128MB
        
        // 3. Compression: LZ4 best for banking
        configs.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "lz4");
        
        // 4. Idempotence: Required
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        configs.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // 5. Concurrency: Multiple producer instances
        configs.put(ProducerConfig.MAX_BLOCK_MS_CONFIG, 60000);
        
        // 6. Socket buffers
        configs.put(ProducerConfig.SEND_BUFFER_CONFIG, 131072); // 128KB
        configs.put(ProducerConfig.RECEIVE_BUFFER_CONFIG, 131072); // 128KB
        
        // 7. Metadata refresh
        configs.put(ProducerConfig.METADATA_MAX_AGE_CONFIG, 300000); // 5 min
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
    
    // ========== Producer Pool for High Throughput ==========
    @Bean
    public ProducerPool<String, TransactionEvent> producerPool() {
        return new ProducerPool<String, TransactionEvent>() {
            private final List<KafkaTemplate<String, TransactionEvent>> producers = 
                new ArrayList<>();
            
            private final AtomicInteger counter = new AtomicInteger(0);
            
            @PostConstruct
            public void init() {
                // Create multiple producers for high throughput
                for (int i = 0; i < 10; i++) {
                    ProducerFactory<String, TransactionEvent> pf = 
                        highPerformanceProducerFactory();
                    KafkaTemplate<String, TransactionEvent> template = 
                        new KafkaTemplate<>(pf);
                    
                    // Set producer per thread
                    template.setProducerPerThread(true);
                    producers.add(template);
                }
            }
            
            @Override
            public KafkaTemplate<String, TransactionEvent> getProducer() {
                // Round-robin load balancing
                return producers.get(counter.getAndIncrement() % producers.size());
            }
        };
    }
}
```

### Performance Metrics Collection

```java
@Component
@Slf4j
public class ProducerPerformanceMonitor {
    
    private final MeterRegistry meterRegistry;
    private final Map<String, Counter> counters = new ConcurrentHashMap<>();
    private final Map<String, Timer> timers = new ConcurrentHashMap<>();
    
    @Autowired
    public ProducerPerformanceMonitor(MeterRegistry meterRegistry) {
        this.meterRegistry = meterRegistry;
        initializeMetrics();
    }
    
    private void initializeMetrics() {
        // ========== Banking Producer Metrics ==========
        
        // 1. Throughput metrics
        Counter throughput = Counter.builder("kafka.producer.throughput")
            .description("Messages sent per second")
            .tag("topic", "banking-transactions")
            .register(meterRegistry);
        counters.put("throughput", throughput);
        
        // 2. Latency metrics
        Timer latency = Timer.builder("kafka.producer.latency")
            .description("Producer send latency")
            .tag("topic", "banking-transactions")
            .register(meterRegistry);
        timers.put("latency", latency);
        
        // 3. Error metrics
        Counter errors = Counter.builder("kafka.producer.errors")
            .description("Producer errors")
            .tag("topic", "banking-transactions")
            .tag("type", "all")
            .register(meterRegistry);
        counters.put("errors", errors);
        
        // 4. Batch size metrics
        DistributionSummary batchSize = DistributionSummary.builder(
                "kafka.producer.batch.size")
            .description("Batch size in bytes")
            .baseUnit("bytes")
            .register(meterRegistry);
        
        // 5. Retry metrics
        Counter retries = Counter.builder("kafka.producer.retries")
            .description("Number of retries")
            .tag("topic", "banking-transactions")
            .register(meterRegistry);
        counters.put("retries", retries);
    }
    
    @EventListener
    public void recordSendSuccess(TransactionSentEvent event) {
        // Record success
        counters.get("throughput").increment();
        timers.get("latency").record(event.getLatency(), TimeUnit.MILLISECONDS);
        
        // Record batch size
        if (event.getBatchSize() > 0) {
            // Update batch size metrics
        }
    }
    
    @EventListener
    public void recordSendError(ProducerErrorEvent event) {
        // Record error with type
        Counter errorCounter = Counter.builder("kafka.producer.errors")
            .tag("type", event.getErrorType())
            .register(meterRegistry);
        errorCounter.increment();
        
        if (event.isRetry()) {
            counters.get("retries").increment();
        }
    }
    
    @Scheduled(fixedDelay = 60000)
    public void reportPerformance() {
        // ========== Generate Performance Report ==========
        
        double throughput = counters.get("throughput").count() / 60.0;
        double avgLatency = timers.get("latency").mean(TimeUnit.MILLISECONDS);
        double errorRate = counters.get("errors").count() / 
                          (counters.get("throughput").count() + 
                           counters.get("errors").count()) * 100;
        
        log.info("""
            \n========== PRODUCER PERFORMANCE REPORT ==========
            Throughput: {:.2f} msg/sec
            Average Latency: {:.2f} ms
            Error Rate: {:.2f}%
            Total Messages: {}
            Total Errors: {}
            ================================================
            """, 
            throughput, avgLatency, errorRate,
            counters.get("throughput").count(),
            counters.get("errors").count());
        
        // Alert if performance degrades
        if (errorRate > 1.0) {
            alertOperations("High error rate: " + errorRate + "%");
        }
        
        if (avgLatency > 100) {
            alertOperations("High latency: " + avgLatency + "ms");
        }
    }
}
```

---

## 🏦 **3.8 BANKING PRODUCER BEST PRACTICES**

### Complete Banking Producer Service

```java
@Service
@Slf4j
public class BankingProducerService {
    
    @Autowired
    private KafkaTemplate<String, TransactionEvent> kafkaTemplate;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @Autowired
    private TransactionRepository transactionRepository;
    
    @Autowired
    private CircuitBreakerFactory circuitBreakerFactory;
    
    private final CircuitBreaker circuitBreaker;
    
    public BankingProducerService() {
        this.circuitBreaker = circuitBreakerFactory.create("kafka-producer");
    }
    
    // ========== Banking Transaction Producer ==========
    
    @EventListener
    @Async
    public void produceTransaction(TransactionEvent event) {
        // 1. Validate event
        if (!isValidTransaction(event)) {
            log.error("Invalid transaction event: {}", event);
            return;
        }
        
        // 2. Store in local DB (for audit and retry)
        transactionRepository.save(
            TransactionRecord.builder()
                .transactionId(event.getTransactionId())
                .status("PRODUCING")
                .createdAt(Instant.now())
                .payload(event)
                .build()
        );
        
        // 3. Send with circuit breaker
        circuitBreaker.run(
            () -> sendToKafka(event),
            throwable -> handleCircuitBreakerOpen(event, throwable)
        );
    }
    
    private void sendToKafka(TransactionEvent event) {
        try {
            // 1. Build producer record
            ProducerRecord<String, TransactionEvent> record = 
                new ProducerRecord<>(
                    "banking-transactions.transfers",
                    event.getCustomerId(),
                    event
                );
            
            // 2. Add metadata headers
            record.headers()
                .add("event-type", "TRANSACTION".getBytes())
                .add("version", "1.0".getBytes())
                .add("producer-id", 
                     InetAddress.getLocalHost().getHostName().getBytes());
            
            // 3. Send synchronously with timeout
            SendResult<String, TransactionEvent> result = 
                kafkaTemplate.send(record)
                    .get(30, TimeUnit.SECONDS);
            
            // 4. Log success
            log.info("Transaction produced successfully: {}", 
                     event.getTransactionId());
            
            // 5. Update local DB
            transactionRepository.updateStatus(
                event.getTransactionId(), 
                "PRODUCED", 
                result.getRecordMetadata().offset()
            );
            
        } catch (TimeoutException e) {
            log.error("Kafka timeout for transaction: {}", 
                      event.getTransactionId(), e);
            throw new RetryableException("Kafka timeout", e);
            
        } catch (Exception e) {
            log.error("Failed to produce transaction: {}", 
                      event.getTransactionId(), e);
            throw new NonRetryableException("Kafka error", e);
        }
    }
    
    private void handleCircuitBreakerOpen(TransactionEvent event, 
                                          Throwable throwable) {
        log.error("Circuit breaker open for transaction: {}", 
                  event.getTransactionId(), throwable);
        
        // 1. Store in fallback location
        transactionRepository.updateStatus(
            event.getTransactionId(), 
            "FALLBACK", 
            null
        );
        
        // 2. Publish to backup queue (e.g., Redis)
        backupQueueService.publish(event);
        
        // 3. Alert operations
        alertOperations("Circuit breaker open", event);
        
        // 4. Schedule recovery
        scheduleRecovery(event);
    }
    
    // ========== Transaction Validation ==========
    private boolean isValidTransaction(TransactionEvent event) {
        return event != null
            && event.getTransactionId() != null
            && event.getAmount() > 0
            && event.getAmount() <= 10000000 // $10M max
            && event.getCustomerId() != null
            && event.getAccountId() != null;
    }
    
    // ========== Recovery Service ==========
    @Scheduled(fixedDelay = 60000)
    public void recoverFailedTransactions() {
        List<TransactionRecord> failedTransactions = 
            transactionRepository.findByStatusIn(
                Arrays.asList("FAILED", "FALLBACK", "RETRY")
            );
        
        for (TransactionRecord record : failedTransactions) {
            try {
                TransactionEvent event = record.getPayload();
                log.info("Recovering transaction: {}", 
                         event.getTransactionId());
                
                // Reprocess
                produceTransaction(event);
                
            } catch (Exception e) {
                log.error("Recovery failed for transaction: {}", 
                          record.getTransactionId(), e);
                
                // Increment retry count
                record.setRetryCount(record.getRetryCount() + 1);
                
                if (record.getRetryCount() >= 5) {
                    // Max retries exceeded, manual intervention
                    record.setStatus("MANUAL_REVIEW");
                    alertManualReview(record);
                }
                
                transactionRepository.save(record);
            }
        }
    }
}
```

---

## 📝 **3.9 PRACTICE EXERCISES**

### Exercise 1: Producer Configuration

<details>
<summary><b>Scenario: High-Value Transaction Producer</b></summary>

**Requirement**: 
- High-value transactions (> $100,000) require stricter guarantees
- Must never lose data
- Must never duplicate
- Latency can be higher (up to 2 seconds)

**Solution**:
```java
@Configuration
public class HighValueProducerConfig {
    
    @Bean
    public ProducerFactory<String, TransactionEvent> 
            highValueProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // ✅ acks=all for no data loss
        configs.put(ProducerConfig.ACKS_CONFIG, "all");
        
        // ✅ Idempotence for no duplicates
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        configs.put(ProducerConfig.TRANSACTIONAL_ID_CONFIG, 
                    "high-value-producer");
        
        // ✅ Longer timeouts for high-value
        configs.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 60000); // 60s
        configs.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000); // 2min
        
        // ✅ Retry forever
        configs.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
        
        // ❌ No batching (latency sensitive)
        configs.put(ProducerConfig.LINGER_MS_CONFIG, 0);
        configs.put(ProducerConfig.BATCH_SIZE_CONFIG, 0);
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
}
```
</details>

### Exercise 2: Error Handling Strategy

<details>
<summary><b>Scenario: Mobile Banking API Producer</b></summary>

**Requirement**:
- Mobile app transactions
- Must handle 1000 TPS
- Mobile network may be unreliable
- Need fast response (< 100ms)

**Solution**:
```java
@Service
public class MobileTransactionProducer {
    
    // ✅ Async sending with callback
    public void sendMobileTransaction(TransactionEvent event) {
        ListenableFuture<SendResult<String, TransactionEvent>> future = 
            kafkaTemplate.send("mobile-transactions", 
                              event.getCustomerId(), event);
        
        // ✅ Immediate response (don't wait for Kafka)
        future.addCallback(
            result -> log.info("Mobile transaction sent: {}", 
                               event.getTransactionId()),
            throwable -> {
                // ✅ Store for later retry
                pendingTransactionService.store(event);
                log.warn("Mobile transaction pending: {}", 
                         event.getTransactionId());
            }
        );
    }
}
```
</details>

### Exercise 3: Partitioning for Regional Banks

<details>
<summary><b>Scenario: Global Bank with Regional Processing</b></summary>

**Requirement**:
- US, EU, APAC regions
- Regional processing for compliance
- Cross-border transactions need special handling

**Solution**:
```java
@Component
public class GlobalBankPartitioner implements Partitioner {
    
    @Override
    public int partition(String topic, Object key, byte[] keyBytes,
                         Object value, byte[] valueBytes, Cluster cluster) {
        
        TransactionEvent event = (TransactionEvent) value;
        int numPartitions = cluster.partitionsForTopic(topic).size();
        
        // 1. US transactions: 0-10
        // 2. EU transactions: 11-20
        // 3. APAC transactions: 21-30
        // 4. Cross-border: 31-40
        
        if (event.isCrossBorder()) {
            return 31 + (Math.abs(event.getCustomerId().hashCode()) % 10);
        }
        
        switch (event.getRegion()) {
            case "US":
                return Math.abs(event.getCustomerId().hashCode()) % 11;
            case "EU":
                return 11 + (Math.abs(event.getCustomerId().hashCode()) % 10);
            case "APAC":
                return 21 + (Math.abs(event.getCustomerId().hashCode()) % 10);
            default:
                return Math.abs(event.getCustomerId().hashCode()) % numPartitions;
        }
    }
}
```
</details>

---

## 🎯 **MODULE 3 COMPLETE!**

### Key Takeaways:
1. ✅ **acks=all** is mandatory for financial transactions
2. ✅ **Idempotence** prevents duplicate transactions
3. ✅ **Transactional producers** enable exactly-once
4. ✅ **Custom partitioning** for business requirements
5. ✅ **Robust error handling** with retries and DLQ
6. ✅ **Performance monitoring** for SLA compliance

---

## 📚 **NEXT: MODULE 4 - CONSUMER API**

In Module 4, we'll cover:
- Consumer groups and group coordination
- Partition assignment strategies
- Offset management
- Exactly-once consumption
- Consumer rebalancing
- Banking consumer patterns

**Ready to proceed to Module 4, or do you have questions about this module?** 🤔