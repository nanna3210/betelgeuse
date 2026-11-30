---
notion_page_id: 3f5db6aa-17a8-813b-9310-ea9e2c194c34
---
Alright—here’s a **production-style, GitHub-ready project structure** for a **Kafka-based Saga banking system**. It’s opinionated, layered, and includes **idempotency, compensation, outbox, saga state persistence, and resiliency hooks**.

---

# 📦 Repo Layout (Monorepo)

```text
banking-saga/
├── docker/
│   ├── docker-compose.yml
│   └── init-kafka.sh
├── common/
│   ├── pom.xml
│   └── src/main/java/com/bank/common/
│       ├── event/TransferEvent.java
│       ├── event/EventType.java
│       ├── outbox/OutboxEvent.java
│       ├── util/JsonUtil.java
│       └── config/KafkaTopics.java
├── order-service/
├── risk-service/
├── payment-service/
├── ledger-service/
├── notification-service/
└── README.md
```

> Each service is an independent Spring Boot app with its own DB.

---

# 🐳 Docker (Kafka + DBs)

**docker/docker-compose.yml**

```yaml
version: '3.8'
services:
  zookeeper:
    image: confluentinc/cp-zookeeper:7.5.0
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181

  kafka:
    image: confluentinc/cp-kafka:7.5.0
    depends_on: [zookeeper]
    ports: ["9092:9092"]
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

  mysql-order:
    image: mysql:8
    environment: { MYSQL_ROOT_PASSWORD: root, MYSQL_DATABASE: orderdb }
    ports: ["3307:3306"]

  mysql-payment:
    image: mysql:8
    environment: { MYSQL_ROOT_PASSWORD: root, MYSQL_DATABASE: paymentdb }
    ports: ["3308:3306"]

  mysql-ledger:
    image: mysql:8
    environment: { MYSQL_ROOT_PASSWORD: root, MYSQL_DATABASE: ledgerdb }
    ports: ["3309:3306"]
```

---

# 🧱 Common Module (events + outbox)

**common/src/.../event/TransferEvent.java**

```java
package com.bank.common.event;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class TransferEvent {
    private String sagaId;
    private EventType type;   // INIT, RISK_PASSED, DEBIT_DONE, CREDIT_DONE, FAILED, ...
    private String fromAccount;
    private String toAccount;
    private double amount;
    private String reason;    // for failures
}
```

**EventType.java**

```java
public enum EventType {
    INIT, RISK_PASSED, RISK_FAILED,
    DEBIT_DONE, DEBIT_FAILED,
    CREDIT_DONE, CREDIT_FAILED,
    LEDGER_DONE, COMPLETED, FAILED
}
```

**OutboxEvent.java**

```java
@Entity
@Table(name = "outbox")
@Data
public class OutboxEvent {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String aggregateId; // sagaId
    private String topic;
    private String key;
    @Lob
    private String payload;
    private String status; // NEW, SENT
    private LocalDateTime createdAt;
}
```

**KafkaTopics.java**

```java
public class KafkaTopics {
    public static final String TRANSFER = "transfer-events";
    public static final String DLQ = "transfer-dlq";
}
```

---

# 🧪 Order Service (Saga Initiator + Outbox)

**order-service structure**

```text
order-service/
├── controller/OrderController.java
├── service/OrderService.java
├── saga/SagaState.java
├── repo/SagaRepository.java
├── outbox/OutboxRepository.java
├── outbox/OutboxPublisher.java
└── config/KafkaConfig.java
```

**SagaState.java**

```java
@Entity
@Data
public class SagaState {
    @Id
    private String sagaId;
    private String status;        // STARTED, COMPLETED, FAILED
    private String currentStep;   // INIT, RISK, DEBIT...
    private LocalDateTime updatedAt;
}
```

**OrderController.java**

```java
@RestController
@RequestMapping("/transfers")
@RequiredArgsConstructor
public class OrderController {
    private final OrderService service;

    @PostMapping
    public ResponseEntity<?> start(@RequestBody TransferRequest req) {
        String sagaId = service.start(req);
        return ResponseEntity.accepted().body(Map.of("sagaId", sagaId));
    }
}
```

**OrderService.java (Outbox pattern)**

```java
@Service
@RequiredArgsConstructor
public class OrderService {
    private final SagaRepository sagaRepo;
    private final OutboxRepository outboxRepo;

    @Transactional
    public String start(TransferRequest req) {
        String sagaId = UUID.randomUUID().toString();

        sagaRepo.save(new SagaState(sagaId, "STARTED", "INIT", LocalDateTime.now()));

        TransferEvent evt = TransferEvent.builder()
                .sagaId(sagaId)
                .type(EventType.INIT)
                .fromAccount(req.getFrom())
                .toAccount(req.getTo())
                .amount(req.getAmount())
                .build();

        OutboxEvent ob = new OutboxEvent();
        ob.setAggregateId(sagaId);
        ob.setTopic(KafkaTopics.TRANSFER);
        ob.setKey(sagaId);
        ob.setPayload(JsonUtil.toJson(evt));
        ob.setStatus("NEW");
        ob.setCreatedAt(LocalDateTime.now());

        outboxRepo.save(ob);
        return sagaId;
    }
}
```

**OutboxPublisher.java (reliable publishing)**

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class OutboxPublisher {

    private final OutboxRepository repo;
    private final KafkaTemplate<String, String> kafka;

    @Scheduled(fixedDelay = 2000)
    @Transactional
    public void publish() {
        List<OutboxEvent> events = repo.findTop100ByStatus("NEW");
        for (OutboxEvent e : events) {
            kafka.send(e.getTopic(), e.getKey(), e.getPayload());
            e.setStatus("SENT");
        }
    }
}
```

---

# 🛡️ Risk Service (velocity + risk score)

```java
@KafkaListener(topics = KafkaTopics.TRANSFER, groupId = "risk")
@Transactional
public void onEvent(String payload) {
    TransferEvent e = JsonUtil.fromJson(payload, TransferEvent.class);
    if (e.getType() != EventType.INIT) return;

    boolean risky = riskCheck(e);
    TransferEvent next = e.toBuilder()
        .type(risky ? EventType.RISK_FAILED : EventType.RISK_PASSED)
        .reason(risky ? "HIGH_RISK" : null)
        .build();

    kafka.send(KafkaTopics.TRANSFER, e.getSagaId(), JsonUtil.toJson(next));
}
```

---

# 💳 Payment Service (Debit + Idempotency + Compensation)

```java
@Entity
class ProcessedEvent {
    @Id private String sagaId;
}
```

```java
@KafkaListener(topics = KafkaTopics.TRANSFER, groupId = "payment")
@Transactional
public void handle(String payload) {
    TransferEvent e = JsonUtil.fromJson(payload, TransferEvent.class);

    if (e.getType() == EventType.RISK_PASSED) {
        if (processedRepo.existsById(e.getSagaId())) return; // idempotent

        try {
            debit(e.getFromAccount(), e.getAmount());
            processedRepo.save(new ProcessedEvent(e.getSagaId()));

            send(e, EventType.DEBIT_DONE);
        } catch (Exception ex) {
            send(e, EventType.DEBIT_FAILED);
        }
    }

    // compensation
    if (e.getType() == EventType.FAILED && "DEBIT_DONE".equals(e.getReason())) {
        credit(e.getFromAccount(), e.getAmount());
    }
}

private void send(TransferEvent e, EventType type) {
    kafka.send(KafkaTopics.TRANSFER, e.getSagaId(),
        JsonUtil.toJson(e.toBuilder().type(type).build()));
}
```

---

# 📒 Ledger Service (finalization)

```java
@KafkaListener(topics = KafkaTopics.TRANSFER, groupId = "ledger")
@Transactional
public void handle(String payload) {
    TransferEvent e = JsonUtil.fromJson(payload, TransferEvent.class);

    if (e.getType() == EventType.DEBIT_DONE) {
        recordLedger(e);
        kafka.send(KafkaTopics.TRANSFER, e.getSagaId(),
            JsonUtil.toJson(e.toBuilder().type(EventType.LEDGER_DONE).build()));
    }
}
```

---

# 📣 Notification Service

```java
@KafkaListener(topics = KafkaTopics.TRANSFER, groupId = "notify")
public void notify(String payload) {
    TransferEvent e = JsonUtil.fromJson(payload, TransferEvent.class);

    if (e.getType() == EventType.COMPLETED) {
        sendSuccess(e);
    }
    if (e.getType() == EventType.FAILED) {
        sendFailure(e);
    }
}
```

---

# ⚙️ Kafka Config (all services)

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9092
    consumer:
      group-id: ${spring.application.name}
      auto-offset-reset: earliest
      enable-auto-commit: false
    listener:
      ack-mode: record
    producer:
      acks: all
      retries: 5
```

---

# 🧯 Resiliency

- **Retries**: `@Retryable` or Kafka retries
    
- **DLQ**: route failures to `transfer-dlq`
    
- **Idempotency**: `ProcessedEvent` table
    
- **Outbox**: prevents dual-write issues
    
- **SagaState**: recover progress after crash
    
- **Circuit breaker**: integrate **Resilience4j**
    

---

# 🧠 Flow Summary

```text
INIT → RISK → DEBIT → LEDGER → COMPLETED
             ↓
           FAILED → COMPENSATE
```

---

# 📘 README (what to include)

- How to run `docker-compose up`
    
- Start services in order
    
- Sample POST:
    

```bash
curl -X POST http://localhost:8080/transfers \
-H "Content-Type: application/json" \
-d '{"from":"A1","to":"B1","amount":100}'
```

- Expected event flow
    

---

# 🚀 What makes this “production-grade”

✔ Decoupled services  
✔ Event-driven (Kafka)  
✔ Outbox pattern  
✔ Idempotency  
✔ Compensation  
✔ Saga persistence  
✔ Retry + DLQ

---

If you want next, I can:

- Convert this into a **ready GitHub repo with pom.xml for each service**
    
- Or add **Kubernetes + Helm deployment** for real-world setup 🔥