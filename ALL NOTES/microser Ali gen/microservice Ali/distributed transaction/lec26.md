---
notion_page_id: 3f5db6aa-17a8-8122-994d-f92929095c6f
---
# Lecture 12 — Saga Pattern with Choreography

Now we reach the **main distributed transaction problem**.

So far, everything works:

```text
Order Service
     ↓
Order DB
     ↓
Outbox + Debezium
     ↓
Kafka
     ↓
Payment Service
     ↓
Payment DB
```

But suppose this happens:

```text
Order created successfully       ✅
Payment created successfully     ✅
```

Easy.

Now suppose:

```text
Order created successfully       ✅
Payment fails                    ❌
```

Can we do this?

```sql
ROLLBACK ORDER;
```

❌ **No.**

The Order DB transaction has already committed.

That is where the **Saga Pattern** comes in.

---

# 1. What is a Saga?

A Saga is a sequence of **local transactions**.

```text
Local Transaction 1
        ↓
Local Transaction 2
        ↓
Local Transaction 3
```

Each service commits to its own database.

For example:

```text
Order Service             Payment Service

Order DB                   Payment DB

CREATE ORDER              CREATE PAYMENT
COMMIT                    COMMIT
```

There is no global transaction:

```text
BEGIN

Order DB
Payment DB

COMMIT
```

Instead:

```text
Order Transaction
       ↓
COMMIT
       ↓
Payment Transaction
       ↓
COMMIT
```

If something later fails, we execute a **compensating transaction**.

---

# 2. Our first Saga

We will initially keep the Saga simple:

```text
CREATE ORDER
      ↓
CREATE PAYMENT
      ↓
SUCCESS
```

If payment fails:

```text
CREATE ORDER
      ↓
CREATE PAYMENT
      ↓
FAIL
      ↓
COMPENSATE
      ↓
CANCEL ORDER
```

So:

```text
OrderCreated
      ↓
Payment Service
      ↓
PaymentFailed
      ↓
Order Service
      ↓
OrderCancelled
```

This is a **Choreography-based Saga**.

---

# 3. What is choreography?

There is no central controller.

```text
                ❌ SagaManager
                ❌ Orchestrator
                ❌ Central Service
```

Instead:

```text
Order Service
      │
      │ OrderCreated
      ▼
Payment Service
      │
      │ PaymentCompleted
      │ OR
      │ PaymentFailed
      ▼
Order Service
```

Each service reacts to events.

Think of it like:

```text
Service A:
"I did my work."
       ↓ event

Service B:
"I heard that. I will do my work."
       ↓ event

Service C:
"I heard that. I will do my work."
```

That is choreography.

---

# 4. Our Saga events

We're going to have:

```text
OrderCreated
```

Then either:

```text
PaymentCompleted
```

or:

```text
PaymentFailed
```

Then potentially:

```text
OrderCancelled
```

The flow:

## Success

```text
OrderCreated
      ↓
Payment Service
      ↓
PaymentCompleted
      ↓
Order Service
      ↓
OrderConfirmed
```

## Failure

```text
OrderCreated
      ↓
Payment Service
      ↓
PaymentFailed
      ↓
Order Service
      ↓
OrderCancelled
```

---

# 5. IMPORTANT: Payment Service now needs an Outbox

This is the next major step.

Currently Payment Service:

```text
Kafka
  ↓
Payment Service
  ↓
Payment DB
```

Now Payment Service must publish:

```text
PaymentCompleted
```

or:

```text
PaymentFailed
```

Should we do this?

```java
paymentRepository.save(payment);

kafkaTemplate.send(...);
```

❌ No.

That recreates the original distributed transaction problem.

Suppose:

```text
Payment DB COMMIT
        ↓
💥 Kafka is down
```

Then:

```text
Payment exists
```

but:

```text
PaymentCompleted event does not exist
```

The Saga gets stuck.

Therefore:

# Every service that changes its DB and publishes an event needs its own Outbox.

So:

```text
Order Service
    │
    ├── Order DB
    │
    └── Order Outbox


Payment Service
    │
    ├── Payment DB
    │
    └── Payment Outbox
```

---

# 6. Our architecture is becoming realistic

```text
                        ORDER SERVICE
                             │
                             ▼
                    ┌─────────────────┐
                    │    Order DB     │
                    │                 │
                    │ orders          │
                    │ outbox_event    │
                    └────────┬────────┘
                             │
                          Debezium
                             │
                             ▼
                           Kafka
                             │
                      OrderCreated
                             │
                             ▼
                       PAYMENT SERVICE
                             │
                             ▼
                    ┌─────────────────┐
                    │   Payment DB    │
                    │                 │
                    │ payments        │
                    │ outbox_event    │
                    └────────┬────────┘
                             │
                          Debezium
                             │
                             ▼
                           Kafka
                             │
                 PaymentCompleted / Failed
                             │
                             ▼
                        ORDER SERVICE
```

This is starting to look like a real Saga.

---

# 7. Our first task: Payment Outbox

We'll create an `outbox_event` table inside:

```text
payment_db
```

Remember:

```text
order_db.outbox_event
        ≠
payment_db.outbox_event
```

Each service owns its own Outbox.

---

# 8. Payment Outbox Entity

We could duplicate the Outbox entity.

But since you already created a **common module**, we should reuse common concepts carefully.

However, I recommend that for now:

```text
Common module
     │
     ├── Event DTOs
     │
     └── Shared value objects
```

But:

```text
JPA Entity
Repository
```

should remain inside each service.

Why?

Because:

```text
Order Service persistence
          ≠
Payment Service persistence
```

So create inside Payment Service:

```text
payment-service
└── src/main/java
    └── ...
        └── outbox
            ├── OutboxEvent.java
            └── OutboxEventRepository.java
```

---

# 9. Payment Outbox Entity

Use this:

```java
package com.example.paymentservice.outbox;

import jakarta.persistence.*;
import lombok.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "outbox_event")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OutboxEvent {

    @Id
    private UUID id;

    @Column(name = "aggregate_type", nullable = false)
    private String aggregateType;

    @Column(name = "aggregate_id", nullable = false)
    private UUID aggregateId;

    @Column(name = "event_type", nullable = false)
    private String eventType;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String payload;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;
}
```

Notice:

```text
Same structure as Order Outbox
```

That is intentional.

Both services are implementing the **Transactional Outbox Pattern**.

---

# 10. Payment Outbox Repository

```java
package com.example.paymentservice.outbox;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface OutboxEventRepository
        extends JpaRepository<OutboxEvent, UUID> {
}
```

---

# 11. Add Payment Event DTOs to Common Module

You already have:

```text
common-module
    │
    └── OrderCreatedEvent
```

Now add:

```text
PaymentCompletedEvent
PaymentFailedEvent
```

Let's define:

## PaymentCompletedEvent

```java
public record PaymentCompletedEvent(
        UUID paymentId,
        UUID orderId,
        UUID customerId,
        BigDecimal amount
) {
}
```

And:

## PaymentFailedEvent

```java
public record PaymentFailedEvent(
        UUID paymentId,
        UUID orderId,
        UUID customerId,
        BigDecimal amount,
        String reason
) {
}
```

---

# 12. Change the Payment Service transaction

Currently:

```text
Kafka
  ↓
PaymentService
  ↓
INSERT payment
```

Now:

```text
Kafka
  ↓
PaymentService

BEGIN TRANSACTION
     │
     ├── INSERT payment
     │
     └── INSERT outbox_event

COMMIT
```

This is extremely important.

We want:

```text
Payment + PaymentCompleted Event
```

to be atomic.

---

# 13. Payment success implementation

Update `PaymentService`:

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final OutboxEventRepository outboxEventRepository;
    private final ObjectMapper objectMapper;

    @Transactional
    public Payment createPayment(OrderCreatedEvent event) {

        Optional<Payment> existing =
                paymentRepository.findByOrderId(event.orderId());

        if (existing.isPresent()) {

            log.info(
                    "Duplicate OrderCreatedEvent ignored. orderId={}",
                    event.orderId()
            );

            return existing.get();
        }

        Payment payment = new Payment();

        payment.setOrderId(event.orderId());
        payment.setCustomerId(event.customerId());
        payment.setAmount(event.amount());

        /*
         * For now:
         * simulate successful payment.
         */
        payment.setStatus(PaymentStatus.COMPLETED);

        Payment savedPayment =
                paymentRepository.save(payment);

        PaymentCompletedEvent completedEvent =
                new PaymentCompletedEvent(
                        savedPayment.getId(),
                        savedPayment.getOrderId(),
                        savedPayment.getCustomerId(),
                        savedPayment.getAmount()
                );

        try {

            String payload =
                    objectMapper.writeValueAsString(
                            completedEvent
                    );

            OutboxEvent outboxEvent =
                    OutboxEvent.builder()
                            .id(UUID.randomUUID())
                            .aggregateType("Payment")
                            .aggregateId(savedPayment.getId())
                            .eventType("PaymentCompleted")
                            .payload(payload)
                            .createdAt(Instant.now())
                            .build();

            outboxEventRepository.save(outboxEvent);

        } catch (JsonProcessingException e) {

            throw new RuntimeException(
                    "Failed to serialize PaymentCompletedEvent",
                    e
            );
        }

        log.info(
                "Payment completed and outbox event created. paymentId={}",
                savedPayment.getId()
        );

        return savedPayment;
    }
}
```

---

# 14. Understand the transaction

This:

```java
@Transactional
```

creates one Payment DB transaction:

```text
BEGIN
    │
    ├── INSERT INTO payments
    │
    ├── INSERT INTO outbox_event
    │
COMMIT
```

Therefore:

### Case A — Success

```text
Payment inserted             ✅
Outbox inserted              ✅
COMMIT                       ✅
```

### Case B — Serialization failure

Suppose:

```java
objectMapper.writeValueAsString(...)
```

throws an exception.

Then:

```text
Payment inserted             ❌
Outbox inserted              ❌
ROLLBACK                     ✅
```

That is exactly what we want.

---

# 15. Payment Debezium connector

Now Debezium needs to watch:

```text
payment-db
```

We cannot use the Order connector for this.

We'll create a second connector:

```text
order-db
   ↓
order-db-connector

payment-db
   ↓
payment-db-connector
```

---

# 16. IMPORTANT: Docker networking

Your Kafka Connect container connects using Docker networking.

So NOT:

```text
localhost:5433
```

Instead:

```text
payment-db:5432
```

Because Kafka Connect is another Docker container.

---

# 17. Payment Connector JSON

Create:

```text
payment-connector.json
```

```json
{
  "name": "payment-db-connector",
  "config": {

    "connector.class":
      "io.debezium.connector.postgresql.PostgresConnector",

    "database.hostname": "payment-db",

    "database.port": "5432",

    "database.user": "payment_user",

    "database.password": "payment_password",

    "database.dbname": "payment_db",

    "topic.prefix": "paymentdb",

    "plugin.name": "pgoutput",

    "slot.name": "paymentdb_slot",

    "publication.name": "paymentdb_publication",

    "publication.autocreate.mode": "filtered",

    "table.include.list":
      "public.outbox_event",

    "snapshot.mode": "initial",

    "transforms": "outbox",

    "transforms.outbox.type":
      "io.debezium.transforms.outbox.EventRouter",

    "transforms.outbox.route.by.field":
      "event_type",

    "transforms.outbox.table.field.event.key":
      "aggregate_id",

    "transforms.outbox.table.field.event.payload":
      "payload"
  }
}
```

This is basically the same pattern as Order Service.

---

# 18. BUT Debezium needs logical replication enabled

Your Payment PostgreSQL container also needs:

```yaml
command:
  - "postgres"
  - "-c"
  - "wal_level=logical"
```

So:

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

  command:
    - "postgres"
    - "-c"
    - "wal_level=logical"

  volumes:
    - payment-db-data:/var/lib/postgresql/data
```

If your Order DB already has:

```text
wal_level=logical
```

the Payment DB needs it too.

---

# 19. Register the Payment connector

After restarting Docker Compose:

```bash
docker compose up -d
```

Check Kafka Connect:

```bash
curl http://localhost:8083/connectors
```

You should see:

```text
order-db-connector
```

Now register Payment:

```bash
curl -X POST \
  http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d @payment-connector.json
```

For PowerShell:

```powershell
Invoke-RestMethod `
  -Method Post `
  -Uri "http://localhost:8083/connectors" `
  -ContentType "application/json" `
  -InFile "payment-connector.json"
```

Check:

```bash
curl http://localhost:8083/connectors/payment-db-connector/status
```

You want:

```text
RUNNING
```

---

# 20. Now test the Saga flow

Create:

```text
POST /orders
```

You should get:

```text
Order Service
    ↓
Order DB
    ↓
Order Outbox
    ↓
Debezium
    ↓
Kafka
    ↓
outbox.event.OrderCreated
    ↓
Payment Service
    ↓
Payment DB
    ├── payments
    │
    └── outbox_event
             ↓
          Debezium
             ↓
          Kafka
             ↓
outbox.event.PaymentCompleted
```

🎉

At this point, Payment Service is no longer just a consumer.

It is:

```text
Consumer
   +
Database owner
   +
Event producer
```

And it does all this safely using:

```text
Payment DB Transaction
        │
        ├── Payment
        │
        └── Outbox Event
```

---

# 21. What happens next?

Now Order Service should consume:

```text
outbox.event.PaymentCompleted
```

and confirm the Order.

So:

```text
PaymentCompleted
        ↓
Order Service
        ↓
Order status = CONFIRMED
```

Then our successful Saga becomes:

```text
OrderCreated
      ↓
PaymentCompleted
      ↓
OrderConfirmed
```

---

# 22. But first, complete this phase

Your **Lecture 12 practical task** is:

## Payment Service

-  Add `OutboxEvent`
    
-  Add `OutboxEventRepository`
    
-  Add `PaymentCompletedEvent` to common module
    
-  Add `PaymentFailedEvent` to common module
    
-  Save Payment + Outbox Event in the same `@Transactional` method
    

## Infrastructure

-  Enable `wal_level=logical` for Payment DB
    
-  Create `payment-db-connector`
    
-  Add Debezium Outbox Event Router
    

## Test

After:

```text
POST /orders
```

verify:

### Payment DB

```sql
SELECT * FROM payments;
```

and:

```sql
SELECT * FROM outbox_event;
```

You should see both records.

Then check Kafdrop for:

```text
outbox.event.PaymentCompleted
```

---

# The key lesson of Lecture 12

We now have **two services independently using the Transactional Outbox Pattern**:

```text
ORDER SERVICE

Transaction:
    Order
      +
    OrderCreated Outbox Event
```

and:

```text
PAYMENT SERVICE

Transaction:
    Payment
      +
    PaymentCompleted Outbox Event
```

That's how we safely extend a distributed workflow without trying to make all databases participate in one giant transaction.

---

## Next step after this works

We'll continue the Saga:

```text
OrderCreated
      ↓
PaymentCompleted
      ↓
Order Service consumes event
      ↓
Order CONFIRMED
```

Then we'll deliberately simulate:

```text
PaymentFailed
```

and implement the first real **compensating transaction**:

```text
OrderCreated
      ↓
PaymentFailed
      ↓
Order CANCELLED
```

That is where you'll really start seeing how a distributed transaction is handled in practice.