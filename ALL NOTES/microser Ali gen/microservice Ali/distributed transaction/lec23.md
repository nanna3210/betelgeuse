---
notion_page_id: 3f5db6aa-17a8-81fc-8592-de6171613592
---
# Lecture 10 — Give Payment Service Its Own Database

Now we're moving from an **event-driven demo** to a real distributed system.

Until now:

```text
Order Service                    Payment Service
     │                                │
     ↓                                │
 Order DB                             │
     │                                │
     ↓                                │
 Outbox                               │
     ↓                                │
 Debezium                             │
     ↓                                │
 Kafka ──────────────────────────────→│
                                      │
                                      ↓
                              OrderCreatedEvent
```

Now we'll add:

```text
Payment Service
      │
      ↓
 Payment DB
```

So we get:

```text
              Kafka
                │
                ↓
       ┌────────────────┐
       │ Payment Service│
       └───────┬────────┘
               │
               ↓
          Payment DB
```

And this is the first point where we have **two independent databases**.

---

# 1. The architecture we're building

After this lecture:

```text
                         ┌─────────────────┐
                         │  Order Service  │
                         └────────┬────────┘
                                  │
                                  ↓
                             Order DB
                                  │
                                  ↓
                              outbox_event
                                  │
                                  ↓
                                 WAL
                                  │
                                  ↓
                              Debezium
                                  │
                                  ↓
                                Kafka
                                  │
                                  ↓
                         OrderCreatedEvent
                                  │
                                  ↓
                         ┌─────────────────┐
                         │ Payment Service │
                         └────────┬────────┘
                                  │
                                  ↓
                            Payment DB
```

Notice:

```text
Order DB ≠ Payment DB
```

That distinction is extremely important.

---

# 2. First, modify Docker Compose

We already have:

```yaml
order-db:
```

Now add another PostgreSQL service:

```yaml
payment-db:
  image: postgres:16
  container_name: payment-db
  ports:
    - "5433:5432"

  environment:
    POSTGRES_DB: payment_db
    POSTGRES_USER: payment_user
    POSTGRES_PASSWORD: payment_password

  volumes:
    - payment-db-data:/var/lib/postgresql/data

  restart: unless-stopped
```

And at the bottom:

```yaml
volumes:
  order-db-data:
  payment-db-data:
```

### Why port `5433`?

Because your Order DB is already using:

```text
localhost:5432
```

We cannot bind another PostgreSQL container to the same host port.

So:

```text
localhost:5432 → order-db
localhost:5433 → payment-db
```

Inside Docker, both PostgreSQL containers still listen on:

```text
5432
```

The port difference is only because we're exposing them to your Windows host.

---

# 3. Your database architecture

You now have:

```text
localhost:5432
       ↓
   order-db
       ↓
    order_db
```

and:

```text
localhost:5433
       ↓
   payment-db
       ↓
   payment_db
```

Credentials:

### Order DB

```text
Host:     localhost
Port:     5432
Database: order_db
User:     order_user
Password: order_password
```

### Payment DB

```text
Host:     localhost
Port:     5433
Database: payment_db
User:     payment_user
Password: payment_password
```

---

# 4. Start Payment DB

Run:

```bash
docker compose up -d payment-db
```

Check:

```bash
docker ps
```

You should see:

```text
order-db
payment-db
kafka
zookeeper
kafdrop
connect
```

Check:

```bash
docker logs payment-db
```

You want:

```text
database system is ready to accept connections
```

---

# 5. Test the Payment DB

Connect:

```bash
docker exec -it payment-db psql \
-U payment_user \
-d payment_db
```

Then:

```sql
SELECT current_database();
```

Expected:

```text
payment_db
```

Exit:

```sql
\q
```

---

# 6. Add JPA to Payment Service

Now Payment Service needs its own persistence layer.

Your Payment Service should now have:

```text
Spring Web
Spring Kafka
Spring Data JPA
PostgreSQL Driver
```

Add:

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

---

# 7. Payment Service `application.yml`

Your existing Kafka configuration stays.

Add the datasource:

```yaml
spring:

  application:
    name: payment-service

  datasource:
    url: jdbc:postgresql://localhost:5433/payment_db
    username: payment_user
    password: payment_password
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

    consumer:
      group-id: payment-service

      auto-offset-reset: earliest

      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer

      value-deserializer: org.apache.kafka.common.serialization.StringDeserializer

      properties:
        spring.json.trusted.packages: com.example.common.event
```

Remember, we're continuing with your current approach:

```text
Kafka value
    ↓
String
    ↓
ObjectMapper
    ↓
OrderCreatedEvent
```

We're **not** changing that yet.

---

# 8. Now what is a Payment?

Let's define a simple payment model.

Create:

```text
payment-service
└── payment
    ├── Payment.java
    └── PaymentStatus.java
```

### `PaymentStatus`

```java
public enum PaymentStatus {

    PENDING,
    COMPLETED,
    FAILED
}
```

---

# 9. Payment Entity

For now:

```java
@Entity
@Table(name = "payments")
@Getter
@Setter
@NoArgsConstructor
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false)
    private UUID orderId;

    @Column(nullable = false)
    private UUID customerId;

    @Column(nullable = false, precision = 19, scale = 2)
    private BigDecimal amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private PaymentStatus status;
}
```

Notice something very important:

```java
private UUID orderId;
```

We store the Order ID.

But we **do not** create:

```java
@ManyToOne
private Order order;
```

Why?

Because `Order` belongs to another service.

Payment Service should not have:

```text
Payment DB
      ↓
Order table
```

The Order Service owns Order data.

---

# 10. Database ownership

This is a fundamental microservice principle:

```text
Order Service
     |
     ↓
Order DB
     |
     └── orders
```

Payment:

```text
Payment Service
     |
     ↓
Payment DB
     |
     └── payments
```

Payment Service knows:

```text
orderId = 123
```

but it does not own:

```text
orders
```

This is **service/database ownership**.

---

# 11. Payment Repository

```java
public interface PaymentRepository
        extends JpaRepository<Payment, UUID> {

    Optional<Payment> findByOrderId(UUID orderId);
}
```

For now, this is enough.

---

# 12. Now modify the Consumer

Your current consumer is:

```java
public class OrderEventConsumer {

    @KafkaListener(
            topics = "outbox.event.OrderCreated",
            groupId = "payment-service"
    )
    public void consume(String message) throws Exception {

        ObjectMapper mapper = new ObjectMapper();

        JsonNode root = mapper.readTree(message);

        String payload;

        if (root.isTextual()) {
            payload = root.asText();
        } else if (root.hasNonNull("payload")) {
            payload = root.get("payload").asText();
        } else {
            payload = message;
        }

        OrderCreatedEvent event =
                mapper.readValue(
                        payload,
                        OrderCreatedEvent.class
                );

        log.info(
                "Received OrderCreatedEvent: {}",
                event
        );
    }
}
```

Now we want:

```text
Kafka
 ↓
OrderCreatedEvent
 ↓
Create Payment
 ↓
Payment DB
```

---

# 13. Create a Payment Service

```java
@Service
@RequiredArgsConstructor
public class PaymentService {

    private final PaymentRepository paymentRepository;

    @Transactional
    public Payment createPayment(
            OrderCreatedEvent event
    ) {

        Payment payment = new Payment();

        payment.setOrderId(event.orderId());
        payment.setCustomerId(event.customerId());
        payment.setAmount(event.amount());
        payment.setStatus(PaymentStatus.PENDING);

        return paymentRepository.save(payment);
    }
}
```

---

# 14. Now connect Consumer → Payment Service

Don't put database logic directly inside the Kafka listener.

Instead:

```text
Kafka Listener
      ↓
Payment Service
      ↓
Payment Repository
      ↓
Payment DB
```

So:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class OrderEventConsumer {

    private final ObjectMapper objectMapper;
    private final PaymentService paymentService;

    @KafkaListener(
            topics = "outbox.event.OrderCreated",
            groupId = "payment-service"
    )
    public void consume(String message) throws Exception {

        JsonNode root =
                objectMapper.readTree(message);

        String payload;

        if (root.isTextual()) {

            payload = root.asText();

        } else if (root.hasNonNull("payload")) {

            payload = root
                    .get("payload")
                    .asText();

        } else {

            payload = message;
        }

        OrderCreatedEvent event =
                objectMapper.readValue(
                        payload,
                        OrderCreatedEvent.class
                );

        log.info(
                "Processing OrderCreatedEvent: {}",
                event
        );

        paymentService.createPayment(event);
    }
}
```

---

# 15. Now test the complete flow

Start:

```text
Kafka
Order DB
Payment DB
Debezium
Kafka Connect
Order Service
Payment Service
```

Then:

```text
POST /orders
```

The flow should be:

```text
POST /orders
      ↓
Order Service
      ↓
Order DB
      ↓
outbox_event
      ↓
WAL
      ↓
Debezium
      ↓
Kafka
      ↓
outbox.event.OrderCreated
      ↓
Payment Service
      ↓
PaymentService
      ↓
Payment DB
```

---

# 16. Verify Order DB

```sql
SELECT * FROM orders;
```

You should have:

```text
orderId
customerId
amount
CREATED
```

---

# 17. Verify Payment DB

Connect:

```bash
docker exec -it payment-db psql \
-U payment_user \
-d payment_db
```

Then:

```sql
SELECT * FROM payments;
```

You should see:

```text
payment id
order id
customer id
amount
PENDING
```

So we now have:

```text
Order DB                    Payment DB
────────                    ──────────
Order                       Payment
  │                            │
  │                            │
  └────── OrderCreated ───────→│
             Kafka              │
                                ↓
                             Payment
```

---

# 18. Now understand the distributed transaction

This is the key part.

When you create an order:

### Transaction A

Order Service:

```text
BEGIN
   ↓
INSERT orders
   ↓
INSERT outbox_event
   ↓
COMMIT
```

Then later:

### Transaction B

Payment Service:

```text
BEGIN
   ↓
INSERT payments
   ↓
COMMIT
```

These are **two different local transactions**.

There is no:

```text
BEGIN
    Order DB
    Payment DB
COMMIT
```

Instead:

```text
Transaction A
Order DB
    ↓
COMMIT

       Kafka

Transaction B
Payment DB
    ↓
COMMIT
```

This is the foundation of our distributed transaction architecture.

---

# 19. Now deliberately create a failure

This is where things become interesting.

Temporarily change:

```java
@Transactional
public Payment createPayment(
        OrderCreatedEvent event
) {

    Payment payment = new Payment();

    payment.setOrderId(event.orderId());
    payment.setCustomerId(event.customerId());
    payment.setAmount(event.amount());
    payment.setStatus(PaymentStatus.PENDING);

    Payment saved = paymentRepository.save(payment);

    throw new RuntimeException(
            "TEST PAYMENT FAILURE"
    );
}
```

Create an order.

What should happen?

```text
Order DB
   ↓
Order created
   ↓
Outbox created
   ↓
Kafka
   ↓
Payment Service
   ↓
Payment DB
   ↓
INSERT
   ↓
EXCEPTION
   ↓
ROLLBACK
```

So:

```text
Order DB:
Order EXISTS

Payment DB:
Payment DOES NOT EXIST
```

That's okay because the Payment transaction rolled back.

But now here's the critical question:

> **What happens to the Kafka message?**

The Kafka message is still there.

Kafka doesn't know that your Payment DB transaction failed.

Therefore the message can be processed again.

This leads us directly to our next major topic:

# **Idempotency**

---

# 20. Why idempotency is essential

Suppose Payment Service receives:

```text
OrderCreated(order-101)
```

It starts:

```text
BEGIN
INSERT payment
COMMIT
```

Then the consumer crashes before its Kafka offset is committed.

Kafka can deliver:

```text
OrderCreated(order-101)
```

again.

Now:

```text
Payment DB
```

might get:

```text
Payment #1
Payment #2
```

That's obviously bad.

And imagine this isn't merely creating a payment record.

Imagine we're actually charging a credit card.

Then:

```text
₹10,000
```

could be charged twice.

So our next lecture is going to be extremely important.

---

# 🎯 Lecture 10 Assignment

Implement:

### Infrastructure

-  Add `payment-db`
    
-  Expose it on `5433`
    
-  Add persistent volume
    
-  Verify PostgreSQL
    

### Payment Service

-  Add JPA
    
-  Add PostgreSQL driver
    
-  Configure `payment_db`
    
-  Create `Payment`
    
-  Create `PaymentStatus`
    
-  Create `PaymentRepository`
    
-  Create `PaymentService`
    
-  Modify Kafka consumer
    
-  Save payment
    

### Verify

Create an order and confirm:

```text
order-db
   ↓
orders
   ↓
outbox_event
```

and:

```text
payment-db
   ↓
payments
```

Then perform the **failure experiment** and confirm the Payment transaction rolls back.

---

## One thing I specifically want you to observe

You now have **two independent transaction boundaries**:

```text
┌─────────────────────────────┐
│ Order DB Transaction        │
│                             │
│ orders + outbox_event       │
└─────────────────────────────┘
                │
                ↓
              Kafka
                │
                ↓
┌─────────────────────────────┐
│ Payment DB Transaction      │
│                             │
│ payments                    │
└─────────────────────────────┘
```

There is **no atomicity between those two boxes**.

And that is exactly the distributed transaction problem we're ultimately going to solve using **Saga + Outbox + CDC + idempotency**.

Once you've completed this, we'll do **Lecture 11 — Kafka Consumer Transactions, Offset Commit, At-Least-Once Delivery & Idempotency**. That's where you'll learn why a Kafka consumer can process the same event more than once and how industry systems deal with it.