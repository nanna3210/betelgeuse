---
notion_page_id: 3f5db6aa-17a8-81c5-94a7-c79d18b552ec
---
In Spring for Apache Kafka, this setup:

```java
DefaultErrorHandler errorHandler =
        new DefaultErrorHandler(recoverer, fixedBackOff);

errorHandler.addRetryableExceptions(
        RuntimeException.class,
        IllegalArgumentException.class
);
```

contains multiple important classes working together.

Let’s understand:

1. What each class does
    
2. Why it exists
    
3. How they collaborate internally
    
4. How to configure them properly in real projects
    

---

# High Level Architecture

```mermaid
flowchart TD

A["@KafkaListener"] --> B["ConcurrentKafkaListenerContainerFactory"]

B --> C["Kafka Consumer Container"]

C --> D["DefaultErrorHandler"]

D --> E["BackOff Strategy"]

D --> F["DeadLetterPublishingRecoverer"]

F --> G["Dead Letter Topic"]
```

---

# Main Classes Explained

---

# 1. `DefaultErrorHandler`

## What Is It?

Central class responsible for:

- handling consumer exceptions
    
- retrying messages
    
- deciding retryable/non-retryable
    
- sending failed records to DLT
    

---

## Think of It As

> Kafka consumer exception manager.

---

## Example

```java
DefaultErrorHandler errorHandler =
        new DefaultErrorHandler(recoverer, fixedBackOff);
```

---

## Constructor Meaning

```java
new DefaultErrorHandler(
        recoverer,
        fixedBackOff
)
```

|Parameter|Purpose|
|---|---|
|recoverer|what to do after retries fail|
|fixedBackOff|retry strategy|

---

# Internal Flow

```mermaid
flowchart TD

A[Message Processing Fails]
--> B[DefaultErrorHandler]

B --> C{Retryable?}

C -->|Yes| D[Retry Using BackOff]

D --> E{Retries Exhausted?}

E -->|No| D

E -->|Yes| F[Recoverer Executes]

C -->|No| F
```

---

# 2. `DeadLetterPublishingRecoverer`

## What Is It?

Publishes failed messages to:

- Dead Letter Topic (DLT)
    

after retries are exhausted.

---

## Why Needed?

Without it:

- failed message may block partition forever
    
- or get lost
    

---

## Example

```java
DeadLetterPublishingRecoverer recoverer =
        new DeadLetterPublishingRecoverer(kafkaTemplate);
```

---

# What Happens Internally?

If retries fail:

```text
orders-topic
```

message gets published to:

```text
orders-topic.DLT
```

---

# Real-Time Example

Suppose payment service fails repeatedly.

Instead of losing message:

```text
payment-created-event
```

goes to:

```text
payment-created-event.DLT
```

Later engineers inspect it.

---

# 3. `FixedBackOff`

## What Is It?

Retry policy.

Controls:

- retry delay
    
- retry count
    

---

# Example

```java
FixedBackOff fixedBackOff =
        new FixedBackOff(2000L, 3);
```

Meaning:

|Value|Meaning|
|---|---|
|2000L|wait 2 seconds|
|3|retry 3 times|

---

# Retry Timeline

```text
Attempt 1 -> Fail
Wait 2 sec

Attempt 2 -> Fail
Wait 2 sec

Attempt 3 -> Fail
Wait 2 sec

Attempt 4 -> Send to DLT
```

---

# Why BackOff Exists?

Without delay:

- retries happen instantly
    
- can overload DB/network/service
    

BackOff gives systems time to recover.

---

# 4. `ExponentialBackOff`

Advanced retry strategy.

---

# Example

```java
ExponentialBackOff backOff =
        new ExponentialBackOff();

backOff.setInitialInterval(1000);
backOff.setMultiplier(2);
backOff.setMaxInterval(10000);
```

---

# Retry Pattern

|Retry|Delay|
|---|---|
|1|1 sec|
|2|2 sec|
|3|4 sec|
|4|8 sec|

---

# Why Better in Production?

Prevents:

- retry storms
    
- service overload
    
- cascading failures
    

---

# 5. `ConcurrentKafkaListenerContainerFactory`

## What Is It?

Factory that creates Kafka listener containers.

---

# Think of It As

> Engine builder for `@KafkaListener`

---

# Example

```java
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
```

---

# Why Important?

It connects:

|Component|Purpose|
|---|---|
|ConsumerFactory|creates Kafka consumers|
|ErrorHandler|handles failures|
|Listener|processes records|

---

# Internal Architecture

```mermaid
flowchart TD

A[ConcurrentKafkaListenerContainerFactory]
--> B[KafkaMessageListenerContainer]

B --> C[Kafka Consumer]

C --> D["@KafkaListener"]

D --> E[DefaultErrorHandler]
```

---

# 6. `ConsumerFactory`

## What Is It?

Creates Kafka consumers.

---

# Example

```java
ConsumerFactory<String, String>
```

---

# It Configures

- bootstrap servers
    
- deserializers
    
- group id
    
- auto commit
    
- security
    

---

# Example Configuration

```yaml
spring:
  kafka:
    consumer:
      bootstrap-servers: localhost:9092
      group-id: order-group
      auto-offset-reset: earliest
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.apache.kafka.common.serialization.StringDeserializer
```

---

# 7. `KafkaTemplate`

## What Is It?

Producer helper class.

Used for:

- sending messages
    
- publishing to DLT
    

---

# Example

```java
KafkaTemplate<Object, Object>
```

---

# Why Needed in Recoverer?

Because DLT publishing itself is Kafka producing.

---

# Complete Real Production Configuration

```java
@Configuration
public class KafkaConfig {

    @Bean
    public DefaultErrorHandler errorHandler(
            KafkaTemplate<Object, Object> template) {

        DeadLetterPublishingRecoverer recoverer =
                new DeadLetterPublishingRecoverer(template);

        ExponentialBackOff backOff =
                new ExponentialBackOff();

        backOff.setInitialInterval(1000);
        backOff.setMultiplier(2);
        backOff.setMaxInterval(10000);

        DefaultErrorHandler handler =
                new DefaultErrorHandler(recoverer, backOff);

        handler.addRetryableExceptions(
                ConnectException.class,
                SocketTimeoutException.class
        );

        handler.addNotRetryableExceptions(
                IllegalArgumentException.class
        );

        return handler;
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

# Real-Time Industry Usage

|Scenario|Retry?|
|---|---|
|DB temporarily down|YES|
|REST API timeout|YES|
|Invalid JSON|NO|
|Missing required field|NO|
|Network glitch|YES|

---

# How Spring Kafka Decides Retry

```java
handler.addRetryableExceptions(...)
```

internally stores:

```text
Set<Class<? extends Throwable>>
```

When exception occurs:

```java
if(retryableExceptions.contains(exception))
```

then retry starts.

---

# Offset Behavior

Important interview topic.

Kafka commits offset ONLY when:

- processing succeeds
    
- or recovery succeeds
    

This prevents message loss.

---

# Interview Answer

## Explain Spring Kafka Retry Architecture

Spring Kafka retry architecture consists of:

- `DefaultErrorHandler`  
    → manages retries and failures
    
- `BackOff`  
    → controls retry timing
    
- `DeadLetterPublishingRecoverer`  
    → publishes permanently failed records to DLT
    
- `ConcurrentKafkaListenerContainerFactory`  
    → attaches error handling to Kafka listeners
    

This architecture improves resiliency and fault tolerance in event-driven systems.

---

# Common & Tricky Interview Questions

## Why use DLT?

To avoid:

- infinite retries
    
- partition blocking
    
- message loss
    

---

## Why retries can block partition?

Kafka guarantees ordering per partition.

So next messages wait until current message resolves.

---

## Can retries happen without DLT?

Yes.

But failed messages may get discarded or endlessly retried.

---

## Why classify retryable vs non-retryable?

Because some failures are temporary while others are permanent.

---

## What happens if consumer crashes during retry?

Kafka reprocesses message after rebalance because offset was not committed.