---
notion_page_id: 3f5db6aa-17a8-81bc-b792-dc9220ec5d51
---
Yes — **this is exactly the right point to pause and decide the database architecture before adding PostgreSQL.** And what you have built so far is a good clean starting point.

Your current system is:

```text
                 ┌─────────────────┐
                 │  Order Service   │
                 │                 │
                 │ No DB yet       │
                 └────────┬────────┘
                          │
                    OrderCreatedEvent
                          │
                          ↓
                 ┌─────────────────┐
                 │     Kafka       │
                 │ order-events    │
                 │                 │
                 │ P0 P1 P2        │
                 └────────┬────────┘
                          │
                    consumer group
                          │
                ┌─────────┴─────────┐
                ↓                   ↓
        Payment Service 1    Payment Service 2
```

And you've already experimentally verified **partition distribution + consumer groups**, which is excellent.

## Now we're going to add databases — carefully

I don't want to suddenly throw three PostgreSQL containers at you and confuse the architecture.

We're going to introduce the databases **one concept at a time**.

### The final architecture will eventually be

```text
                         Kafka
                           │
            ┌──────────────┼──────────────┐
            ↓              ↓              ↓
       Order events    Payment events   Inventory
            │              │              │
            ↓              ↓              ↓
      Order Service   Payment Service  Inventory Service
            │              │              │
            ↓              ↓              ↓
       Order DB       Payment DB       Inventory DB
```

**Each microservice owns its own database.**

That is the important architectural principle we'll follow.

---

# But don't create 3 databases yet

We'll do this progressively.

## Next Lecture: Database Architecture

We'll first introduce **only Order Service + Order DB**.

```text
Order Service
     |
     ↓
PostgreSQL
     |
     └── orders
```

Then we'll add Payment DB:

```text
Order Service                 Payment Service
     |                              |
     ↓                              ↓
 Order DB                       Payment DB
```

Then Inventory:

```text
Order Service       Payment Service       Inventory Service
     |                    |                     |
     ↓                    ↓                     ↓
 Order DB             Payment DB          Inventory DB
```

This will make the distributed transaction problem **visually obvious**.

---

# Docker vs local PostgreSQL

For this course, I recommend:

> **Run PostgreSQL using Docker Compose.**

Don't install PostgreSQL separately on your Windows machine.

Why?

Because eventually we'll need:

```text
PostgreSQL
PostgreSQL
PostgreSQL
Kafka
Debezium
Kafka Connect
```

Docker makes the whole environment reproducible.

Your final `docker-compose.yml` will eventually look roughly like:

```text
infrastructure/
│
├── docker-compose.yml
│
├── order-db
├── payment-db
├── inventory-db
├── kafka
├── kafdrop
└── debezium
```

But **we won't build all of this at once.**

---

# One important architectural decision

For the learning project, I want:

### Option A — Three PostgreSQL containers

```text
order-db
payment-db
inventory-db
```

Each is a separate PostgreSQL instance.

This is the clearest way to learn distributed transactions because the physical separation is obvious.

### Option B — One PostgreSQL container, three databases

```text
postgres
 ├── order_db
 ├── payment_db
 └── inventory_db
```

This is easier locally, but it can blur the concept of database ownership.

### For our course: **Option A**

We'll use separate PostgreSQL containers.

Later I'll explain why production environments don't necessarily mean "one container per service."

---

# And we will NOT add Outbox yet

This is important.

Our progression will now be:

```text
                    CURRENT
                       ↓
             Kafka communication
                       ↓
             Consumer groups
                       ↓
              Partition behavior
                       ↓
              ───────────────
                       ↓
                 NEXT STEP
                       ↓
                Order DB only
                       ↓
              @Transactional
                       ↓
          Order persistence + event
                       ↓
             See dual-write problem
                       ↓
                 Outbox pattern
                       ↓
               Outbox table
                       ↓
                  PostgreSQL
                       ↓
                     WAL
                       ↓
                   Debezium
                       ↓
                    Kafka
                       ↓
                  Payment DB
                       ↓
                    Saga
```

This order is **much better pedagogically** than starting with a giant Docker Compose containing everything.

---

# The next experiment will be very important

We'll modify your current Order Service from:

```text
Order Service
      |
      ↓
Kafka
```

to:

```text
Order Service
      |
      ├────────→ PostgreSQL
      |
      └────────→ Kafka
```

Initially, **we will deliberately implement it the naive way**.

Something conceptually like:

```java
@Transactional
public void createOrder(...) {

    Order order = orderRepository.save(...);

    kafkaTemplate.send(...);
}
```

Then we're going to **break Kafka intentionally**.

We'll observe:

```text
Database
   ↓
Order exists
```

while:

```text
Kafka
   ↓
Event missing
```

That's when you'll actually _feel_ why the Outbox Pattern exists.

Then we'll replace the bad design with:

```text
@Transactional
public void createOrder(...) {

    orderRepository.save(order);

    outboxRepository.save(event);
}
```

and later:

```text
PostgreSQL
    ↓
   WAL
    ↓
Debezium
    ↓
 Kafka
```

---

# So your current setup is correct

You don't need to change your Kafka setup right now.

Your current:

```text
Confluent Kafka 7.6
Zookeeper
Kafdrop
3 partitions
2 Payment Service instances
```

is perfectly fine for this learning exercise.

And **don't worry about the PostgreSQL dependency error yet**. Since we're going to introduce the database properly in the next lecture, we'll configure the dependency and connection from scratch rather than trying to patch the current project.

---

## Next lecture

### **Lecture 5 — Introducing the Order Database**

We'll do it completely practically:

1. Add PostgreSQL to your existing Compose
    
2. Create `order-db`
    
3. Connect Order Service to it
    
4. Add Spring Data JPA
    
5. Create `Order` entity
    
6. Create repository
    
7. Create service
    
8. Persist an actual order
    
9. Verify it directly in PostgreSQL
    
10. Keep Kafka working simultaneously
    
11. Understand exactly where the **local transaction boundary** is
    

Then **only after that** we'll introduce Payment DB and demonstrate the actual distributed transaction problem.

That's the right progression.