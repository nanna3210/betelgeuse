---
notion_page_id: 3f5db6aa-17a8-8123-9bd8-c8fcd785514c
---
This is one of the **most important Kafka Producer configurations** and is frequently asked in Kafka interviews.

The rule is:

```text
delivery.timeout.ms >= linger.ms + request.timeout.ms
```

This isn't an arbitrary formula—it guarantees that the producer has **enough time to batch, compress, send, wait for the broker's response, and retry if necessary**.

Let's break it down from the producer's internal workflow.

---

# The Producer Lifecycle

When you execute:

```java
kafkaTemplate.send(topic, key, message);
```

the message does **not** immediately go to the broker.

Instead, it goes through several stages.

```text
Application
      │
      ▼
Serializer
      │
      ▼
Producer Buffer (Accumulator)
      │
      │  linger.ms
      ▼
Create Record Batch
      │
      ▼
Compression (Optional)
      │
      ▼
Network Send
      │
      │ request.timeout.ms
      ▼
Broker
      │
      ▼
ACK
      │
      ▼
Future Completes
```

Notice that there are **multiple waiting periods** before the send is considered complete.

---

# 1. linger.ms

Suppose

```java
producer.send(Message1);
```

does Kafka immediately send it?

Not necessarily.

Kafka first places it into a batch.

```text
Producer Buffer

┌────────────────────┐
│ Message 1          │
└────────────────────┘
```

Kafka waits for more messages.

```text
Producer Buffer

┌────────────────────┐
│ Message1           │
│ Message2           │
│ Message3           │
│ Message4           │
└────────────────────┘
```

The waiting time is

```text
linger.ms
```

Example

```properties
linger.ms=20
```

means

> Wait **up to 20 milliseconds** to collect additional records before sending.

Why?

Because bigger batches mean:

- better compression
    
- fewer network calls
    
- higher throughput
    

---

# 2. Compression Happens After the Batch Is Built

Suppose

You enabled

```properties
compression.type=zstd
```

Producer buffer

```text
Message1
Message2
Message3
Message4
Message5
```

Kafka creates

```text
Record Batch
```

Then compresses the **entire batch**.

```text
Before Compression

Message1
Message2
Message3
Message4
Message5

↓

Batch = 500 KB
```

After compression

```text
Batch = 120 KB
```

Notice something important.

Kafka **doesn't compress one message at a time**.

It compresses

> **the complete Record Batch**.

That's why batching (`linger.ms`) directly affects compression efficiency.

---

# Example

Without batching

```text
Message1 = 10 KB

↓

Compress

↓

9 KB
```

Savings

```text
10 KB → 9 KB
```

Not much.

---

With batching

```text
Message1
Message2
Message3
Message4
Message5

Total

50 KB
```

Now compression

```text
50 KB

↓

12 KB
```

Huge savings because repeated field names, JSON keys, and similar data compress well together.

---

# 3. request.timeout.ms

Now Kafka has compressed the batch.

```text
Compressed Batch

120 KB
```

Producer sends

```text
Producer
      │
      ▼
Broker
```

Now the producer waits for an ACK.

How long?

```properties
request.timeout.ms=30000
```

means

Wait

```text
30 seconds
```

for the broker to respond.

If no ACK arrives

```text
Timeout
```

Producer assumes

> Something went wrong.

It may retry depending on:

```properties
retries
```

---

# 4. delivery.timeout.ms

This is the **overall maximum lifetime** of a record inside the producer.

Imagine it as a stopwatch that starts **the moment `send()` is called**.

```text
send()
  │
  ▼
Start Timer
```

That timer includes:

- waiting in the batch (`linger.ms`)
    
- compression time
    
- network transmission
    
- broker processing
    
- waiting for ACK (`request.timeout.ms`)
    
- retries (if any)
    

Everything.

---

## Timeline Example

Suppose

```properties
linger.ms=20
request.timeout.ms=30000
delivery.timeout.ms=30020
```

Timeline

```text
0 ms
│
│ Message enters Producer
│
├──────────────20 ms──────────────┐
│                                 │
│ Wait for Batch                  │
└─────────────────────────────────┘

20 ms
│
│ Compress Batch
│
22 ms
│
│ Send to Broker
│
├──────────30000 ms───────────────┐
│ Waiting for ACK                 │
└─────────────────────────────────┘

30022 ms

ACK Received

SUCCESS
```

Perfect.

---

# What Happens If delivery.timeout.ms Is Smaller?

Suppose

```properties
linger.ms=50
request.timeout.ms=30000
delivery.timeout.ms=10000
```

Timeline

```text
0 ms

Message Created

↓

Wait 50 ms

↓

Send

↓

Waiting...

↓

10 seconds reached

↓

Producer throws TimeoutException
```

The producer gives up **before** the request timeout has even finished.

That's a configuration mistake.

---

Therefore Kafka enforces:

```text
delivery.timeout.ms >= linger.ms + request.timeout.ms
```

because the producer cannot wait for the broker's response if the overall deadline expires first.

---

# Relationship with Compression

Compression introduces a small amount of CPU work.

```text
Producer

Messages

↓

Batch

↓

Compression

↓

Network
```

Compression itself is generally fast, but with:

- very large batches
    
- slower CPUs
    
- stronger algorithms like `zstd`
    

it adds some delay before the network send.

If you increase `linger.ms` to build larger batches, compression usually becomes **more efficient**, but the producer also spends a little more time before the batch is transmitted.

---

## Bigger `linger.ms` → Better Compression

### `linger.ms = 0`

```text
Message1

↓

Compress

↓

Send
```

Compression ratio might be modest because there is only one record.

---

### `linger.ms = 100`

```text
Message1
Message2
Message3
Message4
Message5
...
Message200

↓

Compress Entire Batch

↓

Send
```

Because many messages share repeated structures (JSON field names, schema IDs, similar values), algorithms like `gzip`, `snappy`, `lz4`, and especially `zstd` achieve much better compression ratios.

Trade-off:

|Smaller `linger.ms`|Larger `linger.ms`|
|---|---|
|Lower latency|Higher latency|
|Smaller batches|Larger batches|
|Less CPU|More compression work|
|More network requests|Fewer network requests|
|Lower compression ratio|Higher compression ratio|

---

# Putting It All Together

```text
send()
   │
   ▼
─────────────────────────────────────────────────────────────────────────► Time

│<------ linger.ms ------>│
┌──────────────────────────┐
│ Build Record Batch       │
└──────────────────────────┘
            │
            ▼
     Compress Batch
            │
            ▼
      Send to Broker
            │
│<------ request.timeout.ms ------>│
      Wait for ACK
            │
            ▼
     ACK Received

<------------ delivery.timeout.ms ------------>

The total time from send() until success or failure must fit within
delivery.timeout.ms.
```

### A Banking Example

Imagine your banking application publishes transfer events using:

```properties
compression.type=zstd
linger.ms=50
request.timeout.ms=30000
delivery.timeout.ms=120000
batch.size=131072
```

During a busy period, hundreds of transfer events arrive within 50 ms. Kafka groups them into a single record batch, compresses that batch with Zstandard, reducing (for example) 1 MB of JSON events to around 200 KB, sends it to the broker, and waits up to 30 seconds for an acknowledgment. Even if the first attempt times out and the producer retries, the entire process still has a generous overall deadline of 120 seconds (`delivery.timeout.ms`), so the record is not prematurely failed while legitimate retries are still possible.

This is why these three settings—**`linger.ms`**, **`request.timeout.ms`**, and **`delivery.timeout.ms`**—must be considered together rather than independently.

# Kafka Producer Retries: Complete Guide with Diagrams

Kafka's retry mechanism is crucial for reliable message delivery. Let me break down all the configuration parameters, their relationships, and how they work together.

## 📊 Core Retry Parameters

```mermaid
flowchart TD
    A[Producer Configuration] --> B[retries]
    A --> C[retry.backoff.ms]
    A --> D[delivery.timeout.ms]
    A --> E[request.timeout.ms]
    A --> F[linger.ms]
    
    B --> B1[Default: 2147483647<br>Max integer value]
    B --> B2[Retry on transient errors]
    B --> B3[Retry on leader election]
    
    C --> C1[Default: 100ms]
    C --> C2[Delay between retries]
    
    D --> D1[Default: 120000ms<br>2 minutes]
    D --> D2[Total time bound]
    
    E --> E1[Default: 30000ms<br>30 seconds]
    E --> E2[Wait for response]
    
    F --> F1[Default: 0ms]
    F --> F2[Batching delay]
    
    D --> G[Must be >= F + E]
```

## 🔄 Retry Flow Diagram

```mermaid
sequenceDiagram
    participant Producer
    participant Buffer as Producer Buffer
    participant Broker
    participant Retry as Retry Manager
    
    Producer->>Buffer: Send message
    Buffer->>Broker: Send batch
    Note over Broker: Transient Error<br>(Leader election, Network timeout)
    Broker-->>Retry: Error response
    
    Note over Retry: Check retries count<br>Check delivery.timeout.ms
    
    alt Retries available & Time remaining
        Retry->>Retry: Wait retry.backoff.ms
        Retry->>Buffer: Resend message
        Buffer->>Broker: Retry send
    else Max retries reached or Timeout
        Retry-->>Producer: Delivery failure
    end
```

## ⏱️ Timeout Relationship & Validation

```mermaid
flowchart LR
    A["delivery.timeout.ms (Default: 120000ms)"] --> B["Total time allowed"]
    
    B --> C["linger.ms (Default: 0ms)"]
    B --> D["request.timeout.ms (Default: 30000ms)"]
    B --> E["retry.backoff.ms x retries"]
    
    C --> F["Time to batch"]
    D --> G["Wait for response"]
    E --> H["Retry delays"]
    
    F --> I["Condition Check"]
    G --> I
    H --> I
    
    I -->|"Sum <= delivery.timeout.ms"| J["✅ Valid Configuration"]
    I -->|"Sum > delivery.timeout.ms"| K["❌ Invalid Configuration"]
    
    K --> L["Producer throws ConfigException"]
```

```mermaid
flowchart TD
    Start["Start: Producer Configuration"] --> Rule["Rule: delivery.timeout.ms >= linger.ms + request.timeout.ms"]
    
    Rule --> Check{"Validation Check"}
    
    Check -->|"Valid"| Valid["✅ Configuration Accepted"]
    Check -->|"Invalid"| Invalid["❌ ConfigException Thrown"]
    
    Valid --> Send["Producer ready to send"]
    
    Send --> SendAttempt["Send Attempt"]
    SendAttempt --> Success{Success?}
    
    Success -->|Yes| Done["✅ Message Sent"]
    
    Success -->|No| RetryCheck{"Retries left<br>and time remaining?"}
    
    RetryCheck -->|Yes| Backoff["Wait retry.backoff.ms"]
    Backoff --> SendAttempt
    
    RetryCheck -->|No| Fail["❌ Delivery Failed<br>Timeout or Max Retries"]
    
    Invalid --> Stop["Producer fails to start"]
    
    classDef valid fill:#90EE90
    classDef invalid fill:#FFB6C1
    classDef process fill:#87CEEB
    
    class Valid,Done valid
    class Invalid,Fail,Stop invalid
    class Send,SendAttempt,RetryCheck process
```



## 📋 Detailed Parameter Explanations

### 1. **retries** (Default: `2147483647`)

This is the maximum number of retry attempts **per message**.

```java
Properties props = new Properties();
props.put("retries", 5);  // Try up to 5 times

// Current default: Integer.MAX_VALUE (effectively infinite retries)
```

**When retries happen:**
- ✅ Leader election in progress
- ✅ Network timeouts
- ✅ "Not Enough Replicas" errors
- ❌ Serialization errors (not retried)
- ❌ Topic doesn't exist (not retried)

**Retry Flow:**
```mermaid
flowchart TD
    Start([Send Message]) --> Attempt1[Attempt 1]
    Attempt1 --> Check1{Success?}
    Check1 -->|Yes| Done([Done])
    Check1 -->|No| Error1{Retryable?}
    Error1 -->|No| Fail([Fail Immediately])
    Error1 -->|Yes| Retry1[Retry 1]
    Retry1 --> Check2{Success?}
    Check2 -->|Yes| Done
    Check2 -->|No| Error2{Retryable?}
    Error2 -->|No| Fail
    Error2 -->|Yes| CheckRetries{Retries < max?}
    CheckRetries -->|No| Fail
    CheckRetries -->|Yes| Backoff[Wait retry.backoff.ms]
    Backoff --> RetryN[...]
```

### 2. **retry.backoff.ms** (Default: `100ms`)

The delay between retry attempts.

```java
props.put("retry.backoff.ms", 500);  // Wait 500ms between retries
```

**Exponential Backoff Implementation:**
```java
@Service
public class KafkaProducerConfig {
    
    @Bean
    public ProducerFactory<String, String> producerFactory() {
        Map<String, Object> props = new HashMap<>();
        props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        
        // Linear backoff
        props.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 500);
        
        // For exponential backoff, you can't directly configure it
        // But you can achieve it by setting the backoff and retries
        // Or implement custom retry logic with spring-retry
        return new DefaultKafkaProducerFactory<>(props);
    }
}
```

**Custom Exponential Backoff with Spring Retry:**
```java
@Service
public class KafkaProducerWithRetry {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    @Retryable(
        value = {Exception.class},
        maxAttempts = 5,
        backoff = @Backoff(delay = 1000, multiplier = 2)  // 1s, 2s, 4s, 8s
    )
    public void sendWithExponentialBackoff(String topic, String message) {
        kafkaTemplate.send(topic, message);
    }
}
```

### 3. **request.timeout.ms** (Default: `30000ms` = 30 seconds)

How long the producer waits for a response from the broker for a single request.

```java
props.put("request.timeout.ms", 15000);  // 15 seconds
```

**What happens when timeout occurs:**
```mermaid
sequenceDiagram
    participant P as Producer
    participant B as Broker
    
    P->>B: Send request
    Note over P: Start timer<br>request.timeout.ms = 30s
    
    B-->>P: [No response]
    Note over P: Timer reaches 30s
    
    alt retries > 0 and delivery.timeout remains
        P->>P: Consider as error
        P->>B: Retry with backoff
    else No retries left
        P->>P: Throw TimeoutException
    end
```

### 4. **delivery.timeout.ms** (Default: `120000ms` = 2 minutes)

**This is the upper bound on total time** to send a message, including:
- Time spent in `linger.ms`
- All retry attempts
- Time waiting for responses (`request.timeout.ms`)

**The Golden Rule:**
```
delivery.timeout.ms >= linger.ms + request.timeout.ms
```

## 🔍 Validation Example

```java
@Component
public class KafkaValidator {
    
    @PostConstruct
    public void validateConfiguration() {
        int deliveryTimeout = 120000;  // 2 mins
        int lingerMs = 100;            // 100ms
        int requestTimeout = 30000;    // 30 seconds
        
        // ✅ Valid: 120000 >= 100 + 30000 (30100)
        if (deliveryTimeout >= lingerMs + requestTimeout) {
            System.out.println("✅ Configuration is valid");
        } else {
            // ❌ Invalid: Throws ConfigException
            System.err.println("❌ Invalid configuration!");
        }
        
        // With retries: delivery.timeout.ms accounts for all retries
        int retries = 3;
        int backoffMs = 500;
        long maxRetryTime = retries * backoffMs;  // 3 * 500ms = 1500ms
        
        // Total = linger + (retries * request.timeout) + retry backoffs
        long totalTime = lingerMs + (retries * requestTimeout) + maxRetryTime;
        // 100 + (3 * 30000) + 1500 = 91600ms < 120000ms ✅
    }
}
```

## 📊 Complete Configuration Examples

### Example 1: Default Configuration (High Reliability)

```java
@Configuration
public class DefaultKafkaConfig {
    
    @Bean
    public ProducerFactory<String, String> producerFactory() {
        Map<String, Object> props = new HashMap<>();
        
        // Default values
        props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        props.put(ProducerConfig.RETRIES_CONFIG, Integer.MAX_VALUE);  // Infinite
        props.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 100);
        props.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 120000);  // 2 min
        props.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 30000);    // 30 sec
        props.put(ProducerConfig.LINGER_MS_CONFIG, 0);
        
        return new DefaultKafkaProducerFactory<>(props);
    }
}
```

### Example 2: Low Latency (Few Retries)

```java
@Configuration
public class LowLatencyKafkaConfig {
    
    @Bean
    public ProducerFactory<String, String> producerFactory() {
        Map<String, Object> props = new HashMap<>();
        
        props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        props.put(ProducerConfig.RETRIES_CONFIG, 2);  // Only 2 retries
        props.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 50);  // Quick retry
        props.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 5000);  // 5 sec
        props.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 10000);  // 10 sec
        props.put(ProducerConfig.LINGER_MS_CONFIG, 0);
        
        return new DefaultKafkaProducerFactory<>(props);
    }
}
```

### Example 3: High Reliability with Long Retry

```java
@Configuration
public class HighReliabilityKafkaConfig {
    
    @Bean
    public ProducerFactory<String, String> producerFactory() {
        Map<String, Object> props = new HashMap<>();
        
        props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
        props.put(ProducerConfig.RETRIES_CONFIG, 10);  // More retries
        props.put(ProducerConfig.RETRY_BACKOFF_MS_CONFIG, 1000);  // 1 sec backoff
        props.put(ProducerConfig.REQUEST_TIMEOUT_MS_CONFIG, 60000);  // 1 min
        props.put(ProducerConfig.DELIVERY_TIMEOUT_MS_CONFIG, 300000);  // 5 min
        props.put(ProducerConfig.LINGER_MS_CONFIG, 100);  // Small batching
        
        return new DefaultKafkaProducerFactory<>(props);
    }
}
```

## 🔄 Complete Retry Lifecycle Diagram

```mermaid
flowchart TD
    Start([Message Received]) --> LingerCheck{linger.ms > 0?}
    
    LingerCheck -->|Yes| Batch[Batch messages]
    LingerCheck -->|No| Send[Send immediately]
    
    Batch --> Send
    
    Send --> Wait[Wait request.timeout.ms]
    Wait --> Response{Response?}
    
    Response -->|Success| Complete([✅ Complete])
    Response -->|Timeout/Error| ErrorType{Error type?}
    
    ErrorType -->|Serialization| Fail([❌ Immediate Fail])
    ErrorType -->|Topic Unknown| Fail
    ErrorType -->|Not Enough Replicas| RetryCheck
    ErrorType -->|Leader Election| RetryCheck
    ErrorType -->|Network Error| RetryCheck
    
    RetryCheck{retries > 0?} -->|No| Fail
    RetryCheck -->|Yes| TimeCheck{delivery.timeout.ms<br>exceeded?}
    
    TimeCheck -->|Yes| Fail
    TimeCheck -->|No| Backoff[Backoff: retry.backoff.ms]
    
    Backoff --> DecrementRetries[decrement retries]
    DecrementRetries --> Send
    
    Fail --> Cleanup[Clean up resources]
    Cleanup --> ErrorCallback[Error Callback executed]
    ErrorCallback --> End([❌ Failed])
```

## 🛠️ Monitoring Retry Behavior

```java
@Component
public class KafkaProducerWithMetrics {
    
    @Autowired
    private KafkaTemplate<String, String> kafkaTemplate;
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    public void sendWithMonitoring(String topic, String message) {
        long startTime = System.currentTimeMillis();
        int retryCount = 0;
        
        CompletableFuture<SendResult<String, String>> future = 
            kafkaTemplate.send(topic, message).toCompletableFuture();
        
        // Track retries via callback
        future.whenComplete((result, ex) -> {
            long duration = System.currentTimeMillis() - startTime;
            
            // Record metrics
            if (ex != null) {
                meterRegistry.counter("kafka.send.failures", 
                    "topic", topic,
                    "error", ex.getClass().getSimpleName()
                ).increment();
                
                // Check if it was a retry failure
                if (ex.getCause() instanceof TimeoutException) {
                    meterRegistry.counter("kafka.send.timeouts").increment();
                }
            } else {
                meterRegistry.timer("kafka.send.duration", "topic", topic)
                    .record(Duration.ofMillis(duration));
                
                meterRegistry.counter("kafka.send.success", "topic", topic)
                    .increment();
            }
        });
    }
}
```

## 📝 Best Practices

### 1. **Set retries appropriately**
```java
// For critical data
props.put("retries", Integer.MAX_VALUE);

// For non-critical, low-latency
props.put("retries", 3);
```

### 2. **Use idempotent producer for exactly-once**
```java
props.put("enable.idempotence", true);  // For exactly-once
props.put("acks", "all");  // Must be 'all' with idempotence
```

### 3. **Monitor delivery.timeout.ms**
```java
props.put("delivery.timeout.ms", 120000);  // 2 min
// Ensure it's enough for all retries
```

### 4. **Test your configuration**
```yaml
# application.yml example
spring:
  kafka:
    producer:
      retries: 5
      retry-backoff-ms: 1000
      request-timeout-ms: 60000
      delivery-timeout-ms: 300000
      linger-ms: 100
```

## ⚠️ Common Pitfalls

| Pitfall | Solution |
|---------|----------|
| Setting `retries=0` | Messages fail on first error, no resilience |
| Too high `delivery.timeout.ms` | Resource waste, messages stuck in buffer |
| Too low `request.timeout.ms` | False failures on slow networks |
| Not using `enable.idempotence` | Duplicate messages on retries |
| Ignoring validation | `ConfigException` if `delivery.timeout < linger + request.timeout` |

Would you like me to show you how to test these configurations with a real scenario, like simulating broker failures or network issues?