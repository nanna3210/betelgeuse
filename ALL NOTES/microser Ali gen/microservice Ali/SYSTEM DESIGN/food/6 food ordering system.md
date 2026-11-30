---
notion_page_id: 3f5db6aa-17a8-819c-a55b-ea1146d629b0
---
Perfect. From this point onward, let's do this as if I'm mentoring a junior architect. I'll ask the same questions I would ask a team during a DDD design session.

---

# Module 1: Designing the Order Aggregate

Forget Java.

Forget Spring.

Forget JPA.

Imagine you're in a meeting room with the business owner.

I ask:

> **"What is an Order?"**

Most developers answer:

> "It has orderId, customerId, price..."

That's a poor answer.

A DDD architect answers:

> **"An Order is a business commitment made by a customer to purchase products from a restaurant."**

Notice that definition says **what it is**, not **what it contains**.

That difference is huge.

---

# Question 1

## Why does an Order exist?

Not technically.

Business-wise.

I'd answer:

```text
The Order exists to coordinate the entire ordering lifecycle.

Without an Order:

• Customer cannot purchase food.
• Restaurant doesn't know what to prepare.
• Payment has nothing to pay for.
• Delivery has nothing to deliver.
```

So the Order is the **center of the ordering business**.

---

# Question 2

## What responsibilities belong to Order?

This is where most people fail.

People usually list fields.

Instead we list responsibilities.

```text
Create itself

Maintain its own state

Know what was ordered

Know who ordered

Know where to deliver

Calculate total

Validate itself

Accept payment

Approve

Cancel

Reject

Track lifecycle

Publish business events
```

Notice every line is a verb.

---

# Question 3

Now ask yourself:

> **What information does Order need to perform those responsibilities?**

Only now do fields appear.

---

## Responsibility

```text
Know who ordered
```

Requires

```java
CustomerId customerId;
```

---

## Responsibility

```text
Know restaurant
```

Requires

```java
RestaurantId restaurantId;
```

---

## Responsibility

```text
Know products
```

Requires

```java
List<OrderItem> items;
```

---

## Responsibility

```text
Know delivery location
```

Requires

```java
Address deliveryAddress;
```

---

## Responsibility

```text
Track progress
```

Requires

```java
OrderStatus status;
```

---

## Responsibility

```text
Know total
```

Requires

```java
Money totalPrice;
```

---

Notice something.

We didn't invent fields.

The **responsibilities demanded them**.

This is exactly how experienced architects think.

---

# Question 4

Now the important question.

## What must NEVER happen?

These are called **Invariants**.

Think of them as

> "laws of the Order."

Example

---

### Law 1

```text
Order must contain at least one item.
```

Therefore

This is illegal

```text
Order
Items = []
```

---

### Law 2

```text
Every OrderItem quantity must be greater than zero.
```

Illegal

```text
Burger

Quantity = -2
```

---

### Law 3

```text
Total Price must always equal

sum(OrderItem subtotals)
```

If someone changes one item,

Order MUST recalculate.

---

### Law 4

```text
Paid Order cannot be modified.
```

Illegal

```text
Pay

↓

Add Burger
```

---

### Law 5

```text
Delivered Order cannot be cancelled.
```

Illegal

```text
Delivered

↓

Cancelled
```

---

### Law 6

```text
Restaurant cannot change after order creation.
```

Illegal

```text
Restaurant A

↓

Restaurant B
```

---

### Law 7

```text
Customer cannot change after creation.
```

---

### Law 8

```text
TrackingId never changes.
```

---

### Law 9

```text
OrderStatus follows only allowed transitions.
```

---

### Law 10

```text
Every item price contributes to total.
```

---

Notice something.

These rules have NOTHING to do with Java.

These are business laws.

The Aggregate Root exists only to protect them.

---

# Question 5

Now ask

> **Who is responsible for enforcing those laws?**

Answer

```text
Order
```

This single answer explains why Order is the Aggregate Root.

---

# Aggregate Root = Business Guardian

Think of the Aggregate Root as a security guard.

```
                   Order

            ┌──────────────────┐
            │                  │
            │    Security      │
            │      Guard       │
            │                  │
            └──────────────────┘
                     ▲
                     │
      Every modification comes here
```

Nobody bypasses it.

---

Imagine someone says

```java
orderItem.setPrice(...)
```

The guard says

❌

No.

Go through Order.

---

Instead

```java
order.changeItemPrice(...)
```

Order checks

```text
Paid?

Cancelled?

Valid Price?

Recalculate Total?

Publish Event?
```

Only then does the change happen.

---

# One sentence you should remember forever

> **The Aggregate Root exists to protect the business invariants of everything inside its boundary.**

Not to store data.

Not because JPA needs it.

Not because the book said so.

To **protect the business**.

---

## Your Homework (No Coding)

Take a notebook and write one page answering only these four questions for the `Order` aggregate:

1. **Why does the Order exist?**
    
2. **What responsibilities does it have?**
    
3. **What business laws (invariants) must it enforce?**
    
4. **Why is the Order the Aggregate Root instead of `OrderItem`?**
    

If you can answer those without looking back at the notes, you've understood more about DDD than many developers who have used it for years.

After that, we'll move to a topic that almost every DDD learner struggles with initially:

> **How do you decide whether something should be an Entity, a Value Object, or an Aggregate?**

I'll give you a decision framework that you can apply to **any** domain—not just food ordering. That framework is one of the most valuable mental models in DDD.