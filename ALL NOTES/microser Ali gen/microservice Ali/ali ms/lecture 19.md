---
notion_page_id: 3f5db6aa-17a8-816a-98f4-d9eb55f468d5
---
```java
public class PaymentCancelledEvent extends PaymentEvent {

    public PaymentCancelledEvent(Payment payment,
                                 ZonedDateTime createdAt) {
        super(payment, createdAt, Collections.emptyList());
    }

}

%%+++++++++++++++++%%


package com.food.ordering.system.payment.service.domain.event;

import com.food.ordering.system.domain.event.DomainEvent;
import com.food.ordering.system.payment.service.domain.entity.Payment;

import java.time.ZonedDateTime;
import java.util.List;

public abstract class PaymentEvent implements DomainEvent<Payment> {

    private final Payment payment;
    private final ZonedDateTime createdAt;
    private final List<String> failureMessages;

    public PaymentEvent(Payment payment, ZonedDateTime createdAt, List<String> failureMessages) {
        this.payment = payment;
        this.createdAt = createdAt;
        this.failureMessages = failureMessages;
    }

    public Payment getPayment() {
        return payment;
    }

    public ZonedDateTime getCreatedAt() {
        return createdAt;
    }

    public List<String> getFailureMessages() {
        return failureMessages;
    }
}
```


Your two classes fit together in a **Domain‑Driven Design event model**. Let’s unpack them:

## 🧩 `PaymentEvent` (abstract base)

- **Purpose**: A generic domain event tied to a `Payment`.
    
- **Fields**:
    
    - `payment` → the aggregate root (the payment itself).
        
    - `createdAt` → timestamp when the event occurred.
        
    - `failureMessages` → optional list of reasons if something went wrong (e.g., validation errors, external system failures).
        
- **Role**: Defines the **contract** for all payment‑related events (success, failure, cancellation, etc.).
    

## 🧩 `PaymentCancelledEvent` (concrete subclass)

- **Purpose**: A specific event that signals a payment was cancelled.
    
- **Constructor**:
    
    java
    
    ```
    super(payment, createdAt, Collections.emptyList());
    ```
    
    → It passes an empty list of failure messages because cancellation is not treated as a “failure” with multiple error reasons — it’s a deliberate action.
    
- **Role**: Represents a clean cancellation event, distinct from a “failed payment” event.
    

## ⚡ Why This Design

- **Polymorphism**: You can handle all payment events through the `PaymentEvent` interface, but still distinguish between `PaymentCancelledEvent`, `PaymentFailedEvent`, `PaymentCompletedEvent`, etc.
    
- **Consistency**: Every event carries the same core data (`payment`, `createdAt`, `failureMessages`), but subclasses tailor the meaning.
    
- **Event sourcing / messaging**: These events can be published to Kafka or stored in an event store, allowing other services to react (e.g., notify user, trigger refund, update ledger).
    

## 📊 Example Flow

1. **Payment succeeds** → `PaymentCompletedEvent(payment, now, emptyList)`
    
2. **Payment fails** → `PaymentFailedEvent(payment, now, List.of("Insufficient funds", "Card expired"))`
    
3. **Payment cancelled** → `PaymentCancelledEvent(payment, now)`
    

Downstream services can consume these events and act accordingly.

## ✅ Takeaway

- `PaymentEvent` = **base abstraction** for all payment domain events.
    
- `PaymentCancelledEvent` = **specialized event** for cancellations, with no failure messages.
    
- This design makes your event system **extensible, expressive, and consistent** across different payment outcomes.
    

Would you like me to also sketch out a `PaymentFailedEvent` **class** example, so you can see how the `failureMessages` list is actually used in contrast to the cancellation case?