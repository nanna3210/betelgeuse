---
notion_page_id: 3f5db6aa-17a8-819b-95b7-cf793b370298
---
# Lecture 11 — Kafka Consumer Transactions, Offset Commit & Idempotency

This is a **very important lecture**.

You now have a real distributed flow:

```text
Order Service
     |
     ↓
Order DB
     |
     ↓
Outbox
     |
     ↓
Debezium
     |
     ↓
Kafka
     |
     ↓
Payment Service
     |
     ↓
Payment DB
```

And there are now **two independent database transactions**:

```text
Transaction A                 Transaction B
──────────────                 ──────────────
Order DB                      Payment DB

orders                         payments
outbox_event
```

Today we're going to understand what happens when the **Payment consumer crashes at exactly the wrong moment**.

---

# 1. The first question: What is a Kafka offset?

When Kafka stores messages, each partition has offsets.

For example:

```text
Topic: outbox.event.OrderCreated

Partition 0

Offset     Event
──────     ─────────────────
  0        OrderCreated(101)
  1        OrderCreated(102)
  2        OrderCreated(103)
  3        OrderCreated(104)
```

The consumer reads:

```text
0 → 1 → 2 → 3
```

The offset is essentially the consumer's position in the partition.

---

# 2. Consumer group tracks progress

Your Payment Service has:

```yaml
group-id: payment-service
```

So Kafka tracks offsets for:

```text
payment-service
```

Conceptually:

```text
Kafka
  |
  └── payment-service
          |
          ├── Partition 0 → offset 10
          ├── Partition 1 → offset 7
          └── Partition 2 → offset 14
```

This is why two Payment Service instances can share the workload.

You already experimented with this in Lecture 4.

---

# 3. The critical question

Suppose Kafka gives Payment Service:

```text
OrderCreated(order-101)
```

Payment Service does:

```text
INSERT payment
```

and commits successfully.

Then the application crashes.

But Kafka doesn't know that the business operation succeeded.

So we could have:

```text
Kafka
   ↓
OrderCreated(order-101)
   ↓
Payment Service
   ↓
INSERT payment
   ↓
COMMIT
   ↓
💥 CRASH
```

The Kafka offset might not have been committed yet.

When the consumer comes back:

```text
Kafka
   ↓
OrderCreated(order-101)
   ↓
Payment Service AGAIN
```

That's a **duplicate delivery**.

---

# 4. At-least-once delivery

This is one of the most important concepts in Kafka-based systems.

Our goal generally isn't:

> "The message will be delivered exactly once."

Instead, many systems work with:

> **At-least-once delivery**

Meaning:

```text
Message
  ↓
Consumer
```

will be delivered **one or more times**, provided the system continues recovering.

So:

```text
OrderCreated
OrderCreated
```

is possible.

Therefore the consumer must be able to handle duplicates safely.

---

# 5. Let's demonstrate it ourselves

Our Payment Service currently has something like:

```java
@KafkaListener(
        topics = "outbox.event.OrderCreated",
        groupId = "payment-service"
)
public void consume(String message) throws Exception {

    // deserialize

    paymentService.createPayment(event);
}
```

And:

```java
@Transactional
public Payment createPayment(OrderCreatedEvent event) {

    Payment payment = new Payment();

    payment.setOrderId(event.orderId());
    payment.setCustomerId(event.customerId());
    payment.setAmount(event.amount());
    payment.setStatus(PaymentStatus.PENDING);

    return paymentRepository.save(payment);
}
```

Looks good.

But let's create a failure.

---

# 6. Failure experiment

Temporarily modify:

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

    Payment saved =
            paymentRepository.save(payment);

    log.info("Payment saved: {}", saved.getId());

    return saved;
}
```

Now we want to simulate:

```text
Payment DB COMMIT
        ↓
Consumer crashes
        ↓
Kafka thinks message wasn't successfully processed
```

For a clean experiment, we'll later use Spring Kafka's acknowledgement controls rather than randomly killing the process.

---

# 7. Kafka acknowledgement vs database commit

This is a subtle but critical concept.

We have two things happening:

```text
A. Payment DB transaction

BEGIN
INSERT payment
COMMIT
```

and:

```text
B. Kafka consumer offset

process record
commit offset
```

They are **not automatically one transaction**.

So:

```text
Payment DB
    ↓
COMMIT
```

and:

```text
Kafka offset
    ↓
COMMIT
```

are separate operations.

This gives us a dangerous window:

```text
DB COMMIT
    ↓
   ????
    ↓
Offset COMMIT
```

If the application dies in that window:

```text
DB = SUCCESS
Kafka offset = NOT COMMITTED
```

The message is delivered again.

---

# 8. Why duplicate payments are dangerous

Imagine our Payment Service does this:

```java
paymentGateway.charge(
    event.orderId(),
    event.amount()
);
```

First delivery:

```text
OrderCreated
    ↓
₹1500 charged
    ↓
DB commit
```

Duplicate delivery:

```text
OrderCreated
    ↓
₹1500 charged AGAIN
```

Now customer has been charged:

```text
₹3000
```

instead of:

```text
₹1500
```

So **idempotency is not optional** for important business operations.

---

# 9. What does idempotent mean?

An operation is idempotent if performing it multiple times has the same business effect as performing it once.

Mathematically:

```text
f(f(x)) = f(x)
```

For our application:

```text
process(OrderCreated #123)
```

once:

```text
Payment created
```

twice:

```text
Still only ONE payment
```

three times:

```text
Still only ONE payment
```

---

# 10. How do we make Payment Service idempotent?

The simplest approach is to use a **business uniqueness constraint**.

We already have:

```java
private UUID orderId;
```

An order should have only one payment in our current model.

So make `orderId` unique.

Change:

```java
@Column(nullable = false)
private UUID orderId;
```

to:

```java
@Column(nullable = false, unique = true)
private UUID orderId;
```

Better still, explicitly define the database constraint:

```java
@Entity
@Table(
        name = "payments",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_payment_order_id",
                        columnNames = "order_id"
                )
        }
)
@Getter
@Setter
@NoArgsConstructor
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "order_id", nullable = false)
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

Now PostgreSQL guarantees:

```text
order_id
──────────────
order-101  ← allowed
order-101  ← NOT allowed
```

---

# 11. But don't stop there

You might think:

> "Great. Duplicate event causes unique constraint violation. Problem solved."

Not quite.

A database constraint prevents duplicate data, but ideally our application should **recognize duplicates intentionally**, rather than throwing errors every time.

We can first check:

```java
Optional<Payment> existing =
        paymentRepository.findByOrderId(event.orderId());

if (existing.isPresent()) {
    return existing.get();
}
```

So:

```java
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
                "Payment already exists for orderId={}",
                event.orderId()
        );

        return existing.get();
    }

    Payment payment = new Payment();

    payment.setOrderId(event.orderId());
    payment.setCustomerId(event.customerId());
    payment.setAmount(event.amount());
    payment.setStatus(PaymentStatus.PENDING);

    return paymentRepository.save(payment);
}
```

Now:

```text
Event #1
   ↓
No payment
   ↓
INSERT
```

Then:

```text
Event #1 AGAIN
   ↓
Payment already exists
   ↓
return existing
```

---

# 12. But there is a race condition

This is a very important senior-level detail.

Imagine two duplicate events arrive concurrently:

```text
Consumer A                    Consumer B
    |                             |
    ↓                             ↓
find payment                  find payment
    ↓                             ↓
NOT FOUND                     NOT FOUND
    ↓                             ↓
INSERT                        INSERT
```

Both might see:

```text
NOT FOUND
```

Then both attempt the insert.

That's why the database uniqueness constraint is still necessary.

So the robust pattern is:

```text
Application check
      +
Database unique constraint
```

The application gives us clean behavior in the normal case.

The database gives us the final concurrency guarantee.

---

# 13. Better architecture: idempotency table

For many event-driven systems, we eventually want to track **event IDs**, not just business IDs.

Remember our Outbox has:

```text
id
aggregate_id
event_type
payload
```

That `id` is our:

> **Event ID**

For example:

```text
eventId = 550e8400...
```

We could create:

```text
processed_events
```

with:

```text
event_id
consumer
processed_at
```

Then:

```text
Kafka Event
    ↓
eventId = abc123
    ↓
Check processed_events
    ↓
Already exists?
   /       \
 YES       NO
 ↓          ↓
Skip       Process
            ↓
      Mark processed
```

This is a more general idempotency strategy.

We'll implement this shortly.

---

# 14. Why event ID is different from Order ID

This distinction is important.

Suppose:

```text
Order ID:
order-101
```

Events:

```text
Event 1:
OrderCreated
eventId = A

Event 2:
OrderConfirmed
eventId = B

Event 3:
OrderCancelled
eventId = C
```

So:

```text
orderId = 101
```

but:

```text
eventId = A
eventId = B
eventId = C
```

The order identifies the **business entity**.

The event ID identifies the **specific event occurrence**.

---

# 15. Our Outbox already has the event ID

Remember:

```java
.id(UUID.randomUUID())
```

in:

```java
OutboxEvent
```

That UUID becomes the unique identity of the event.

So our event flow has:

```text
Order
   |
   ├── orderId
   |
   ↓
Outbox Event
   |
   ├── eventId
   ├── aggregateId = orderId
   ├── eventType
   └── payload
```

This will become very useful.

---

# 16. Now let's look at the consumer transaction

At the moment:

```text
Kafka
 ↓
Consumer
 ↓
PaymentService
 ↓
@Transactional
 ↓
Payment DB
```

We have:

```text
Kafka offset transaction
          ≠
Payment DB transaction
```

This is why duplicates can happen.

And **this is not necessarily a bug**.

At-least-once delivery + idempotent consumers is a very common distributed-systems design.

---

# 17. Don't jump to Kafka transactions yet

You may be thinking:

> "Why don't we just use Kafka transactions and solve this?"

Good question.

Kafka transactions can coordinate Kafka read/process/write workflows under certain conditions, but they don't automatically make:

```text
Kafka
+
Payment PostgreSQL
```

one atomic transaction.

Our Payment DB is still a completely independent resource.

We'll study Kafka transactions later.

For now:

```text
Kafka
 ↓
Payment Service
 ↓
PostgreSQL
```

will use:

> **At-least-once + idempotent consumer**

That's an important production pattern.

---

# 18. Let's improve our Payment entity

For now, change it to:

```java
@Entity
@Table(
        name = "payments",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_payment_order_id",
                        columnNames = "order_id"
                )
        }
)
@Getter
@Setter
@NoArgsConstructor
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "order_id", nullable = false)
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

And repository:

```java
public interface PaymentRepository
        extends JpaRepository<Payment, UUID> {

    Optional<Payment> findByOrderId(UUID orderId);
}
```

---

# 19. Improve PaymentService

Use:

```java
@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentService {

    private final PaymentRepository paymentRepository;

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
        payment.setStatus(PaymentStatus.PENDING);

        Payment saved =
                paymentRepository.save(payment);

        log.info(
                "Payment created. paymentId={}, orderId={}",
                saved.getId(),
                saved.getOrderId()
        );

        return saved;
    }
}
```

---

# 20. Test duplicate events yourself

Create one order.

You should get:

```text
OrderCreated(order-101)
        ↓
Payment created
```

Database:

```text
payments

paymentId | orderId | status
----------+---------+---------
P-1       | O-101   | PENDING
```

Now make the same Kafka event get delivered again.

Payment Service should log:

```text
Duplicate OrderCreatedEvent ignored.
orderId=O-101
```

And the database should still contain:

```text
ONE PAYMENT
```

not:

```text
TWO PAYMENTS
```

---

# 21. Now we need to address one weakness

Our current consumer doesn't know the **event ID**.

We're only receiving:

```java
OrderCreatedEvent
```

which contains:

```text
orderId
customerId
amount
```

But it doesn't contain:

```text
eventId
```

That is because our current payload doesn't include the Outbox event ID.

For a serious event-driven architecture, I'd like us eventually to have an event envelope such as:

```json
{
  "eventId": "...",
  "eventType": "OrderCreated",
  "occurredAt": "...",
  "aggregateId": "...",
  "payload": {
    "orderId": "...",
    "customerId": "...",
    "amount": 1500
  }
}
```

Then every consumer can reason about:

```text
eventId
```

independently of the business entity.

We'll introduce that when we improve our event contract.

---

# 22. Current architecture after Lecture 11

You now have:

```text
                        Order Service
                             |
                             ↓
                        Order DB
                             |
                  ┌──────────┴──────────┐
                  ↓                     ↓
               orders               outbox_event
                                         |
                                         ↓
                                        WAL
                                         |
                                         ↓
                                     Debezium
                                         |
                                         ↓
                                  Event Router
                                         |
                                         ↓
                                       Kafka
                                         |
                                         ↓
                              OrderCreated Event
                                         |
                                         ↓
                                Payment Service
                                         |
                               local transaction
                                         |
                                         ↓
                                    Payment DB
```

The important part is:

```text
Order DB transaction
        ≠
Payment DB transaction
```

and:

```text
Kafka offset
        ≠
Payment DB transaction
```

Therefore we use:

```text
At-least-once delivery
        +
Idempotent consumer
```

---

# 🧪 Lecture 11 Exercises

Do these before Lecture 12.

### Exercise 1 — Duplicate delivery

Get the same `OrderCreated` delivered twice.

Verify:

```text
payments = 1
```

not:

```text
payments = 2
```

---

### Exercise 2 — Restart Payment Service

1. Create an order.
    
2. Stop Payment Service.
    
3. Create several orders.
    
4. Start Payment Service.
    
5. Observe that Kafka delivers the pending records.
    

---

### Exercise 3 — Two Payment instances

Run:

```text
Payment Service #1
Payment Service #2
```

with:

```text
group-id = payment-service
```

Verify partitions are distributed.

Then change one instance to:

```text
group-id = another-payment-group
```

and observe that the second group receives its own copy of the events.

---

### Exercise 4 — Database constraint

Try inserting two payments with the same:

```text
orderId
```

directly into PostgreSQL.

Verify PostgreSQL rejects the second one.

This demonstrates:

> **Application-level idempotency + database-level uniqueness = much stronger protection.**

---

# 🔥 What comes next

We've now reached an important point.

We have:

```text
Order Service
     ↓
Outbox + CDC
     ↓
Kafka
     ↓
Payment Service
     ↓
Payment DB
```

But there's still a major business problem.

Suppose:

```text
Order CREATED
       ↓
Payment FAILED
```

What should happen?

And suppose inventory has already been reserved:

```text
Order CREATED
       ↓
Inventory RESERVED
       ↓
Payment FAILED
```

We cannot use database rollback because:

```text
Order DB
    ↓
COMMITTED

Inventory DB
    ↓
COMMITTED
```

Those transactions are already finished.

So we need:

```text
PaymentFailed
      ↓
ReleaseInventory
      ↓
CancelOrder
```

That's where we'll start **Lecture 12 — Saga Pattern**, first with **Choreography**, and we'll build it using the exact Kafka + Outbox + CDC architecture you've now implemented.