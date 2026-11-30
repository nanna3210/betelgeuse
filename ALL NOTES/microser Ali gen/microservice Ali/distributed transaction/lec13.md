---
notion_page_id: 3f5db6aa-17a8-81fe-83bb-c7fc7326bc86
---
Perfect. **Your current state is actually better architecturally** than the simple structure I initially suggested.

And your reasoning about the shared event module is correct.

# Current State — Lecture 5 Completed

You now have:

```text
                         Kafka
                           │
                           │ OrderCreatedEvent
                           ↓
┌──────────────────┐             ┌──────────────────┐
│  Order Service   │             │ Payment Service  │
│                  │             │                  │
│  Spring Boot     │             │  Spring Boot     │
│  JPA             │             │  Kafka Consumer  │
└────────┬─────────┘             └──────────────────┘
         │
         ↓
   PostgreSQL
    order-db
```

And importantly:

```text
Order Service
     │
     ├── customerId = YOUR UUID
     │
     └── orderId = SERVER-GENERATED UUID
```

That is exactly what we want.

---

# Your Common Module Decision

You moved:

```text
OrderCreatedEvent
```

out of Order Service into something like:

```text
common/
└── events/
    └── OrderCreatedEvent
```

So now:

```text
             common-events
             /           \
            ↓             ↓
   Order Service      Payment Service
```

This is much cleaner than making Payment Service depend on the entire Order Service.

You correctly identified the problem:

```text
Payment Service
      ↓
depends on
      ↓
Order Service
      ↓
Spring Data JPA
      ↓
Database configuration
```

That's an undesirable dependency.

Instead:

```text
Order Service ──────┐
                    ↓
               common-events
                    ↑
                    │
Payment Service ────┘
```

Both services depend only on the **shared event contract**, not on each other's implementation.

### One architectural warning for later

We'll eventually discuss whether a shared Java event library is always desirable, because shared event classes can create coupling between services.

For our learning project, though, **this is perfectly fine** and will make the code easier to work with.

---

# Your Current Database Architecture

Right now we intentionally have:

```text
Order Service
     │
     ↓
 Order DB
```

but:

```text
Payment Service
     │
     X
   No DB
```

That's intentional.

We haven't reached the distributed database part yet.

---

# Now we're going to do something VERY important

Your current Order Service probably looks conceptually like:

```java
@Transactional
public UUID createOrder(...) {

    Order order = new Order();

    // populate order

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
```

This looks perfectly reasonable.

But now we're going to **break it deliberately**.

Because until you actually see the failure, the Outbox Pattern won't really make sense.

---

# Lecture 6 — The Dual-Write Failure Experiment

Our current flow is:

```text
                Order Service
                     |
              @Transactional
                     |
              ┌──────┴──────┐
              ↓             ↓
          Order DB        Kafka
              |             |
              ↓             ↓
          COMMIT        Event sent
                            |
                            ↓
                     Payment Service
```

The problem is:

> **PostgreSQL and Kafka are two different systems.**

They aren't automatically one transaction.

---

# Experiment 1 — Database succeeds, Kafka fails

We're going to simulate:

```text
Order DB
   ↓
SUCCESS

Kafka
   ↓
FAILURE
```

## Step 1

Stop Kafka:

```bash
docker stop kafka
```

Don't stop PostgreSQL.

Check:

```bash
docker ps
```

You should have:

```text
order-db       UP
kafka          STOPPED
```

---

## Step 2

Now send:

```text
POST /orders
```

Your Order Service will attempt:

```text
save Order
     ↓
send Kafka event
```

Kafka will fail because the broker isn't available.

---

# What I want you to observe

Look at your application logs.

You'll probably see a Kafka connection error such as:

```text
Connection to localhost:9092 failed
```

or a timeout/retry-related error.

Now check your database:

```sql
SELECT * FROM orders;
```

And here's the interesting part.

Depending on your current Kafka producer configuration and Spring transaction/error behavior, you may observe that the database transaction is rolled back **if the Kafka failure propagates into the transactional method**, or you may observe the order persisted while Kafka retries/fails asynchronously if the send isn't awaited.

**This is exactly why we need to inspect how your current producer is implemented rather than assuming the outcome.**

If your producer currently does:

```java
kafkaTemplate.send(...);
```

without waiting for the result, then the method may return before Kafka has actually confirmed the send.

---

# This is an important lesson

This code:

```java
kafkaTemplate.send(...);
```

doesn't mean:

> "Kafka definitely received my message."

It initiates an asynchronous send.

That's why earlier we discussed the return value of `KafkaTemplate.send()`.

It gives you a future representing the send operation.

Conceptually:

```text
Application
    |
    | send()
    ↓
KafkaTemplate
    |
    | asynchronous
    ↓
Kafka
```

The application doesn't necessarily wait for the broker's acknowledgement.

---

# Experiment 2 — Make the failure obvious

For the learning exercise, temporarily change your producer to wait for the Kafka result.

Something like:

```java
public void publish(OrderCreatedEvent event) {

    try {

        kafkaTemplate
                .send(
                        "order-events",
                        event.orderId().toString(),
                        event
                )
                .get();

    } catch (InterruptedException e) {

        Thread.currentThread().interrupt();

        throw new IllegalStateException(
                "Kafka publish interrupted",
                e
        );

    } catch (ExecutionException e) {

        throw new IllegalStateException(
                "Kafka publish failed",
                e
        );
    }
}
```

You will need:

```java
import java.util.concurrent.ExecutionException;
```

Now the flow becomes:

```text
save order
    ↓
send Kafka
    ↓
WAIT
    ↓
Kafka succeeds?
    ↓
YES → return
NO  → exception
```

---

# But here's the subtle problem

You might think:

> "Great! If Kafka fails, my `@Transactional` method throws an exception, so PostgreSQL rolls back. Problem solved!"

Not so fast.

This is **not a robust distributed transaction solution**.

Why?

Because we're now making the database transaction depend on an external Kafka operation:

```text
BEGIN DB TRANSACTION
       |
       ↓
INSERT order
       |
       ↓
WAIT FOR KAFKA
       |
       ↓
Kafka succeeds?
       |
       ↓
COMMIT DB
```

Now imagine:

```text
DB transaction open
       |
       ↓
Kafka request
       |
       ↓
Kafka successfully stores event
       |
       X
       |
       ↓
Order Service crashes
```

What happens?

Kafka has:

```text
OrderCreated
```

But PostgreSQL may never commit the order.

Now we have the **opposite inconsistency**:

```text
Kafka
──────
OrderCreated exists


Order DB
──────
Order does NOT exist
```

Boom. 💥

That's the dual-write problem.

---

# The two possible inconsistencies

This is what I want you to remember.

### Case 1

```text
DB SUCCESS
Kafka FAILURE
```

```text
Order exists
Event doesn't exist
```

### Case 2

```text
Kafka SUCCESS
DB FAILURE
```

```text
Event exists
Order doesn't exist
```

Neither is acceptable.

And we cannot make:

```text
PostgreSQL + Kafka
```

one normal local transaction simply by writing:

```java
@Transactional
```

---

# And THIS is why we need Outbox

Instead of:

```text
             Order Service
              /         \
             ↓           ↓
        PostgreSQL      Kafka
```

we change it to:

```text
             Order Service
                   |
                   ↓
              PostgreSQL
             /          \
            ↓            ↓
        orders        outbox_event
```

Both writes happen inside the same local database transaction:

```text
BEGIN

INSERT INTO orders;

INSERT INTO outbox_event;

COMMIT
```

Then:

```text
PostgreSQL
     |
     ↓
    WAL
     |
     ↓
  Debezium
     |
     ↓
   Kafka
     |
     ↓
Payment Service
```

Now the application doesn't have to perform:

```text
DB + Kafka
```

as two independent writes.

---

# But don't implement Outbox yet

I want you to do the failure experiment first.

Because after that, when we write:

```java
@Transactional
public void createOrder(...) {

    orderRepository.save(order);

    outboxRepository.save(event);
}
```

you'll understand **why that second repository exists**.

---

# One more thing about your architecture

Your current project should now look approximately like:

```text
distributed-transaction-demo/
│
├── common-events/
│   └── src/main/java/...
│       └── OrderCreatedEvent.java
│
├── order-service/
│   ├── entity/
│   │   └── Order.java
│   ├── repository/
│   │   └── OrderRepository.java
│   ├── service/
│   │   └── OrderService.java
│   ├── producer/
│   │   └── OrderEventProducer.java
│   └── controller/
│       └── OrderController.java
│
├── payment-service/
│   └── consumer/
│       └── OrderEventConsumer.java
│
└── docker-compose.yml
```

That's a good starting structure.

Later, when Payment gets its own database:

```text
payment-service/
├── entity/
├── repository/
├── service/
└── consumer/
```

and its database will be completely independent.

---

# Your task now

Do **only this experiment**:

1. Stop Kafka.
    
2. Make your producer wait for the Kafka send result using `.get()`.
    
3. Call `POST /orders`.
    
4. Observe the exception.
    
5. Check whether the order exists in PostgreSQL.
    
6. Start Kafka again.
    
7. Then we'll deliberately test the **other direction**: Kafka succeeds but the DB transaction fails.
    

**Don't modify the architecture yet.**

Once you've done those two failure experiments, tell me what happened in the DB and Kafka. Then we'll implement the **Outbox Pattern from scratch**, including the actual `outbox_event` table and transaction.