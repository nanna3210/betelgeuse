---
notion_page_id: 3f5db6aa-17a8-815f-adf2-ca931f8aecbe
---
# Lecture 7 — Implementing the Outbox Pattern 🚀

Excellent. Now we're at the **most important practical part so far**.

You've already seen the problem experimentally:

```text
             ┌──────────────┐
             │ Order Service│
             └──────┬───────┘
                    │
             ┌──────┴───────┐
             ↓              ↓
        PostgreSQL        Kafka
             │              │
          SUCCESS         FAILURE
             │              │
             └──────┬───────┘
                    ↓
              INCONSISTENCY
```

Now we're going to change the architecture to:

```text
                 Order Service
                      │
                      ↓
                PostgreSQL
               /          \
              ↓            ↓
          orders       outbox_event
                           │
                           │
                       later...
                           ↓
                         CDC
                           ↓
                         Kafka
                           ↓
                    Payment Service
```

The **key idea** is:

> The Order Service will no longer publish directly to Kafka as part of creating the order.

Instead, it will write the **event into the database**.

---

# 1. What exactly are we implementing?

Our current code is roughly:

```java
@Transactional
public UUID createOrder(...) {

    Order order = orderRepository.save(order);

    OrderCreatedEvent event = ...;

    orderEventProducer.publish(event);

    return order.getId();
}
```

We're going to change it to:

```java
@Transactional
public UUID createOrder(...) {

    Order order = orderRepository.save(order);

    OrderCreatedEvent event = ...;

    outboxRepository.save(...);

    return order.getId();
}
```

Notice:

### Kafka disappeared from `createOrder()`.

That's intentional.

The transaction becomes:

```text
BEGIN
  │
  ├── INSERT orders
  │
  ├── INSERT outbox_event
  │
COMMIT
```

Both records are controlled by **the same PostgreSQL transaction**.

---

# 2. Our new database structure

Currently:

```text
order-db
    │
    └── orders
```

We'll add:

```text
order-db
    │
    ├── orders
    │
    └── outbox_event
```

Eventually:

```text
order-db
    │
    ├── orders
    │
    └── outbox_event
              │
              ↓
             WAL
              │
              ↓
           Debezium
              │
              ↓
            Kafka
```

---

# 3. First: Design the Outbox table

Let's create:

```text
outbox_event
```

A good starting schema:

```text
id
aggregate_type
aggregate_id
event_type
payload
created_at
```

For example:

|Column|Example|
|---|---|
|`id`|`event UUID`|
|`aggregate_type`|`Order`|
|`aggregate_id`|`order UUID`|
|`event_type`|`OrderCreated`|
|`payload`|JSON|
|`created_at`|timestamp|

Why do we need all these?

We'll go through them one by one.

---

# 4. `id`

Every event needs its own unique identifier.

Example:

```text
event id:

550e8400-e29b-41d4-a716-446655440000
```

This is **not** the Order ID.

We have:

```text
Order ID
    ↓
identifies the business entity

Event ID
    ↓
identifies this particular event
```

That's extremely useful later for **idempotency**.

For example:

```text
event_id = abc123
```

If Payment Service receives:

```text
abc123
abc123
abc123
```

it can recognize:

> "I've already processed this event."

We'll implement that later.

---

# 5. `aggregate_type`

For our application:

```text
Order
```

Eventually we could have:

```text
Order
Payment
Customer
Inventory
```

So:

```text
aggregate_type = Order
```

---

# 6. `aggregate_id`

This is the ID of the business object that generated the event.

For our event:

```text
aggregate_type = Order
aggregate_id   = 9a7c...
```

That means:

> This event belongs to Order `9a7c...`.

---

# 7. `event_type`

For us:

```text
OrderCreated
```

Later:

```text
OrderConfirmed
OrderCancelled
PaymentCompleted
PaymentFailed
InventoryReserved
InventoryReleased
```

---

# 8. `payload`

This contains the actual event data.

Example:

```json
{
  "orderId": "123...",
  "customerId": "456...",
  "amount": 1500.00
}
```

We'll store this as PostgreSQL `jsonb`.

That's important because eventually Debezium will read this record and publish it to Kafka.

---

# 9. Create the Entity

Create:

```text
order-service
└── outbox
    └── OutboxEvent.java
```

Use:

```java
@Entity
@Table(
    name = "outbox_event",
    indexes = {
        @Index(name = "idx_outbox_created_at", columnList = "created_at"),
        @Index(
            name = "idx_outbox_aggregate",
            columnList = "aggregate_type, aggregate_id"
        )
    }
)
@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OutboxEvent {

    @Id
    private UUID id;

    @Column(name = "aggregate_type", nullable = false, length = 100)
    private String aggregateType;

    @Column(name = "aggregate_id", nullable = false)
    private UUID aggregateId;

    @Column(name = "event_type", nullable = false, length = 100)
    private String eventType;

    @Column(name = "payload", nullable = false, columnDefinition = "jsonb")
    private String payload;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;
}
```

---

# 10. Why `String payload`?

You might ask:

> "Why aren't we storing `OrderCreatedEvent` directly?"

Because the database doesn't understand our Java object.

We serialize:

```text
Java object
     ↓
JSON
     ↓
PostgreSQL jsonb
```

For example:

```java
OrderCreatedEvent
```

becomes:

```json
{
  "orderId": "...",
  "customerId": "...",
  "amount": 1500
}
```

Later:

```text
PostgreSQL JSON
      ↓
Debezium
      ↓
Kafka
      ↓
Payment Service
```

---

# 11. Create the Repository

```java
public interface OutboxEventRepository
        extends JpaRepository<OutboxEvent, UUID> {
}
```

Simple.

---

# 12. Add Jackson

Your Order Service already needs Jackson because we're working with JSON.

We'll inject:

```java
private final ObjectMapper objectMapper;
```

Spring Boot automatically configures it.

---

# 13. Now change `OrderService`

This is the important part.

Your service should become conceptually:

```java
@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final OutboxEventRepository outboxEventRepository;
    private final ObjectMapper objectMapper;

    @Transactional
    public UUID createOrder(
            UUID customerId,
            BigDecimal amount
    ) {

        // 1. Create Order

        Order order = new Order();

        order.setCustomerId(customerId);
        order.setAmount(amount);
        order.setStatus(OrderStatus.CREATED);

        Order savedOrder =
                orderRepository.save(order);


        // 2. Create Event

        OrderCreatedEvent event =
                new OrderCreatedEvent(
                        savedOrder.getId(),
                        savedOrder.getCustomerId(),
                        savedOrder.getAmount()
                );


        // 3. Store Event in Outbox

        try {

            String payload =
                    objectMapper.writeValueAsString(event);

            OutboxEvent outboxEvent =
                    OutboxEvent.builder()
                            .id(UUID.randomUUID())
                            .aggregateType("Order")
                            .aggregateId(savedOrder.getId())
                            .eventType("OrderCreated")
                            .payload(payload)
                            .createdAt(Instant.now())
                            .build();

            outboxEventRepository.save(outboxEvent);

        } catch (JsonProcessingException e) {

            throw new IllegalStateException(
                    "Failed to serialize OrderCreatedEvent",
                    e
            );
        }


        return savedOrder.getId();
    }
}
```

---

# 14. Look carefully at the transaction

This is the heart of the Outbox Pattern.

```java
@Transactional
public UUID createOrder(...) {
```

Inside:

```java
orderRepository.save(order);
```

and:

```java
outboxEventRepository.save(outboxEvent);
```

are participating in the **same database transaction**.

Conceptually:

```text
BEGIN
  │
  ├── INSERT INTO orders
  │
  ├── INSERT INTO outbox_event
  │
COMMIT
```

---

# 15. Test success

Start:

```text
Kafka
PostgreSQL
Order Service
Payment Service
```

Call:

```text
POST /orders
```

Then:

```sql
SELECT * FROM orders;
```

You should have:

```text
order
----------------
order-123
```

And:

```sql
SELECT * FROM outbox_event;
```

You should see:

```text
id          | aggregate_type | aggregate_id | event_type   | payload
------------+----------------+--------------+--------------+----------------
event-123   | Order          | order-123    | OrderCreated | {...}
```

---

# 16. VERY IMPORTANT: Payment Service will NOT receive the event now

You might see:

```text
Order Service
     |
     ↓
PostgreSQL
     |
     ├── orders
     └── outbox_event
```

but:

```text
Kafka
   ↓
nothing
```

And that's **correct**.

We intentionally removed:

```java
orderEventProducer.publish(event);
```

because **CDC hasn't been implemented yet**.

Our pipeline currently ends at:

```text
Order
  ↓
Outbox
```

---

# 17. Now test the most important property

Stop Kafka completely:

```bash
docker stop kafka
```

Then create an order.

What should happen?

### The Order should still be created.

Because our transaction no longer depends on Kafka.

We have:

```text
Order Service
     |
     ↓
PostgreSQL
     |
     ├── orders       ← SUCCESS
     │
     └── outbox_event ← SUCCESS
```

Kafka is completely irrelevant to this transaction.

---

# 18. This is the key difference

### OLD architecture

```text
@Transactional
     |
     ├── DB
     |
     └── Kafka
```

Problem:

```text
DB ≠ Kafka
```

### NEW architecture

```text
@Transactional
     |
     ├── orders
     |
     └── outbox_event
```

Both are:

```text
PostgreSQL
```

Therefore:

```text
DB transaction
     |
     ├── Order
     └── Event
```

is atomic.

---

# 19. Test rollback

Now let's prove it.

Temporarily introduce an exception **after** saving the outbox:

```java
outboxEventRepository.save(outboxEvent);

throw new RuntimeException("TEST ROLLBACK");
```

Call:

```text
POST /orders
```

Then:

```sql
SELECT * FROM orders;
```

The new order should **not exist**.

And:

```sql
SELECT * FROM outbox_event;
```

The corresponding event should **also not exist**.

Because:

```text
BEGIN
  ↓
INSERT order       SUCCESS
  ↓
INSERT outbox      SUCCESS
  ↓
EXCEPTION
  ↓
ROLLBACK
```

Therefore:

```text
Order       → ROLLED BACK
Outbox      → ROLLED BACK
```

This is the fundamental guarantee we're after.

**Remove the test exception afterward.**

---

# 20. What we've achieved

We've transformed:

```text
Order Service
     |
     ├────→ PostgreSQL
     |
     └────→ Kafka
```

into:

```text
Order Service
     |
     ↓
PostgreSQL Transaction
     |
     ├────→ orders
     |
     └────→ outbox_event
```

The remaining problem is:

> **How does `outbox_event` get from PostgreSQL to Kafka?**

That's where **CDC + Debezium** enters.

---

# 21. The next architecture

We're going to build:

```text
                       Order Service
                            │
                            ↓
                      PostgreSQL
                     /          \
                    ↓            ↓
                 orders       outbox_event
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
                          Payment Service
```

And eventually your Payment Service will again receive:

```text
OrderCreatedEvent
```

But this time the application itself never called:

```java
kafkaTemplate.send(...)
```

for the order creation.

That's the beauty of the architecture.

---

# ⚠️ One important production consideration

For this first implementation, we're using:

```yaml
ddl-auto: update
```

That's fine for learning.

Before we get to the production-grade version, we'll replace that with **Flyway migrations**, so our schema is explicitly version-controlled:

```text
V1__create_orders.sql
V2__create_outbox_event.sql
```

We'll also improve the Outbox model before calling it "industry standard":

- event schema/version
    
- headers/metadata
    
- aggregate type/id
    
- event ID
    
- timestamps
    
- JSON payload
    
- indexing
    
- retention/deletion strategy
    
- transaction boundaries
    
- failure handling
    

We won't pretend a six-column table is the entire production Outbox implementation.

---

## Your Lecture 7 Practice

Do these in order:

-  Create `OutboxEvent`
    
-  Create `OutboxEventRepository`
    
-  Add `ObjectMapper`
    
-  Remove direct Kafka publishing from `OrderService`
    
-  Save `Order`
    
-  Save `OutboxEvent`
    
-  Verify both tables
    
-  Stop Kafka
    
-  Create an order
    
-  Verify the order and outbox record still exist
    
-  Add a temporary exception after both saves
    
-  Verify **both rollback**
    
-  Remove the exception
    

### Expected final state

With Kafka stopped:

```text
POST /orders
      ↓
Order DB
 ┌───────────────┐
 │ orders        │ ← record
 │ outbox_event  │ ← record
 └───────────────┘

Kafka
  X

Payment Service
  X
```

That's **exactly what we want at this stage**.

Once this works, the next lecture is **Lecture 8 — PostgreSQL WAL + Debezium CDC**, where we'll configure your existing Docker environment to watch `order-db` and start moving the Outbox record into Kafka.