---
notion_page_id: 3f5db6aa-17a8-81ed-8255-d43fcdc0ae92
---
```java
  
@Configuration  
public class KafkaConfig {  
    @Value ("${spring.kafka.producer.bootstrap-servers}")  
    private String bootstrapServers;  
    @Value("${spring.kafka.producer.key-serializer}")  
    private String keySerializer;  
    @Value("${spring.kafka.producer.value-serializer}")  
    private String valueSerializer;  
    @Value("${spring.kafka.producer.acks}")  
    private String acks;  
    @Value("${spring.kafka.producer.properties.delivery.timeout.ms}")  
    private String deliveryTimeout;  
    @Value("${spring.kafka.producer.properties.linger.ms}")  
    private String linger;  
    @Value("${spring.kafka.producer.properties.request.timeout.ms}")  
    private String requestTimeout;  
    @Value("${spring.kafka.producer.properties.enable.idempotence}")  
    private boolean idempotence;  
    @Value("${spring.kafka.producer.properties.max.in.flight.requests.per.connection}")  
    private Integer inflightRequests;  
    Map <String, Object> producerConfigs() {  
       Map<String, Object> config = new HashMap <> ();  
       config.put( ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, bootstrapServers);  
       config.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, keySerializer);  
       config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, valueSerializer);  
       config.put(ProducerConfig.ACKS_CONFIG, acks);  
       config.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, deliveryTimeout);  
       config.put(ProducerConfig.LINGER_MS_CONFIG, linger);  
       config.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, requestTimeout);  
       config.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, idempotence);  
       config.put(ProducerConfig.MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION, inflightRequests);  
       //config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);  
       return config;  
    }  
    @Bean  
    ProducerFactory <String, ProductCreatedEvent > producerFactory() {  
       return new DefaultKafkaProducerFactory <> (producerConfigs());  
    }  
    @Bean  
    KafkaTemplate <String, ProductCreatedEvent> kafkaTemplate() {  
       return new KafkaTemplate<String, ProductCreatedEvent>(producerFactory());  
    }  
  
    @Bean  
    NewTopic createTopic() {  
       return TopicBuilder.name("product-created-events-topic")  
             .partitions(3)  
             .replicas(1)  
             .configs(Map.of("min.insync.replicas","1"))  
             .build();  
    }  
    }
```

# KafkaConfig Class Explanation

This is a **Spring Configuration class** that sets up a Kafka **Producer** for publishing events to a Kafka topic. Let me break it down section by section.

---

## 1. Class-Level Annotations

```java
@Configuration
public class KafkaConfig {
```

| Annotation | Purpose |
|------------|---------|
| `@Configuration` | Marks this class as a Spring configuration class. It will be processed by Spring container to generate bean definitions. |

---

## 2. Configuration Properties (Injected from `application.yml`)

The class uses `@Value` annotations to inject Kafka configuration from Spring's property files (typically `application.yml` or `application.properties`):

| Field | Property Key | Purpose |
|-------|--------------|---------|
| `bootstrapServers` | `spring.kafka.producer.bootstrap-servers` | Kafka broker addresses (e.g., `localhost:9092`) |
| `keySerializer` | `spring.kafka.producer.key-serializer` | Serializer class for message keys (e.g., `StringSerializer`) |
| `valueSerializer` | `spring.kafka.producer.value-serializer` | Serializer class for message values (e.g., `JsonSerializer`) |
| `acks` | `spring.kafka.producer.acks` | Durability guarantee level (`0`, `1`, or `all`) |
| `deliveryTimeout` | `spring.kafka.producer.properties.delivery.timeout.ms` | Max time to wait for delivery completion |
| `linger` | `spring.kafka.producer.properties.linger.ms` | Time to batch messages before sending |
| `requestTimeout` | `spring.kafka.producer.properties.request.timeout.ms` | Max time for a request to complete |
| `idempotence` | `spring.kafka.producer.properties.enable.idempotence` | Enable duplicate message prevention |
| `inflightRequests` | `spring.kafka.producer.properties.max.in.flight.requests.per.connection` | Max concurrent requests per connection |

---

## 3. producerConfigs() Method

```java
Map<String, Object> producerConfigs() {
    Map<String, Object> config = new HashMap<>();
    
    config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, bootstrapServers);
    // ... more configs
    
    return config;
}
```

**Purpose:** Builds a `Map` of all Kafka producer configuration properties.

### Configuration Breakdown:

| Config Key | Value | Explanation |
|------------|-------|-------------|
| `BOOTSTRAP_SERVERS_CONFIG` | `bootstrapServers` | List of Kafka brokers to connect to initially |
| `KEY_SERIALIZER_CLASS_CONFIG` | `keySerializer` | How to serialize message keys to bytes |
| `VALUE_SERIALIZER_CLASS_CONFIG` | `valueSerializer` | How to serialize message values to bytes |
| `ACKS_CONFIG` | `acks` | **Durability**: `0`=fire-and-forget, `1`=leader confirms, `all`=all replicas confirm |
| `DELIVERY_TIMEOUT_MS_CONFIG` | `deliveryTimeout` | **Timeout**: Total time allowed for delivery (includes retries) |
| `LINGER_MS_CONFIG` | `linger` | **Batching**: Time to wait for more messages before sending a batch |
| `REQUEST_TIMEOUT_MS_CONFIG` | `requestTimeout` | **Network timeout**: Max time for a request to complete |
| `ENABLE_IDEMPOTENCE_CONFIG` | `idempotence` | **Exactly-once**: Prevents duplicate messages on retries |
| `MAX_IN_FLIGHT_REQUESTS_PER_CONNECTION` | `inflightRequests` | **Ordering**: Must be `1` with idempotence to preserve order |
| `RETRIES_CONFIG` (commented) | `Integer.MAX_VALUE` | **Retries**: Max retry attempts (unlimited when idempotence is enabled) |

---

## 4. producerFactory() Bean

```java
@Bean
ProducerFactory<String, ProductCreatedEvent> producerFactory() {
    return new DefaultKafkaProducerFactory<>(producerConfigs());
}
```

**Purpose:** Creates a `ProducerFactory` that generates Kafka producers.

| Component | Detail |
|-----------|--------|
| **Bean Name** | `producerFactory` |
| **Key Type** | `String` (the message key) |
| **Value Type** | `ProductCreatedEvent` (custom event class) |
| **Implementation** | `DefaultKafkaProducerFactory` - Spring's standard producer factory |

---

## 5. kafkaTemplate() Bean

```java
@Bean
KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate() {
    return new KafkaTemplate<>(producerFactory());
}
```

**Purpose:** Creates the `KafkaTemplate` - the main API for sending messages.

| Component | Detail |
|-----------|--------|
| **Bean Name** | `kafkaTemplate` |
| **Key Type** | `String` |
| **Value Type** | `ProductCreatedEvent` |
| **Usage** | Injected into services to send messages: `kafkaTemplate.send(topic, key, event)` |

---

## 6. createTopic() Bean

```java
@Bean
NewTopic createTopic() {
    return TopicBuilder.name("product-created-events-topic")
            .partitions(3)
            .replicas(1)
            .configs(Map.of("min.insync.replicas", "1"))
            .build();
}
```

**Purpose:** **Auto-creates** the topic if it doesn't already exist in Kafka.

| Property | Value | Explanation |
|----------|-------|-------------|
| **Topic Name** | `product-created-events-topic` | The topic where events will be sent |
| **Partitions** | `3` | Allows parallel consumption by up to 3 consumers |
| **Replicas** | `1` | Single copy (no fault tolerance — suitable for dev) |
| **min.insync.replicas** | `1` | Minimum replicas that must acknowledge writes |

---

## 7. How This All Fits Together

```
┌─────────────────────────────────────────────────────────────┐
│                     application.yml                        │
│  (Configuration values injected via @Value)                │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  producerConfigs()                                         │
│  Builds configuration Map for Kafka producer              │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  producerFactory()                                         │
│  Creates factory that can generate Kafka producers         │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  kafkaTemplate()                                           │
│  Main API for sending messages to Kafka                   │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  createTopic()                                             │
│  Ensures the topic exists before sending messages         │
└─────────────────────────────────────────────────────────────┘
```

---

## 8. Usage Example

```java
@Service
public class ProductService {
    
    @Autowired
    private KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate;
    
    public void createProduct(Product product) {
        ProductCreatedEvent event = new ProductCreatedEvent(product);
        
        // Send the event to Kafka
        kafkaTemplate.send("product-created-events-topic", 
                          product.getId(), 
                          event);
    }
}
```

---

## 9. Best Practices Applied in This Config

| Practice | Implementation |
|----------|----------------|
| **Idempotence** | Enabled to prevent duplicates |
| **Explicit acks** | Configurable durability level |
| **Batching** | `linger.ms` optimizes throughput |
| **Topic auto-creation** | `NewTopic` bean ensures topic exists |
| **Type safety** | Generic types `String, ProductCreatedEvent` |

---

## 10. Potential Improvements

```java
// 1. Uncomment retries with idempotence
config.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);

// 2. Add compression for better throughput
config.put(ProducerConfig.COMPRESSION_TYPE_CONFIG, "snappy");

// 3. Add transaction support for exactly-once
@Bean
KafkaTransactionManager<String, ProductCreatedEvent> transactionManager() {
    return new KafkaTransactionManager<>(producerFactory());
}
```

---

## Summary

This `KafkaConfig` class is a **production-ready** setup for a Kafka producer that:

1. **Reads configuration** from Spring properties
2. **Creates a producer** with idempotence and proper timeouts
3. **Provides a KafkaTemplate** for sending `ProductCreatedEvent` messages
4. **Auto-creates** a topic with 3 partitions

The commented `RETRIES_CONFIG` line suggests the developer intended to set it to `Integer.MAX_VALUE` (common when idempotence is enabled) but chose not to for some reason (perhaps relying on defaults). 

Excellent questions! Let me address each one in detail:

---

## Question 1: Is `producerFactory()` necessary? Why not use KafkaTemplate directly?

**Short Answer:** Yes, it's necessary because `KafkaTemplate` needs a `ProducerFactory` to create actual Kafka producer instances.

### The Dependency Chain:
```
KafkaTemplate → needs → ProducerFactory → creates → Kafka Producer instances
```

### Why this design?

| Component | Responsibility |
|-----------|----------------|
| **ProducerFactory** | Creates **new** producer instances when needed (thread-safe, can create multiple) |
| **KafkaTemplate** | Uses the factory to **get/create** producers for sending messages |

### Without ProducerFactory:
```java
// ❌ This WON'T work - KafkaTemplate has no way to create producers
@Bean
public KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate() {
    return new KafkaTemplate<>(); // No producer factory!
}
```

### With ProducerFactory:
```java
// ✅ This works - KafkaTemplate uses the factory to create producers
@Bean
public ProducerFactory<String, ProductCreatedEvent> producerFactory() {
    return new DefaultKafkaProducerFactory<>(producerConfigs());
}

@Bean
public KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate() {
    return new KafkaTemplate<>(producerFactory());
}
```

### Are we restricting to only `ProductCreatedEvent`?

**Yes and No:**

| Aspect | Explanation |
|--------|-------------|
| **Type restriction** | This specific bean is **typed** to only accept `ProductCreatedEvent` |
| **Solution** | Create **multiple** `KafkaTemplate` beans for different event types |
| **Alternative** | Use raw `KafkaTemplate` (without generics) but lose type safety |

```java
// For different event types:
@Bean
public KafkaTemplate<String, ProductCreatedEvent> productEventTemplate() {
    return new KafkaTemplate<>(producerFactory());
}

@Bean
public KafkaTemplate<String, OrderCreatedEvent> orderEventTemplate() {
    return new KafkaTemplate<>(orderProducerFactory());
}
```

---

## Question 2: Do we have to create a `KafkaTemplate` bean? Can't we use it directly?

**Short Answer:** Yes, you **must** create it as a bean (or use Spring Boot's auto-configuration). You cannot just "use it directly" without configuration.

### Option A: Manual Bean Creation (Your Current Approach)
```java
@Bean
public KafkaTemplate<String, ProductCreatedEvent> kafkaTemplate() {
    return new KafkaTemplate<>(producerFactory());
}
```
- ✅ Full control over configuration
- ✅ Custom serializers
- ✅ Explicit type safety

### Option B: Spring Boot Auto-Configuration (Simpler)
```java
@Autowired
private KafkaTemplate<String, Object> kafkaTemplate; // Auto-configured
```
- Spring Boot automatically creates a `KafkaTemplate` if you have `spring-kafka` dependency
- Uses properties from `application.yml` (no Java config needed)
- Less control but simpler

### Option C: Creating Multiple Templates
```java
@Configuration
public class KafkaConfig {
    
    // Generic template for any type
    @Bean
    public KafkaTemplate<String, Object> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }
    
    // OR specific templates for different types
    @Bean
    public KafkaTemplate<String, ProductCreatedEvent> productKafkaTemplate() {
        return new KafkaTemplate<>(productProducerFactory());
    }
    
    @Bean
    public KafkaTemplate<String, OrderCreatedEvent> orderKafkaTemplate() {
        return new KafkaTemplate<>(orderProducerFactory());
    }
}
```

### Are we forcing it to use only `ProductCreatedEvent`?

| Scenario | Restriction | Workaround |
|----------|-------------|------------|
| **Single bean** | Yes, forced to `ProductCreatedEvent` | Use `KafkaTemplate<String, Object>` for flexibility |
| **Multiple beans** | No, each template handles its own type | Create separate beans |
| **Raw type** | No restriction | `KafkaTemplate<String, ?>` but lose type safety |

---

## Question 3: How is `bootstrapServers` an object when it's a String?

**Short Answer:** It's **NOT** an object — it's a **String**. In your code, you're treating it correctly as a String.

### Your Code:
```java
@Value("${spring.kafka.producer.bootstrap-servers}")
private String bootstrapServers;  // ← This is a String

config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, bootstrapServers);
// ↑ This accepts any Object (String is an Object)
```

### Understanding the `put()` Method:
```java
// From java.util.Map interface:
public V put(K key, V value)  // value accepts any Object
```

| Argument | Type | What it receives |
|----------|------|------------------|
| `BOOTSTRAP_SERVERS_CONFIG` | `String` | The config key |
| `bootstrapServers` | `String` | The value ("localhost:9092") |

### The Generic Type Confusion:
```java
Map<String, Object> config = new HashMap<>();
//     ↑        ↑
//   String   Object (can be String, Integer, Boolean, etc.)
```

Since `Map<String, Object>` accepts **any** Object as value, a `String` works perfectly:

```java
// All of these are valid because String extends Object:
config.put("key1", "localhost:9092");     // String
config.put("key2", 5000);                 // Integer (auto-boxed)
config.put("key3", true);                 // Boolean (auto-boxed)
config.put("key4", new MyCustomClass());  // Any object
```

### What Spring's `@Value` Actually Does:

| In `application.yml` | In Java Class |
|----------------------|---------------|
| `spring.kafka.producer.bootstrap-servers: localhost:9092` | `private String bootstrapServers;` → value is "localhost:9092" (String) |
| `spring.kafka.producer.acks: all` | `private String acks;` → value is "all" (String) |
| `spring.kafka.producer.properties.linger.ms: 5` | `private String linger;` → value is "5" (String, not int!) |

**Important Note:** In your code, all values are `String` because you used `@Value` with String fields. Even numbers become Strings:

```java
@Value("${spring.kafka.producer.properties.linger.ms}")  // "5"
private String linger;  // This is "5", not 5

// Later, you can convert if needed:
config.put(ProducerConfig.LINGER_MS_CONFIG, Integer.parseInt(linger));  // int
```

### Why `ProducerConfig` accepts String values:
```java
// From Kafka's ProducerConfig.java:
public static final String LINGER_MS_CONFIG = "linger.ms";
// It expects the value to be a String representation of an integer
// Kafka internally converts: "5" → 5 (int)
```

---

## Summary Table

| Question | Answer |
|----------|--------|
| **1. Is ProducerFactory necessary?** | YES - KafkaTemplate needs it to create producer instances |
| **1b. Restricting to ProductCreatedEvent?** | YES for this specific bean, but you can create multiple templates |
| **2. Must we create KafkaTemplate bean?** | YES (or use Spring Boot's auto-configuration) |
| **2b. Forcing only ProductCreatedEvent?** | Only if you create it that way - use `Object` for flexibility |
| **3. Is bootstrapServers an Object?** | NO - it's a String, but Map accepts it because String extends Object |

---

## Recommended Approach for Flexibility:

```java
@Configuration
public class KafkaConfig {
    
    @Bean
    public ProducerFactory<String, Object> producerFactory() {
        return new DefaultKafkaProducerFactory<>(producerConfigs());
    }
    
    @Bean
    public KafkaTemplate<String, Object> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }
    
    // Now you can send ANY type:
    // kafkaTemplate.send("topic", new ProductCreatedEvent());
    // kafkaTemplate.send("topic", new OrderCreatedEvent());
    // kafkaTemplate.send("topic", "Hello World");
}
```