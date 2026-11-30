# 📚 **MODULE 8: ADVANCED TOPICS**

---

## 🎯 **Module 8 Learning Objectives**

By the end of this module, you'll understand:
- Kafka Streams for real-time stream processing
- Kafka Connect for data integration
- Schema Registry management & evolution
- Multi-cluster replication & disaster recovery
- Advanced exactly-once semantics
- Performance optimization patterns
- **Banking-specific advanced use cases**

---

## 🌊 **8.1 KAFKA STREAMS - REAL-TIME PROCESSING**

### Kafka Streams Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         KAFKA STREAMS APPLICATION                          │
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │                    STREAM PROCESSING TOPOLOGY                        │ │
│  │                                                                       │ │
│  │  Input Topic: transactions.transfers                                 │ │
│  │         │                                                             │ │
│  │         ▼                                                             │ │
│  │  ┌─────────────────────────────────────────────────────────────┐    │ │
│  │  │  KStream<String, TransactionEvent>                          │    │ │
│  │  │    - Filter: amount > $10,000                               │    │ │
│  │  │    - Map: Extract customerId, amount, timestamp             │    │ │
│  │  └─────────────────────────────────────────────────────────────┘    │ │
│  │         │                                                             │ │
│  │         ▼                                                             │ │
│  │  ┌─────────────────────────────────────────────────────────────┐    │ │
│  │  │  GROUP BY customerId (Windowed Aggregation)                 │    │ │
│  │  │    - 1-hour tumbling windows                                │    │ │
│  │  │    - Count transactions                                      │    │ │
│  │  │    - Sum amounts                                             │    │ │
│  │  └─────────────────────────────────────────────────────────────┘    │ │
│  │         │                                                             │ │
│  │         ▼                                                             │ │
│  │  ┌─────────────────────────────────────────────────────────────┐    │ │
│  │  │  KTable<String, CustomerAggregation>                        │    │ │
│  │  │    - Materialized view                                       │    │ │
│  │  │    - Queryable state store                                   │    │ │
│  │  └─────────────────────────────────────────────────────────────┘    │ │
│  │         │                                                             │ │
│  │         ▼                                                             │ │
│  │  Output Topic: customer-activity-summary                             │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Banking Stream Processing Implementation

```java
@Configuration
@EnableKafkaStreams
@Slf4j
public class BankingStreamProcessor {
    
    @Autowired
    private StreamsBuilder streamsBuilder;
    
    @Value("${kafka.topics.transaction}")
    private String transactionTopic;
    
    @Value("${kafka.topics.fraud}")
    private String fraudTopic;
    
    @Value("${kafka.topics.analytics}")
    private String analyticsTopic;
    
    // ========== 1. REAL-TIME FRAUD DETECTION STREAM ==========
    
    @Bean
    public KStream<String, FraudAlert> fraudDetectionStream() {
        // 1. Create stream from transaction topic
        KStream<String, TransactionEvent> transactionStream = 
            streamsBuilder.stream(transactionTopic, 
                Consumed.with(Serdes.String(), 
                             new JsonSerde<>(TransactionEvent.class)));
        
        // 2. Process for fraud detection
        KStream<String, FraudAlert> fraudStream = transactionStream
            // 2a. Filter high-value transactions
            .filter((key, value) -> 
                value.getAmount().compareTo(BigDecimal.valueOf(10000)) > 0)
            
            // 2b. Group by customer for pattern detection
            .groupBy((key, value) -> value.getCustomerId(),
                     Grouped.with(Serdes.String(), 
                                 new JsonSerde<>(TransactionEvent.class)))
            
            // 2c. Windowed aggregation (1-hour windows)
            .windowedBy(TimeWindows.of(Duration.ofHours(1)))
            
            // 2d. Aggregate transaction patterns
            .aggregate(
                CustomerActivity::new,
                (customerId, event, activity) -> {
                    activity.addTransaction(event);
                    return activity;
                },
                Materialized.<String, CustomerActivity, WindowStore<Bytes, byte[]>>as(
                    "customer-activity-store")
                    .withKeySerde(Serdes.String())
                    .withValueSerde(new JsonSerde<>(CustomerActivity.class))
            )
            
            // 2e. Convert back to stream
            .toStream()
            
            // 2f. Detect fraud patterns
            .filter((windowedKey, activity) -> 
                detectFraudPattern(activity))
            
            // 2g. Create fraud alerts
            .map((windowedKey, activity) -> {
                FraudAlert alert = FraudAlert.builder()
                    .customerId(windowedKey.key())
                    .windowStart(windowedKey.window().startTime())
                    .windowEnd(windowedKey.window().endTime())
                    .transactionCount(activity.getTransactionCount())
                    .totalAmount(activity.getTotalAmount())
                    .riskScore(calculateRiskScore(activity))
                    .timestamp(Instant.now())
                    .build();
                
                return KeyValue.pair(windowedKey.key(), alert);
            });
        
        // 3. Send fraud alerts to fraud topic
        fraudStream.to(fraudTopic,
            Produced.with(Serdes.String(), 
                         new JsonSerde<>(FraudAlert.class)));
        
        log.info("Fraud detection stream initialized");
        return fraudStream;
    }
    
    // ========== 2. CUSTOMER ACTIVITY ANALYTICS STREAM ==========
    
    @Bean
    public KStream<String, CustomerActivitySummary> activityAnalyticsStream() {
        KStream<String, TransactionEvent> transactionStream = 
            streamsBuilder.stream(transactionTopic,
                Consumed.with(Serdes.String(), 
                             new JsonSerde<>(TransactionEvent.class)));
        
        // 1. Enrich transactions with account type
        KStream<String, EnrichedTransaction> enrichedStream = 
            transactionStream.map((key, event) -> {
                EnrichedTransaction enriched = EnrichedTransaction.builder()
                    .transactionId(event.getTransactionId())
                    .customerId(event.getCustomerId())
                    .amount(event.getAmount())
                    .type(event.getType())
                    .timestamp(event.getTimestamp())
                    .accountType(getAccountType(event.getAccountId()))
                    .region(event.getRegion())
                    .build();
                
                return KeyValue.pair(event.getCustomerId(), enriched);
            });
        
        // 2. Aggregate by customer and account type
        KTable<String, CustomerActivitySummary> summaryTable = 
            enrichedStream
                .groupByKey(Grouped.with(Serdes.String(), 
                                         new JsonSerde<>(EnrichedTransaction.class)))
                .aggregate(
                    CustomerActivitySummary::new,
                    (customerId, transaction, summary) -> {
                        summary.addTransaction(transaction);
                        return summary;
                    },
                    Materialized.<String, CustomerActivitySummary>as(
                        "customer-summary-store")
                        .withKeySerde(Serdes.String())
                        .withValueSerde(new JsonSerde<>(CustomerActivitySummary.class))
                );
        
        // 3. Send to analytics topic
        summaryTable.toStream()
            .to(analyticsTopic,
                Produced.with(Serdes.String(), 
                             new JsonSerde<>(CustomerActivitySummary.class)));
        
        log.info("Activity analytics stream initialized");
        return summaryTable.toStream();
    }
    
    // ========== 3. REAL-TIME BALANCE UPDATE STREAM ==========
    
    @Bean
    public KStream<String, BalanceUpdateEvent> balanceUpdateStream() {
        KStream<String, TransactionEvent> transactionStream = 
            streamsBuilder.stream(transactionTopic,
                Consumed.with(Serdes.String(), 
                             new JsonSerde<>(TransactionEvent.class)));
        
        // 1. Separate deposits and withdrawals
        KStream<String, BalanceUpdateEvent> balanceUpdates = 
            transactionStream
                .flatMap((key, event) -> {
                    List<KeyValue<String, BalanceUpdateEvent>> updates = 
                        new ArrayList<>();
                    
                    // Debit from account
                    if (event.getFromAccount() != null) {
                        BalanceUpdateEvent debit = BalanceUpdateEvent.builder()
                            .accountId(event.getFromAccount())
                            .amount(event.getAmount().negate())
                            .transactionId(event.getTransactionId())
                            .type("DEBIT")
                            .timestamp(event.getTimestamp())
                            .build();
                        updates.add(KeyValue.pair(event.getFromAccount(), debit));
                    }
                    
                    // Credit to account
                    if (event.getToAccount() != null) {
                        BalanceUpdateEvent credit = BalanceUpdateEvent.builder()
                            .accountId(event.getToAccount())
                            .amount(event.getAmount())
                            .transactionId(event.getTransactionId())
                            .type("CREDIT")
                            .timestamp(event.getTimestamp())
                            .build();
                        updates.add(KeyValue.pair(event.getToAccount(), credit));
                    }
                    
                    return updates;
                });
        
        // 2. Aggregate balances per account (stateful)
        KTable<String, BigDecimal> accountBalances = 
            balanceUpdates
                .groupByKey(Grouped.with(Serdes.String(), 
                                         new JsonSerde<>(BalanceUpdateEvent.class)))
                .aggregate(
                    () -> BigDecimal.ZERO,
                    (accountId, update, currentBalance) -> {
                        // Only update if transaction is processed
                        if (update.isProcessed()) {
                            return currentBalance.add(update.getAmount());
                        }
                        return currentBalance;
                    },
                    Materialized.<String, BigDecimal>as("account-balance-store")
                        .withKeySerde(Serdes.String())
                        .withValueSerde(Serdes.BigDecimal())
                );
        
        log.info("Balance update stream initialized");
        return accountBalances.toStream()
            .map((key, balance) -> 
                KeyValue.pair(key, 
                    BalanceUpdateEvent.builder()
                        .accountId(key)
                        .newBalance(balance)
                        .timestamp(Instant.now())
                        .build()));
    }
    
    // ========== 4. JOIN STREAMS - ENRICHED TRANSACTIONS ==========
    
    @Bean
    public KStream<String, EnrichedTransaction> enrichedTransactionStream() {
        // 1. Transaction stream
        KStream<String, TransactionEvent> transactionStream = 
            streamsBuilder.stream(transactionTopic,
                Consumed.with(Serdes.String(), 
                             new JsonSerde<>(TransactionEvent.class)));
        
        // 2. Customer profile table (from customer-updates topic)
        KTable<String, CustomerProfile> customerTable = 
            streamsBuilder.table("customer-profiles",
                Consumed.with(Serdes.String(), 
                             new JsonSerde<>(CustomerProfile.class)));
        
        // 3. Account table (from account-updates topic)
        KTable<String, AccountInfo> accountTable = 
            streamsBuilder.table("account-information",
                Consumed.with(Serdes.String(), 
                             new JsonSerde<>(AccountInfo.class)));
        
        // 4. Join transaction with customer info
        KStream<String, EnrichedTransaction> enrichedStream = 
            transactionStream
                // Join with customer profile (left join)
                .leftJoin(customerTable,
                    (transaction, customer) -> {
                        EnrichedTransaction enriched = EnrichedTransaction.builder()
                            .transactionId(transaction.getTransactionId())
                            .customerId(transaction.getCustomerId())
                            .amount(transaction.getAmount())
                            .type(transaction.getType())
                            .timestamp(transaction.getTimestamp())
                            .build();
                        
                        if (customer != null) {
                            enriched.setCustomerTier(customer.getTier());
                            enriched.setCustomerSince(customer.getSince());
                            enriched.setAverageBalance(customer.getAverageBalance());
                        }
                        
                        return enriched;
                    },
                    Joined.with(Serdes.String(), 
                               new JsonSerde<>(TransactionEvent.class),
                               new JsonSerde<>(CustomerProfile.class)))
                
                // Join with account info (left join)
                .leftJoin(accountTable,
                    (enriched, account) -> {
                        if (account != null) {
                            enriched.setAccountType(account.getType());
                            enriched.setBranchCode(account.getBranchCode());
                            enriched.setAccountStatus(account.getStatus());
                        }
                        return enriched;
                    },
                    Joined.with(Serdes.String(),
                               new JsonSerde<>(EnrichedTransaction.class),
                               new JsonSerde<>(AccountInfo.class)));
        
        // 5. Send enriched transactions to new topic
        enrichedStream.to("enriched-transactions",
            Produced.with(Serdes.String(), 
                         new JsonSerde<>(EnrichedTransaction.class)));
        
        log.info("Enriched transaction stream initialized");
        return enrichedStream;
    }
}
```

### Interactive Queries with Kafka Streams

```java
@RestController
@RequestMapping("/api/streams")
@Slf4j
public class StreamQueryController {
    
    @Autowired
    private KafkaStreams streams;
    
    @Autowired
    private InteractiveQueryService queryService;
    
    // ========== QUERY STATE STORE ==========
    
    @GetMapping("/customer/{customerId}/activity")
    public ResponseEntity<CustomerActivitySummary> getCustomerActivity(
            @PathVariable String customerId) {
        
        try {
            // 1. Get state store
            ReadOnlyKeyValueStore<String, CustomerActivitySummary> store = 
                streams.store(
                    StoreQueryParameters.fromNameAndType(
                        "customer-summary-store",
                        QueryableStoreTypes.keyValueStore()
                    )
                );
            
            // 2. Query by customer ID
            CustomerActivitySummary summary = store.get(customerId);
            
            if (summary == null) {
                return ResponseEntity.notFound().build();
            }
            
            return ResponseEntity.ok(summary);
            
        } catch (InvalidStateStoreException e) {
            log.error("State store not ready", e);
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).build();
        }
    }
    
    // ========== RANGE QUERY ==========
    
    @GetMapping("/customers/activity-range")
    public ResponseEntity<List<CustomerActivitySummary>> getCustomerActivityRange(
            @RequestParam String startKey,
            @RequestParam String endKey) {
        
        try {
            ReadOnlyKeyValueStore<String, CustomerActivitySummary> store = 
                streams.store(
                    StoreQueryParameters.fromNameAndType(
                        "customer-summary-store",
                        QueryableStoreTypes.keyValueStore()
                    )
                );
            
            // 2. Range query
            List<CustomerActivitySummary> results = new ArrayList<>();
            try (KeyValueIterator<String, CustomerActivitySummary> iterator = 
                     store.range(startKey, endKey)) {
                iterator.forEachRemaining(kv -> results.add(kv.value));
            }
            
            return ResponseEntity.ok(results);
            
        } catch (InvalidStateStoreException e) {
            log.error("State store not ready", e);
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).build();
        }
    }
    
    // ========== WINDOWED QUERY ==========
    
    @GetMapping("/customer/{customerId}/activity/window")
    public ResponseEntity<List<WindowedActivity>> getWindowedActivity(
            @PathVariable String customerId,
            @RequestParam long startTime,
            @RequestParam long endTime) {
        
        try {
            // 1. Get windowed state store
            ReadOnlyWindowStore<String, CustomerActivity> store = 
                streams.store(
                    StoreQueryParameters.fromNameAndType(
                        "customer-activity-store",
                        QueryableStoreTypes.windowStore()
                    )
                );
            
            // 2. Query by time range
            List<WindowedActivity> results = new ArrayList<>();
            try (WindowStoreIterator<CustomerActivity> iterator = 
                     store.fetch(customerId, startTime, endTime)) {
                iterator.forEachRemaining(kv -> {
                    WindowedActivity activity = WindowedActivity.builder()
                        .timestamp(kv.key)
                        .activity(kv.value)
                        .build();
                    results.add(activity);
                });
            }
            
            return ResponseEntity.ok(results);
            
        } catch (InvalidStateStoreException e) {
            log.error("Window store not ready", e);
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).build();
        }
    }
    
    // ========== ALL KEYS QUERY ==========
    
    @GetMapping("/customers/all-activity")
    public ResponseEntity<Map<String, CustomerActivitySummary>> getAllCustomerActivity() {
        try {
            ReadOnlyKeyValueStore<String, CustomerActivitySummary> store = 
                streams.store(
                    StoreQueryParameters.fromNameAndType(
                        "customer-summary-store",
                        QueryableStoreTypes.keyValueStore()
                    )
                );
            
            Map<String, CustomerActivitySummary> results = new HashMap<>();
            try (KeyValueIterator<String, CustomerActivitySummary> iterator = 
                     store.all()) {
                iterator.forEachRemaining(kv -> 
                    results.put(kv.key, kv.value)
                );
            }
            
            return ResponseEntity.ok(results);
            
        } catch (InvalidStateStoreException e) {
            log.error("State store not ready", e);
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).build();
        }
    }
}
```

---

## 🔌 **8.2 KAFKA CONNECT**

### Kafka Connect Configuration

```yaml
# connect-distributed.properties
bootstrap.servers=localhost:9092
group.id=connect-cluster
key.converter=org.apache.kafka.connect.json.JsonConverter
value.converter=org.apache.kafka.connect.json.JsonConverter
key.converter.schemas.enable=true
value.converter.schemas.enable=true
offset.storage.topic=connect-offsets
offset.storage.replication.factor=3
config.storage.topic=connect-configs
config.storage.replication.factor=3
status.storage.topic=connect-status
status.storage.replication.factor=3
offset.flush.interval.ms=10000
```

### JDBC Source Connector - Banking Database to Kafka

```java
@Configuration
@Slf4j
public class KafkaConnectConfig {
    
    // ========== JDBC SOURCE CONNECTOR ==========
    
    @Bean
    public ConnectorConfig jdbcSourceConnector() {
        Map<String, String> config = new HashMap<>();
        
        // 1. Basic configuration
        config.put("name", "jdbc-source-connector");
        config.put("connector.class", 
                   "io.confluent.connect.jdbc.JdbcSourceConnector");
        config.put("tasks.max", "3");
        
        // 2. Database connection
        config.put("connection.url", 
                   "jdbc:postgresql://localhost:5432/banking_db");
        config.put("connection.user", "banking_user");
        config.put("connection.password", "secure_password");
        
        // 3. Table configuration
        config.put("table.whitelist", 
                   "transactions,accounts,customers");
        config.put("mode", "timestamp+incrementing");
        config.put("timestamp.column.name", "updated_at");
        config.put("incrementing.column.name", "id");
        
        // 4. Topic configuration
        config.put("topic.prefix", "jdbc-");
        config.put("key.converter", 
                   "org.apache.kafka.connect.json.JsonConverter");
        config.put("value.converter", 
                   "org.apache.kafka.connect.json.JsonConverter");
        config.put("key.converter.schemas.enable", "false");
        config.put("value.converter.schemas.enable", "false");
        
        // 5. Polling configuration
        config.put("poll.interval.ms", "5000");
        config.put("batch.max.rows", "100");
        config.put("query.timeout.ms", "30000");
        
        // 6. Error handling
        config.put("errors.tolerance", "all");
        config.put("errors.deadletterqueue.topic.name", "connect-dlq");
        config.put("errors.deadletterqueue.context.headers.enable", "true");
        
        return new ConnectorConfig(config);
    }
    
    // ========== JDBC SINK CONNECTOR ==========
    
    @Bean
    public ConnectorConfig jdbcSinkConnector() {
        Map<String, String> config = new HashMap<>();
        
        // 1. Basic configuration
        config.put("name", "jdbc-sink-connector");
        config.put("connector.class", 
                   "io.confluent.connect.jdbc.JdbcSinkConnector");
        config.put("tasks.max", "2");
        
        // 2. Database connection
        config.put("connection.url", 
                   "jdbc:postgresql://localhost:5432/warehouse_db");
        config.put("connection.user", "warehouse_user");
        config.put("connection.password", "secure_password");
        
        // 3. Topic configuration
        config.put("topics", "enriched-transactions,customer-activity-summary");
        
        // 4. Write configuration
        config.put("insert.mode", "upsert");
        config.put("pk.mode", "record_key");
        config.put("pk.fields", "id");
        config.put("table.name.format", "${topic}_table");
        config.put("auto.create", "true");
        config.put("auto.evolve", "true");
        
        // 5. Batch configuration
        config.put("batch.size", "100");
        config.put("max.retries", "3");
        config.put("retry.backoff.ms", "1000");
        
        // 6. Data mapping
        config.put("fields.whitelist", 
                   "transactionId,customerId,amount,type,timestamp");
        
        return new ConnectorConfig(config);
    }
    
    // ========== DEBEZIUM CDC CONNECTOR ==========
    
    @Bean
    public ConnectorConfig debeziumConnector() {
        Map<String, String> config = new HashMap<>();
        
        // 1. Basic configuration
        config.put("name", "debezium-postgres-connector");
        config.put("connector.class", 
                   "io.debezium.connector.postgresql.PostgresConnector");
        config.put("tasks.max", "1");
        
        // 2. Database connection
        config.put("database.hostname", "postgresql");
        config.put("database.port", "5432");
        config.put("database.user", "banking_user");
        config.put("database.password", "secure_password");
        config.put("database.dbname", "banking_db");
        config.put("database.server.name", "banking");
        
        // 3. Table configuration
        config.put("table.include.list", 
                   "public.transactions,public.accounts,public.customers");
        
        // 4. Plugin configuration
        config.put("plugin.name", "pgoutput");
        config.put("slot.name", "debezium_slot");
        
        // 5. Snapshot configuration
        config.put("snapshot.mode", "initial");
        config.put("snapshot.locking.mode", "none");
        
        // 6. Schema configuration
        config.put("key.converter", 
                   "org.apache.kafka.connect.json.JsonConverter");
        config.put("value.converter", 
                   "org.apache.kafka.connect.json.JsonConverter");
        config.put("key.converter.schemas.enable", "true");
        config.put("value.converter.schemas.enable", "true");
        
        // 7. Event configuration
        config.put("topic.prefix", "cdc");
        config.put("include.schema.changes", "true");
        
        return new ConnectorConfig(config);
    }
}
```

### Debezium Change Data Capture

```java
@Component
@Slf4j
public class DebeziumChangeHandler {
    
    // ========== CONSUME CDC EVENTS ==========
    
    @KafkaListener(
        topics = "cdc.banking.public.transactions",
        groupId = "cdc-processor"
    )
    public void handleTransactionChange(ConsumerRecord<String, String> record) {
        try {
            // 1. Parse CDC event
            ObjectMapper mapper = new ObjectMapper();
            JsonNode event = mapper.readTree(record.value());
            
            // 2. Determine operation
            String operation = event.get("payload").get("op").asText();
            
            // 3. Process based on operation
            switch (operation) {
                case "c": // Create
                    handleInsert(event);
                    break;
                case "u": // Update
                    handleUpdate(event);
                    break;
                case "d": // Delete
                    handleDelete(event);
                    break;
                case "r": // Read (snapshot)
                    handleSnapshot(event);
                    break;
                default:
                    log.warn("Unknown operation: {}", operation);
            }
            
        } catch (Exception e) {
            log.error("Failed to process CDC event", e);
        }
    }
    
    private void handleInsert(JsonNode event) {
        JsonNode after = event.get("payload").get("after");
        String transactionId = after.get("transaction_id").asText();
        
        log.info("New transaction inserted: {}", transactionId);
        
        // Trigger downstream processing
        TransactionEvent txEvent = TransactionEvent.builder()
            .transactionId(transactionId)
            .amount(BigDecimal.valueOf(after.get("amount").asDouble()))
            .customerId(after.get("customer_id").asText())
            .build();
        
        // Publish to Kafka for further processing
        kafkaTemplate.send("cdc-transactions", txEvent);
    }
}
```

---

## 📋 **8.3 SCHEMA REGISTRY**

### Schema Registry Configuration

```yaml
# application.yml - Schema Registry Config
spring:
  kafka:
    properties:
      schema.registry.url: http://schema-registry:8081
    
    producer:
      value-serializer: io.confluent.kafka.serializers.KafkaAvroSerializer
      properties:
        schema.registry.url: ${spring.kafka.properties.schema.registry.url}
        auto.register.schemas: true
        use.latest.version: false
    
    consumer:
      value-deserializer: io.confluent.kafka.serializers.KafkaAvroDeserializer
      properties:
        schema.registry.url: ${spring.kafka.properties.schema.registry.url}
        specific.avro.reader: true
```

### Avro Schema Definition

```avro
// transaction.avsc - Avro Schema
{
  "namespace": "com.banking.avro",
  "type": "record",
  "name": "TransactionEvent",
  "doc": "Banking transaction event",
  "version": "1",
  "fields": [
    {"name": "transactionId", "type": "string", "doc": "Unique transaction identifier"},
    {"name": "customerId", "type": "string", "doc": "Customer identifier"},
    {"name": "accountId", "type": "string", "doc": "Account identifier"},
    {"name": "amount", "type": "double", "doc": "Transaction amount"},
    {"name": "currency", "type": "string", "doc": "Currency code", "default": "USD"},
    {"name": "type", "type": {
      "type": "enum",
      "name": "TransactionType",
      "symbols": ["TRANSFER", "DEPOSIT", "WITHDRAWAL", "PAYMENT"]
    }},
    {"name": "fromAccount", "type": ["null", "string"], "default": null},
    {"name": "toAccount", "type": ["null", "string"], "default": null},
    {"name": "timestamp", "type": "long", "logicalType": "timestamp-millis"},
    {"name": "status", "type": {
      "type": "enum",
      "name": "TransactionStatus",
      "symbols": ["PENDING", "PROCESSING", "COMPLETED", "FAILED", "REVERSED"]
    }},
    {"name": "metadata", "type": {
      "type": "map",
      "values": "string"
    }, "default": {}}
  ]
}
```

### Schema Evolution Management

```java
@Component
@Slf4j
public class SchemaRegistryService {
    
    @Autowired
    private SchemaRegistryClient schemaRegistryClient;
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    // ========== SCHEMA COMPATIBILITY CHECK ==========
    
    public void checkSchemaCompatibility(String subject, Schema newSchema) {
        try {
            // 1. Get current schema
            Schema currentSchema = schemaRegistryClient.getLatestSchemaMetadata(subject)
                .getSchema();
            
            // 2. Check compatibility
            Compatibility compatibility = schemaRegistryClient
                .testCompatibility(subject, newSchema);
            
            if (!compatibility.isCompatible()) {
                log.error("Schema incompatible: {}", compatibility.getMessages());
                throw new SchemaIncompatibleException("Schema evolution not allowed");
            }
            
            log.info("Schema is compatible for subject: {}", subject);
            
        } catch (Exception e) {
            log.error("Schema compatibility check failed", e);
            throw new RuntimeException("Schema compatibility check failed", e);
        }
    }
    
    // ========== SCHEMA EVOLUTION STRATEGIES ==========
    
    @Component
    public class SchemaEvolutionStrategy {
        
        // 1. BACKWARD COMPATIBLE - New schema can read old data
        public void backwardCompatibleEvolution() {
            // Add field with default value
            // Remove field (old consumers ignore)
            // Change field type (if compatible)
            
            Schema newSchema = SchemaBuilder.record("TransactionEvent")
                .fields()
                .name("transactionId").type().stringType().noDefault()
                .name("customerId").type().stringType().noDefault()
                .name("amount").type().doubleType().noDefault()
                .name("currency").type().stringType().stringDefault("USD")
                .name("newField").type().stringType().stringDefault("")
                .endRecord();
        }
        
        // 2. FORWARD COMPATIBLE - Old schema can read new data
        public void forwardCompatibleEvolution() {
            // Add field with default value
            // Only add optional fields
            // Never remove fields
            
            Schema newSchema = SchemaBuilder.record("TransactionEvent")
                .fields()
                .name("transactionId").type().stringType().noDefault()
                .name("customerId").type().stringType().noDefault()
                .name("amount").type().doubleType().noDefault()
                .name("newOptionalField").type().optional().stringType()
                .endRecord();
        }
        
        // 3. FULL COMPATIBLE - Both directions
        public void fullCompatibleEvolution() {
            // Most restrictive
            // Only add fields with defaults
            // Cannot remove or change types
        }
    }
    
    // ========== DYNAMIC SCHEMA LOADING ==========
    
    public Schema loadSchema(String subject, int version) {
        try {
            SchemaMetadata metadata = schemaRegistryClient
                .getSchemaMetadata(subject, version);
            return metadata.getSchema();
            
        } catch (Exception e) {
            log.error("Failed to load schema: {} v{}", subject, version, e);
            return null;
        }
    }
    
    // ========== SCHEMA REGISTRY METRICS ==========
    
    @Scheduled(fixedDelay = 300000) // Every 5 minutes
    public void collectSchemaMetrics() {
        try {
            // 1. Get all subjects
            List<String> subjects = schemaRegistryClient.getAllSubjects();
            
            for (String subject : subjects) {
                // 2. Get versions
                List<Integer> versions = schemaRegistryClient
                    .getAllVersions(subject);
                
                // 3. Get compatibility
                String compatibility = schemaRegistryClient
                    .getCompatibility(subject);
                
                log.info("Schema subject: {}, versions: {}, compatibility: {}",
                         subject, versions.size(), compatibility);
                
                // 4. Record metrics
                meterRegistry.gauge("schema.registry.subject.versions",
                    Tags.of("subject", subject),
                    versions.size()
                );
            }
            
        } catch (Exception e) {
            log.error("Failed to collect schema metrics", e);
        }
    }
}
```

---

## 🔄 **8.4 MULTI-CLUSTER REPLICATION**

### Cross-Cluster Replication Configuration

```java
@Configuration
@Slf4j
public class CrossClusterReplicationConfig {
    
    @Bean
    @Primary
    public KafkaTemplate<String, Object> primaryKafkaTemplate() {
        return new KafkaTemplate<>(primaryProducerFactory());
    }
    
    @Bean
    public KafkaTemplate<String, Object> secondaryKafkaTemplate() {
        return new KafkaTemplate<>(secondaryProducerFactory());
    }
    
    // ========== PRIMARY CLUSTER ==========
    
    @Bean
    public ProducerFactory<String, Object> primaryProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG,
                    "primary-broker1:9092,primary-broker2:9092");
        configs.put(ProducerConfig.ACKS_CONFIG, "all");
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        return new DefaultKafkaProducerFactory<>(configs);
    }
    
    // ========== SECONDARY CLUSTER ==========
    
    @Bean
    public ProducerFactory<String, Object> secondaryProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG,
                    "secondary-broker1:9092,secondary-broker2:9092");
        configs.put(ProducerConfig.ACKS_CONFIG, "all");
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        return new DefaultKafkaProducerFactory<>(configs);
    }
    
    // ========== REPLICATION SERVICE ==========
    
    @Service
    public class ReplicationService {
        
        @Autowired
        private KafkaTemplate<String, Object> primaryTemplate;
        
        @Autowired
        private KafkaTemplate<String, Object> secondaryTemplate;
        
        private final Set<String> replicatedTopics = Set.of(
            "banking-transactions.transfers",
            "banking-accounts",
            "banking-fraud"
        );
        
        @Scheduled(fixedDelay = 5000)
        public void replicateTopics() {
            for (String topic : replicatedTopics) {
                replicateTopic(topic);
            }
        }
        
        private void replicateTopic(String topic) {
            // 1. Consume from primary
            Consumer<String, Object> consumer = createConsumer(topic);
            
            // 2. Produce to secondary
            while (true) {
                ConsumerRecords<String, Object> records = 
                    consumer.poll(Duration.ofMillis(1000));
                
                if (records.isEmpty()) {
                    break;
                }
                
                for (ConsumerRecord<String, Object> record : records) {
                    // 3. Send to secondary
                    secondaryTemplate.send(topic, record.key(), record.value())
                        .addCallback(
                            success -> log.debug("Replicated: {}", 
                                                record.key()),
                            failure -> log.error("Replication failed", failure)
                        );
                }
                
                // 4. Commit offsets
                consumer.commitSync();
            }
            
            consumer.close();
        }
    }
}
```

---

## 🎯 **8.5 EXACTLY-ONCE SEMANTICS - ADVANCED**

### Transactional Exactly-Once Implementation

```java
@Service
@Slf4j
public class ExactlyOnceProcessor {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private TransactionalOperator transactionalOperator;
    
    // ========== EXACTLY-ONCE WITH KAFKA TRANSACTIONS ==========
    
    @Transactional
    public void processExactlyOnce(TransactionEvent event) {
        // 1. Start Kafka transaction
        kafkaTemplate.executeInTransaction(operations -> {
            
            // 2. Process business logic
            processBusinessLogic(event);
            
            // 3. Send result to Kafka (same transaction)
            operations.send("processed-transactions", 
                           event.getCustomerId(), event);
            
            // 4. Send audit (same transaction)
            operations.send("audit-transactions", event);
            
            // 5. All succeed or fail together
            return true;
        });
    }
    
    // ========== IDEMPOTENT PROCESSING ==========
    
    @Component
    public class IdempotentProcessor {
        
        private final Cache<String, Boolean> processedCache = 
            Caffeine.newBuilder()
                .maximumSize(1000000)
                .expireAfterWrite(7, TimeUnit.DAYS)
                .build();
        
        @KafkaListener(topics = "incoming-transactions")
        public void processIdempotently(TransactionEvent event) {
            String idempotencyKey = event.getTransactionId();
            
            // 1. Check if already processed
            if (processedCache.getIfPresent(idempotencyKey) != null) {
                log.warn("Duplicate transaction: {}", idempotencyKey);
                return;
            }
            
            // 2. Process with database lock
            synchronized (idempotencyKey.intern()) {
                if (processedCache.getIfPresent(idempotencyKey) != null) {
                    return;
                }
                
                try {
                    // 3. Process transaction
                    processTransaction(event);
                    
                    // 4. Mark as processed
                    processedCache.put(idempotencyKey, true);
                    
                    // 5. Store in DB for persistence
                    processedTransactionRepository.save(
                        ProcessedTransaction.builder()
                            .transactionId(event.getTransactionId())
                            .processedAt(Instant.now())
                            .build()
                    );
                    
                } catch (Exception e) {
                    log.error("Processing failed", e);
                    throw e;
                }
            }
        }
    }
    
    // ========== COMPENSATING TRANSACTIONS ==========
    
    @Component
    public class CompensatingTransactionHandler {
        
        @KafkaListener(topics = "failed-transactions")
        public void handleFailedTransaction(TransactionEvent event) {
            // 1. Determine compensation action
            CompensationAction action = determineCompensation(event);
            
            // 2. Execute compensation
            switch (action) {
                case REVERSE:
                    reverseTransaction(event);
                    break;
                case ADJUST:
                    adjustBalances(event);
                    break;
                case MANUAL:
                    alertManualReview(event);
                    break;
            }
        }
        
        private void reverseTransaction(TransactionEvent event) {
            // Create reverse transaction
            TransactionEvent reverse = TransactionEvent.builder()
                .transactionId("REV-" + event.getTransactionId())
                .customerId(event.getCustomerId())
                .amount(event.getAmount())
                .fromAccount(event.getToAccount()) // Swap
                .toAccount(event.getFromAccount())
                .type(TransactionType.REVERSAL)
                .timestamp(Instant.now())
                .build();
            
            // Send reverse transaction
            kafkaTemplate.send("reversal-transactions", reverse);
        }
    }
}
```

---

## 📝 **8.6 PRACTICE EXERCISES**

### Exercise 1: Real-Time Fraud Detection with Streams

<details>
<summary><b>Implement real-time fraud detection using Kafka Streams</b></summary>

**Requirements**:
- Detect unusual transaction patterns
- 1-minute sliding windows
- Alert on suspicious activity
- Stateful processing with recovery

**Implementation**:
```java
@Configuration
public class FraudDetectionStream {
    
    @Bean
    public KStream<String, FraudAlert> fraudStream() {
        return streamsBuilder
            .stream("transactions")
            .groupByKey()
            .windowedBy(SlidingWindows.of(Duration.ofMinutes(1)))
            .aggregate(
                CustomerActivity::new,
                (key, value, agg) -> agg.addTransaction(value),
                Materialized.as("fraud-detection-store")
            )
            .toStream()
            .filter((key, value) -> isSuspicious(value))
            .map((key, value) -> createFraudAlert(value));
    }
}
```
</details>

### Exercise 2: CDC with Debezium

<details>
<summary><b>Set up CDC for banking database</b></summary>

**Requirements**:
- Capture all database changes
- Stream to Kafka in real-time
- Handle schema evolution
- Exactly-once delivery

**Configuration**:
```yaml
connector.class: io.debezium.connector.postgresql.PostgresConnector
database.hostname: postgres
database.port: 5432
database.user: banking_user
database.password: secure_password
database.dbname: banking_db
table.include.list: public.transactions,public.accounts
schema.include.list: public
plugin.name: pgoutput
```
</details>

### Exercise 3: Multi-Datacenter Replication

<details>
<summary><b>Implement cross-DC replication for disaster recovery</b></summary>

**Requirements**:
- Active-active replication
- Conflict resolution
- Failover automation
- Data consistency

**Implementation**:
```java
@Configuration
public class CrossDcReplication {
    
    @Bean
    public ReplicationService replicationService() {
        return new ReplicationService()
            .addSource("dc1-kafka:9092")
            .addSource("dc2-kafka:9092")
            .addTarget("dc1-kafka:9092")
            .addTarget("dc2-kafka:9092")
            .withConflictResolution(ConflictResolution.LAST_WRITE_WINS)
            .withFailoverStrategy(FailoverStrategy.AUTOMATIC)
            .build();
    }
}
```
</details>

---

## 🎯 **MODULE 8 COMPLETE!**

### Key Takeaways:
1. ✅ **Kafka Streams** for real-time processing
2. ✅ **Kafka Connect** for data integration
3. ✅ **Schema Registry** for schema evolution
4. ✅ **Multi-cluster replication** for HA
5. ✅ **Exactly-once semantics** for banking
6. ✅ **Advanced patterns** for complex use cases

---

## 📚 **COMPLETE COURSE SUMMARY**

### What You've Learned:

| Module | Topic | Key Skills |
|--------|-------|------------|
| 1 | Fundamentals | Core concepts, architecture |
| 2 | Deep Architecture | Partitions, replication, ISR |
| 3 | Producer API | Configuration, idempotence, acks |
| 4 | Consumer API | Groups, offsets, rebalancing |
| 5 | Spring Boot | Integration, configuration |
| 6 | Banking Domain | Event models, pipelines |
| 7 | Production | Tuning, monitoring, security |
| 8 | Advanced | Streams, Connect, Schema Registry |

### Banking System You Can Build:

```
┌─────────────────────────────────────────────────────────────────┐
│                    COMPLETE BANKING SYSTEM                      │
│                                                                 │
│  ✅ Transaction Processing Pipeline                            │
│  ✅ Real-time Fraud Detection                                  │
│  ✅ Account Balance Management                                 │
│  ✅ Notification Service                                       │
│  ✅ Audit & Compliance                                         │
│  ✅ Event Sourcing                                             │
│  ✅ CDC from Database                                          │
│  ✅ Real-time Analytics                                        │
│  ✅ Multi-cluster HA                                          │
│  ✅ Production-ready Monitoring                                │
└─────────────────────────────────────────────────────────────────┘
```

### Next Steps:
1. ✅ Build the complete banking system
2. ✅ Deploy to production
3. ✅ Monitor and optimize
4. ✅ Extend with new features
5. ✅ Scale for growth

---

## 🎉 **CONGRATULATIONS!**

You've completed the complete Kafka mastery course with Spring Boot and banking domain implementation!

**You now have the skills to:**
- Design and implement Kafka-based banking systems
- Handle high-throughput, mission-critical transactions
- Implement fraud detection and compliance
- Deploy and operate production Kafka clusters
- Build event-driven microservices

**Keep Learning:**
- Practice with real banking scenarios
- Explore advanced Kafka features
- Contribute to open-source Kafka projects
- Share your knowledge with the community

---

## 📚 **RESOURCES & REFERENCES**

### Documentation
- [Apache Kafka Documentation](https://kafka.apache.org/documentation/)
- [Spring Kafka Documentation](https://docs.spring.io/spring-kafka/reference/)
- [Confluent Documentation](https://docs.confluent.io/)

### Books
- "Kafka: The Definitive Guide" - O'Reilly
- "Designing Event-Driven Systems" - O'Reilly
- "Streaming Systems" - O'Reilly

### Courses
- Apache Kafka Series on Udemy
- Confluent Developer Courses
- Spring Kafka Training

### Tools
- Kafka UI / Conduktor
- Prometheus + Grafana
- Debezium
- Schema Registry

---

**Thank you for completing this course!** 🚀