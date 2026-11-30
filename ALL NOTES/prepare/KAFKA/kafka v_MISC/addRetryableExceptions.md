---
notion_page_id: 3f5db6aa-17a8-8168-8607-d05ae8699bce
---
In Spring Boot with Apache Kafka, `addRetryableExceptions()` is used with Spring Kafka retry handling to tell Kafka consumers:

> “If this exception happens, retry consuming the message instead of failing immediately.”

---

# Where `addRetryableExceptions()` is Used

Usually inside:

- `DefaultErrorHandler`
    
- `DeadLetterPublishingRecoverer`
    
- Kafka Listener Container Factory
    

Most commonly:

```java
DefaultErrorHandler errorHandler = new DefaultErrorHandler(...);
errorHandler.addRetryableExceptions(...);
```

---

# Basic Example

## Step 1: Create Kafka Consumer Config

```java
@Configuration
public class KafkaConsumerConfig {

    @Bean
    public DefaultErrorHandler errorHandler(KafkaTemplate<Object, Object> kafkaTemplate) {

        DeadLetterPublishingRecoverer recoverer =
                new DeadLetterPublishingRecoverer(kafkaTemplate);

        FixedBackOff fixedBackOff =
                new FixedBackOff(2000L, 3);

        DefaultErrorHandler errorHandler =
                new DefaultErrorHandler(recoverer, fixedBackOff);

        // Retry these exceptions
        errorHandler.addRetryableExceptions(
                RuntimeException.class,
                IllegalArgumentException.class
        );

        return errorHandler;
    }

    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, String>
    kafkaListenerContainerFactory(
            ConsumerFactory<String, String> consumerFactory,
            DefaultErrorHandler errorHandler
    ) {

        ConcurrentKafkaListenerContainerFactory<String, String> factory =
                new ConcurrentKafkaListenerContainerFactory<>();

        factory.setConsumerFactory(consumerFactory);

        factory.setCommonErrorHandler(errorHandler);

        return factory;
    }
}
```

---

# What Happens Internally

Suppose your listener:

```java
@KafkaListener(topics = "orders")
public void consume(String message) {

    if(message.contains("fail")) {
        throw new RuntimeException("Temporary issue");
    }

    System.out.println(message);
}
```

If message processing fails:

1. Kafka consumer catches exception
    
2. `DefaultErrorHandler` checks:
    
    - Is exception retryable?
        
3. YES → Retry
    
4. Retry count exhausted?
    
    - YES → Send to DLT (Dead Letter Topic)
        
    - NO → Retry again
        

---

# Retry Flow Diagram

```mermaid
flowchart TD

A[Kafka Message Received] --> B[Listener Processes Message]

B -->|Success| C[Commit Offset]

B -->|Exception Thrown| D{Retryable Exception?}

D -->|Yes| E[Retry Again]

E --> F{Retry Count Exhausted?}

F -->|No| E

F -->|Yes| G[Send To Dead Letter Topic]

D -->|No| H[Fail Immediately]
```

---

# Difference Between Retryable vs Non-Retryable

|Type|Meaning|
|---|---|
|Retryable|Temporary issue → retry|
|Non-Retryable|Permanent issue → don't retry|

---

# Add Non Retryable Exceptions

```java
errorHandler.addNotRetryableExceptions(
        NullPointerException.class
);
```

Meaning:

- If `NullPointerException` happens
    
- Skip retries immediately
    

---

# Real-Time Example

## Retryable

```java
throw new DatabaseConnectionException();
```

Why retry?

- DB may temporarily be down
    
- Network issue
    
- Timeout
    

Retry can succeed later.

---

## Non Retryable

```java
throw new InvalidOrderFormatException();
```

Why not retry?

- Bad data will remain bad forever
    
- Retrying wastes resources
    

---

# Common BackOff Strategies

## FixedBackOff

Retry after fixed delay.

```java
new FixedBackOff(2000, 3)
```

Meaning:

- Retry every 2 sec
    
- Maximum 3 retries
    

---

## ExponentialBackOff

Delay increases each retry.

```java
ExponentialBackOff backOff = new ExponentialBackOff();

backOff.setInitialInterval(1000);
backOff.setMultiplier(2);
backOff.setMaxInterval(10000);
```

Retry delays:

- 1s
    
- 2s
    
- 4s
    
- 8s
    

---

# Production-Level Example

```java
@Bean
public DefaultErrorHandler errorHandler(
        KafkaTemplate<Object, Object> template) {

    DeadLetterPublishingRecoverer recoverer =
            new DeadLetterPublishingRecoverer(template);

    ExponentialBackOff backOff = new ExponentialBackOff();

    backOff.setInitialInterval(1000);
    backOff.setMultiplier(2);
    backOff.setMaxInterval(10000);

    DefaultErrorHandler handler =
            new DefaultErrorHandler(recoverer, backOff);

    handler.addRetryableExceptions(
            SocketTimeoutException.class,
            ConnectException.class
    );

    handler.addNotRetryableExceptions(
            IllegalArgumentException.class
    );

    return handler;
}
```

---

# Interview Answer

## What is `addRetryableExceptions()` in Spring Kafka?

`addRetryableExceptions()` is used in Spring Kafka's `DefaultErrorHandler` to specify which exceptions should trigger message retries during Kafka consumer processing.

It helps distinguish temporary failures from permanent failures.

---

# Why Is It Useful?

It prevents:

- unnecessary message loss
    
- infinite retry loops
    
- retrying invalid data forever
    

It improves:

- resiliency
    
- fault tolerance
    
- message reliability
    

---

# Common & Tricky Interview Questions

## 1. What happens after retries are exhausted?

Usually message goes to:

- Dead Letter Topic (DLT)
    
- or gets discarded based on configuration
    

---

## 2. Does Kafka retry automatically?

Kafka itself does not retry consumer business logic.

Spring Kafka provides retry handling.

---

## 3. Can retries block partition consumption?

Yes.

Kafka processes messages sequentially per partition.

Retries can pause processing for that partition.

---

## 4. Difference between `SeekToCurrentErrorHandler` and `DefaultErrorHandler`?

`SeekToCurrentErrorHandler`

- Older approach
    

`DefaultErrorHandler`

- Modern replacement in newer Spring Kafka versions
    

---

# Important Note

If using modern Spring Kafka:

```xml
spring-kafka 2.8+
```

Prefer:

```java
DefaultErrorHandler
```

instead of older:

```java
SeekToCurrentErrorHandler
```