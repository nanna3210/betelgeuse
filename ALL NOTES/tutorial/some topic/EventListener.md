---
notion_page_id: 3f5db6aa-17a8-811d-b77e-e61fe4609d64
---
# `@EventListener` in Spring Framework

Now we move into:

# Event-Driven Architecture inside Spring

This is VERY important in:

- microservices
    
- decoupled design
    
- async processing
    
- domain events
    
- notifications
    
- auditing
    
- workflow systems
    

---

# Core Idea

`@EventListener` lets one part of application:

```text
publish event
```

and another part:

```text
react to event
```

WITHOUT tight coupling.

---

# Real-world Analogy

Suppose:

```text
Order Placed
```

Many things may happen:

- send email
    
- update analytics
    
- notify warehouse
    
- create invoice
    

Order service SHOULD NOT directly call all these services.

Instead:

```text
Publish event
```

and listeners react independently.

---

# Traditional Tight Coupling (BAD)

```mermaid
flowchart TD

    A[Order Service]

    A --> B[Email Service]

    A --> C[Invoice Service]

    A --> D[Analytics Service]
```

Order service tightly coupled.

---

# Event-Driven Design (GOOD)

```mermaid
flowchart TD

    A[Order Service]

    A --> B[OrderPlacedEvent]

    B --> C[Email Listener]

    B --> D[Invoice Listener]

    B --> E[Analytics Listener]
```

Much cleaner.

---

# PART 1 — Basic Event Flow

VERY IMPORTANT.

---

# Step 1 — Create Event Class

```java
public class OrderPlacedEvent {

    private Long orderId;

    public OrderPlacedEvent(
        Long orderId
    ) {
        this.orderId = orderId;
    }

    public Long getOrderId() {
        return orderId;
    }
}
```

---

# Step 2 — Publish Event

Using:

```java
ApplicationEventPublisher
```

---

# Service

```java
@Service
public class OrderService {

    @Autowired
    private ApplicationEventPublisher
        publisher;

    public void placeOrder() {

        System.out.println(
            "Order Saved"
        );

        publisher.publishEvent(
            new OrderPlacedEvent(101L)
        );
    }
}
```

---

# Step 3 — Listen to Event

```java
@Component
public class EmailListener {

    @EventListener
    public void handleOrderPlaced(
        OrderPlacedEvent event
    ) {

        System.out.println(
            "Sending email for order: "
            + event.getOrderId()
        );
    }
}
```

---

# Flow

```mermaid
sequenceDiagram

    participant O as OrderService
    participant P as EventPublisher
    participant E as EmailListener

    O->>P: publishEvent()

    P->>E: handleOrderPlaced()
```

---

# Output

```text
Order Saved
Sending email for order: 101
```

---

# VERY IMPORTANT

Publisher does NOT know listeners.

This creates:

# Loose Coupling

---

# PART 2 — Multiple Listeners

VERY important.

ONE event can trigger MANY listeners.

---

# Example

```java
@Component
public class InvoiceListener {

    @EventListener
    public void createInvoice(
        OrderPlacedEvent event
    ) {

        System.out.println(
            "Creating invoice"
        );
    }
}
```

---

# Another

```java
@Component
public class AnalyticsListener {

    @EventListener
    public void updateAnalytics(
        OrderPlacedEvent event
    ) {

        System.out.println(
            "Updating analytics"
        );
    }
}
```

---

# Mermaid

```mermaid
flowchart TD

    A[OrderPlacedEvent]

    A --> B[EmailListener]

    A --> C[InvoiceListener]

    A --> D[AnalyticsListener]
```

---

# PART 3 — Synchronous Behavior (IMPORTANT)

By default:

```text
@EventListener is synchronous
```

---

# Meaning

Publisher thread waits for listeners.

---

# Example

```java
placeOrder()
```

waits until ALL listeners complete.

---

# Problem

Suppose email sending slow.

Entire request becomes slow.

---

# Solution → Async Event Listener

---

# PART 4 — `@Async` + `@EventListener`

VERY IMPORTANT production pattern.

---

# Enable Async

```java
@EnableAsync
@SpringBootApplication
public class App {
}
```

---

# Async Listener

```java
@Component
public class EmailListener {

    @Async
    @EventListener
    public void sendEmail(
        OrderPlacedEvent event
    ) {

        System.out.println(
            "Async Email Sent"
        );
    }
}
```

---

# Mermaid

```mermaid
flowchart TD

    A[Publish Event]

    A --> B[Main Thread Continues]

    A --> C[Async Listener Thread]
```

---

# HUGE BENEFIT

Fast API responses.

---

# VERY IMPORTANT WARNING

Async listeners:

❌ different thread  
❌ different transaction context

This becomes VERY important later.

---

# PART 5 — Transactional Event Listener

MOST IMPORTANT advanced topic.

---

# Problem

Suppose:

```java
@Transactional
public void placeOrder() {

    saveOrder();

    publishEvent();
}
```

---

# What if transaction FAILS later?

Listener may already process event.

DISASTER.

---

# Example Problem

Email sent:

```text
"Your order confirmed"
```

BUT DB transaction rolled back.

Order never saved.

---

# Solution

# `@TransactionalEventListener`

---

# Example

```java
@Component
public class EmailListener {

    @TransactionalEventListener(
        phase =
        TransactionPhase.AFTER_COMMIT
    )
    public void handle(
        OrderPlacedEvent event
    ) {

        System.out.println(
            "Email after successful commit"
        );
    }
}
```

---

# HUGE DIFFERENCE

Listener runs ONLY AFTER successful transaction commit.

---

# Mermaid

```mermaid
flowchart TD

    A[Start Transaction]

    A --> B[Save Order]

    B --> C[Commit Success]

    C --> D[Run Listener]
```

---

# VERY IMPORTANT Transaction Phases

|Phase|Meaning|
|---|---|
|BEFORE_COMMIT|Before commit|
|AFTER_COMMIT|After successful commit|
|AFTER_ROLLBACK|After rollback|
|AFTER_COMPLETION|After commit/rollback|

---

# Example — Rollback Listener

```java
@TransactionalEventListener(
    phase =
    TransactionPhase.AFTER_ROLLBACK
)
```

Useful for:

- cleanup
    
- alerts
    
- compensation logging
    

---

# PART 6 — Event Listener vs Kafka

VERY IMPORTANT interview topic.

---

|Feature|Spring EventListener|Kafka|
|---|---|---|
|Scope|Same application|Distributed systems|
|Persistence|❌ No|✅ Yes|
|Reliability|Low|High|
|Async support|Limited|Strong|
|Cross-service|❌|✅|

---

# Use `@EventListener` For

✅ internal modularity  
✅ decoupling inside monolith  
✅ domain events  
✅ internal workflows

---

# Use Kafka For

✅ microservices  
✅ durable messaging  
✅ distributed systems  
✅ retries  
✅ event streaming

---

# PART 7 — Real Production Use Cases

VERY IMPORTANT.

---

# Common Uses

|Use Case|Example|
|---|---|
|Email notifications|Order placed|
|Audit logging|User updated|
|Analytics|Purchase tracking|
|Cache eviction|Product updated|
|Search indexing|New article created|

---

# Example — Cache Eviction

```java
@EventListener
public void clearCache(
    ProductUpdatedEvent event
) {

    cacheManager.evict(...);
}
```

---

# PART 8 — Domain Events (DDD)

VERY advanced architecture concept.

---

# Core Idea

Entities emit business events.

---

# Example

```text
OrderPlaced
PaymentCompleted
InventoryReserved
```

---

# Mermaid

```mermaid
flowchart TD

    A[Domain Entity]

    A --> B[Domain Event]

    B --> C[Listeners]
```

---

# HUGE Enterprise Benefit

Business workflows become modular.

---

# PART 9 — Common Mistakes

---

# 1. Heavy Logic Inside Listeners

Can slow system badly.

---

# 2. Assuming Listener Runs After Commit

`@EventListener` does NOT guarantee that.

Need:

```java
@TransactionalEventListener
```

---

# 3. Async Listener Without Error Handling

Exceptions may disappear silently.

---

# 4. Using EventListener as Kafka Replacement

Not suitable for distributed systems.

---

# 5. Circular Event Chains

Can create infinite loops.

---

# MOST IMPORTANT THINGS TO REMEMBER

---

# 1. `@EventListener` enables loose coupling

---

# 2. Multiple listeners can react to same event

---

# 3. Default listeners are synchronous

---

# 4. `@Async` enables async listeners

---

# 5. `@TransactionalEventListener(AFTER_COMMIT)` is VERY important

---

# 6. Spring events are intra-application only

---

# 7. Kafka used for distributed systems

---

# Common Interview Questions

---

# Q1. Difference between `@EventListener` and Kafka?

EventListener is internal application eventing.

Kafka is distributed durable messaging.

---

# Q2. Why use `@TransactionalEventListener`?

Ensures listener executes only after successful DB commit.

---

# Q3. Default behavior of EventListener?

Synchronous.

---

# Q4. Can multiple listeners consume same event?

✅ Yes.

---

# Q5. Why use async listeners?

Prevent slow listeners from blocking main request thread.