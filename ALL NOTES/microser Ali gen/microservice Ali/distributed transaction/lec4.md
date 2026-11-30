---
notion_page_id: 3f5db6aa-17a8-81aa-a4d6-faae3ba04902
---
Absolutely. **From Lecture 4 onward, we'll make this a hands-on course**, not just theory.

We'll use **Java + Spring Boot + PostgreSQL + Kafka + Debezium + Docker Compose**, and every lecture will add something to the same project.

Also, when we reach Kafka transactions, I'll explicitly distinguish them from the Outbox pattern—Spring Kafka supports Kafka transactions and transaction synchronization, but that does **not** mean Kafka transactions magically make several independent service databases one atomic business transaction. ([Home](https://docs.spring.io/spring-kafka/reference/kafka/transactions.html?utm_source=chatgpt.com "Transactions :: Spring Kafka"))

# Our Practical Project

We'll build an industry-style **Order Management System**:

```text
                    ┌───────────────┐
                    │     Client    │
                    └───────┬───────┘
                            │
                            ↓
                    ┌───────────────┐
                    │ Order Service │
                    └───────┬───────┘
                            │
                     PostgreSQL
                      /       \
                     ↓         ↓
                  orders     outbox
                               │
                               ↓
                              WAL
                               │
                               ↓
                           Debezium
                               │
                               ↓
                             Kafka
                        ┌──────┴──────┐
                        ↓             ↓
                 Inventory       Payment
                  Service         Service
                     │               │
                     ↓               ↓
                PostgreSQL       PostgreSQL
```

Eventually:

```text
Order
  ↓
Inventory Reservation
  ↓
Payment
  ↓
Order Confirmation
```

and failure:

```text
Payment FAILED
      ↓
Release Inventory
      ↓
Cancel Order
```

---

# How I'll teach every lecture

For **each lecture**, we'll follow this structure:

### 1. Concept

Understand what problem we're solving.

### 2. Architecture

See where the component fits.

### 3. Industry-standard code

I'll give you actual Spring Boot code, not toy pseudocode.

### 4. Explain every important line

For example:

```java
@Transactional
public OrderResponse createOrder(CreateOrderCommand command) {
```

I won't just say "this creates an order."

We'll discuss:

- transaction boundary
    
- proxy behavior
    
- repository transaction
    
- rollback
    
- entity state
    
- event creation
    
- why this code is designed this way
    

### 5. You implement it

I'll give you a small exercise.

### 6. We test failure scenarios

This is **very important** for distributed systems.

We'll deliberately simulate:

```text
Kafka DOWN
Database DOWN
Consumer CRASH
Duplicate EVENT
Network TIMEOUT
Payment FAILURE
Inventory FAILURE
```

### 7. Interview questions

At the end of every lecture:

- beginner questions
    
- intermediate questions
    
- senior-level questions
    
- architecture questions
    

---

# Lecture 4 — Kafka Fundamentals Through Our Project

Before implementing Outbox + CDC, we need to understand exactly what Kafka is doing.

## Our first practical milestone

We're going to build:

```text
Order Service
      |
      ↓
    Kafka
      |
      ↓
Payment Service
```

**No Outbox yet.**

Why?

Because I don't want you to blindly copy:

```text
Outbox → Debezium → Kafka
```

without understanding what Kafka itself is doing.

---

# Step 1 — Create the project structure

We'll eventually have:

```text
distributed-transaction-demo/
│
├── order-service/
│
├── payment-service/
│
├── inventory-service/
│
└── infrastructure/
    ├── docker-compose.yml
    └── debezium/
```

For now, we start with only:

```text
distributed-transaction-demo/
│
├── order-service/
│
└── payment-service/
```

---

# Step 2 — Order Service

Create a Spring Boot application with:

- Spring Web
    
- Spring Data JPA
    
- PostgreSQL Driver
    
- Spring for Apache Kafka
    
- Lombok
    

Spring Boot provides Kafka auto-configuration through `spring.kafka.*`, including `KafkaTemplate` for producing messages and `@KafkaListener` for consuming them. ([Home](https://docs.spring.io/spring-boot/reference/messaging/kafka.html?utm_source=chatgpt.com "Apache Kafka Support :: Spring Boot"))

---

## `pom.xml`

For Spring Boot, don't manually specify the `spring-kafka` version; let Spring Boot manage the compatible version. ([Spring Framework Documentation](https://docs.enterprise.spring.io/spring-kafka/reference/quick-tour.html?utm_source=chatgpt.com "Quick Tour :: Spring Kafka"))

```xml
<dependencies>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>

    <dependency>
        <groupId>org.springframework.kafka</groupId>
        <artifactId>spring-kafka</artifactId>
    </dependency>

    <dependency>
        <groupId>org.postgresql</groupId>
        <artifactId>postgresql</artifactId>
        <scope>runtime</scope>
    </dependency>

    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
        <optional>true</optional>
    </dependency>

</dependencies>
```

---

# Step 3 — Docker Kafka

Since you've already been working with Kafka and Docker, we'll use Docker rather than installing Kafka directly on Windows.

For our learning environment:

```yaml
services:

  kafka:
    image: apache/kafka:latest
    container_name: kafka
    ports:
      - "9092:9092"
    environment:
      KAFKA_NODE_ID: 1
      KAFKA_PROCESS_ROLES: broker,controller

      KAFKA_LISTENERS: PLAINTEXT://:9092,CONTROLLER://:9093
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092

      KAFKA_CONTROLLER_LISTENER_NAMES: CONTROLLER

      KAFKA_CONTROLLER_QUORUM_VOTERS: 1@kafka:9093

      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
      KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR: 1
      KAFKA_TRANSACTION_STATE_LOG_MIN_ISR: 1

      KAFKA_AUTO_CREATE_TOPICS_ENABLE: "false"
```

Start it:

```bash
docker compose up -d
```

Check:

```bash
docker ps
```

You should see:

```text
kafka
```

---

# Step 4 — Create our first topic

We'll have:

```text
order-events
```

Create it:

```bash
docker exec -it kafka \
kafka-topics.sh \
--bootstrap-server localhost:9092 \
--create \
--topic order-events \
--partitions 3 \
--replication-factor 1
```

Check:

```bash
docker exec -it kafka \
kafka-topics.sh \
--bootstrap-server localhost:9092 \
--describe \
--topic order-events
```

You should see something conceptually like:

```text
Topic: order-events
PartitionCount: 3
ReplicationFactor: 1
```

---

# Step 5 — Understand the partition

Our topic:

```text
order-events
```

contains:

```text
                order-events

        ┌──────────┐
        │Partition0│
        └──────────┘

        ┌──────────┐
        │Partition1│
        └──────────┘

        ┌──────────┐
        │Partition2│
        └──────────┘
```

Suppose:

```text
Order 101
Order 102
Order 103
Order 104
```

Kafka distributes them among partitions according to the producer's partitioning/keying rules.

This becomes **very important later for ordering**.

---

# Step 6 — Our first Kafka event

Let's define an event:

```java
public record OrderCreatedEvent(
        UUID orderId,
        UUID customerId,
        BigDecimal amount
) {
}
```

For example:

```json
{
  "orderId": "8f2b...",
  "customerId": "c101...",
  "amount": 1500.00
}
```

---

# Step 7 — Kafka configuration

`application.yml`:

```yaml
spring:

  application:
    name: order-service

  kafka:
    bootstrap-servers: localhost:9092

    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JacksonJsonSerializer

      acks: all

      properties:
        enable.idempotence: true
        max.in.flight.requests.per.connection: 5
```

We're deliberately using:

```yaml
acks: all
```

and:

```yaml
enable.idempotence: true
```

because we're learning production-style producer configuration rather than the absolute minimum configuration.

**But don't confuse producer idempotence with business-level idempotency.**

We'll spend an entire lecture on that.

---

# Step 8 — Kafka Producer

Create:

```text
OrderEventProducer.java
```

```java
@Component
@RequiredArgsConstructor
public class OrderEventProducer {

    private final KafkaTemplate<String, OrderCreatedEvent> kafkaTemplate;

    public CompletableFuture<SendResult<String, OrderCreatedEvent>> publish(
            OrderCreatedEvent event
    ) {

        return kafkaTemplate.send(
                "order-events",
                event.orderId().toString(),
                event
        );
    }
}
```

Notice this:

```java
event.orderId().toString()
```

is our **Kafka key**.

That's intentional.

We're saying:

> Events belonging to the same order should use the same key.

Why?

Because Kafka ordering is maintained within a partition, not globally across the entire topic.

We'll investigate this experimentally.

---

# Step 9 — Create an Order Service

```java
@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderEventProducer orderEventProducer;

    public void createOrder() {

        UUID orderId = UUID.randomUUID();

        UUID customerId = UUID.randomUUID();

        OrderCreatedEvent event =
                new OrderCreatedEvent(
                        orderId,
                        customerId,
                        BigDecimal.valueOf(1500)
                );

        orderEventProducer.publish(event);
    }
}
```

For now we're not even using the database.

We're learning Kafka first.

---

# Step 10 — REST Controller

```java
@RestController
@RequestMapping("/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    public ResponseEntity<Void> createOrder() {

        orderService.createOrder();

        return ResponseEntity.accepted().build();
    }
}
```

Run:

```bash
POST http://localhost:8080/orders
```

The application should publish:

```text
OrderCreatedEvent
```

to:

```text
order-events
```

---

# Step 11 — Now build Payment Service

Create another Spring Boot application:

```text
payment-service
```

Add:

```xml
<dependency>
    <groupId>org.springframework.kafka</groupId>
    <artifactId>spring-kafka</artifactId>
</dependency>
```

---

## `application.yml`

```yaml
spring:

  application:
    name: payment-service

  kafka:
    bootstrap-servers: localhost:9092

    consumer:
      group-id: payment-service

      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer

      value-deserializer: org.springframework.kafka.support.serializer.JacksonJsonDeserializer

      properties:
        spring.json.value.default.type: com.example.payment.OrderCreatedEvent
        spring.json.trusted.packages: com.example.payment
```

---

# Step 12 — Kafka Consumer

```java
@Component
@Slf4j
public class OrderEventConsumer {

    @KafkaListener(
            topics = "order-events",
            groupId = "payment-service"
    )
    public void consume(OrderCreatedEvent event) {

        log.info(
                "Received OrderCreatedEvent: orderId={}, customerId={}, amount={}",
                event.orderId(),
                event.customerId(),
                event.amount()
        );

        // Later:
        // process payment
    }
}
```

Start Payment Service.

Now:

```text
Order Service
      |
      ↓
    Kafka
      |
      ↓
Payment Service
```

---

# Step 13 — What just happened?

You called:

```text
POST /orders
```

Order Service:

```text
Create event
    ↓
KafkaTemplate
    ↓
Kafka
```

Kafka:

```text
order-events
    ↓
partition
```

Payment Service:

```text
@KafkaListener
    ↓
receive event
```

So:

```text
HTTP
 ↓
Order Service
 ↓
Kafka
 ↓
Payment Service
```

Congratulations — you've built the **first piece of our distributed system**.

---

# But now we're going to break it 😈

This is where the practical learning starts becoming valuable.

Suppose Payment Service receives:

```text
OrderCreated
```

and then:

```java
paymentRepository.save(payment);
```

What if:

```text
paymentRepository.save()
       ↓
     SUCCESS
       ↓
consumer crashes
       ↓
Kafka offset NOT committed
```

Kafka may deliver the same event again.

So Payment Service could see:

```text
OrderCreated
OrderCreated
```

and potentially charge the customer twice.

That's a **business-level idempotency problem**.

We'll solve this later.

---

# Another experiment

Now imagine:

```text
Order Service
     |
     ↓
Database INSERT
     |
     ↓
SUCCESS
     |
     X
     |
Kafka SEND
     ↓
FAILURE
```

The order exists.

But Payment Service doesn't know about it.

That's exactly why we eventually need:

```text
Order DB
   ↓
Outbox
   ↓
CDC
   ↓
Kafka
```

---

# Your Practice Assignment — Lecture 4

Don't just read this lecture.

Build it.

### Project

```text
distributed-transaction-demo
```

Create:

```text
order-service
payment-service
```

### Implement

-  Kafka Docker container
    
-  `order-events` topic
    
-  3 partitions
    
-  `OrderCreatedEvent`
    
-  `OrderEventProducer`
    
-  `OrderController`
    
-  Payment Service
    
-  `@KafkaListener`
    
-  Run both applications
    
-  Call `POST /orders`
    
-  Verify Payment Service receives the event
    

### Then experiment

1. Stop Payment Service.
    
2. Create 3 orders.
    
3. Start Payment Service again.
    
4. Observe what happens.
    

Then:

1. Start 2 instances of Payment Service.
    
2. Give both the same consumer group:
    
    ```text
    payment-service
    ```
    
3. Create several orders.
    
4. Observe how Kafka distributes partitions between consumers.
    

Then change the group IDs:

```text
payment-service
inventory-service
```

and observe that **both consumer groups receive the event**.

---

## One important correction to our earlier learning path

We are **not going to rush into Debezium immediately**.

Our practical progression will now be:

```text
LECTURE 4
Kafka Producer / Consumer
        ↓
LECTURE 5
Partitions + Consumer Groups + Offsets
        ↓
LECTURE 6
Delivery Semantics + Idempotency
        ↓
LECTURE 7
Dual-Write Problem
        ↓
LECTURE 8
Outbox Pattern
        ↓
LECTURE 9
Outbox Implementation
        ↓
LECTURE 10
PostgreSQL WAL + CDC
        ↓
LECTURE 11
Debezium
        ↓
LECTURE 12
Outbox + Debezium + Kafka
        ↓
LECTURE 13+
Saga
```

That way, when we finally write:

```text
@Transactional
public void createOrder(...) {

    orderRepository.save(order);
    outboxRepository.save(event);
}
```

you'll understand **exactly why we're writing that code**, rather than just memorizing the Outbox pattern.

**For the next lecture, we'll stay hands-on: Kafka partitions, keys, consumer groups, offsets, and rebalancing—with commands and experiments you can run locally.**