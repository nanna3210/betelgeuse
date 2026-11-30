---
notion_page_id: 3f5db6aa-17a8-81c5-8991-e5870b893c8b
---
# Lecture 14 — Saga Failure Path & Compensating Transaction

Now we implement the **other half of the Saga**.

So far, our success path is:

```text
OrderCreated
      ↓
PaymentCompleted
      ↓
OrderConfirmed
```

Now we need:

```text
OrderCreated
      ↓
Payment processing
      ↓
❌ PaymentFailed
      ↓
Order Service
      ↓
OrderCancelled
```

This is where Saga becomes truly useful.

---

# 1. The problem we are solving

Suppose this happens:

```text
Order Service
     │
     ▼
Order = CREATED
     │
     ▼
OrderCreated
     │
     ▼
Payment Service
     │
     ▼
❌ Payment Failed
```

The Order already exists in the Order database.

We **cannot** do:

```text
ROLLBACK ORDER TRANSACTION
```

because the original Order transaction committed long ago.

Instead, we perform a **compensating transaction**:

```text
PaymentFailed
      ↓
Order Service
      ↓
UPDATE Order
SET status = CANCELLED
```

This is the key idea:

> A Saga does not roll back previous distributed transactions. It performs new transactions that compensate for previous actions.

---

# 2. Our complete Saga flow

## Success

```text
Order Service
    │
    │ OrderCreated
    ▼
Payment Service
    │
    │ PaymentCompleted
    ▼
Order Service
    │
    ▼
Order CONFIRMED
```

## Failure

```text
Order Service
    │
    │ OrderCreated
    ▼
Payment Service
    │
    │ PaymentFailed
    ▼
Order Service
    │
    ▼
Order CANCELLED
```

The state machine becomes:

```text
                         CREATED
                        /       \
                       /         \
                      ▼           ▼
              PaymentCompleted  PaymentFailed
                    │                │
                    ▼                ▼
                CONFIRMED        CANCELLED
```

---

# 3. First: simulate payment failure

We don't have a real payment gateway yet.

So we'll deliberately simulate success or failure.

A simple approach for learning is:

```java
boolean paymentSuccessful = false;
```

Later we can make this more realistic.

---

# 4. Modify `PaymentService`

We want this logic:

```text
Receive OrderCreated
       │
       ▼
Create Payment
       │
       ├── Success → COMPLETED + PaymentCompleted event
       │
       └── Failure → FAILED + PaymentFailed event
```

Let's implement both paths.

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final OutboxEventRepository outboxEventRepository;
    private final ObjectMapper objectMapper;

    @Transactional
    public Payment createPayment(
            OrderCreatedEvent event
    ) {

        Optional<Payment> existing =
                paymentRepository.findByOrderId(
                        event.orderId()
                );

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

        boolean paymentSuccessful =
                processPayment(event);

        if (paymentSuccessful) {

            payment.setStatus(
                    PaymentStatus.COMPLETED
            );

        } else {

            payment.setStatus(
                    PaymentStatus.FAILED
            );
        }

        Payment savedPayment =
                paymentRepository.save(payment);

        createPaymentResultOutboxEvent(
                savedPayment
        );

        return savedPayment;
    }

    private boolean processPayment(
            OrderCreatedEvent event
    ) {

        /*
         * TEMPORARY:
         * Simulate payment failure.
         */

        return false;
    }

    private void createPaymentResultOutboxEvent(
            Payment payment
    ) {

        try {

            if (payment.getStatus()
                    == PaymentStatus.COMPLETED) {

                PaymentCompletedEvent event =
                        new PaymentCompletedEvent(
                                payment.getId(),
                                payment.getOrderId(),
                                payment.getCustomerId(),
                                payment.getAmount()
                        );

                saveOutboxEvent(
                        payment.getId(),
                        "PaymentCompleted",
                        objectMapper.writeValueAsString(event)
                );

            } else {

                PaymentFailedEvent event =
                        new PaymentFailedEvent(
                                payment.getId(),
                                payment.getOrderId(),
                                payment.getCustomerId(),
                                payment.getAmount(),
                                "Payment processing failed"
                        );

                saveOutboxEvent(
                        payment.getId(),
                        "PaymentFailed",
                        objectMapper.writeValueAsString(event)
                );
            }

        } catch (JsonProcessingException e) {

            throw new RuntimeException(
                    "Failed to serialize payment event",
                    e
            );
        }
    }

    private void saveOutboxEvent(
            UUID paymentId,
            String eventType,
            String payload
    ) {

        OutboxEvent outboxEvent =
                OutboxEvent.builder()
                        .id(UUID.randomUUID())
                        .aggregateType("Payment")
                        .aggregateId(paymentId)
                        .eventType(eventType)
                        .payload(payload)
                        .createdAt(Instant.now())
                        .build();

        outboxEventRepository.save(outboxEvent);

        log.info(
                "Outbox event created. type={}, paymentId={}",
                eventType,
                paymentId
        );
    }
}
```

---

# 5. Understand the transaction

Because this method is:

```java
@Transactional
```

the following happens atomically.

## Failure case

```text
BEGIN TRANSACTION

INSERT payment
status = FAILED

INSERT outbox_event
eventType = PaymentFailed

COMMIT
```

So we get:

```text
Payment DB
│
├── Payment FAILED
│
└── Outbox PaymentFailed
```

Both exist together or neither exists.

---

# 6. Why do we save the failed payment?

Some beginners think:

> Payment failed, so why save it?

Because the payment attempt is a **business event and audit record**.

You want to know:

```text
Order ID
Payment ID
Amount
Status
Failure reason
Time
```

For example:

```text
payments

id       order_id       amount      status
------------------------------------------------
P-101    O-101          1500        FAILED
```

This can later support:

- Retry
    
- Customer notification
    
- Investigation
    
- Audit
    
- Payment recovery
    

So failure is still meaningful data.

---

# 7. PaymentFailed topic

Your Debezium Event Router should create:

```text
outbox.event.PaymentFailed
```

So now you should have:

```text
outbox.event.OrderCreated

outbox.event.PaymentCompleted

outbox.event.PaymentFailed
```

The Payment Service produces one of:

```text
PaymentCompleted
```

OR:

```text
PaymentFailed
```

---

# 8. Order Service consumes `PaymentFailed`

Create another consumer.

You can either create a separate class:

```text
PaymentFailedEventConsumer
```

or handle both events in your existing:

```text
PaymentEventConsumer
```

For learning, I recommend a separate class.

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class PaymentFailedEventConsumer {

    private final ObjectMapper objectMapper;
    private final OrderService orderService;

    @KafkaListener(
            topics = "outbox.event.PaymentFailed",
            groupId = "order-service"
    )
    public void consume(String message)
            throws Exception {

        log.info(
                "Received raw PaymentFailed message: {}",
                message
        );

        JsonNode root =
                objectMapper.readTree(message);

        String payload;

        if (root.isTextual()) {

            payload = root.asText();

        } else if (root.hasNonNull("payload")) {

            payload = root.get("payload").asText();

        } else {

            payload = message;
        }

        PaymentFailedEvent event =
                objectMapper.readValue(
                        payload,
                        PaymentFailedEvent.class
                );

        log.info(
                "Received PaymentFailedEvent: {}",
                event
        );

        orderService.cancelOrder(
                event.orderId()
        );
    }
}
```

---

# 9. Implement the compensating transaction

Inside `OrderService`:

```java
@Transactional
public void cancelOrder(UUID orderId) {

    Order order =
            orderRepository.findById(orderId)
                    .orElseThrow(() ->
                            new IllegalArgumentException(
                                    "Order not found: "
                                            + orderId
                            )
                    );

    /*
     * Idempotency:
     * duplicate PaymentFailed events
     * should not cause problems.
     */
    if (order.getStatus()
            == OrderStatus.CANCELLED) {

        log.info(
                "Order already cancelled. orderId={}",
                orderId
        );

        return;
    }

    /*
     * Safety:
     * don't cancel an already confirmed order.
     */
    if (order.getStatus()
            == OrderStatus.CONFIRMED) {

        log.warn(
                "Cannot cancel confirmed order. orderId={}",
                orderId
        );

        return;
    }

    order.setStatus(
            OrderStatus.CANCELLED
    );

    orderRepository.save(order);

    log.info(
            "Order cancelled successfully. orderId={}",
            orderId
    );
}
```

---

# 10. This is the compensating transaction

Look carefully.

Original transaction:

```text
Order Service

BEGIN

INSERT ORDER
status = CREATED

INSERT OUTBOX
OrderCreated

COMMIT
```

Much later:

```text
Payment Service

BEGIN

INSERT PAYMENT
status = FAILED

INSERT OUTBOX
PaymentFailed

COMMIT
```

Then:

```text
Order Service

BEGIN

UPDATE ORDER

status = CANCELLED

COMMIT
```

The final transaction is a **new transaction**.

It does not magically undo the original transaction.

It explicitly performs:

```text
CREATED → CANCELLED
```

That is a compensating transaction.

---

# 11. Test the failure path

Set:

```java
private boolean processPayment(
        OrderCreatedEvent event
) {

    return false;
}
```

Then create an order.

The expected flow:

```text
POST /orders
      │
      ▼
Order CREATED
      │
      ▼
OrderCreated
      │
      ▼
Kafka
      │
      ▼
Payment Service
      │
      ▼
Payment FAILED
      │
      ▼
PaymentFailed Outbox Event
      │
      ▼
Debezium
      │
      ▼
Kafka
      │
      ▼
Order Service
      │
      ▼
Order CANCELLED
```

---

# 12. Verify databases

## Order database

```sql
SELECT id, status
FROM orders;
```

Expected:

```text
id                  status
--------------------------------
O-101               CANCELLED
```

## Payment database

```sql
SELECT id, order_id, status
FROM payments;
```

Expected:

```text
id                  order_id      status
-------------------------------------------
P-101               O-101         FAILED
```

## Payment Outbox

```sql
SELECT id, event_type
FROM outbox_event;
```

Expected:

```text
id                  event_type
--------------------------------
...                 PaymentFailed
```

---

# 13. Test success again

Change:

```java
return false;
```

to:

```java
return true;
```

Create another order.

Expected:

```text
Order
   ↓
CREATED
   ↓
PaymentCompleted
   ↓
CONFIRMED
```

Database:

```text
Order = CONFIRMED

Payment = COMPLETED
```

---

# 14. Current complete Saga 🎉

You have now built a working choreography Saga.

```text
                         ┌───────────────┐
                         │ Order Service │
                         └───────┬───────┘
                                 │
                          OrderCreated
                                 │
                                 ▼
                               Kafka
                                 │
                                 ▼
                        ┌─────────────────┐
                        │ Payment Service │
                        └────────┬────────┘
                                 │
                    ┌────────────┴────────────┐
                    │                         │
                    ▼                         ▼
           PaymentCompleted              PaymentFailed
                    │                         │
                    ▼                         ▼
                  Kafka                    Kafka
                    │                         │
                    └────────────┬────────────┘
                                 ▼
                         ┌───────────────┐
                         │ Order Service │
                         └───────┬───────┘
                                 │
                    ┌────────────┴────────────┐
                    ▼                         ▼
                CONFIRMED                 CANCELLED
```

---

# 15. But now comes a very important problem ⚠️

Imagine this sequence:

```text
PaymentCompleted
```

and:

```text
PaymentFailed
```

Somehow both events occur due to a bug or retry problem.

Or events arrive out of order.

You could get:

```text
PaymentFailed
      ↓
Order CANCELLED

later...

PaymentCompleted
      ↓
???
```

Should a cancelled order become confirmed?

Obviously:

```text
NO
```

This introduces:

# **Saga state management and invalid state transitions**

We'll handle this next.

---

# Your Lecture 14 checklist

-  `PaymentStatus.FAILED`
    
-  `PaymentFailedEvent`
    
-  Simulate payment failure
    
-  Save `Payment` with `FAILED`
    
-  Create `PaymentFailed` outbox event
    
-  Verify Debezium publishes it
    
-  Order Service consumes it
    
-  Implement `cancelOrder()`
    
-  Verify Order becomes `CANCELLED`
    
-  Test duplicate `PaymentFailed`
    
-  Test success and failure separately
    

---

## What you've built so far

This is no longer just a Kafka demo. You now have:

```text
Transactional Outbox
        +
CDC / Debezium
        +
Kafka
        +
Independent Databases
        +
At-least-once Delivery
        +
Idempotent Consumers
        +
Saga Choreography
        +
Compensating Transactions
```

That's a very solid practical foundation for understanding distributed transactions.

**Next, Lecture 15 should make the Saga more production-grade by handling duplicate/conflicting events and enforcing valid state transitions.**

I can also create an image explaining the complete Saga success and failure flow.