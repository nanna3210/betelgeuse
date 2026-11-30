# 📚 **MODULE 7: PRODUCTION & OPERATIONS**

---

## 🎯 **Module 7 Learning Objectives**

By the end of this module, you'll understand:
- Performance tuning for banking workloads
- Monitoring and observability with Prometheus/Grafana
- Error handling and recovery strategies
- Security configuration for banking compliance
- Deployment strategies (Docker/Kubernetes)
- Disaster recovery and business continuity
- **Production-ready banking Kafka cluster**

---

## ⚡ **7.1 PERFORMANCE TUNING**

### Performance Tuning Framework

```java
@Configuration
@Slf4j
public class PerformanceTuningConfig {
    
    // ========== PRODUCER PERFORMANCE TUNING ==========
    
    @Bean
    @Profile("high-throughput")
    public ProducerFactory<String, Object> highThroughputProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // 1. BATCHING - Increase for throughput
        configs.put(ProducerConfig.BATCH_SIZE_CONFIG, 131072); // 128KB
        configs.put(ProducerConfig.LINGER_MS_CONFIG, 20); // 20ms
        configs.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 268435456); // 256MB
        
        // 2. COMPRESSION - LZ4 for banking
        configs.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "lz4");
        
        // 3. IDEMPOTENCE - Required
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        configs.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        
        // 4. TIMEOUTS - Optimized for banking
        configs.put(ProducerConfig.MAX_BLOCK_MS_CONFIG, 60000);
        configs.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        configs.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
        
        // 5. SOCKET BUFFERS
        configs.put(ProducerConfig.SEND_BUFFER_CONFIG, 131072); // 128KB
        configs.put(ProducerConfig.RECEIVE_BUFFER_CONFIG, 131072); // 128KB
        
        // 6. METADATA
        configs.put(ProducerConfig.METADATA_MAX_AGE_CONFIG, 300000); // 5min
        configs.put(ProducerConfig.METADATA_MAX_IDLE_CONFIG, 300000); // 5min
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
    
    // ========== CONSUMER PERFORMANCE TUNING ==========
    
    @Bean
    @Profile("low-latency")
    public ConsumerFactory<String, Object> lowLatencyConsumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // 1. FETCH - Small for low latency
        configs.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 1);
        configs.put(ConsumerConfig.FETCH_MAX_WAIT_MS_CONFIG, 10);
        configs.put(ConsumerConfig.MAX_PARTITION_FETCH_BYTES_CONFIG, 1048576); // 1MB
        
        // 2. POLL - Few records for fast processing
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 10);
        
        // 3. HEARTBEAT - Quick failure detection
        configs.put(ConsumerConfig.HEARTBEAT_INTERVAL_MS_CONFIG, 1000);
        configs.put(ConsumerConfig.SESSION_TIMEOUT_MS_CONFIG, 10000);
        configs.put(ConsumerConfig.MAX_POLL_INTERVAL_MS_CONFIG, 60000);
        
        // 4. OFFSET - Manual for banking
        configs.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        configs.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        
        // 5. ISOLATION - Read committed
        configs.put(ConsumerConfig.ISOLATION_LEVEL_CONFIG, "read_committed");
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
}
```

### Performance Testing Utility

```java
@Component
@Slf4j
public class PerformanceTestUtility {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    // ========== LOAD TEST PRODUCER ==========
    
    public void runLoadTest(int messageCount, int batchSize) {
        log.info("Starting load test: {} messages, batch size: {}", 
                 messageCount, batchSize);
        
        long startTime = System.currentTimeMillis();
        AtomicInteger successCount = new AtomicInteger(0);
        AtomicInteger failureCount = new AtomicInteger(0);
        
        // 1. Create test messages
        List<TransactionEvent> events = generateTestEvents(messageCount);
        
        // 2. Send in batches
        List<List<TransactionEvent>> batches = Lists.partition(events, batchSize);
        
        for (List<TransactionEvent> batch : batches) {
            // 3. Send batch synchronously
            try {
                kafkaTemplate.executeInTransaction(operations -> {
                    for (TransactionEvent event : batch) {
                        operations.send("test-transactions", 
                                       event.getCustomerId(), event);
                    }
                    return true;
                });
                
                successCount.addAndGet(batch.size());
                
            } catch (Exception e) {
                log.error("Batch failed", e);
                failureCount.addAndGet(batch.size());
            }
        }
        
        // 4. Calculate metrics
        long duration = System.currentTimeMillis() - startTime;
        double throughput = (double) successCount.get() / (duration / 1000.0);
        
        log.info("""
            \n========== LOAD TEST RESULTS ==========
            Total Messages: {}
            Success: {}
            Failures: {}
            Duration: {} ms
            Throughput: {:.2f} msg/sec
            ========================================
            """, 
            messageCount, successCount.get(), failureCount.get(),
            duration, throughput);
        
        // 5. Record metrics
        meterRegistry.counter("performance.test.messages",
            "status", "success"
        ).increment(successCount.get());
        
        meterRegistry.counter("performance.test.messages",
            "status", "failure"
        ).increment(failureCount.get());
        
        meterRegistry.timer("performance.test.duration")
            .record(duration, TimeUnit.MILLISECONDS);
    }
    
    // ========== LATENCY TEST ==========
    
    public void runLatencyTest(int messageCount) {
        log.info("Starting latency test: {} messages", messageCount);
        
        List<Long> latencies = new ArrayList<>();
        
        for (int i = 0; i < messageCount; i++) {
            long startTime = System.nanoTime();
            
            try {
                // 1. Send message with timestamp
                TransactionEvent event = createTestEvent(i);
                
                // 2. Send and wait for result
                kafkaTemplate.send("test-latency", 
                                  event.getCustomerId(), event)
                            .get(5, TimeUnit.SECONDS);
                
                long latency = System.nanoTime() - startTime;
                latencies.add(latency);
                
            } catch (Exception e) {
                log.error("Message {} failed", i, e);
            }
        }
        
        // 3. Calculate latency percentiles
        Collections.sort(latencies);
        
        long p50 = latencies.get((int) (latencies.size() * 0.5));
        long p95 = latencies.get((int) (latencies.size() * 0.95));
        long p99 = latencies.get((int) (latencies.size() * 0.99));
        long max = latencies.get(latencies.size() - 1);
        double avg = latencies.stream()
            .mapToLong(Long::longValue)
            .average()
            .orElse(0);
        
        log.info("""
            \n========== LATENCY TEST RESULTS ==========
            Average Latency: {} ms
            P50 Latency: {} ms
            P95 Latency: {} ms
            P99 Latency: {} ms
            Max Latency: {} ms
            ==========================================
            """,
            avg / 1_000_000,
            p50 / 1_000_000,
            p95 / 1_000_000,
            p99 / 1_000_000,
            max / 1_000_000
        );
    }
}
```

---

## 📊 **7.2 MONITORING & OBSERVABILITY**

### Complete Monitoring Configuration

```yaml
# prometheus.yml - Prometheus Configuration
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  # ========== KAFKA METRICS ==========
  - job_name: 'kafka'
    static_configs:
      - targets:
        - 'kafka-broker1:9090'
        - 'kafka-broker2:9090'
        - 'kafka-broker3:9090'
    metrics_path: '/metrics'

  # ========== SPRING BOOT METRICS ==========
  - job_name: 'banking-services'
    metrics_path: '/actuator/prometheus'
    kubernetes_sd_configs:
      - role: pod
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_label_app]
        action: keep
        regex: 'banking-.*'

  # ========== CONSUMER LAG METRICS ==========
  - job_name: 'kafka-consumer-lag'
    static_configs:
      - targets:
        - 'kafka-exporter:9308'
```

### Custom Monitoring Service

```java
@Component
@Slf4j
public class KafkaMonitoringService {
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    @Autowired
    private AdminClient adminClient;
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    private final Map<String, AtomicLong> consumerLags = new ConcurrentHashMap<>();
    
    // ========== COLLECT METRICS ==========
    
    @Scheduled(fixedDelay = 30000) // Every 30 seconds
    public void collectMetrics() {
        try {
            // 1. Collect broker metrics
            collectBrokerMetrics();
            
            // 2. Collect topic metrics
            collectTopicMetrics();
            
            // 3. Collect consumer lag
            collectConsumerLag();
            
            // 4. Collect producer metrics
            collectProducerMetrics();
            
            // 5. Collect partition metrics
            collectPartitionMetrics();
            
        } catch (Exception e) {
            log.error("Failed to collect metrics", e);
        }
    }
    
    // ========== BROKER METRICS ==========
    
    private void collectBrokerMetrics() {
        try {
            // 1. Get cluster info
            Cluster cluster = adminClient.describeCluster();
            
            // 2. Get broker count
            int brokerCount = cluster.nodes().get().size();
            meterRegistry.gauge("kafka.cluster.brokers", brokerCount);
            
            // 3. Get controller
            Node controller = cluster.controller().get();
            meterRegistry.gauge("kafka.cluster.controller", 
                               controller.id() == getCurrentBrokerId() ? 1 : 0);
            
            // 4. Get broker health
            for (Node node : cluster.nodes().get()) {
                String brokerId = String.valueOf(node.id());
                boolean isAlive = isBrokerAlive(node);
                
                meterRegistry.gauge("kafka.broker.alive",
                    Tags.of("broker", brokerId),
                    isAlive ? 1 : 0
                );
            }
            
        } catch (Exception e) {
            log.error("Failed to collect broker metrics", e);
        }
    }
    
    // ========== TOPIC METRICS ==========
    
    private void collectTopicMetrics() {
        try {
            // 1. Get all topics
            Set<String> topics = adminClient.listTopics().names().get();
            
            for (String topic : topics) {
                // 2. Get topic description
                TopicDescription description = adminClient
                    .describeTopics(List.of(topic))
                    .allTopicNames()
                    .get(topic);
                
                // 3. Get partition count
                int partitionCount = description.partitions().size();
                meterRegistry.gauge("kafka.topic.partitions",
                    Tags.of("topic", topic),
                    partitionCount
                );
                
                // 4. Get replication factor
                int replicationFactor = description.partitions().stream()
                    .mapToInt(p -> p.replicas().size())
                    .findFirst()
                    .orElse(0);
                
                meterRegistry.gauge("kafka.topic.replication.factor",
                    Tags.of("topic", topic),
                    replicationFactor
                );
            }
            
        } catch (Exception e) {
            log.error("Failed to collect topic metrics", e);
        }
    }
    
    // ========== CONSUMER LAG ==========
    
    private void collectConsumerLag() {
        try {
            // 1. Get consumer groups
            List<String> groups = adminClient.listConsumerGroups()
                .all()
                .get()
                .stream()
                .map(ConsumerGroupListing::groupId)
                .toList();
            
            for (String group : groups) {
                // 2. Get group description
                ConsumerGroupDescription groupDesc = adminClient
                    .describeConsumerGroups(List.of(group))
                    .all()
                    .get(group);
                
                // 3. Get lag for each partition
                for (MemberDescription member : groupDesc.members()) {
                    for (TopicPartition partition : member.assignment()
                                                         .topicPartitions()) {
                        // 4. Get current offset
                        OffsetAndMetadata offset = adminClient
                            .listConsumerGroupOffsets(group)
                            .partitionsToOffsetAndMetadata()
                            .get()
                            .get(partition);
                        
                        if (offset != null) {
                            // 5. Get end offset
                            Map<TopicPartition, OffsetAndMetadata> endOffsets = 
                                adminClient.listOffsets(
                                    Map.of(partition, OffsetSpec.latest())
                                ).all().get();
                            
                            long endOffset = endOffsets.get(partition).offset();
                            long lag = endOffset - offset.offset();
                            
                            // 6. Record lag
                            meterRegistry.gauge("kafka.consumer.lag",
                                Tags.of("group", group, 
                                       "partition", String.valueOf(partition.partition())),
                                lag
                            );
                            
                            // 7. Alert if lag is too high
                            if (lag > 100000) {
                                alertService.alertHighConsumerLag(group, 
                                                                 partition, 
                                                                 lag);
                            }
                        }
                    }
                }
            }
            
        } catch (Exception e) {
            log.error("Failed to collect consumer lag", e);
        }
    }
    
    // ========== HEALTH DASHBOARD ==========
    
    @GetMapping("/actuator/kafka-health")
    public Map<String, Object> getKafkaHealth() {
        Map<String, Object> health = new LinkedHashMap<>();
        
        try {
            // 1. Cluster health
            Cluster cluster = adminClient.describeCluster();
            health.put("clusterId", cluster.clusterId().get());
            health.put("brokerCount", cluster.nodes().get().size());
            health.put("controller", cluster.controller().get().host());
            
            // 2. Topic health
            Map<String, Object> topics = new HashMap<>();
            for (String topic : getCriticalTopics()) {
                TopicDescription desc = adminClient
                    .describeTopics(List.of(topic))
                    .allTopicNames()
                    .get(topic);
                
                Map<String, Object> topicHealth = new HashMap<>();
                topicHealth.put("partitions", desc.partitions().size());
                topicHealth.put("healthy", isTopicHealthy(desc));
                topics.put(topic, topicHealth);
            }
            health.put("topics", topics);
            
            // 3. Consumer health
            Map<String, Object> consumers = new HashMap<>();
            for (String group : getCriticalConsumerGroups()) {
                consumers.put(group, getConsumerGroupHealth(group));
            }
            health.put("consumers", consumers);
            
            // 4. Producer health
            health.put("producer", getProducerHealth());
            
            health.put("status", "UP");
            health.put("timestamp", Instant.now());
            
        } catch (Exception e) {
            health.put("status", "DOWN");
            health.put("error", e.getMessage());
            health.put("timestamp", Instant.now());
        }
        
        return health;
    }
}
```

### Grafana Dashboard Configuration

```json
{
  "dashboard": {
    "title": "Banking Kafka Monitoring",
    "panels": [
      {
        "title": "Message Throughput",
        "targets": [
          {
            "expr": "rate(kafka_producer_messages_sent_total[5m])",
            "legendFormat": "Produced"
          },
          {
            "expr": "rate(kafka_consumer_messages_processed_total[5m])",
            "legendFormat": "Consumed"
          }
        ],
        "fieldConfig": {
          "unit": "msg/sec"
        }
      },
      {
        "title": "Consumer Lag",
        "targets": [
          {
            "expr": "kafka_consumer_lag",
            "legendFormat": "{{group}} - {{partition}}"
          }
        ],
        "fieldConfig": {
          "unit": "messages"
        },
        "alert": {
          "conditions": [
            {
              "evaluator": {
                "type": "gt",
                "params": [100000]
              },
              "type": "alert"
            }
          ],
          "title": "High Consumer Lag"
        }
      },
      {
        "title": "Transaction Processing Time",
        "targets": [
          {
            "expr": "histogram_quantile(0.95, rate(banking_transaction_processing_time_bucket[5m]))",
            "legendFormat": "P95"
          },
          {
            "expr": "histogram_quantile(0.99, rate(banking_transaction_processing_time_bucket[5m]))",
            "legendFormat": "P99"
          }
        ],
        "fieldConfig": {
          "unit": "ms"
        }
      },
      {
        "title": "Error Rate",
        "targets": [
          {
            "expr": "rate(kafka_producer_errors_total[5m]) / rate(kafka_producer_messages_sent_total[5m]) * 100",
            "legendFormat": "Producer Error %"
          },
          {
            "expr": "rate(kafka_consumer_errors_total[5m]) / rate(kafka_consumer_messages_processed_total[5m]) * 100",
            "legendFormat": "Consumer Error %"
          }
        ],
        "fieldConfig": {
          "unit": "percent"
        },
        "alert": {
          "conditions": [
            {
              "evaluator": {
                "type": "gt",
                "params": [1]
              },
              "type": "alert"
            }
          ],
          "title": "High Error Rate"
        }
      }
    ]
  }
}
```

---

## 🔐 **7.3 SECURITY CONFIGURATION**

### SSL/TLS Configuration

```java
@Configuration
@Slf4j
public class KafkaSecurityConfig {
    
    @Value("${kafka.security.ssl.truststore.location}")
    private String truststoreLocation;
    
    @Value("${kafka.security.ssl.truststore.password}")
    private String truststorePassword;
    
    @Value("${kafka.security.ssl.keystore.location}")
    private String keystoreLocation;
    
    @Value("${kafka.security.ssl.keystore.password}")
    private String keystorePassword;
    
    @Value("${kafka.security.ssl.key.password}")
    private String keyPassword;
    
    // ========== SSL CONFIGURATION ==========
    
    public Map<String, Object> getSSLConfigs() {
        Map<String, Object> configs = new HashMap<>();
        
        // 1. Enable SSL
        configs.put(CommonClientConfigs.SECURITY_PROTOCOL_CONFIG, "SSL");
        
        // 2. Truststore
        configs.put(SslConfigs.SSL_TRUSTSTORE_LOCATION_CONFIG, 
                    truststoreLocation);
        configs.put(SslConfigs.SSL_TRUSTSTORE_PASSWORD_CONFIG, 
                    truststorePassword);
        
        // 3. Keystore
        configs.put(SslConfigs.SSL_KEYSTORE_LOCATION_CONFIG, 
                    keystoreLocation);
        configs.put(SslConfigs.SSL_KEYSTORE_PASSWORD_CONFIG, 
                    keystorePassword);
        configs.put(SslConfigs.SSL_KEY_PASSWORD_CONFIG, 
                    keyPassword);
        
        // 4. SSL Protocol
        configs.put(SslConfigs.SSL_PROTOCOL_CONFIG, "TLSv1.3");
        configs.put(SslConfigs.SSL_ENABLED_PROTOCOLS_CONFIG, 
                    "TLSv1.3,TLSv1.2");
        
        // 5. Cipher suites
        configs.put(SslConfigs.SSL_CIPHER_SUITES_CONFIG, 
                    "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384," +
                    "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384");
        
        // 6. Certificate verification
        configs.put(SslConfigs.SSL_ENDPOINT_IDENTIFICATION_ALGORITHM_CONFIG, 
                    "HTTPS");
        
        return configs;
    }
    
    // ========== SASL CONFIGURATION ==========
    
    public Map<String, Object> getSASLConfigs() {
        Map<String, Object> configs = new HashMap<>();
        
        // 1. Enable SASL
        configs.put(CommonClientConfigs.SECURITY_PROTOCOL_CONFIG, "SASL_SSL");
        
        // 2. SASL Mechanism
        configs.put(SaslConfigs.SASL_MECHANISM, "PLAIN");
        
        // 3. JAAS Configuration
        String jaasConfig = """
            org.apache.kafka.common.security.plain.PlainLoginModule required
            username="%s"
            password="%s";
            """.formatted(getKafkaUsername(), getKafkaPassword());
        
        configs.put(SaslConfigs.SASL_JAAS_CONFIG, jaasConfig);
        
        // 4. SASL Protocol
        configs.put(SaslConfigs.SASL_CLIENT_CALLBACK_HANDLER_CLASS,
                    "org.apache.kafka.common.security.plain.PlainAuthenticateCallbackHandler");
        
        return configs;
    }
}
```

### ACL Configuration

```java
@Component
@Slf4j
public class KafkaACLConfig {
    
    @PostConstruct
    public void setupACLs() {
        log.info("Setting up Kafka ACLs...");
        
        // ========== PRODUCER ACLS ==========
        createProducerACL("transaction-producer", 
                         "banking-transactions.transfers");
        createProducerACL("account-producer", 
                         "banking-accounts");
        createProducerACL("fraud-producer", 
                         "banking-fraud");
        
        // ========== CONSUMER ACLS ==========
        createConsumerACL("transaction-consumer-group", 
                         "banking-transactions.transfers");
        createConsumerACL("fraud-consumer-group", 
                         "banking-transactions.transfers");
        createConsumerACL("notification-consumer-group", 
                         "banking-notifications");
        createConsumerACL("audit-consumer-group", 
                         "banking-audit");
        
        // ========== ADMIN ACLS ==========
        createAdminACL("admin-user");
        
        log.info("ACLs configured successfully");
    }
    
    private void createProducerACL(String principal, String topic) {
        String command = String.format("""
            kafka-acls --authorizer-properties zookeeper.connect=localhost:2181 \
            --add \
            --allow-principal User:%s \
            --operation Write \
            --operation Describe \
            --topic %s
            """, principal, topic);
        
        executeACLCommand(command);
    }
    
    private void createConsumerACL(String principal, String topic) {
        String command = String.format("""
            kafka-acls --authorizer-properties zookeeper.connect=localhost:2181 \
            --add \
            --allow-principal User:%s \
            --operation Read \
            --operation Describe \
            --topic %s \
            --group %s
            """, principal, topic, principal);
        
        executeACLCommand(command);
    }
}
```

---

## 🚀 **7.4 DEPLOYMENT STRATEGIES**

### Docker Compose Configuration

```yaml
# docker-compose.yml
version: '3.8'

services:
  # ========== KAFKA BROKERS ==========
  kafka-broker1:
    image: confluentinc/cp-kafka:latest
    container_name: kafka-broker1
    ports:
      - "9091:9091"
    environment:
      KAFKA_NODE_ID: 1
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: INTERNAL:PLAINTEXT,EXTERNAL:PLAINTEXT
      KAFKA_LISTENERS: INTERNAL://0.0.0.0:9092,EXTERNAL://0.0.0.0:9091
      KAFKA_ADVERTISED_LISTENERS: INTERNAL://kafka-broker1:9092,EXTERNAL://localhost:9091
      KAFKA_INTER_BROKER_LISTENER_NAME: INTERNAL
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 3
      KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR: 3
      KAFKA_TRANSACTION_STATE_LOG_MIN_ISR: 2
      KAFKA_LOG_RETENTION_MS: 604800000
      KAFKA_LOG_SEGMENT_BYTES: 1073741824
      KAFKA_COMPRESSION_TYPE: lz4
      KAFKA_MIN_INSYNC_REPLICAS: 2
      KAFKA_DEFAULT_REPLICATION_FACTOR: 3
      KAFKA_NUM_PARTITIONS: 12
    volumes:
      - kafka-data1:/var/lib/kafka/data
    networks:
      - banking-network

  kafka-broker2:
    image: confluentinc/cp-kafka:latest
    container_name: kafka-broker2
    ports:
      - "9092:9092"
    environment:
      KAFKA_NODE_ID: 2
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: INTERNAL:PLAINTEXT,EXTERNAL:PLAINTEXT
      KAFKA_LISTENERS: INTERNAL://0.0.0.0:9092,EXTERNAL://0.0.0.0:9092
      KAFKA_ADVERTISED_LISTENERS: INTERNAL://kafka-broker2:9092,EXTERNAL://localhost:9092
      KAFKA_INTER_BROKER_LISTENER_NAME: INTERNAL
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 3
      KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR: 3
      KAFKA_TRANSACTION_STATE_LOG_MIN_ISR: 2
      KAFKA_LOG_RETENTION_MS: 604800000
      KAFKA_LOG_SEGMENT_BYTES: 1073741824
      KAFKA_COMPRESSION_TYPE: lz4
      KAFKA_MIN_INSYNC_REPLICAS: 2
      KAFKA_DEFAULT_REPLICATION_FACTOR: 3
      KAFKA_NUM_PARTITIONS: 12
    volumes:
      - kafka-data2:/var/lib/kafka/data
    networks:
      - banking-network

  kafka-broker3:
    image: confluentinc/cp-kafka:latest
    container_name: kafka-broker3
    ports:
      - "9093:9093"
    environment:
      KAFKA_NODE_ID: 3
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: INTERNAL:PLAINTEXT,EXTERNAL:PLAINTEXT
      KAFKA_LISTENERS: INTERNAL://0.0.0.0:9092,EXTERNAL://0.0.0.0:9093
      KAFKA_ADVERTISED_LISTENERS: INTERNAL://kafka-broker3:9092,EXTERNAL://localhost:9093
      KAFKA_INTER_BROKER_LISTENER_NAME: INTERNAL
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 3
      KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR: 3
      KAFKA_TRANSACTION_STATE_LOG_MIN_ISR: 2
      KAFKA_LOG_RETENTION_MS: 604800000
      KAFKA_LOG_SEGMENT_BYTES: 1073741824
      KAFKA_COMPRESSION_TYPE: lz4
      KAFKA_MIN_INSYNC_REPLICAS: 2
      KAFKA_DEFAULT_REPLICATION_FACTOR: 3
      KAFKA_NUM_PARTITIONS: 12
    volumes:
      - kafka-data3:/var/lib/kafka/data
    networks:
      - banking-network

  # ========== SCHEMA REGISTRY ==========
  schema-registry:
    image: confluentinc/cp-schema-registry:latest
    container_name: schema-registry
    ports:
      - "8081:8081"
    environment:
      SCHEMA_REGISTRY_HOST_NAME: schema-registry
      SCHEMA_REGISTRY_KAFKASTORE_BOOTSTRAP_SERVERS: PLAINTEXT://kafka-broker1:9092,kafka-broker2:9092,kafka-broker3:9092
      SCHEMA_REGISTRY_KAFKASTORE_TOPIC: _schemas
    depends_on:
      - kafka-broker1
      - kafka-broker2
      - kafka-broker3
    networks:
      - banking-network

  # ========== KAFKA UI ==========
  kafka-ui:
    image: provectuslabs/kafka-ui:latest
    container_name: kafka-ui
    ports:
      - "8080:8080"
    environment:
      KAFKA_CLUSTERS_0_NAME: local
      KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS: kafka-broker1:9092,kafka-broker2:9092,kafka-broker3:9092
      KAFKA_CLUSTERS_0_SCHEMAREGISTRY: http://schema-registry:8081
    depends_on:
      - kafka-broker1
      - kafka-broker2
      - kafka-broker3
    networks:
      - banking-network

  # ========== PROMETHEUS ==========
  prometheus:
    image: prom/prometheus:latest
    container_name: prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus-data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
    networks:
      - banking-network

  # ========== GRAFANA ==========
  grafana:
    image: grafana/grafana:latest
    container_name: grafana
    ports:
      - "3000:3000"
    volumes:
      - grafana-data:/var/lib/grafana
    environment:
      GF_SECURITY_ADMIN_PASSWORD: admin
    networks:
      - banking-network

volumes:
  kafka-data1:
  kafka-data2:
  kafka-data3:
  prometheus-data:
  grafana-data:

networks:
  banking-network:
    driver: bridge
```

### Kubernetes Deployment

```yaml
# kafka-statefulset.yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: kafka
  namespace: banking
spec:
  serviceName: kafka
  replicas: 3
  selector:
    matchLabels:
      app: kafka
  template:
    metadata:
      labels:
        app: kafka
    spec:
      containers:
      - name: kafka
        image: confluentinc/cp-kafka:latest
        ports:
        - containerPort: 9092
        env:
        - name: KAFKA_NODE_ID
          valueFrom:
            fieldRef:
              fieldPath: metadata.name
        - name: KAFKA_LISTENER_SECURITY_PROTOCOL_MAP
          value: "INTERNAL:PLAINTEXT,EXTERNAL:PLAINTEXT"
        - name: KAFKA_LISTENERS
          value: "INTERNAL://0.0.0.0:9092,EXTERNAL://0.0.0.0:9093"
        - name: KAFKA_ADVERTISED_LISTENERS
          value: "INTERNAL://$(POD_NAME).kafka:9092,EXTERNAL://$(POD_NAME).kafka:9093"
        - name: KAFKA_INTER_BROKER_LISTENER_NAME
          value: "INTERNAL"
        - name: KAFKA_ZOOKEEPER_CONNECT
          value: "zookeeper:2181"
        - name: KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR
          value: "3"
        - name: KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR
          value: "3"
        - name: KAFKA_TRANSACTION_STATE_LOG_MIN_ISR
          value: "2"
        - name: KAFKA_MIN_INSYNC_REPLICAS
          value: "2"
        - name: KAFKA_DEFAULT_REPLICATION_FACTOR
          value: "3"
        - name: KAFKA_NUM_PARTITIONS
          value: "12"
        volumeMounts:
        - name: kafka-data
          mountPath: /var/lib/kafka/data
        resources:
          requests:
            memory: "4Gi"
            cpu: "2"
          limits:
            memory: "8Gi"
            cpu: "4"
        livenessProbe:
          exec:
            command:
            - /bin/sh
            - -c
            - "kafka-broker-api-versions --bootstrap-server localhost:9092"
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          exec:
            command:
            - /bin/sh
            - -c
            - "kafka-topics --bootstrap-server localhost:9092 --list"
          initialDelaySeconds: 30
          periodSeconds: 10
  volumeClaimTemplates:
  - metadata:
      name: kafka-data
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 100Gi
---
# Spring Boot Deployment
apiVersion: apps/v1
kind: Deployment
metadata:
  name: banking-transaction-service
  namespace: banking
spec:
  replicas: 3
  selector:
    matchLabels:
      app: banking-transaction-service
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: banking-transaction-service
    spec:
      containers:
      - name: app
        image: banking-transaction-service:latest
        ports:
        - containerPort: 8080
        env:
        - name: SPRING_KAFKA_BOOTSTRAP_SERVERS
          value: "kafka-0.kafka:9093,kafka-1.kafka:9093,kafka-2.kafka:9093"
        - name: SPRING_DATASOURCE_URL
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: url
        - name: SPRING_DATASOURCE_USERNAME
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: username
        - name: SPRING_DATASOURCE_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: password
        resources:
          requests:
            memory: "1Gi"
            cpu: "1"
          limits:
            memory: "2Gi"
            cpu: "2"
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8080
          initialDelaySeconds: 60
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 10
      terminationGracePeriodSeconds: 120
```

---

## 🔄 **7.5 DISASTER RECOVERY**

### Backup and Recovery Service

```java
@Component
@Slf4j
public class DisasterRecoveryService {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private AdminClient adminClient;
    
    @Autowired
    private BackupRepository backupRepository;
    
    // ========== BACKUP CONFIGURATION ==========
    
    @Scheduled(cron = "0 0 2 * * ?") // 2 AM daily
    public void performBackup() {
        log.info("Starting Kafka backup...");
        
        try {
            // 1. Get all topics
            Set<String> topics = adminClient.listTopics().names().get();
            
            // 2. Backup each topic
            for (String topic : topics) {
                if (isBackupRequired(topic)) {
                    backupTopic(topic);
                }
            }
            
            // 3. Store backup metadata
            storeBackupMetadata();
            
            // 4. Verify backup
            verifyBackup();
            
            log.info("Kafka backup completed successfully");
            
        } catch (Exception e) {
            log.error("Backup failed", e);
            alertService.alertBackupFailure(e);
        }
    }
    
    // ========== TOPIC BACKUP ==========
    
    private void backupTopic(String topic) {
        try {
            // 1. Get topic metadata
            TopicDescription description = adminClient
                .describeTopics(List.of(topic))
                .allTopicNames()
                .get(topic);
            
            // 2. Get partitions
            List<TopicPartitionInfo> partitions = description.partitions();
            
            // 3. Backup each partition
            for (int i = 0; i < partitions.size(); i++) {
                backupPartition(topic, i);
            }
            
            log.info("Backed up topic: {}", topic);
            
        } catch (Exception e) {
            log.error("Failed to backup topic: {}", topic, e);
        }
    }
    
    // ========== RESTORE FROM BACKUP ==========
    
    public void restoreFromBackup(String backupId) {
        log.info("Restoring from backup: {}", backupId);
        
        try {
            // 1. Get backup metadata
            BackupMetadata backup = backupRepository.findById(backupId)
                .orElseThrow(() -> new BackupNotFoundException(backupId));
            
            // 2. Validate backup
            if (!validateBackup(backup)) {
                throw new BackupValidationException("Backup validation failed");
            }
            
            // 3. Restore topics
            for (TopicBackup topicBackup : backup.getTopics()) {
                restoreTopic(topicBackup);
            }
            
            // 4. Verify restoration
            verifyRestoration(backup);
            
            log.info("Restored from backup: {}", backupId);
            
        } catch (Exception e) {
            log.error("Restore failed", e);
            alertService.alertRestoreFailure(backupId, e);
            throw new RestoreException("Restore failed", e);
        }
    }
    
    // ========== SNAPSHOT MANAGEMENT ==========
    
    @Component
    public class SnapshotManager {
        
        public void createSnapshot() {
            // 1. Pause all consumers
            pauseConsumers();
            
            try {
                // 2. Flush all pending writes
                flushPendingWrites();
                
                // 3. Create snapshot
                String snapshotId = createKafkaSnapshot();
                
                // 4. Backup snapshot
                backupSnapshot(snapshotId);
                
                // 5. Record snapshot metadata
                recordSnapshot(snapshotId);
                
            } finally {
                // 6. Resume consumers
                resumeConsumers();
            }
        }
        
        public void restoreFromSnapshot(String snapshotId) {
            // 1. Pause all consumers
            pauseConsumers();
            
            try {
                // 2. Stop all producers
                stopProducers();
                
                // 3. Restore snapshot
                restoreKafkaSnapshot(snapshotId);
                
                // 4. Resume producers
                resumeProducers();
                
            } finally {
                // 5. Resume consumers
                resumeConsumers();
            }
        }
    }
}
```

---

## 📝 **7.6 PRACTICE EXERCISES**

### Exercise 1: Performance Tuning

<details>
<summary><b>Optimize Kafka for 10,000 TPS</b></summary>

**Requirements**:
- 10,000 transactions per second
- 100ms processing time
- Exactly-once delivery

**Solution**:
```yaml
# Producer Configuration
batch.size: 65536 (64KB)
linger.ms: 10
compression.type: lz4
buffer.memory: 268435456 (256MB)
max.in.flight: 5
enable.idempotence: true

# Consumer Configuration
fetch.min.bytes: 1048576 (1MB)
fetch.max.wait.ms: 10
max.poll.records: 500
max.poll.interval.ms: 300000

# Broker Configuration
num.network.threads: 8
num.io.threads: 8
socket.send.buffer.bytes: 102400
socket.receive.buffer.bytes: 102400
socket.request.max.bytes: 104857600
```
</details>

### Exercise 2: Monitoring Setup

<details>
<summary><b>Set up complete monitoring stack</b></summary>

**Components**:
1. Prometheus for metrics collection
2. Grafana for visualization
3. AlertManager for alerts

**Key Metrics**:
- Producer throughput
- Consumer lag
- Error rates
- Processing latency
- Partition balance

**Alerts**:
- High consumer lag (>100k)
- High error rate (>1%)
- Broker down
- High processing latency (>500ms)
</details>

### Exercise 3: Disaster Recovery Plan

<details>
<summary><b>Create DR plan for banking Kafka</b></summary>

**RTO (Recovery Time Objective)**: 1 hour
**RPO (Recovery Point Objective)**: 5 minutes

**Plan Components**:
1. Daily full backups (2 AM)
2. Hourly incremental backups
3. Cross-region replication
4. Automated failover
5. Manual recovery procedures

**DR Scenarios**:
1. Single broker failure → Automatic failover
2. Multi-broker failure → Manual failover
3. Region failure → Cross-region failover
4. Data corruption → Restore from backup
</details>

---

## 🎯 **MODULE 7 COMPLETE!**

### Key Takeaways:
1. ✅ **Performance tuning** for banking workloads
2. ✅ **Comprehensive monitoring** with Prometheus/Grafana
3. ✅ **Security configuration** for compliance
4. ✅ **Production deployment** with Docker/Kubernetes
5. ✅ **Disaster recovery** with backup/restore
6. ✅ **Business continuity** with RTO/RPO objectives

---

## 📚 **NEXT: MODULE 8 - ADVANCED TOPICS**

In Module 8, we'll cover:
- Kafka Streams for real-time processing
- Kafka Connect for data integration
- Schema Registry management
- Multi-cluster replication
- Advanced exactly-once semantics
- Performance optimization patterns

**Ready to proceed to Module 8?** 🤔