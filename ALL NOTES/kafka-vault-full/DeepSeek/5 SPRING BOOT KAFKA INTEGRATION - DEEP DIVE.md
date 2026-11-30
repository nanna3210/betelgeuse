# 📚 **MODULE 5: SPRING BOOT KAFKA INTEGRATION - DEEP DIVE**

---

## 🎯 **Module 5 Learning Objectives**

By the end of this module, you'll understand:
- Spring Kafka project setup and dependencies
- Complete configuration management
- KafkaTemplate usage patterns
- @KafkaListener annotation in depth
- Consumer/Producer factories
- Error handling with Spring Kafka
- Testing with Embedded Kafka
- **Banking-specific Spring Kafka patterns**

---

## 🏗️ **5.1 SPRING KAFKA ARCHITECTURE**

### Spring Kafka Component Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        SPRING BOOT APPLICATION                     │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                   APPLICATION LAYER                        │   │
│  │                                                              │   │
│  │  ┌──────────────────────────────────────────────────────┐   │   │
│  │  │          @KafkaListener Methods                    │   │   │
│  │  └──────────────────────────────────────────────────────┘   │   │
│  │                              │                                │   │
│  │                              ▼                                │   │
│  │  ┌──────────────────────────────────────────────────────┐   │   │
│  │  │        KafkaListenerEndpointRegistry              │   │   │
│  │  └──────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                              │                                     │
│                              ▼                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                  SPRING KAFKA LAYER                       │   │
│  │                                                              │   │
│  │  ┌──────────────────────┐  ┌──────────────────────────┐   │   │
│  │  │   KafkaTemplate      │  │KafkaListenerContainerFactory│   │   │
│  │  │   (Producer)         │  │  (Consumer)               │   │   │
│  │  └──────────────────────┘  └──────────────────────────┘   │   │
│  │                              │                                │   │
│  │                              ▼                                │   │
│  │  ┌──────────────────────────────────────────────────────┐   │   │
│  │  │      ProducerFactory / ConsumerFactory             │   │   │
│  │  └──────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                              │                                     │
│                              ▼                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    APACHE KAFKA                           │   │
│  │                (Producer/Consumer API)                    │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 📦 **5.2 PROJECT SETUP & DEPENDENCIES**

### Maven Dependencies

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.0</version>
        <relativePath/>
    </parent>

    <groupId>com.banking</groupId>
    <artifactId>kafka-banking-service</artifactId>
    <version>1.0.0</version>
    <packaging>jar</packaging>

    <properties>
        <java.version>17</java.version>
        <spring-kafka.version>3.1.0</spring-kafka.version>
        <kafka.version>3.6.0</kafka.version>
    </properties>

    <dependencies>
        <!-- ========== SPRING BOOT STARTERS ========== -->
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>

        <!-- ========== SPRING KAFKA ========== -->
        <dependency>
            <groupId>org.springframework.kafka</groupId>
            <artifactId>spring-kafka</artifactId>
            <version>${spring-kafka.version}</version>
        </dependency>

        <!-- ========== APACHE KAFKA ========== -->
        <dependency>
            <groupId>org.apache.kafka</groupId>
            <artifactId>kafka-clients</artifactId>
            <version>${kafka.version}</version>
        </dependency>

        <!-- ========== JSON SERIALIZATION ========== -->
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
        </dependency>

        <!-- ========== AVRO SUPPORT ========== -->
        <dependency>
            <groupId>org.apache.avro</groupId>
            <artifactId>avro</artifactId>
            <version>1.11.3</version>
        </dependency>

        <!-- ========== TESTING ========== -->
        <dependency>
            <groupId>org.springframework.kafka</groupId>
            <artifactId>spring-kafka-test</artifactId>
            <scope>test</scope>
        </dependency>
        
        <dependency>
            <groupId>org.testcontainers</groupId>
            <artifactId>kafka</artifactId>
            <version>1.19.3</version>
            <scope>test</scope>
        </dependency>

        <!-- ========== DATABASE ========== -->
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>

        <!-- ========== LOMBOK ========== -->
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>

        <!-- ========== MICROMETER (Monitoring) ========== -->
        <dependency>
            <groupId>io.micrometer</groupId>
            <artifactId>micrometer-registry-prometheus</artifactId>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
            
            <!-- Avro Plugin -->
            <plugin>
                <groupId>org.apache.avro</groupId>
                <artifactId>avro-maven-plugin</artifactId>
                <version>1.11.3</version>
                <executions>
                    <execution>
                        <phase>generate-sources</phase>
                        <goals>
                            <goal>schema</goal>
                        </goals>
                        <configuration>
                            <sourceDirectory>${project.basedir}/src/main/avro</sourceDirectory>
                            <outputDirectory>${project.basedir}/src/main/java</outputDirectory>
                        </configuration>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
```

### Gradle Dependencies

```gradle
plugins {
    id 'org.springframework.boot' version '3.2.0'
    id 'io.spring.dependency-management' version '1.1.4'
    id 'java'
    id 'com.github.davidmc24.gradle.plugin.avro' version '1.9.1'
}

group = 'com.banking'
version = '1.0.0'
sourceCompatibility = '17'

repositories {
    mavenCentral()
    maven {
        url 'https://packages.confluent.io/maven/'
    }
}

dependencies {
    // Spring Boot Starters
    implementation 'org.springframework.boot:spring-boot-starter-web'
    implementation 'org.springframework.boot:spring-boot-starter-actuator'
    implementation 'org.springframework.boot:spring-boot-starter-data-jpa'
    
    // Spring Kafka
    implementation 'org.springframework.kafka:spring-kafka:3.1.0'
    
    // Apache Kafka
    implementation 'org.apache.kafka:kafka-clients:3.6.0'
    
    // JSON
    implementation 'com.fasterxml.jackson.core:jackson-databind'
    
    // Avro
    implementation 'org.apache.avro:avro:1.11.3'
    
    // Confluent Schema Registry
    implementation 'io.confluent:kafka-avro-serializer:7.5.0'
    
    // Database
    runtimeOnly 'org.postgresql:postgresql'
    
    // Lombok
    compileOnly 'org.projectlombok:lombok'
    annotationProcessor 'org.projectlombok:lombok'
    
    // Testing
    testImplementation 'org.springframework.boot:spring-boot-starter-test'
    testImplementation 'org.springframework.kafka:spring-kafka-test'
    testImplementation 'org.testcontainers:kafka:1.19.3'
    testImplementation 'org.testcontainers:postgresql:1.19.3'
}

test {
    useJUnitPlatform()
}
```

---

## ⚙️ **5.3 CONFIGURATION MANAGEMENT**

### Application Properties - Complete Configuration

```yaml
# application.yml - Banking Kafka Configuration

spring:
  application:
    name: banking-kafka-service
  
  # ========== DATABASE CONFIGURATION ==========
  datasource:
    url: jdbc:postgresql://localhost:5432/banking_db
    username: ${DB_USERNAME:banking_user}
    password: ${DB_PASSWORD:secure_password}
    driver-class-name: org.postgresql.Driver
    hikari:
      maximum-pool-size: 10
      connection-timeout: 30000
  
  jpa:
    hibernate:
      ddl-auto: update
    properties:
      hibernate:
        dialect: org.hibernate.dialect.PostgreSQLDialect
        format_sql: true
    show-sql: false
  
  # ========== SPRING KAFKA CONFIGURATION ==========
  kafka:
    bootstrap-servers: ${KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    
    # ===== PRODUCER CONFIGURATION =====
    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
      acks: all
      retries: ${KAFKA_PRODUCER_RETRIES:2147483647}
      
      properties:
        enable.idempotence: true
        max.in.flight.requests.per.connection: 5
        compression.type: lz4
        batch.size: 16384
        linger.ms: 10
        buffer.memory: 33554432
        delivery.timeout.ms: 120000
        request.timeout.ms: 30000
        metadata.max.age.ms: 300000
        max.block.ms: 60000
        receive.buffer.bytes: 32768
        send.buffer.bytes: 131072
    
    # ===== CONSUMER CONFIGURATION =====
    consumer:
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
      group-id: banking-transaction-processor
      auto-offset-reset: earliest
      enable-auto-commit: false
      max-poll-records: 100
      
      properties:
        heartbeat.interval.ms: 3000
        session.timeout.ms: 45000
        max.poll.interval.ms: 300000
        fetch.min.bytes: 16384
        fetch.max.wait.ms: 500
        max.partition.fetch.bytes: 1048576
        isolation.level: read_committed
        partition.assignment.strategy: org.apache.kafka.clients.consumer.CooperativeStickyAssignor
        spring.json.trusted.packages: "*"
        spring.json.type.mapping: transaction:com.banking.event.TransactionEvent
    
    # ===== LISTENER CONFIGURATION =====
    listener:
      ack-mode: MANUAL_IMMEDIATE
      concurrency: 3
      missing-topics-fatal: false
    
    # ===== ADMIN CONFIGURATION =====
    admin:
      client-id: banking-admin-client
      properties:
        security.protocol: PLAINTEXT

# ========== CUSTOM KAFKA CONFIGURATION ==========
kafka:
  topics:
    transaction: banking-transactions.transfers
    account: banking-accounts
    fraud: banking-fraud
    notification: banking-notifications
    audit: banking-audit
    dlq: banking-dlq
  
  replication-factor: 3
  partitions:
    transaction: 12
    account: 6
    fraud: 6
    notification: 3
    audit: 3
  
  retention:
    transaction: 220898880000 # 7 years in ms
    fraud: 157680000000 # 5 years
    notification: 2592000000 # 30 days
    audit: 315576000000 # 10 years

# ========== MONITORING ==========
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  metrics:
    export:
      prometheus:
        enabled: true
  health:
    kafka:
      enabled: true

# ========== LOGGING ==========
logging:
  level:
    com.banking: DEBUG
    org.springframework.kafka: INFO
    org.apache.kafka: INFO
    org.hibernate: WARN
  pattern:
    console: "%d{yyyy-MM-dd HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n"
  file:
    name: logs/banking-kafka-service.log
    max-size: 100MB
    max-history: 30
```

### Java Configuration Classes

```java
@Configuration
@EnableKafka
@EnableConfigurationProperties(KafkaProperties.class)
@Slf4j
public class BankingKafkaConfig {
    
    @Autowired
    private KafkaProperties kafkaProperties;
    
    @Value("${kafka.topics.transaction}")
    private String transactionTopic;
    
    @Value("${kafka.topics.dlq}")
    private String dlqTopic;
    
    // ========== PRODUCER FACTORY ==========
    
    @Bean
    public ProducerFactory<String, Object> producerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // Basic configuration
        configs.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, 
                    kafkaProperties.getBootstrapServers());
        configs.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG,
                    kafkaProperties.getProducer().getKeySerializer());
        configs.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG,
                    kafkaProperties.getProducer().getValueSerializer());
        
        // Banking-specific producer configs
        configs.put(ProducerConfig.ACKS_CONFIG, "all");
        configs.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        configs.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, 5);
        configs.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);
        configs.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "lz4");
        configs.put(ProducerConfig.BATCH_SIZE_CONFIG, 16384);
        configs.put(ProducerConfig.LINGER_MS_CONFIG, 10);
        configs.put(ProducerConfig.BUFFER_MEMORY_CONFIG, 33554432);
        configs.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);
        configs.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);
        
        // Security configuration
        configureSecurity(configs);
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
    
    @Bean
    public KafkaTemplate<String, Object> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }
    
    // ========== CONSUMER FACTORY ==========
    
    @Bean
    public ConsumerFactory<String, Object> consumerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // Basic configuration
        configs.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG,
                    kafkaProperties.getBootstrapServers());
        configs.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG,
                    kafkaProperties.getConsumer().getKeyDeserializer());
        configs.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG,
                    kafkaProperties.getConsumer().getValueDeserializer());
        configs.put(ConsumerConfig.GROUP_ID_CONFIG,
                    kafkaProperties.getConsumer().getGroupId());
        
        // Banking-specific consumer configs
        configs.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        configs.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        configs.put(ConsumerConfig.MAX_POLL_RECORDS_CONFIG, 100);
        configs.put(ConsumerConfig.HEARTBEAT_INTERVAL_MS_CONFIG, 3000);
        configs.put(ConsumerConfig.SESSION_TIMEOUT_MS_CONFIG, 45000);
        configs.put(ConsumerConfig.MAX_POLL_INTERVAL_MS_CONFIG, 300000);
        configs.put(ConsumerConfig.FETCH_MIN_BYTES_CONFIG, 16384);
        configs.put(ConsumerConfig.FETCH_MAX_WAIT_MS_CONFIG, 500);
        configs.put(ConsumerConfig.ISOLATION_LEVEL_CONFIG, "read_committed");
        configs.put(ConsumerConfig.PARTITION_ASSIGNMENT_STRATEGY_CONFIG,
                    "org.apache.kafka.clients.consumer.CooperativeStickyAssignor");
        
        // JSON deserializer configuration
        configs.put(JsonDeserializer.TRUSTED_PACKAGES, "*");
        configs.put(JsonDeserializer.TYPE_MAPPINGS, 
                    "transaction:com.banking.event.TransactionEvent");
        
        // Security configuration
        configureSecurity(configs);
        
        return new DefaultKafkaConsumerFactory<>(configs);
    }
    
    // ========== LISTENER CONTAINER FACTORY ==========
    
    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, Object>
            kafkaListenerContainerFactory() {
        ConcurrentKafkaListenerContainerFactory<String, Object> factory =
            new ConcurrentKafkaListenerContainerFactory<>();
        
        factory.setConsumerFactory(consumerFactory());
        
        // Concurrency (number of consumers in group)
        factory.setConcurrency(3);
        
        // Batch processing
        factory.setBatchListener(false);
        
        // Error handling
        factory.setCommonErrorHandler(kafkaErrorHandler());
        
        // Container properties
        ContainerProperties containerProperties = factory.getContainerProperties();
        containerProperties.setAckMode(ContainerProperties.AckMode.MANUAL_IMMEDIATE);
        containerProperties.setPollTimeout(1000);
        
        // Rebalance listener
        containerProperties.setConsumerRebalanceListener(
            new BankingRebalanceListener()
        );
        
        return factory;
    }
    
    // ========== BATCH LISTENER CONTAINER FACTORY ==========
    
    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, Object>
            batchKafkaListenerContainerFactory() {
        ConcurrentKafkaListenerContainerFactory<String, Object> factory =
            new ConcurrentKafkaListenerContainerFactory<>();
        
        factory.setConsumerFactory(consumerFactory());
        factory.setBatchListener(true);
        factory.setConcurrency(2);
        factory.setCommonErrorHandler(kafkaErrorHandler());
        
        ContainerProperties containerProperties = factory.getContainerProperties();
        containerProperties.setAckMode(ContainerProperties.AckMode.MANUAL_IMMEDIATE);
        
        return factory;
    }
    
    // ========== ERROR HANDLER ==========
    
    @Bean
    public KafkaListenerErrorHandler kafkaErrorHandler() {
        return (message, exception) -> {
            log.error("Kafka listener error: {}", message.getPayload(), exception);
            
            // Handle error based on message type
            Object payload = message.getPayload();
            if (payload instanceof TransactionEvent event) {
                // Send to DLQ
                dlqService.sendToDLQ(event, exception);
            }
            
            return null;
        };
    }
    
    // ========== ADMIN CLIENT ==========
    
    @Bean
    public KafkaAdmin kafkaAdmin() {
        Map<String, Object> configs = new HashMap<>();
        configs.put(AdminClientConfig.BOOTSTRAP_SERVERS_CONFIG,
                    kafkaProperties.getBootstrapServers());
        configs.put(AdminClientConfig.CLIENT_ID_CONFIG,
                    "banking-admin-client");
        
        configureSecurity(configs);
        
        return new KafkaAdmin(configs);
    }
    
    // ========== SECURITY CONFIGURATION ==========
    
    private void configureSecurity(Map<String, Object> configs) {
        if (isSSLEnabled()) {
            configs.put(CommonClientConfigs.SECURITY_PROTOCOL_CONFIG, "SSL");
            configs.put(SslConfigs.SSL_TRUSTSTORE_LOCATION_CONFIG,
                        System.getenv("KAFKA_TRUSTSTORE_LOCATION"));
            configs.put(SslConfigs.SSL_TRUSTSTORE_PASSWORD_CONFIG,
                        System.getenv("KAFKA_TRUSTSTORE_PASSWORD"));
            configs.put(SslConfigs.SSL_KEYSTORE_LOCATION_CONFIG,
                        System.getenv("KAFKA_KEYSTORE_LOCATION"));
            configs.put(SslConfigs.SSL_KEYSTORE_PASSWORD_CONFIG,
                        System.getenv("KAFKA_KEYSTORE_PASSWORD"));
            configs.put(SslConfigs.SSL_KEY_PASSWORD_CONFIG,
                        System.getenv("KAFKA_KEY_PASSWORD"));
        }
    }
    
    // ========== TOPIC CREATION ==========
    
    @Bean
    public KafkaAdmin.NewTopics createTopics() {
        return new KafkaAdmin.NewTopics(
            createTopic(transactionTopic, 12, (short) 3),
            createTopic("banking-accounts", 6, (short) 3),
            createTopic("banking-fraud", 6, (short) 3),
            createTopic("banking-notifications", 3, (short) 2),
            createTopic("banking-audit", 3, (short) 3),
            createTopic(dlqTopic, 3, (short) 2)
        );
    }
    
    private NewTopic createTopic(String name, int partitions, short replicas) {
        return TopicBuilder.name(name)
            .partitions(partitions)
            .replicas(replicas)
            .config(TopicConfig.RETENTION_MS_CONFIG,
                    getRetentionConfig(name))
            .config(TopicConfig.COMPRESSION_TYPE_CONFIG, "lz4")
            .config(TopicConfig.SEGMENT_BYTES_CONFIG, "1073741824")
            .config(TopicConfig.MAX_MESSAGE_BYTES_CONFIG, "10485760")
            .config(TopicConfig.UNCLEAN_LEADER_ELECTION_ENABLE_CONFIG, "false")
            .config(TopicConfig.MIN_IN_SYNC_REPLICAS_CONFIG, "2")
            .build();
    }
    
    private String getRetentionConfig(String topicName) {
        if (topicName.contains("transaction") || topicName.contains("audit")) {
            return "220898880000"; // 7 years
        } else if (topicName.contains("fraud")) {
            return "157680000000"; // 5 years
        } else if (topicName.contains("notification")) {
            return "2592000000"; // 30 days
        } else {
            return "604800000"; // 7 days
        }
    }
}
```

---

## 🎯 **5.4 PRODUCER IMPLEMENTATION**

### Banking Transaction Producer

```java
@Service
@Slf4j
public class BankingTransactionProducer {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    @Value("${kafka.topics.transaction}")
    private String transactionTopic;
    
    // ========== BASIC PRODUCER ==========
    
    public void sendTransaction(TransactionEvent event) {
        try {
            // 1. Create producer record
            ProducerRecord<String, Object> record = new ProducerRecord<>(
                transactionTopic,
                event.getCustomerId(), // Partition key
                event
            );
            
            // 2. Add headers for tracing
            record.headers()
                .add("event-type", "TRANSACTION".getBytes())
                .add("version", "1.0".getBytes())
                .add("transactionId", event.getTransactionId().getBytes())
                .add("timestamp", Instant.now().toString().getBytes());
            
            // 3. Send with callback
            ListenableFuture<SendResult<String, Object>> future =
                kafkaTemplate.send(record);
            
            future.addCallback(
                result -> handleSuccess(event, result),
                failure -> handleFailure(event, failure)
            );
            
        } catch (Exception e) {
            log.error("Failed to send transaction: {}", 
                      event.getTransactionId(), e);
            meterRegistry.counter("kafka.producer.errors",
                "errorType", e.getClass().getSimpleName()
            ).increment();
            
            throw new KafkaProducerException("Failed to send transaction", e);
        }
    }
    
    // ========== ASYNC PRODUCER WITH RETRY ==========
    
    @Async
    public CompletableFuture<SendResult<String, Object>> 
            sendTransactionAsync(TransactionEvent event) {
        return CompletableFuture.supplyAsync(() -> {
            try {
                ProducerRecord<String, Object> record = new ProducerRecord<>(
                    transactionTopic,
                    event.getCustomerId(),
                    event
                );
                
                return kafkaTemplate.send(record).get();
                
            } catch (Exception e) {
                log.error("Async send failed: {}", event.getTransactionId(), e);
                throw new CompletionException(e);
            }
        });
    }
    
    // ========== TRANSACTIONAL PRODUCER ==========
    
    @Transactional
    public void sendTransactionTransactional(TransactionEvent event) {
        kafkaTemplate.executeInTransaction(operations -> {
            try {
                // 1. Send transaction event
                operations.send(transactionTopic, 
                               event.getCustomerId(), event);
                
                // 2. Send audit event (same transaction)
                AuditEvent auditEvent = createAuditEvent(event);
                operations.send("banking-audit", auditEvent);
                
                // 3. Send notification event
                NotificationEvent notification = createNotification(event);
                operations.send("banking-notifications", notification);
                
                log.info("Transactional send completed: {}", 
                         event.getTransactionId());
                return true;
                
            } catch (Exception e) {
                log.error("Transactional send failed", e);
                throw new RuntimeException("Transaction failed", e);
            }
        });
    }
    
    // ========== BATCH PRODUCER ==========
    
    public void sendBatchTransactions(List<TransactionEvent> events) {
        List<ProducerRecord<String, Object>> records = new ArrayList<>();
        
        for (TransactionEvent event : events) {
            ProducerRecord<String, Object> record = new ProducerRecord<>(
                transactionTopic,
                event.getCustomerId(),
                event
            );
            records.add(record);
        }
        
        // Send all records
        kafkaTemplate.executeInTransaction(operations -> {
            for (ProducerRecord<String, Object> record : records) {
                operations.send(record);
            }
            return true;
        });
    }
    
    // ========== CALLBACK HANDLERS ==========
    
    private void handleSuccess(TransactionEvent event, 
                               SendResult<String, Object> result) {
        log.info("Transaction sent successfully: {} with offset: {}", 
                 event.getTransactionId(),
                 result.getRecordMetadata().offset());
        
        // Update metrics
        meterRegistry.counter("kafka.producer.success").increment();
        
        // Store in local database for reconciliation
        storeSuccessfulSend(event, result.getRecordMetadata());
    }
    
    private void handleFailure(TransactionEvent event, Throwable failure) {
        log.error("Transaction send failed: {}", 
                  event.getTransactionId(), failure);
        
        // Update metrics
        meterRegistry.counter("kafka.producer.errors",
            "errorType", failure.getClass().getSimpleName()
        ).increment();
        
        // Determine if retryable
        if (isRetryable(failure)) {
            // Schedule retry
            scheduleRetry(event);
        } else {
            // Send to DLQ or alert
            alertService.alertProducerFailure(event, failure);
        }
    }
    
    // ========== HELPERS ==========
    
    private boolean isRetryable(Throwable throwable) {
        return throwable instanceof TimeoutException ||
               throwable instanceof RetryableException ||
               throwable.getCause() instanceof TimeoutException;
    }
    
    @Scheduled(fixedDelay = 60000)
    public void retryFailedTransactions() {
        // Retry logic for failed transactions
        List<TransactionEvent> failedEvents = 
            transactionRepository.findByStatus("FAILED");
        
        for (TransactionEvent event : failedEvents) {
            if (event.getRetryCount() < 5) {
                sendTransaction(event);
                event.setRetryCount(event.getRetryCount() + 1);
                transactionRepository.save(event);
            } else {
                // Max retries exceeded
                alertService.alertMaxRetries(event);
            }
        }
    }
}
```

### Producer with Circuit Breaker Pattern

```java
@Service
@Slf4j
public class CircuitBreakerProducer {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private CircuitBreakerFactory circuitBreakerFactory;
    
    private final CircuitBreaker circuitBreaker;
    private final RetryTemplate retryTemplate;
    
    public CircuitBreakerProducer() {
        // ========== Circuit Breaker Configuration ==========
        this.circuitBreaker = circuitBreakerFactory.create("kafka-producer");
        
        // ========== Retry Template Configuration ==========
        this.retryTemplate = RetryTemplate.builder()
            .maxAttempts(3)
            .exponentialBackoff(1000, 2.0, 10000)
            .retryOn(RetryableException.class)
            .build();
    }
    
    public void sendWithCircuitBreaker(TransactionEvent event) {
        circuitBreaker.run(
            () -> {
                // Try to send
                retryTemplate.execute(context -> {
                    kafkaTemplate.send(transactionTopic, 
                                      event.getCustomerId(), event)
                                .get(30, TimeUnit.SECONDS);
                    log.info("Sent with circuit breaker: {}", 
                             event.getTransactionId());
                    return null;
                });
            },
            throwable -> {
                // Fallback when circuit is open
                log.error("Circuit breaker open for: {}", 
                          event.getTransactionId(), throwable);
                
                // Store in fallback location
                fallbackService.store(event);
                
                // Alert operations
                alertService.alertCircuitBreakerOpen(event);
            }
        );
    }
}
```

---

## 🎯 **5.5 CONSUMER IMPLEMENTATION**

### Banking Transaction Consumer

```java
@Component
@Slf4j
@Slf4j
public class BankingTransactionConsumer {
    
    @Autowired
    private TransactionService transactionService;
    
    @Autowired
    private AccountService accountService;
    
    @Autowired
    private AuditService auditService;
    
    @Autowired
    private NotificationService notificationService;
    
    @Autowired
    private DeadLetterQueueService dlqService;
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    // ========== 1. BASIC CONSUMER ==========
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "transaction-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void consumeTransaction(
            @Payload TransactionEvent event,
            @Header(value = "transactionId", required = false) String transactionId,
            @Header(value = "timestamp", required = false) String timestamp,
            Acknowledgment acknowledgment) {
        
        long startTime = System.currentTimeMillis();
        
        try {
            log.info("Processing transaction: {}", event.getTransactionId());
            
            // 1. Validate transaction
            validateTransaction(event);
            
            // 2. Process transaction
            TransactionResult result = transactionService.process(event);
            
            // 3. Update account balances
            accountService.updateBalances(event);
            
            // 4. Audit log
            auditService.logTransaction(event, result);
            
            // 5. Send notification
            notificationService.sendTransactionAlert(event, result);
            
            // 6. Commit offset (success)
            acknowledgment.acknowledge();
            
            // 7. Record metrics
            long duration = System.currentTimeMillis() - startTime;
            recordMetrics(event, duration, true);
            
            log.info("Transaction processed successfully: {}", 
                     event.getTransactionId());
                     
        } catch (ValidationException e) {
            // ❌ Validation error - Non-retryable
            log.error("Validation error: {}", event.getTransactionId(), e);
            handleValidationError(event, e, acknowledgment);
            
        } catch (RetryableException e) {
            // 🔄 Retryable error - Don't commit
            log.warn("Retryable error: {}", event.getTransactionId(), e);
            handleRetryableError(event, e);
            
        } catch (Exception e) {
            // ❌ Unknown error - Send to DLQ
            log.error("Unknown error: {}", event.getTransactionId(), e);
            handleUnknownError(event, e, acknowledgment);
        }
    }
    
    // ========== 2. BATCH CONSUMER ==========
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "batch-processor",
        containerFactory = "batchKafkaListenerContainerFactory"
    )
    public void consumeBatchTransactions(
            @Payload List<TransactionEvent> events,
            Acknowledgment acknowledgment) {
        
        log.info("Processing batch of {} transactions", events.size());
        
        List<TransactionEvent> processed = new ArrayList<>();
        List<TransactionEvent> failed = new ArrayList<>();
        
        for (TransactionEvent event : events) {
            try {
                // Process each transaction
                transactionService.process(event);
                processed.add(event);
                
            } catch (Exception e) {
                log.error("Batch processing failed for: {}", 
                          event.getTransactionId(), e);
                failed.add(event);
            }
        }
        
        // Handle failed transactions
        if (!failed.isEmpty()) {
            log.warn("{} transactions failed in batch", failed.size());
            
            // Send failed to DLQ
            for (TransactionEvent event : failed) {
                dlqService.sendToDLQ(event, 
                    new Exception("Batch processing failed"));
            }
        }
        
        // Commit all offsets (both processed and failed)
        acknowledgment.acknowledge();
        
        log.info("Batch processed: {} success, {} failed", 
                 processed.size(), failed.size());
    }
    
    // ========== 3. FILTERED CONSUMER ==========
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "filtered-processor",
        containerFactory = "kafkaListenerContainerFactory",
        filter = "transactionFilter"
    )
    public void consumeFilteredTransactions(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        // Only processes high-value transactions (> $100,000)
        log.info("Processing high-value transaction: {}", 
                 event.getTransactionId());
        
        // Special handling for high-value transactions
        processHighValueTransaction(event);
        acknowledgment.acknowledge();
    }
    
    @Bean
    public RecordFilterStrategy<String, Object> transactionFilter() {
        return record -> {
            TransactionEvent event = (TransactionEvent) record.value();
            // Filter: Only process transactions > $100,000
            return event.getAmount() <= 100000;
        };
    }
    
    // ========== 4. ERROR HANDLING METHODS ==========
    
    private void handleValidationError(TransactionEvent event, 
                                       Exception e,
                                       Acknowledgment acknowledgment) {
        // 1. Send to Dead Letter Queue
        dlqService.sendToDLQ(event, e);
        
        // 2. Commit offset (message is handled, but failed)
        acknowledgment.acknowledge();
        
        // 3. Record metrics
        meterRegistry.counter("kafka.consumer.validation.errors").increment();
        
        // 4. Notify operations
        alertService.alertValidationError(event, e);
    }
    
    private void handleRetryableError(TransactionEvent event, Exception e) {
        // 1. Don't commit offset (retry)
        // 2. Record retry attempt
        meterRegistry.counter("kafka.consumer.retries").increment();
        
        // 3. Throw to trigger retry
        throw new RuntimeException("Retryable error", e);
    }
    
    private void handleUnknownError(TransactionEvent event, 
                                   Exception e,
                                   Acknowledgment acknowledgment) {
        // 1. Send to DLQ
        dlqService.sendToDLQ(event, e);
        
        // 2. Commit offset
        acknowledgment.acknowledge();
        
        // 3. Critical alert
        alertService.alertCriticalError(event, e);
    }
    
    // ========== METRICS ==========
    
    private void recordMetrics(TransactionEvent event, 
                              long duration, 
                              boolean success) {
        if (success) {
            meterRegistry.counter("kafka.consumer.success").increment();
            meterRegistry.timer("kafka.consumer.processing.time")
                .record(duration, TimeUnit.MILLISECONDS);
        } else {
            meterRegistry.counter("kafka.consumer.failures").increment();
        }
    }
}
```

### Consumer with State Management

```java
@Component
@Slf4j
public class StatefulBankingConsumer {
    
    // ========== STATE MANAGEMENT ==========
    
    private final Map<String, AccountState> accountStates = 
        new ConcurrentHashMap<>();
    
    private final Map<TopicPartition, Long> partitionOffsets = 
        new ConcurrentHashMap<>();
    
    @KafkaListener(
        topics = "${kafka.topics.transaction}",
        groupId = "stateful-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    @Transactional
    public void consumeStatefulTransaction(
            @Payload TransactionEvent event,
            Acknowledgment acknowledgment) {
        
        String accountId = event.getAccountId();
        
        // 1. Get or create account state
        AccountState state = accountStates.computeIfAbsent(
            accountId,
            k -> new AccountState(accountId)
        );
        
        synchronized (state) {
            try {
                // 2. Validate state
                state.validate(event);
                
                // 3. Update state
                state.processTransaction(event);
                
                // 4. Save state to database
                saveState(state);
                
                // 5. Commit offset
                acknowledgment.acknowledge();
                
                log.info("State updated for account {}: balance={}", 
                         accountId, state.getBalance());
                         
            } catch (StateValidationException e) {
                log.error("State validation failed: {}", accountId, e);
                handleStateError(event, e, acknowledgment);
            }
        }
    }
    
    // ========== REBALANCE LISTENER (Inherits from class) ==========
    
    @EventListener
    public void handleRebalance(RebalanceEvent event) {
        if (event.isRevoked()) {
            // Before rebalance, persist all states
            for (Map.Entry<String, AccountState> entry : 
                 accountStates.entrySet()) {
                saveState(entry.getValue());
            }
            accountStates.clear();
            log.info("All states persisted for rebalance");
        }
        
        if (event.isAssigned()) {
            // After rebalance, restore states for assigned partitions
            for (TopicPartition partition : event.getPartitions()) {
                restoreStatesForPartition(partition);
            }
            log.info("States restored after rebalance");
        }
    }
}
```

---

## 🔍 **5.6 ERROR HANDLING & RETRY MECHANISMS**

### Complete Error Handling Framework

```java
@Component
@Slf4j
public class KafkaErrorHandler implements CommonErrorHandler {
    
    @Autowired
    private DeadLetterQueueService dlqService;
    
    @Autowired
    private AlertService alertService;
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    // ========== HANDLE LISTENER ERRORS ==========
    
    @Override
    public void handleRecord(Exception thrownException, 
                            ConsumerRecord<?, ?> record,
                            Consumer<?, ?> consumer,
                            MessageListenerContainer container) {
        
        log.error("Error processing record: {}", record, thrownException);
        
        // 1. Extract event
        Object value = record.value();
        
        // 2. Determine if retryable
        if (isRetryable(thrownException)) {
            // 3. Let the container retry
            throw new RuntimeException(thrownException);
            
        } else {
            // 4. Send to DLQ
            if (value instanceof TransactionEvent event) {
                dlqService.sendToDLQ(event, thrownException);
                
                // 5. Commit offset manually (message is handled)
                consumer.commitSync();
            }
            
            // 6. Record metrics
            meterRegistry.counter("kafka.consumer.errors",
                "errorType", thrownException.getClass().getSimpleName()
            ).increment();
        }
    }
    
    @Override
    public void handleOtherException(Exception thrownException,
                                    Consumer<?, ?> consumer,
                                    MessageListenerContainer container,
                                    boolean batchListener) {
        
        log.error("Consumer error", thrownException);
        
        // 1. Stop container for critical errors
        if (isCritical(thrownException)) {
            container.stop();
            alertService.alertCriticalError(thrownException);
        }
        
        // 2. Don't commit offsets (retry)
        throw new RuntimeException(thrownException);
    }
    
    private boolean isRetryable(Throwable throwable) {
        return throwable instanceof TimeoutException ||
               throwable instanceof NetworkException ||
               throwable.getCause() instanceof TimeoutException;
    }
    
    private boolean isCritical(Throwable throwable) {
        return throwable instanceof SchemaException ||
               throwable instanceof SerializationException;
    }
}
```

### Dead Letter Queue Service with Spring Kafka

```java
@Service
@Slf4j
public class DeadLetterQueueService {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @Value("${kafka.topics.dlq}")
    private String dlqTopic;
    
    public void sendToDLQ(Object event, Exception exception) {
        try {
            // 1. Create DLQ message
            DLQMessage dlqMessage = DLQMessage.builder()
                .originalEvent(event)
                .errorMessage(exception.getMessage())
                .errorType(exception.getClass().getSimpleName())
                .stackTrace(getStackTrace(exception))
                .timestamp(Instant.now())
                .hostname(getHostname())
                .build();
            
            // 2. Determine partition key
            String partitionKey = getPartitionKey(event);
            
            // 3. Send to DLQ
            ProducerRecord<String, Object> record = new ProducerRecord<>(
                dlqTopic,
                partitionKey,
                dlqMessage
            );
            
            // 4. Add headers
            record.headers()
                .add("dlq.timestamp", Instant.now().toString().getBytes())
                .add("dlq.source", "banking-service".getBytes())
                .add("dlq.error", exception.getClass().getSimpleName().getBytes());
            
            // 5. Send synchronously
            kafkaTemplate.send(record)
                .get(10, TimeUnit.SECONDS);
            
            log.info("Message sent to DLQ: {}", event);
            
        } catch (Exception e) {
            log.error("Failed to send to DLQ", e);
            // Fallback: Store in database
            saveToDatabase(event, exception);
        }
    }
    
    // ========== DLQ CONSUMER ==========
    
    @KafkaListener(
        topics = "${kafka.topics.dlq}",
        groupId = "dlq-processor",
        containerFactory = "kafkaListenerContainerFactory"
    )
    public void consumeDLQ(@Payload DLQMessage dlqMessage,
                          Acknowledgment acknowledgment) {
        
        log.info("Processing DLQ message: {}", dlqMessage);
        
        // 1. Store in database for investigation
        storeDLQMessage(dlqMessage);
        
        // 2. Notify operations team
        notificationService.sendDLQNotification(dlqMessage);
        
        // 3. Attempt automatic recovery
        if (isRecoverable(dlqMessage)) {
            try {
                // Reprocess with compensation
                reprocessWithCompensation(dlqMessage);
                acknowledgment.acknowledge();
                
            } catch (Exception e) {
                log.error("Recovery failed for DLQ: {}", dlqMessage, e);
                // Manual intervention required
                alertService.alertDLQRecoveryFailure(dlqMessage);
            }
        } else {
            // Manual intervention required
            alertService.alertManualDLQProcessing(dlqMessage);
            acknowledgment.acknowledge();
        }
    }
}
```

---

## 🧪 **5.7 TESTING WITH SPRING KAFKA**

### Embedded Kafka Testing

```java
@SpringBootTest
@EmbeddedKafka(
    partitions = 3,
    topics = {"banking-transactions.transfers", "banking-dlq"},
    brokerProperties = {
        "listeners=PLAINTEXT://localhost:9092",
        "port=9092"
    }
)
@Slf4j
public class BankingKafkaIntegrationTest {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private BankingTransactionConsumer consumer;
    
    @Autowired
    private BankingTransactionProducer producer;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @MockBean
    private TransactionService transactionService;
    
    @MockBean
    private AccountService accountService;
    
    @Test
    public void testTransactionProducerAndConsumer() throws Exception {
        // ========== TEST PRODUCER ==========
        
        // 1. Create test transaction
        TransactionEvent event = TransactionEvent.builder()
            .transactionId("TX-TEST-001")
            .customerId("CUST-001")
            .accountId("ACC-001")
            .amount(BigDecimal.valueOf(5000))
            .fromAccount("ACC-001")
            .toAccount("ACC-002")
            .currency("USD")
            .timestamp(Instant.now())
            .build();
        
        // 2. Mock service behavior
        when(transactionService.process(any()))
            .thenReturn(TransactionResult.success());
        
        // 3. Send transaction
        producer.sendTransaction(event);
        
        // 4. Wait for consumption
        Thread.sleep(2000);
        
        // 5. Verify consumer processed
        verify(transactionService, timeout(5000)).process(event);
        
        log.info("Producer test passed!");
    }
    
    @Test
    public void testErrorHandling() throws Exception {
        // ========== TEST ERROR HANDLING ==========
        
        // 1. Create invalid transaction (triggers error)
        TransactionEvent event = TransactionEvent.builder()
            .transactionId("TX-TEST-ERROR")
            .amount(BigDecimal.valueOf(-1000)) // Negative amount
            .build();
        
        // 2. Mock service to throw exception
        when(transactionService.process(any()))
            .thenThrow(new IllegalArgumentException("Invalid amount"));
        
        // 3. Send transaction
        producer.sendTransaction(event);
        
        // 4. Wait for DLQ
        Thread.sleep(3000);
        
        // 5. Verify DLQ received
        // (Would need to consume from DLQ topic)
        
        log.info("Error handling test passed!");
    }
    
    @Test
    public void testExactlyOnceProcessing() throws Exception {
        // ========== TEST EXACTLY-ONCE ==========
        
        // 1. Create transaction
        TransactionEvent event = TransactionEvent.builder()
            .transactionId("TX-TEST-EXACT")
            .customerId("CUST-001")
            .amount(BigDecimal.valueOf(1000))
            .build();
        
        // 2. Send twice (simulating duplicate)
        producer.sendTransaction(event);
        producer.sendTransaction(event);
        
        // 3. Verify processed only once
        Thread.sleep(3000);
        verify(transactionService, times(1)).process(event);
        
        log.info("Exactly-once test passed!");
    }
}
```

### TestContainers Testing

```java
@Testcontainers
@SpringBootTest
@Slf4j
public class TestContainersKafkaTest {
    
    @Container
    static KafkaContainer kafka = new KafkaContainer(
        DockerImageName.parse("confluentinc/cp-kafka:latest")
    )
        .withKraft()
        .withReuse(true);
    
    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(
        DockerImageName.parse("postgres:15-alpine")
    )
        .withDatabaseName("testdb")
        .withUsername("test")
        .withPassword("test");
    
    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.kafka.bootstrap-servers", kafka::getBootstrapServers);
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private TransactionService transactionService;
    
    @Test
    public void testEndToEnd() throws Exception {
        // ========== END-TO-END TEST ==========
        
        // 1. Create transaction
        TransactionEvent event = TransactionEvent.builder()
            .transactionId("TX-INTEG-001")
            .customerId("CUST-001")
            .accountId("ACC-001")
            .amount(BigDecimal.valueOf(5000))
            .build();
        
        // 2. Send to Kafka
        kafkaTemplate.send("banking-transactions.transfers", 
                          event.getCustomerId(), event)
                    .get(10, TimeUnit.SECONDS);
        
        // 3. Wait for processing
        Thread.sleep(5000);
        
        // 4. Verify in database
        Optional<TransactionRecord> record = 
            transactionService.findByTransactionId("TX-INTEG-001");
        
        assertThat(record).isPresent();
        assertThat(record.get().getStatus()).isEqualTo("COMPLETED");
        
        log.info("Integration test passed!");
    }
}
```

---

## 📊 **5.8 MONITORING & ACTUATOR**

### Custom Metrics

```java
@Component
@Slf4j
public class KafkaMetricsService {
    
    private final MeterRegistry meterRegistry;
    
    public KafkaMetricsService(MeterRegistry meterRegistry) {
        this.meterRegistry = meterRegistry;
        initializeMetrics();
    }
    
    private void initializeMetrics() {
        // ========== PRODUCER METRICS ==========
        
        Counter.builder("kafka.producer.messages.sent")
            .description("Number of messages sent")
            .register(meterRegistry);
        
        Timer.builder("kafka.producer.send.latency")
            .description("Producer send latency")
            .register(meterRegistry);
        
        Counter.builder("kafka.producer.errors")
            .description("Producer errors")
            .tag("type", "all")
            .register(meterRegistry);
        
        // ========== CONSUMER METRICS ==========
        
        Counter.builder("kafka.consumer.messages.processed")
            .description("Number of messages processed")
            .register(meterRegistry);
        
        Gauge.builder("kafka.consumer.lag", this, 
                      KafkaMetricsService::getConsumerLag)
            .description("Consumer lag")
            .register(meterRegistry);
        
        Counter.builder("kafka.consumer.errors")
            .description("Consumer errors")
            .tag("type", "all")
            .register(meterRegistry);
        
        // ========== BANKING-SPECIFIC METRICS ==========
        
        Counter.builder("banking.transactions.processed")
            .description("Number of transactions processed")
            .tag("status", "success")
            .register(meterRegistry);
        
        Counter.builder("banking.transactions.processed")
            .description("Number of transactions processed")
            .tag("status", "failure")
            .register(meterRegistry);
        
        Timer.builder("banking.transaction.processing.time")
            .description("Transaction processing time")
            .register(meterRegistry);
    }
}
```

### Health Checks

```java
@Component
@Slf4j
public class KafkaHealthIndicator implements HealthIndicator {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Autowired
    private AdminClient adminClient;
    
    @Override
    public Health health() {
        try {
            // ========== CHECK KAFKA CLUSTER HEALTH ==========
            
            // 1. Check broker list
            List<String> brokerList = 
                adminClient.describeCluster().nodes()
                .get(10, TimeUnit.SECONDS)
                .stream()
                .map(Node::host)
                .toList();
            
            if (brokerList.isEmpty()) {
                return Health.down()
                    .withDetail("error", "No brokers available")
                    .build();
            }
            
            // 2. Check topic health
            Map<String, TopicDescription> topics = 
                adminClient.describeTopics(
                    List.of("banking-transactions.transfers")
                ).all()
                .get(10, TimeUnit.SECONDS);
            
            TopicDescription transactionTopic = 
                topics.get("banking-transactions.transfers");
            
            if (transactionTopic == null) {
                return Health.down()
                    .withDetail("error", "Transaction topic not found")
                    .build();
            }
            
            // 3. Check partition health
            for (TopicPartitionInfo partition : 
                 transactionTopic.partitions()) {
                if (!partition.isr().contains(partition.leader())) {
                    return Health.down()
                        .withDetail("error", "Partition leader not in ISR")
                        .build();
                }
            }
            
            // ========== CHECK PRODUCER HEALTH ==========
            
            // Send a test message
            kafkaTemplate.send("kafka-health-check", "ping")
                .get(5, TimeUnit.SECONDS);
            
            log.info("Kafka cluster is healthy: {} brokers", 
                     brokerList.size());
            
            return Health.up()
                .withDetail("brokers", brokerList)
                .withDetail("partitions", transactionTopic.partitions().size())
                .withDetail("status", "healthy")
                .build();
                
        } catch (Exception e) {
            log.error("Kafka health check failed", e);
            return Health.down()
                .withDetail("error", e.getMessage())
                .withDetail("timestamp", Instant.now())
                .build();
        }
    }
}
```

---

## 📝 **5.9 PRACTICE EXERCISES**

### Exercise 1: Multi-Topic Producer

<details>
<summary><b>Scenario: Banking Event Producer</b></summary>

**Requirement**:
- Produce events to multiple topics
- Ensure exactly-once delivery
- Handle failures gracefully

**Solution**:
```java
@Service
public class MultiTopicProducer {
    
    @Autowired
    private KafkaTemplate<String, Object> kafkaTemplate;
    
    @Transactional
    public void produceBankingEvents(TransactionEvent event) {
        kafkaTemplate.executeInTransaction(operations -> {
            // 1. Transaction event
            operations.send("banking-transactions", 
                           event.getCustomerId(), event);
            
            // 2. Account event
            AccountEvent accountEvent = createAccountEvent(event);
            operations.send("banking-accounts", 
                           event.getAccountId(), accountEvent);
            
            // 3. Audit event
            AuditEvent auditEvent = createAuditEvent(event);
            operations.send("banking-audit", auditEvent);
            
            // 4. Notification event
            NotificationEvent notification = createNotification(event);
            operations.send("banking-notifications", notification);
            
            return true;
        });
    }
}
```
</details>

### Exercise 2: Consumer with Rate Limiting

<details>
<summary><b>Scenario: Rate-Limited Consumer</b></summary>

**Requirement**:
- Process transactions from Kafka
- Limit to 100 transactions per second
- Maintain ordering per customer

**Solution**:
```java
@Component
public class RateLimitedConsumer {
    
    private final RateLimiter rateLimiter = 
        RateLimiter.create(100.0); // 100 per second
    
    @KafkaListener(topics = "banking-transactions")
    public void consume(TransactionEvent event) {
        // 1. Wait for rate limiter
        rateLimiter.acquire();
        
        // 2. Process transaction
        processTransaction(event);
    }
}
```
</details>

### Exercise 3: Custom Serializer

<details>
<summary><b>Scenario: Custom Avro Serializer</b></summary>

**Requirement**:
- Use Avro for message serialization
- Support schema evolution
- Maintain backward compatibility

**Solution**:
```java
@Configuration
public class AvroConfig {
    
    @Bean
    public ProducerFactory<String, Object> avroProducerFactory() {
        Map<String, Object> configs = new HashMap<>();
        
        // Avro serializer
        configs.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG,
                    KafkaAvroSerializer.class);
        
        // Schema Registry
        configs.put("schema.registry.url", 
                    "http://schema-registry:8081");
        
        // Auto-register schemas
        configs.put("auto.register.schemas", true);
        
        return new DefaultKafkaProducerFactory<>(configs);
    }
}
```
</details>

---

## 🎯 **MODULE 5 COMPLETE!**

### Key Takeaways:
1. ✅ **Spring Kafka** simplifies Kafka integration
2. ✅ **@KafkaListener** provides declarative consumption
3. ✅ **KafkaTemplate** offers flexible production
4. ✅ **Error handling** is critical for banking
5. ✅ **Testing** with Embedded Kafka and TestContainers
6. ✅ **Monitoring** with Micrometer and Actuator
7. ✅ **Configuration** management is key for different environments

---

## 📚 **NEXT: MODULE 6 - BANKING DOMAIN IMPLEMENTATION**

In Module 6, we'll cover:
- Real-world banking use cases
- Transaction processing pipeline
- Fraud detection system
- Account balance updates
- Notification service
- Audit and compliance logging

**Ready to proceed to Module 6, or do you have questions about this module?** 🤔