---
notion_page_id: 3f5db6aa-17a8-8146-967d-e18e0086fe04
---
Perfect. This is exactly how senior architects do domain modeling on a whiteboard. **We're not going to think about Java, Spring Boot, JPA, or databases.** We are business analysts first.

I'm going to guide you, but **you will do most of the thinking**. I'll correct you whenever necessary.

---

# Phase 1 – Understand the Business

Imagine a client tells us:

> "We want to build a food ordering system like Swiggy or Uber Eats."

Before writing code, we ask:

## What can happen in this system?

Let's brainstorm.

```text
Customer registers
Customer browses restaurants
Customer views menu
Customer places order
Restaurant accepts order
Restaurant rejects order
Customer pays
Kitchen prepares food
Delivery partner picks order
Order delivered
Customer rates restaurant
```

Notice these are **verbs (behaviors)**.

---

# Phase 2 – Extract the nouns

Now underline every noun.

```text
Customer
Restaurant
Menu
Product
Order
Order Item
Payment
Delivery Partner
Address
Money
Tracking
Review
Coupon
```

These are only **candidates**.

Some will become:

- Aggregate Roots
    
- Entities
    
- Value Objects
    

---

# Phase 3 – Which nouns have their own life?

Ask:

> "Can this object exist independently?"

Let's evaluate.

|Candidate|Independent?|Why?|
|---|---|---|
|Customer|✅ Yes|Exists before placing orders|
|Restaurant|✅ Yes|Exists independently|
|Order|✅ Yes|Lives through many states|
|Product|🤔 Depends|We'll discuss|
|Address|❌ No|Just describes a location|
|Money|❌ No|Just a value|
|TrackingId|❌ No|Just an identifier|
|OrderStatus|❌ No|Enum/value|
|Coupon|✅ Probably|Has its own lifecycle|
|Payment|✅ Yes|Separate process|

Already we're thinking differently.

---

# Phase 4 – Business Rules (Most Important)

Now ask:

## What must NEVER happen?

For example:

```
Customer cannot order from inactive restaurant.

Restaurant must contain the ordered products.

Order must contain at least one item.

Total price =
sum(item subtotal)

Paid order cannot be modified.

Cancelled order cannot become delivered.

Customer cannot pay twice.
```

These are called **invariants**.

Everything in DDD exists to protect these.

---

# Phase 5 – Discover Aggregates

Now ask the magic question.

> **Which objects must always stay consistent together?**

Suppose customer clicks

```
Place Order
```

What changes together?

```
Order created

Order Items created

Total calculated

Status = PENDING

TrackingId generated
```

All happen together.

So they belong in one aggregate.

```
Order Aggregate

Order
OrderItem
Product Snapshot
```

---

Restaurant

What changes together?

```
Restaurant

Menu

Products

Availability
```

Different aggregate.

---

Customer

```
Customer

Addresses

Reward Points
```

Different aggregate.

---

Payment

```
Payment

Transaction

Payment Status
```

Different aggregate.

---

Already we have

```
Order Aggregate

Restaurant Aggregate

Customer Aggregate

Payment Aggregate
```

Notice

Nobody told us.

The business told us.

---

# Phase 6 – Design the Order Aggregate

Now let's think deeply.

Question:

When an order exists,

what information MUST it always know?

I would start with

```java
Order

OrderId

CustomerId

RestaurantId

DeliveryAddress

OrderStatus

TrackingId

List<OrderItem>

TotalPrice

FailureMessages
```

Now ask

Should it contain

```
Restaurant
```

No.

Only

```
RestaurantId
```

Why?

Because Restaurant belongs to another Aggregate.

---

Now OrderItem.

What should OrderItem know?

Maybe

```java
OrderItem

OrderItemId

Product

Quantity

Price

Subtotal
```

Notice

No Customer.

No Restaurant.

Only things related to itself.

---

Product inside Order

Should it contain

```
Description

Ingredients

Category

Restaurant
```

Probably not.

Maybe only

```java
Product

ProductId

Name

Price
```

Why?

Because we only need a snapshot.

---

# Now comes the fun part

This is how I want **you** to think.

## Exercise 1

Design the **Restaurant Aggregate**.

Don't worry about Java syntax.

Just tell me:

```
Restaurant Aggregate

Aggregate Root:
Restaurant

Fields:
?

Contains:
?

Business Rules:
?
```

For example, you can write:

```text
Restaurant

restaurantId
name
active
???

Contains

Product
???

Business Rules

Cannot accept orders if inactive
???
```

Don't look at the course diagram.

Think like you're designing Swiggy from scratch.

Once you answer, we'll review it together like two architects in a design meeting. This back-and-forth is the fastest way to build DDD intuition.