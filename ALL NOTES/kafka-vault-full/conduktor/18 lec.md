---
notion_page_id: 3f5db6aa-17a8-81c6-bfe4-d695b1b4dd79
---
This is actually the point where many people get confused because there are **three different "producers/consumers"** involved:

1. **SSE Producer/Consumer** (HTTP world)
    
2. **Kafka Producer/Consumer** (Kafka world)
    
3. **Spring Boot applications**
    

Let's build the entire picture from scratch.

---

# What are we trying to achieve?

Suppose we want to continuously receive changes happening on Wikipedia and store them in Kafka.

The flow is:

```text
                 Internet
                     │
                     ▼
          Wikimedia Server (SSE Server)
                     │
        (Server Sent Events over HTTP)
                     │
                     ▼
        Spring Boot App #1
       (Consumes SSE)
       (Produces Kafka)
                     │
             Kafka Broker
                     │
                     ▼
        Spring Boot App #2
      (Consumes Kafka)
                     │
             Business Logic
```

Notice carefully.

The first Spring Boot application **is not consuming Kafka**.

It is consuming **HTTP events**.

---

# Step 1 : Wikimedia

Wikipedia continuously generates events.

```text
Wikipedia

Article Edited
Article Deleted
Article Created
User Blocked
```

They expose it using SSE.

Think of it as

```text
https://stream.wikimedia.org/v2/stream/recentchange
```

---

# Step 2 : Spring Boot Producer

This application connects to Wikimedia.

```text
Spring Boot

WebClient
        │
        ▼
Receives HTTP Event
```

This is **NOT Kafka**.

It is just reading HTTP events.

---

Then

```text
HTTP Event
     │
     ▼
KafkaTemplate.send()
```

Now it becomes a Kafka Producer.

So one application is

```text
Consumes SSE
Produces Kafka
```

---

# Step 3 : Kafka

Kafka stores the events.

```text
Topic

Message 1
Message 2
Message 3
Message 4
```

---

# Step 4 : Consumer Application

Another Spring Boot application reads Kafka.

```text
Kafka Topic

        │
        ▼

@KafkaListener
```

Now it processes data.

Maybe

- Save to database
    
- Send email
    
- Update cache
    
- Call another API
    

---

# Therefore we have TWO Spring Boot Applications

```
Application 1

Consumes SSE
Produces Kafka
```

```
Application 2

Consumes Kafka
```

Exactly.

---

# Application 1

Structure

```text
wikimedia-producer

src
 ├── config
 │      KafkaProducerConfig
 │
 ├── service
 │      WikimediaStreamService
 │      KafkaProducerService
 │
 └── Application
```

Notice

Only Producer configuration.

No Kafka Consumer.

---

KafkaConfig

```java
@Bean
public ProducerFactory<String,String> producerFactory(){...}

@Bean
public KafkaTemplate<String,String> kafkaTemplate(){...}
```

Only Producer Beans.

---

# Application 2

Structure

```text
wikimedia-consumer

src
 ├── config
 │      KafkaConsumerConfig
 │
 ├── consumer
 │      WikimediaConsumer
 │
 └── Application
```

Only Consumer Beans.

---

KafkaConfig

```java
@Bean
public ConsumerFactory<String,String> consumerFactory(){...}

@Bean
public ConcurrentKafkaListenerContainerFactory...
```

Notice

No KafkaTemplate.

Because this application never produces.

---

# Can both exist in one application?

Absolutely.

Then

```text
Application

Consumes SSE

↓

Produces Kafka

↓

Consumes Kafka

↓

Database
```

Same application.

Now KafkaConfig contains BOTH producer and consumer beans.

```text
KafkaConfig

ProducerFactory

KafkaTemplate

ConsumerFactory

KafkaListenerContainerFactory
```

---

# How does the consumer receive data?

Using

```java
@KafkaListener(
    topics = "wikimedia.recentchange",
    groupId = "wikimedia-group")
public void consume(String message){

    System.out.println(message);

}
```

You never call this method yourself.

Spring does.

---

# Complete Flow

```
                  Wikipedia
                      │
             SSE (HTTP Stream)
                      │
                      ▼
        Spring Boot Producer App
        ┌────────────────────┐
        │                    │
        │ WebClient          │
        │                    │
        │ receives SSE       │
        │                    │
        │ KafkaTemplate.send │
        └─────────┬──────────┘
                  │
                  ▼
             Kafka Broker
          Topic : wikimedia
                  │
                  ▼
       Spring Boot Consumer App
      ┌──────────────────────────┐
      │ @KafkaListener           │
      │                          │
      │ receives Kafka message   │
      │                          │
      │ save DB                  │
      │ send mail                │
      │ call another service     │
      └──────────────────────────┘
```

---

# How many `KafkaConfig` classes?

There isn't a fixed rule; it depends on the application.

### **If you have two Spring Boot applications (most common)**

```
wikimedia-producer
    └── KafkaProducerConfig

wikimedia-consumer
    └── KafkaConsumerConfig
```

Each application has **its own configuration** because each is deployed independently.

### **If you have one Spring Boot application that both produces and consumes**

```
spring-kafka-app

    KafkaConfig
        ├── ProducerFactory
        ├── KafkaTemplate
        ├── ConsumerFactory
        └── KafkaListenerContainerFactory
```

Everything can live in a single configuration class, or you can split it into `KafkaProducerConfig` and `KafkaConsumerConfig` for better organization.

---

## For your learning journey

Since you've already built Kafka producers with `KafkaTemplate` and experimented with consumers, I'd recommend building this in **three phases**:

1. **Phase 1:** Spring Boot Producer → Kafka (you've largely done this already).
    
2. **Phase 2:** Create a **separate** Spring Boot Consumer using `@KafkaListener` and verify it receives the messages.
    
3. **Phase 3:** Replace the dummy producer input with a real `WebClient` consuming the Wikimedia SSE stream.
    

This progression makes each piece easy to understand before combining them into a complete event-driven pipeline.