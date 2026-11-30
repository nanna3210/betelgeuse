---
notion_page_id: 3f5db6aa-17a8-81c7-aae9-c7acbf9bb6d1
---
Yes. Let's make **Lecture 5** practical and set up the database properly.

We will **not** add Payment DB yet. First, we'll establish a clean foundation:

```text
Order Service
     |
     ├──────────────→ Kafka
     |
     ↓
 PostgreSQL
  order-db
```

Then in the next stage we'll add `payment-db`.

---

# Lecture 5 — Adding the Order Database

## 1. Our infrastructure now

Your Docker Compose should contain:

```text
┌─────────────────────────────────────┐
│             Docker                  │
│                                     │
│  ┌─────────────┐                    │
│  │ Zookeeper   │                    │
│  └──────┬──────┘                    │
│         │                            │
│  ┌──────▼──────┐     ┌───────────┐ │
│  │    Kafka    │────→│  Kafdrop  │ │
│  └─────────────┘     └───────────┘ │
│                                     │
│  ┌───────────────────────────────┐  │
│  │          PostgreSQL           │  │
│  │           order-db            │  │
│  └───────────────────────────────┘  │
│                                     │
└─────────────────────────────────────┘
```

Your **Spring Boot applications remain running from your IDE**, not inside Docker, for now.

That's intentional. It makes debugging easier while you're learning.

---

# 2. Complete `docker-compose.yml`

Replace your current Compose file with this:

```yaml
version: '3.8'

services:

  # =========================
  # ZOOKEEPER
  # =========================
  zookeeper:
    image: confluentinc/cp-zookeeper:7.6.0
    container_name: zookeeper
    ports:
      - "2181:2181"
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
      ZOOKEEPER_TICK_TIME: 2000


  # =========================
  # KAFKA
  # =========================
  kafka:
    image: confluentinc/cp-kafka:7.6.0
    container_name: kafka
    ports:
      - "9092:9092"
      - "29092:29092"

    environment:
      KAFKA_BROKER_ID: 1

      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181

      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: >
        PLAINTEXT:PLAINTEXT,
        PLAINTEXT_HOST:PLAINTEXT

      KAFKA_LISTENERS: >
        PLAINTEXT://0.0.0.0:29092,
        PLAINTEXT_HOST://0.0.0.0:9092

      KAFKA_ADVERTISED_LISTENERS: >
        PLAINTEXT://kafka:29092,
        PLAINTEXT_HOST://localhost:9092

      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

    depends_on:
      - zookeeper


  # =========================
  # KAFDROP
  # =========================
  kafdrop:
    image: obsidiandynamics/kafdrop
    container_name: kafdrop
    ports:
      - "9000:9000"
    environment:
      KAFKA_BROKERCONNECT: kafka:29092

    depends_on:
      - kafka


  # =========================
  # ORDER DATABASE
  # =========================
  order-db:
    image: postgres:16
    container_name: order-db
    ports:
      - "5432:5432"

    environment:
      POSTGRES_DB: order_db
      POSTGRES_USER: order_user
      POSTGRES_PASSWORD: order_password

    volumes:
      - order-db-data:/var/lib/postgresql/data

    restart: unless-stopped


# =========================
# VOLUMES
# =========================
volumes:
  order-db-data:
```

---

# 3. Start everything

From the directory containing your Compose file:

```bash
docker compose up -d
```

Check:

```bash
docker ps
```

You should now have:

```text
zookeeper
kafka
kafdrop
order-db
```

Check specifically PostgreSQL:

```bash
docker logs order-db
```

You should eventually see something similar to:

```text
database system is ready to accept connections
```

---

# 4. Understand the PostgreSQL configuration

We configured:

```yaml
POSTGRES_DB: order_db
POSTGRES_USER: order_user
POSTGRES_PASSWORD: order_password
```

Therefore:

|Property|Value|
|---|---|
|Database|`order_db`|
|Username|`order_user`|
|Password|`order_password`|
|Host|`localhost`|
|Port|`5432`|

Your Spring Boot application will connect to:

```text
localhost:5432
```

because your Spring Boot application is running **outside Docker**.

This distinction is very important.

---

# 5. Why does Kafka use `localhost:9092`?

Your Spring Boot application is also outside Docker.

Therefore:

```text
Spring Boot
    |
    ↓
localhost:9092
    |
    ↓
Docker Kafka
```

Inside Docker, however:

```text
Kafdrop
   |
   ↓
kafka:29092
```

because Kafdrop is itself running inside Docker.

That's why we have two Kafka listeners:

```text
localhost:9092
```

for applications running on your machine, and:

```text
kafka:29092
```

for containers communicating with Kafka.

---

# 6. Now add PostgreSQL dependency to Order Service

Earlier you said you commented out the dependency because it caused an error.

Now let's add it back.

Your Order Service needs:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>

<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>
```

You should already have:

```xml
<dependency>
    <groupId>org.springframework.kafka</groupId>
    <artifactId>spring-kafka</artifactId>
</dependency>
```

So conceptually:

```text
Order Service
│
├── Spring Web
├── Spring Data JPA
├── PostgreSQL Driver
└── Spring Kafka
```

---

# 7. Configure `application.yml`

In your **Order Service**:

```yaml
spring:

  application:
    name: order-service

  datasource:
    url: jdbc:postgresql://localhost:5432/order_db
    username: order_user
    password: order_password
    driver-class-name: org.postgresql.Driver

  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
    properties:
      hibernate:
        format_sql: true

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

### Important

For our learning environment we're using:

```yaml
ddl-auto: update
```

Later, when we move toward a more production-style setup, we'll use **Flyway migrations** instead of relying on Hibernate to modify the schema.

---

# 8. Now create the Order entity

Create:

```text
src/main/java/com/example/orderservice/order/Order.java
```

For now keep it simple:

```java
@Entity
@Table(name = "orders")
@Getter
@Setter
@NoArgsConstructor
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false)
    private UUID customerId;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private OrderStatus status;
}
```

And:

```java
public enum OrderStatus {

    CREATED,
    PAYMENT_PENDING,
    CONFIRMED,
    CANCELLED
}
```

---

# 9. Create Repository

```java
public interface OrderRepository
        extends JpaRepository<Order, UUID> {
}
```

That's all we need initially.

---

# 10. Create the Order Service

Now change your existing service.

```java
@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final OrderEventProducer orderEventProducer;

    @Transactional
    public UUID createOrder(
            UUID customerId,
            BigDecimal amount
    ) {

        Order order = new Order();

        order.setCustomerId(customerId);
        order.setAmount(amount);
        order.setStatus(OrderStatus.CREATED);

        Order savedOrder = orderRepository.save(order);

        OrderCreatedEvent event =
                new OrderCreatedEvent(
                        savedOrder.getId(),
                        savedOrder.getCustomerId(),
                        savedOrder.getAmount()
                );

        orderEventProducer.publish(event);

        return savedOrder.getId();
    }
}
```

---

# 11. Understand this code carefully

We now have:

```java
@Transactional
public UUID createOrder(...) {
```

This creates a **local database transaction**.

Inside it:

```text
BEGIN
   |
   ↓
INSERT Order
   |
   ↓
Kafka publish
   |
   ↓
COMMIT
```

And this is exactly where we're going to start exploring the **dual-write problem**.

Don't worry if this implementation isn't the final architecture.

### In fact, it is deliberately NOT our final architecture.

We're going to break it.

---

# 12. Controller

```java
@RestController
@RequestMapping("/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    public ResponseEntity<UUID> createOrder(
            @RequestParam UUID customerId,
            @RequestParam BigDecimal amount
    ) {

        UUID orderId =
                orderService.createOrder(
                        customerId,
                        amount
                );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(orderId);
    }
}
```

---

# 13. Start Order Service

Start:

```text
Docker
 ├── Kafka
 ├── Zookeeper
 ├── Kafdrop
 └── PostgreSQL

IDE
 ├── Order Service
 └── Payment Service
```

Then call:

```text
POST /orders?customerId=<UUID>&amount=1500
```

For example, using Postman.

---

# 14. Check PostgreSQL

You can connect directly:

```bash
docker exec -it order-db psql \
-U order_user \
-d order_db
```

Then:

```sql
SELECT * FROM orders;
```

You should see:

```text
                  id                  | customer_id | amount  | status
--------------------------------------+-------------+---------+---------
 ...                                  | ...         | 1500.00 | CREATED
```

Now you have **real persistence**.

---

# 15. Your architecture has changed

Before:

```text
Order Service
      |
      ↓
Kafka
      |
      ↓
Payment Service
```

Now:

```text
                 Order Service
                 /           \
                ↓             ↓
          PostgreSQL        Kafka
           order-db           |
                              ↓
                       Payment Service
```

And notice something important:

### We still have only ONE database.

That's intentional.

---

# 16. Don't add Payment DB yet

This is where I want you to slow down.

First understand:

```text
Order Service
     |
     ↓
Order DB
```

Then understand:

```text
Order Service
     |
     ├────→ Order DB
     |
     └────→ Kafka
```

Then we're going to deliberately create the failure:

```text
Order DB
   ↓
SUCCESS

Kafka
   ↓
FAILURE
```

Once you understand that problem completely, we'll add:

```text
Payment Service
      |
      ↓
Payment DB
```

Then we'll finally have:

```text
Order DB                 Payment DB
    ↑                        ↑
Order Service             Payment Service
    │                        ↑
    └────── Kafka ───────────┘
```

And **then** we'll introduce Outbox.

---

# Your Lecture 5 Practice

Do these in order:

### Part A — Infrastructure

-  Replace your Compose with the one above
    
-  `docker compose up -d`
    
-  Confirm `order-db` is running
    
-  Confirm Kafka is still running
    
-  Confirm Kafdrop is still accessible
    

### Part B — Order Service

-  Add JPA dependency
    
-  Add PostgreSQL dependency
    
-  Configure datasource
    
-  Create `Order`
    
-  Create `OrderStatus`
    
-  Create `OrderRepository`
    
-  Add `@Transactional`
    
-  Persist the order
    

### Part C — Verify

Call:

```text
POST /orders
```

Then verify:

```sql
SELECT * FROM orders;
```

And simultaneously verify that:

```text
OrderCreatedEvent
```

is still arriving at your Payment Service.

---

## One thing I want you to notice

At the moment our code is intentionally:

```java
orderRepository.save(order);

orderEventProducer.publish(event);
```

That is **not** the final production architecture.

We're going to use this deliberately to demonstrate:

> **"What exactly can go wrong when the database and Kafka are involved in the same business operation?"**

Once you've completed this, tell me **"done"** (and if you hit an error, paste the error). Then we'll do the failure experiment before introducing the Outbox table.