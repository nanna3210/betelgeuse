---
notion_page_id: 3f5db6aa-17a8-812c-829e-db3bcd79f783
---
# Lecture 13 — Complete the Success Path: `PaymentCompleted → OrderConfirmed`

Great. At this point, your flow should be:

```text
Order Service
    │
    │ Order + OrderCreated Outbox
    ▼
Order DB
    │
    ▼
Debezium
    │
    ▼
Kafka
    │
    ▼
Payment Service
    │
    │ Payment + PaymentCompleted Outbox
    ▼
Payment DB
    │
    ▼
Debezium
    │
    ▼
Kafka
```

Now we need to complete the Saga's **success path**:

```text
OrderCreated
      ↓
Payment Service
      ↓
PaymentCompleted
      ↓
Order Service
      ↓
Order CONFIRMED
```

---

# 1. First understand what we're doing

Currently, after payment succeeds:

```text
Order DB:

Order
├── orderId
├── customerId
├── amount
└── status = CREATED
```

Payment Service processes it:

```text
Payment
├── paymentId
├── orderId
├── amount
└── status = COMPLETED
```

But the Order is still:

```text
CREATED
```

We now want:

```text
PaymentCompleted
       ↓
Order Service
       ↓
Order status = CONFIRMED
```

---

# 2. Final success flow

```text
┌────────────────────┐
│   Order Service    │
└─────────┬──────────┘
          │
          │ Create Order
          ▼
┌────────────────────┐
│     Order DB       │
│                    │
│ Order = CREATED    │
│ Outbox Event       │
└─────────┬──────────┘
          │
          ▼
       Debezium
          │
          ▼
        Kafka
          │
          │ OrderCreated
          ▼
┌────────────────────┐
│  Payment Service   │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│    Payment DB      │
│                    │
│ Payment=COMPLETED  │
│ Outbox Event       │
└─────────┬──────────┘
          │
          ▼
       Debezium
          │
          ▼
        Kafka
          │
          │ PaymentCompleted
          ▼
┌────────────────────┐
│   Order Service    │
└─────────┬──────────┘
          │
          ▼
 Order = CONFIRMED
```

---

# 3. Add `CONFIRMED` to OrderStatus

Your Order Service should have something similar to:

```java
public enum OrderStatus {

    CREATED,
    CONFIRMED,
    CANCELLED
}
```

If your enum already has these statuses, don't duplicate them.

The state flow is now:

```text
CREATED
   │
   ├──────────────→ CONFIRMED
   │
   │
   └──────────────→ CANCELLED
```

---

# 4. PaymentCompletedEvent

You already created this in your **common module**:

```java
public record PaymentCompletedEvent(
        UUID paymentId,
        UUID orderId,
        UUID customerId,
        BigDecimal amount
) {
}
```

That is good for now.

The event means:

> Payment Service has successfully completed the payment for this order.

---

# 5. Order Service must consume PaymentCompleted

Create a package:

```text
order-service
└── src/main/java
    └── com.example.orderservice
        └── messaging
            └── PaymentEventConsumer.java
```

Now create:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentEventConsumer {

    private final ObjectMapper objectMapper;
    private final OrderService orderService;

    @KafkaListener(
            topics = "outbox.event.PaymentCompleted",
            groupId = "order-service"
    )
    public void consume(String message) throws Exception {

        log.info(
                "Received raw PaymentCompleted message: {}",
                message
        );

        JsonNode root = objectMapper.readTree(message);

        String payload;

        if (root.isTextual()) {

            payload = root.asText();

        } else if (root.hasNonNull("payload")) {

            payload = root.get("payload").asText();

        } else {

            payload = message;
        }

        PaymentCompletedEvent event =
                objectMapper.readValue(
                        payload,
                        PaymentCompletedEvent.class
                );

        log.info(
                "Received PaymentCompletedEvent: {}",
                event
        );

        orderService.confirmOrder(event.orderId());
    }
}
```

### Why are we using the same parsing logic?

Because your current Debezium/Kafka message format required this:

```java
if (root.isTextual()) {
    payload = root.asText();
} else if (root.hasNonNull("payload")) {
    payload = root.get("payload").asText();
} else {
    payload = message;
}
```

Later, we will **clean this up properly** using a proper event envelope and consistent serialization.

For now, we continue with your working implementation.

---

# 6. Implement `confirmOrder`

Inside your `OrderService`:

```java
@Transactional
public void confirmOrder(UUID orderId) {

    Order order = orderRepository
            .findById(orderId)
            .orElseThrow(() ->
                    new IllegalArgumentException(
                            "Order not found: " + orderId
                    )
            );

    if (order.getStatus() == OrderStatus.CONFIRMED) {

        log.info(
                "Order already confirmed. orderId={}",
                orderId
        );

        return;
    }

    if (order.getStatus() == OrderStatus.CANCELLED) {

        log.warn(
                "Cannot confirm cancelled order. orderId={}",
                orderId
        );

        return;
    }

    order.setStatus(OrderStatus.CONFIRMED);

    orderRepository.save(order);

    log.info(
            "Order confirmed successfully. orderId={}",
            orderId
    );
}
```

---

# 7. Wait — why idempotency again?

Suppose Kafka delivers:

```text
PaymentCompleted(order-101)
```

twice.

First delivery:

```text
CREATED
   ↓
CONFIRMED
```

Second delivery:

```text
CONFIRMED
   ↓
CONFIRMED
```

Nothing bad happens.

That is an **idempotent state transition**.

Your code handles:

```java
if (order.getStatus() == OrderStatus.CONFIRMED) {
    return;
}
```

This is important.

Kafka consumers should generally assume:

```text
Message may arrive more than once
```

---

# 8. Should Order confirmation create another Outbox event?

This is an important architectural question.

You might ask:

> We changed Order DB. Should we also create `OrderConfirmedEvent`?

### The answer:

**Yes, if another service needs to know that the order was confirmed.**

For example:

```text
PaymentCompleted
      ↓
Order Service
      ↓
OrderConfirmed
      ↓
Inventory Service
      ↓
Shipping Service
      ↓
Notification Service
```

But right now, no other service needs it.

So for this exact lecture, we can simply do:

```text
PaymentCompleted
       ↓
Order = CONFIRMED
```

However, in a real Saga, the next step could be:

```text
PaymentCompleted
       ↓
Order CONFIRMED
       +
OrderConfirmed Outbox Event
```

We will add this as the Saga grows.

---

# 9. Test the complete success flow

Start everything:

```text
Zookeeper
Kafka
Kafdrop
Kafka Connect
Order DB
Payment DB
Order Service
Payment Service
```

Then:

```text
POST /orders
```

Expected flow:

```text
1. Order created
       │
       ▼

2. OrderCreated Outbox created
       │
       ▼

3. Debezium reads Order DB WAL
       │
       ▼

4. Kafka: OrderCreated
       │
       ▼

5. Payment Service consumes event
       │
       ▼

6. Payment created
       │
       ▼

7. PaymentCompleted Outbox created
       │
       ▼

8. Debezium reads Payment DB WAL
       │
       ▼

9. Kafka: PaymentCompleted
       │
       ▼

10. Order Service consumes event
       │
       ▼

11. Order = CONFIRMED
```

---

# 10. Verify databases

## Order database

Run:

```sql
SELECT id, customer_id, status
FROM orders;
```

You should see:

```text
orderId        customerId       CONFIRMED
```

## Payment database

```sql
SELECT id, order_id, status
FROM payments;
```

Expected:

```text
paymentId      orderId          COMPLETED
```

---

# 11. Look at Kafdrop

You should now have these important topics:

```text
outbox.event.OrderCreated

outbox.event.PaymentCompleted
```

And the flow is:

```text
outbox.event.OrderCreated
             │
             ▼
       Payment Service
             │
             ▼
outbox.event.PaymentCompleted
             │
             ▼
        Order Service
```

This is now a **real event-driven Saga flow**.

---

# 12. One important issue with our current `groupId`

We have:

```java
@KafkaListener(
    topics = "outbox.event.PaymentCompleted",
    groupId = "order-service"
)
```

This is fine.

But remember:

```text
Consumer Group = one logical consumer application
```

Later, if you run:

```text
Order Service Instance 1
Order Service Instance 2
Order Service Instance 3
```

they should all use:

```text
groupId = order-service
```

Kafka distributes partitions between them.

---

# 13. Current Saga state machine

We now have:

```text
                    ┌─────────────┐
                    │   CREATED   │
                    └──────┬──────┘
                           │
                PaymentCompleted
                           │
                           ▼
                    ┌─────────────┐
                    │  CONFIRMED  │
                    └─────────────┘
```

But we still need:

```text
PaymentFailed
      ↓
CANCELLED
```

So the complete state machine will be:

```text
                     CREATED
                    /       \
                   /         \
    PaymentCompleted       PaymentFailed
                 │              │
                 ▼              ▼
             CONFIRMED       CANCELLED
```

That is our next step.

---

# 14. Your task for Lecture 13

Implement:

-  `PaymentEventConsumer` in Order Service
    
-  Consume `outbox.event.PaymentCompleted`
    
-  Deserialize `PaymentCompletedEvent`
    
-  Add `confirmOrder(UUID orderId)`
    
-  Change status to `CONFIRMED`
    
-  Make duplicate `PaymentCompleted` safe
    
-  Test the complete flow
    

Your final successful flow should be:

```text
POST /orders
     ↓
Order CREATED
     ↓
OrderCreated
     ↓
Payment COMPLETED
     ↓
PaymentCompleted
     ↓
Order CONFIRMED
```

# What comes in Lecture 14 🔥

Now we implement the **failure path**:

```text
Order CREATED
      ↓
OrderCreated
      ↓
Payment processing
      ↓
❌ PAYMENT FAILED
      ↓
PaymentFailed
      ↓
Order Service consumes event
      ↓
COMPENSATING TRANSACTION
      ↓
Order CANCELLED
```

This is where you will see the real reason the Saga pattern exists.

I can also create an image explaining the complete Saga success and failure flow.# Lecture 13 — Complete the Success Path: `PaymentCompleted → OrderConfirmed`

Great. At this point, your flow should be:

```text
Order Service
    │
    │ Order + OrderCreated Outbox
    ▼
Order DB
    │
    ▼
Debezium
    │
    ▼
Kafka
    │
    ▼
Payment Service
    │
    │ Payment + PaymentCompleted Outbox
    ▼
Payment DB
    │
    ▼
Debezium
    │
    ▼
Kafka
```

Now we need to complete the Saga's **success path**:

```text
OrderCreated
      ↓
Payment Service
      ↓
PaymentCompleted
      ↓
Order Service
      ↓
Order CONFIRMED
```

---

# 1. First understand what we're doing

Currently, after payment succeeds:

```text
Order DB:

Order
├── orderId
├── customerId
├── amount
└── status = CREATED
```

Payment Service processes it:

```text
Payment
├── paymentId
├── orderId
├── amount
└── status = COMPLETED
```

But the Order is still:

```text
CREATED
```

We now want:

```text
PaymentCompleted
       ↓
Order Service
       ↓
Order status = CONFIRMED
```

---

# 2. Final success flow

```text
┌────────────────────┐
│   Order Service    │
└─────────┬──────────┘
          │
          │ Create Order
          ▼
┌────────────────────┐
│     Order DB       │
│                    │
│ Order = CREATED    │
│ Outbox Event       │
└─────────┬──────────┘
          │
          ▼
       Debezium
          │
          ▼
        Kafka
          │
          │ OrderCreated
          ▼
┌────────────────────┐
│  Payment Service   │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│    Payment DB      │
│                    │
│ Payment=COMPLETED  │
│ Outbox Event       │
└─────────┬──────────┘
          │
          ▼
       Debezium
          │
          ▼
        Kafka
          │
          │ PaymentCompleted
          ▼
┌────────────────────┐
│   Order Service    │
└─────────┬──────────┘
          │
          ▼
 Order = CONFIRMED
```

---

# 3. Add `CONFIRMED` to OrderStatus

Your Order Service should have something similar to:

```java
public enum OrderStatus {

    CREATED,
    CONFIRMED,
    CANCELLED
}
```

If your enum already has these statuses, don't duplicate them.

The state flow is now:

```text
CREATED
   │
   ├──────────────→ CONFIRMED
   │
   │
   └──────────────→ CANCELLED
```

---

# 4. PaymentCompletedEvent

You already created this in your **common module**:

```java
public record PaymentCompletedEvent(
        UUID paymentId,
        UUID orderId,
        UUID customerId,
        BigDecimal amount
) {
}
```

That is good for now.

The event means:

> Payment Service has successfully completed the payment for this order.

---

# 5. Order Service must consume PaymentCompleted

Create a package:

```text
order-service
└── src/main/java
    └── com.example.orderservice
        └── messaging
            └── PaymentEventConsumer.java
```

Now create:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentEventConsumer {

    private final ObjectMapper objectMapper;
    private final OrderService orderService;

    @KafkaListener(
            topics = "outbox.event.PaymentCompleted",
            groupId = "order-service"
    )
    public void consume(String message) throws Exception {

        log.info(
                "Received raw PaymentCompleted message: {}",
                message
        );

        JsonNode root = objectMapper.readTree(message);

        String payload;

        if (root.isTextual()) {

            payload = root.asText();

        } else if (root.hasNonNull("payload")) {

            payload = root.get("payload").asText();

        } else {

            payload = message;
        }

        PaymentCompletedEvent event =
                objectMapper.readValue(
                        payload,
                        PaymentCompletedEvent.class
                );

        log.info(
                "Received PaymentCompletedEvent: {}",
                event
        );

        orderService.confirmOrder(event.orderId());
    }
}
```

### Why are we using the same parsing logic?

Because your current Debezium/Kafka message format required this:

```java
if (root.isTextual()) {
    payload = root.asText();
} else if (root.hasNonNull("payload")) {
    payload = root.get("payload").asText();
} else {
    payload = message;
}
```

Later, we will **clean this up properly** using a proper event envelope and consistent serialization.

For now, we continue with your working implementation.

---

# 6. Implement `confirmOrder`

Inside your `OrderService`:

```java
@Transactional
public void confirmOrder(UUID orderId) {

    Order order = orderRepository
            .findById(orderId)
            .orElseThrow(() ->
                    new IllegalArgumentException(
                            "Order not found: " + orderId
                    )
            );

    if (order.getStatus() == OrderStatus.CONFIRMED) {

        log.info(
                "Order already confirmed. orderId={}",
                orderId
        );

        return;
    }

    if (order.getStatus() == OrderStatus.CANCELLED) {

        log.warn(
                "Cannot confirm cancelled order. orderId={}",
                orderId
        );

        return;
    }

    order.setStatus(OrderStatus.CONFIRMED);

    orderRepository.save(order);

    log.info(
            "Order confirmed successfully. orderId={}",
            orderId
    );
}
```

---

# 7. Wait — why idempotency again?

Suppose Kafka delivers:

```text
PaymentCompleted(order-101)
```

twice.

First delivery:

```text
CREATED
   ↓
CONFIRMED
```

Second delivery:

```text
CONFIRMED
   ↓
CONFIRMED
```

Nothing bad happens.

That is an **idempotent state transition**.

Your code handles:

```java
if (order.getStatus() == OrderStatus.CONFIRMED) {
    return;
}
```

This is important.

Kafka consumers should generally assume:

```text
Message may arrive more than once
```

---

# 8. Should Order confirmation create another Outbox event?

This is an important architectural question.

You might ask:

> We changed Order DB. Should we also create `OrderConfirmedEvent`?

### The answer:

**Yes, if another service needs to know that the order was confirmed.**

For example:

```text
PaymentCompleted
      ↓
Order Service
      ↓
OrderConfirmed
      ↓
Inventory Service
      ↓
Shipping Service
      ↓
Notification Service
```

But right now, no other service needs it.

So for this exact lecture, we can simply do:

```text
PaymentCompleted
       ↓
Order = CONFIRMED
```

However, in a real Saga, the next step could be:

```text
PaymentCompleted
       ↓
Order CONFIRMED
       +
OrderConfirmed Outbox Event
```

We will add this as the Saga grows.

---

# 9. Test the complete success flow

Start everything:

```text
Zookeeper
Kafka
Kafdrop
Kafka Connect
Order DB
Payment DB
Order Service
Payment Service
```

Then:

```text
POST /orders
```

Expected flow:

```text
1. Order created
       │
       ▼

2. OrderCreated Outbox created
       │
       ▼

3. Debezium reads Order DB WAL
       │
       ▼

4. Kafka: OrderCreated
       │
       ▼

5. Payment Service consumes event
       │
       ▼

6. Payment created
       │
       ▼

7. PaymentCompleted Outbox created
       │
       ▼

8. Debezium reads Payment DB WAL
       │
       ▼

9. Kafka: PaymentCompleted
       │
       ▼

10. Order Service consumes event
       │
       ▼

11. Order = CONFIRMED
```

---

# 10. Verify databases

## Order database

Run:

```sql
SELECT id, customer_id, status
FROM orders;
```

You should see:

```text
orderId        customerId       CONFIRMED
```

## Payment database

```sql
SELECT id, order_id, status
FROM payments;
```

Expected:

```text
paymentId      orderId          COMPLETED
```

---

# 11. Look at Kafdrop

You should now have these important topics:

```text
outbox.event.OrderCreated

outbox.event.PaymentCompleted
```

And the flow is:

```text
outbox.event.OrderCreated
             │
             ▼
       Payment Service
             │
             ▼
outbox.event.PaymentCompleted
             │
             ▼
        Order Service
```

This is now a **real event-driven Saga flow**.

---

# 12. One important issue with our current `groupId`

We have:

```java
@KafkaListener(
    topics = "outbox.event.PaymentCompleted",
    groupId = "order-service"
)
```

This is fine.

But remember:

```text
Consumer Group = one logical consumer application
```

Later, if you run:

```text
Order Service Instance 1
Order Service Instance 2
Order Service Instance 3
```

they should all use:

```text
groupId = order-service
```

Kafka distributes partitions between them.

---

# 13. Current Saga state machine

We now have:

```text
                    ┌─────────────┐
                    │   CREATED   │
                    └──────┬──────┘
                           │
                PaymentCompleted
                           │
                           ▼
                    ┌─────────────┐
                    │  CONFIRMED  │
                    └─────────────┘
```

But we still need:

```text
PaymentFailed
      ↓
CANCELLED
```

So the complete state machine will be:

```text
                     CREATED
                    /       \
                   /         \
    PaymentCompleted       PaymentFailed
                 │              │
                 ▼              ▼
             CONFIRMED       CANCELLED
```

That is our next step.

---

# 14. Your task for Lecture 13

Implement:

-  `PaymentEventConsumer` in Order Service
    
-  Consume `outbox.event.PaymentCompleted`
    
-  Deserialize `PaymentCompletedEvent`
    
-  Add `confirmOrder(UUID orderId)`
    
-  Change status to `CONFIRMED`
    
-  Make duplicate `PaymentCompleted` safe
    
-  Test the complete flow
    

Your final successful flow should be:

```text
POST /orders
     ↓
Order CREATED
     ↓
OrderCreated
     ↓
Payment COMPLETED
     ↓
PaymentCompleted
     ↓
Order CONFIRMED
```

# What comes in Lecture 14 🔥

Now we implement the **failure path**:

```text
Order CREATED
      ↓
OrderCreated
      ↓
Payment processing
      ↓
❌ PAYMENT FAILED
      ↓
PaymentFailed
      ↓
Order Service consumes event
      ↓
COMPENSATING TRANSACTION
      ↓
Order CANCELLED
```

This is where you will see the real reason the Saga pattern exists.

I can also create an image explaining the complete Saga success and failure flow.