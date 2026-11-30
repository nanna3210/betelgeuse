---
notion_page_id: 3f5db6aa-17a8-815b-8679-ebfe9ea6a6b1
---
Yes. The important thing is to understand **what `PaymentEvent` represents**.

```java
public abstract class PaymentEvent implements DomainEvent<Payment> {

    private final Payment payment;
    private final ZonedDateTime createdAt;
    private final List<String> failureMessages;

    public PaymentEvent(
            Payment payment,
            ZonedDateTime createdAt,
            List<String> failureMessages) {

        this.payment = payment;
        this.createdAt = createdAt;
        this.failureMessages = failureMessages;
    }
}
```

The confusing part is:

```java
private final List<String> failureMessages;
```

Why **a list** instead of just:

```java
private final String failureMessage;
```

Let's understand it from the business perspective.

---

# 1. What is a `PaymentEvent`?

A `PaymentEvent` represents something that happened to a payment.

For example:

```text
Payment
   │
   ├── PaymentStarted
   ├── PaymentCompleted
   └── PaymentFailed
```

You might have:

```java
public class PaymentCompletedEvent extends PaymentEvent {
    ...
}
```

and:

```java
public class PaymentFailedEvent extends PaymentEvent {
    ...
}
```

So when something happens:

```text
Payment
   │
   │ something happened
   ↓
PaymentEvent
   │
   ├── payment
   ├── createdAt
   └── failureMessages
```

---

# 2. Why would a payment have multiple failure messages?

Imagine your payment processing operation.

Suppose a payment fails validation.

You might discover:

```text
1. Card has expired
2. Billing address is invalid
3. Currency is not supported
```

Instead of only keeping:

```text
"Card has expired"
```

you could keep:

```java
List<String>
```

containing:

```text
[
    "Card has expired",
    "Billing address is invalid",
    "Currency is not supported"
]
```

That's why it's a `List`.

---

# 3. Why not just one String?

You could technically do:

```java
private final String failureMessage;
```

But then you can represent only one failure:

```text
"Card has expired"
```

Suppose your validation finds three problems:

```text
Card expired
Invalid billing address
Unsupported currency
```

You would have to combine them into one String:

```text
"Card expired; Invalid billing address; Unsupported currency"
```

Now you've lost the structure.

With:

```java
List<String>
```

you preserve the individual errors:

```text
failureMessages
    │
    ├── "Card expired"
    ├── "Invalid billing address"
    └── "Unsupported currency"
```

This is much easier for another component to process.

---

# 4. But here's something important

The `List<String>` doesn't necessarily mean:

> "Every payment failure always has multiple errors."

It means:

> **"The event is capable of carrying zero, one, or many failure messages."**

For example:

### Successful payment

```java
failureMessages = []
```

### One failure

```java
failureMessages = [
    "Insufficient funds"
]
```

### Multiple failures

```java
failureMessages = [
    "Card expired",
    "Invalid CVV",
    "Billing address mismatch"
]
```

So `List` gives you flexibility.

---

# 5. Why is it inside the EVENT?

This is the more important DDD/event-driven question.

Imagine your payment service processes:

```text
Payment P100
```

and it fails.

The payment domain might publish:

```text
PaymentFailedEvent
```

The event should contain enough information for other components to understand **what happened**.

For example:

```text
PaymentFailedEvent
────────────────────────────
payment
createdAt
failureMessages
```

Then another service receives it:

```text
Payment Service
       │
       │ PaymentFailedEvent
       ↓
      Kafka
       │
       ├────────→ Notification Service
       │
       ├────────→ Order Service
       │
       └────────→ Monitoring
```

The notification service might receive:

```json
{
  "paymentId": "P100",
  "failureMessages": [
      "Insufficient funds",
      "Card expired"
  ]
}
```

It can then tell the customer what went wrong.

---

# 6. Think about your Food Ordering System

You have:

```text
Order
   ↓
Payment
```

Suppose the customer places an order.

```text
Order #100
₹1500
```

Payment processing happens.

Maybe:

```text
Payment
   ↓
Validate
   ↓
❌ Failed
```

There could be several reasons:

```text
failureMessages:

1. Payment gateway unavailable
2. Card authorization failed
```

Then:

```text
PaymentFailedEvent
        │
        ├── payment
        ├── createdAt
        └── failureMessages
                │
                ├── gateway unavailable
                └── authorization failed
```

Kafka can carry that event to other services.

---

# 7. What does `final` mean here?

You have:

```java
private final List<String> failureMessages;
```

`final` means the **reference** cannot be reassigned:

```java
failureMessages = anotherList; // ❌
```

But be careful:

```java
failureMessages.add("another error");
```

could still be possible if the list itself is mutable.

So:

```text
final List
```

does **NOT** automatically mean:

```text
immutable List
```

It only means the reference cannot point to another list.

For a truly immutable event, you might do:

```java
this.failureMessages =
    List.copyOf(failureMessages);
```

Then the event keeps an immutable snapshot.

---

# 8. Why `List<String>` instead of `List<Exception>`?

Because an event is a **message/data contract**.

You don't want to send Java exception objects around:

```java
List<Exception> // ❌
```

Instead:

```java
List<String> // ✅
```

contains simple information:

```text
"Insufficient funds"
"Gateway timeout"
"Invalid card"
```

That can easily become JSON/Kafka data:

```json
{
  "failureMessages": [
    "Insufficient funds",
    "Gateway timeout"
  ]
}
```

That's much more appropriate for an event.

---

# 9. But there's another possibility in this particular design

You should notice that:

```java
PaymentEvent
```

is **abstract**.

That means this is probably a base class for multiple payment events.

For example:

```text
                 PaymentEvent
                      │
             ┌────────┴────────┐
             │                 │
             ↓                 ↓
    PaymentCompleted      PaymentFailed
```

For a completed event:

```text
failureMessages = []
```

For a failed event:

```text
failureMessages = [
    "Insufficient funds"
]
```

So the base class is giving all payment events a common structure.

---

# 10. Why not put failure messages directly in `Payment`?

This is where the event concept becomes useful.

`Payment` represents the **current state** of the payment.

`PaymentEvent` represents **something that happened**.

For example:

```text
Payment current state:

status = FAILED
```

while:

```text
PaymentFailedEvent:

payment = P100
createdAt = 2026-08-15T...
failureMessages = [
    "Insufficient funds",
    "Card expired"
]
```

The event is a historical fact:

> **"At this point in time, this payment failed for these reasons."**

---

# 11. One subtle point: failure messages may not actually need to be a list

This is worth knowing.

Don't think:

> "DDD requires failureMessages to be a List."

No.

That's simply a **design decision** by whoever wrote this model.

If the business guarantees only one failure reason, this would be perfectly reasonable:

```java
private final String failureMessage;
```

If multiple independent validation/process failures can happen, then:

```java
private final List<String> failureMessages;
```

makes more sense.

For example:

```text
Payment validation
       │
       ├── Card expired
       ├── CVV invalid
       └── Currency unsupported
              ↓
        List<String>
```

---

# The simplest way to remember it

Think of:

```java
private final List<String> failureMessages;
```

as:

> **"When this PaymentEvent represents a failure, I want to carry all the reasons that caused or describe that failure."**

So:

```text
SUCCESS
failureMessages = []


FAILURE
failureMessages = [
    "Insufficient funds"
]


MULTIPLE PROBLEMS
failureMessages = [
    "Card expired",
    "CVV invalid",
    "Billing address mismatch"
]
```

And because this is an **event**, those messages can travel with the event to Kafka/other services so consumers know **what happened and why**.