---
notion_page_id: 3f5db6aa-17a8-817c-b573-e161d39e958a
---
Nice — let’s implement **Eventual Consistency + Compensation** in a Spring Boot microservice example.  
I’ll give you a practical, production-minded pattern you can copy: **Order Service (producer + outbox)** → **Kafka** → **Payment Service (consumer)**. If payment fails, Payment Service sends a `PaymentFailed` event and Order Service **runs a compensating action** (cancel order / refund / release inventory). We'll include **Outbox pattern**, **idempotency**, and **compensation**.

You get:

1. architecture overview + sequence (Mermaid)
    
2. DB schema (outbox)
    
3. OrderService code (JPA entity, outbox write in same tx, outbox dispatcher that publishes to Kafka)
    
4. PaymentService code (consumer, idempotency, compensation event)
    
5. notes on retries, idempotency, and cleanup
    

---

# 1) Architecture & Sequence

```mermaid
sequenceDiagram
    participant Client
    participant OrderSvc as Order Service
    participant Outbox as Outbox Table
    participant Kafka
    participant PaymentSvc as Payment Service

    Client->>OrderSvc: POST /orders (create order)
    OrderSvc->>DB: Save Order (status=CREATED) + write Outbox Event (ORDER_CREATED)  -- in same DB tx
    Outbox->>Outbox: Marked pending
    Outbox->>Kafka: Outbox dispatcher publishes ORDER_CREATED to Kafka
    Kafka->>PaymentSvc: ORDER_CREATED consumed
    PaymentSvc->>DB: Start local payment tx
    alt payment success
        PaymentSvc->>Kafka: publish PAYMENT_SUCCEEDED
        Kafka->>OrderSvc: OrderSvc consumes PAYMENT_SUCCEEDED -> mark order CONFIRMED
    else payment failed
        PaymentSvc->>Kafka: publish PAYMENT_FAILED
        Kafka->>OrderSvc: OrderSvc consumes PAYMENT_FAILED -> compensate: cancel order, release inventory, refund if needed
    end
```

---

# 2) Database: Outbox table (example SQL)

```sql
CREATE TABLE outbox_event (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  aggregate_type VARCHAR(100),
  aggregate_id VARCHAR(100),
  type VARCHAR(100),
  payload TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  published BOOLEAN DEFAULT false,
  published_at TIMESTAMP NULL
);
```

Key idea: write your business DB change and an outbox row in the **same DB transaction** so they’re atomic.

---

# 3) OrderService (producer + outbox)

Dependencies (Maven):

```xml
<!-- spring-boot-starter-data-jpa, spring-boot-starter-web, spring-kafka, mysql (or your db) -->
<dependency>org.springframework.boot:spring-boot-starter-web</dependency>
<dependency>org.springframework.boot:spring-boot-starter-data-jpa</dependency>
<dependency>org.springframework.kafka:spring-kafka</dependency>
<dependency>mysql:mysql-connector-java</dependency>
```

Entities & repos:

```java
// Order.java
@Entity
public class Order {
    @Id @GeneratedValue
    private Long id;
    private String userId;
    private BigDecimal amount;
    @Enumerated(EnumType.STRING)
    private OrderStatus status; // CREATED, CONFIRMED, CANCELLED
    // getters/setters
}

// OutboxEvent.java
@Entity
@Table(name = "outbox_event")
public class OutboxEvent {
    @Id @GeneratedValue
    private Long id;
    private String aggregateType;
    private String aggregateId;
    private String type;
    @Lob
    private String payload;
    private boolean published = false;
    private Instant createdAt = Instant.now();
    private Instant publishedAt;
    // getters/setters
}
```

```java
// OrderRepository, OutboxRepository (Spring Data JPA)
public interface OrderRepository extends JpaRepository<Order, Long> {}
public interface OutboxRepository extends JpaRepository<OutboxEvent, Long> {
    List<OutboxEvent> findTop100ByPublishedFalseOrderByCreatedAtAsc();
}
```

Controller + service (transactional write of order + outbox):

```java
@RestController
@RequestMapping("/orders")
public class OrderController {
    private final OrderService orderService;
    public OrderController(OrderService orderService) { this.orderService = orderService; }

    @PostMapping
    public ResponseEntity<?> create(@RequestBody CreateOrderDto dto) {
        var order = orderService.createOrder(dto);
        return ResponseEntity.ok(Map.of("orderId", order.getId()));
    }
}

@Service
public class OrderService {
    private final OrderRepository orderRepo;
    private final OutboxRepository outboxRepo;
    public OrderService(OrderRepository orderRepo, OutboxRepository outboxRepo){
        this.orderRepo = orderRepo; this.outboxRepo = outboxRepo;
    }

    @Transactional
    public Order createOrder(CreateOrderDto dto) {
        Order order = new Order();
        order.setUserId(dto.getUserId());
        order.setAmount(dto.getAmount());
        order.setStatus(OrderStatus.CREATED);
        orderRepo.save(order);

        // create event payload (JSON)
        Map<String,Object> payload = Map.of(
            "orderId", order.getId(),
            "userId", order.getUserId(),
            "amount", order.getAmount()
        );
        OutboxEvent ev = new OutboxEvent();
        ev.setAggregateType("order");
        ev.setAggregateId(order.getId().toString());
        ev.setType("ORDER_CREATED");
        ev.setPayload(new ObjectMapper().writeValueAsString(payload));
        outboxRepo.save(ev);

        return order;
    }
}
```

Outbox dispatcher (publishes pending events to Kafka):

```java
@Component
public class OutboxDispatcher {
    private final OutboxRepository repo;
    private final KafkaTemplate<String,String> kafka;

    public OutboxDispatcher(OutboxRepository repo, KafkaTemplate<String,String> kafka){
        this.repo = repo;
        this.kafka = kafka;
    }

    // schedule or use a CDC connector (Debezium) in prod
    @Scheduled(fixedDelay = 2000)
    public void dispatch() {
        List<OutboxEvent> events = repo.findTop100ByPublishedFalseOrderByCreatedAtAsc();
        for (OutboxEvent e : events) {
            try {
                kafka.send("orders", e.getAggregateId(), e.getPayload()).get(5, TimeUnit.SECONDS);
                e.setPublished(true);
                e.setPublishedAt(Instant.now());
                repo.save(e);
            } catch(Exception ex){
                // log and leave published=false so retry later
            }
        }
    }
}
```

Consume payment results (OrderService consumes `PAYMENT_SUCCEEDED` / `PAYMENT_FAILED`):

```java
@KafkaListener(topics = "payments")
public void onPaymentEvent(String payload) {
    // parse payload -> contains orderId, status
    var node = new ObjectMapper().readTree(payload);
    String type = node.get("type").asText();
    Long orderId = node.get("orderId").asLong();

    if ("PAYMENT_SUCCEEDED".equals(type)) {
        orderRepo.findById(orderId).ifPresent(o -> {
            o.setStatus(OrderStatus.CONFIRMED);
            orderRepo.save(o);
        });
    } else if ("PAYMENT_FAILED".equals(type)) {
        // Compensation: cancel order, release inventory, refund, etc
        orderRepo.findById(orderId).ifPresent(o -> {
            o.setStatus(OrderStatus.CANCELLED);
            orderRepo.save(o);
            // publish ORDER_CANCELLED outbox event if downstreams need it
            OutboxEvent ev = ... // similar save
            outboxRepo.save(ev);
        });
    }
}
```

Notes:

- OutboxDispatcher should be robust (batching, backoff). In production prefer Debezium CDC connector + Kafka Connect for exactly-once outbox -> topic.
    
- Keep events small and versioned.
    

---

# 4) PaymentService (consumer + compensating event)

Dependencies: `spring-kafka`, `spring-data-jpa`.

Payment consumer:

```java
@Service
public class PaymentHandler {
    private final PaymentRepository paymentRepo;
    private final KafkaTemplate<String,String> kafka;
    private final ProcessedMessageRepository processedRepo; // for idempotency

    public PaymentHandler(PaymentRepository p, KafkaTemplate<String,String> k, ProcessedMessageRepository pr) {
        this.paymentRepo = p; this.kafka = k; this.processedRepo = pr;
    }

    @KafkaListener(topics = "orders", groupId = "payment-svc")
    public void onOrderCreated(String payload) throws Exception {
        var json = new ObjectMapper().readTree(payload);
        Long orderId = json.get("orderId").asLong();
        String msgId = "ORDER_CREATED:" + orderId;

        // Idempotency: skip if processed
        if (processedRepo.existsById(msgId)) return;

        boolean success = processPayment(orderId, json.get("amount").decimalValue());

        if (success) {
            kafka.send("payments", new ObjectMapper().writeValueAsString(
                Map.of("type","PAYMENT_SUCCEEDED","orderId",orderId)
            ));
        } else {
            kafka.send("payments", new ObjectMapper().writeValueAsString(
                Map.of("type","PAYMENT_FAILED","orderId",orderId,"reason","insufficient_funds")
            ));
        }

        processedRepo.save(new ProcessedMessage(msgId));
    }

    private boolean processPayment(Long orderId, BigDecimal amount){
        // local DB transaction: reserve funds, etc.
        // return false to simulate failure
    }
}
```

Important:

- `ProcessedMessage` table tracks processed event ids so consumer is idempotent.
    
- If payment fails, we **publish PAYMENT_FAILED**, OrderService will compensate.
    

Compensation logic (example in OrderService) sets order CANCELLED and publishes `ORDER_CANCELLED` to other services (inventory).

---

# 5) Idempotency, Retries, and Compensations

- **Idempotency**:
    
    - Consumer stores message id (or event id) to avoid reprocessing duplicates.
        
    - For commands (like debit account), use idempotency keys.
        
- **Retries**:
    
    - When publishing fails, Outbox leaves `published=false` and retries.
        
    - Consumers should retry transient errors with backoff; for permanent errors, publish a specific failure event.
        
- **Compensation**:
    
    - Compensation is a business operation that _undoes_ previous work (e.g., cancel shipping, refund).
        
    - Make compensations as explicit events so every service can reconcile.
        
- **Exactly-once concerns**:
    
    - Use idempotency + transactional outbox to get effectively-once semantics.
        
    - Kafka + transactional producer or Debezium + Kafka Connect improves guarantees.
        

---

# 6) Docker-compose (dev) — Kafka + Zookeeper (simple)

You can test locally with:

```yaml
version: '3'
services:
  zookeeper:
    image: confluentinc/cp-zookeeper:7.4.1
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
  kafka:
    image: confluentinc/cp-kafka:7.4.1
    depends_on: [zookeeper]
    ports: ["9092:9092"]
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
```

---

# 7) Tips & Production Considerations

- Prefer **Debezium (CDC)** + **Kafka Connect** to publish DB changes to Kafka automatically from outbox (avoids poller races).
    
- Use **transactions** where possible (DB transaction for business + outbox insert).
    
- Design events **idempotently** and version payloads.
    
- Keep compensating actions **simple & automatable**.
    
- Monitor dead-letter topics for failed events needing manual intervention.
    
- Use **sagas/orchestration** if you need centralized control (less eventual consistency complexity for complex flows).
    

---

If you want, I can:

- generate a **complete starter repo** structure for OrderService and PaymentService (pom, config, entities, controllers), or
    
- draw a more detailed **Mermaid sequence** showing 10 requests and the compensating steps, or
    
- show how to implement the **Outbox using Debezium** with example connector config.
    

Which of those would you like next?