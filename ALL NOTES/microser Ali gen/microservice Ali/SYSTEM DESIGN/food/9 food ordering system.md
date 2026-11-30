---
notion_page_id: 3f5db6aa-17a8-810c-b862-e2457d35991d
---
Excellent. This is the session that ties everything together.

Imagine we have just joined a company. The Product Manager walks into the room and says:

---

# Requirement Document

> We are building an online food ordering platform.

Features:

- Customers can browse restaurants.
    
- Restaurants have menus.
    
- Customers place orders.
    
- Restaurants accept/reject orders.
    
- Customers pay.
    
- Delivery partner delivers food.
    
- Customers can cancel before preparation.
    
- Notifications are sent.
    

That's all the requirements we have.

**We don't open IntelliJ.**

---

# Step 1 — Discover the Business

First question:

> **What businesses exist inside this company?**

People often answer:

> Food Ordering

Wrong.

There are **multiple businesses**.

```text
                 Food Ordering Company
                         │
      ┌──────────┬──────────┬──────────┬──────────┬──────────┐
      ▼          ▼          ▼          ▼          ▼
 Customer   Restaurant   Ordering   Payment   Delivery
```

Notice something.

The company is **not one business**.

It contains multiple smaller businesses.

This is the first DDD concept.

## Bounded Context

Each business has

- its own rules
    
- its own language
    
- its own data
    
- its own lifecycle
    

---

# Step 2 — Why do we split them?

Imagine we didn't.

We make one huge service.

```text
FoodService

Customer

Restaurant

Payment

Delivery

Notification

Order

Coupon

Review

Wallet

Invoice

Driver

Address

Menu

...
```

Soon it becomes

```
FoodService.java

15000 lines
```

Everything depends on everything.

Every deployment becomes risky.

Every developer touches the same code.

---

Instead

DDD says

Split by business capability.

```text
Customer Context

Restaurant Context

Ordering Context

Payment Context

Delivery Context

Notification Context
```

Each team can own one context.

---

# Step 3 — What belongs inside each Context?

This is where architecture begins.

---

## Customer Context

Question

What does Customer Business care about?

Not Orders.

Not Payments.

Only customer-related things.

```text
Customer

Addresses

Reward Points

Preferences

Profile
```

Business Rules

```text
Customer can register.

Customer can block.

Customer can update address.

Customer earns points.
```

Notice

No payment logic.

No restaurant logic.

---

## Restaurant Context

Restaurant Business cares about

```text
Restaurant

Products

Menu

Opening Hours

Availability
```

Business Rules

```text
Restaurant can deactivate.

Restaurant changes menu.

Restaurant changes prices.

Restaurant marks products unavailable.
```

Nothing about payment.

---

## Ordering Context

Ordering Business only cares about

```text
Order

OrderItem

Tracking

Status
```

Business Rules

```text
Create Order

Approve Order

Cancel Order

Calculate Total

Track Order
```

---

## Payment Context

```text
Payment

Transaction

Refund

Authorization
```

Business Rules

```text
Process Payment

Refund

Fail Payment

Retry
```

---

## Delivery Context

```text
Driver

Delivery

Route

Pickup

Drop
```

Business Rules

```text
Assign Driver

Pickup

Deliver

Cancel Delivery
```

---

Already our huge system has become understandable.

---

# Step 4 — Context Communication

This is another place beginners struggle.

Question

Does Order call Payment directly?

Many people say

Yes.

DDD says

Usually **No**.

Instead

```
Customer clicks Pay

↓

Ordering Context

↓

OrderPaid Event

↓

Payment Context

↓

PaymentCompleted Event

↓

Ordering Context

↓

OrderApproved Event
```

Notice

Contexts communicate through **events**.

Not giant object references.

---

# Step 5 — Now zoom into ONE Context

Forget the whole company.

Let's only study

```
Ordering Context
```

Inside it

What business concepts exist?

```
Order

OrderItem

Money

Address

TrackingId

OrderStatus
```

Now ask

Which of these have identity?

---

Order

Yes.

---

Money

No.

---

TrackingId

No.

---

Address

No.

---

OrderItem

Yes.

---

Now ask

Can OrderItem live alone?

No.

Therefore

```
Order
```

becomes Aggregate Root.

---

# Step 6 — The Order Aggregate

Now let's build it.

```
                Order
          (Aggregate Root)
                    │
     ┌──────────────┼──────────────┐
     │              │              │
     ▼              ▼              ▼
 OrderItem      Address        Money
                    │
                    ▼
              TrackingId
```

Notice

Only

```
Order
```

can change anything.

Nobody modifies OrderItem directly.

---

# Step 7 — Why does Order own OrderItem?

Imagine

```
Burger x2
```

changes to

```
Burger x10
```

What changes?

```
Subtotal

↓

Total

↓

Tax

↓

Discount

↓

Final Amount
```

One change affects everything.

Therefore

Order protects it.

---

# Step 8 — Why isn't Restaurant inside Order?

Imagine

Restaurant changes

```
Address
```

Should Order total change?

No.

Restaurant changes

```
Phone Number
```

Should Order change?

No.

Restaurant changes

```
Rating
```

Should Order change?

No.

Therefore

Restaurant belongs outside.

Order stores only

```
RestaurantId
```

---

# Step 9 — The Repository Rule

Now comes something many people misunderstand.

Suppose we have

```
Order

↓

OrderItem
```

Should we create

```
OrderRepository

OrderItemRepository
```

No.

Why?

Because nobody loads an OrderItem independently.

You always load

```
Order
```

which already contains its OrderItems.

Therefore

```
OrderRepository
```

is enough.

General rule:

> **Only Aggregate Roots get repositories.**

---

# Step 10 — Where does business logic go?

Suppose someone writes

```java
order.setStatus(APPROVED);
```

This is bad.

Why?

Because

Who checked

- payment?
    
- cancellation?
    
- restaurant acceptance?
    

Nobody.

Instead

```java
order.approve();
```

Now Order can verify

```
Already cancelled?

Already delivered?

Payment completed?

Restaurant accepted?
```

Business logic belongs inside the aggregate.

---

# The Big Picture

Let's put everything together.

```text
                          Food Ordering Company
                                      │
      ┌───────────────┬───────────────┬───────────────┐
      ▼               ▼               ▼
 Customer        Restaurant       Ordering
 Context          Context          Context
                                      │
                                      ▼
                            +------------------+
                            |      Order       |  <-- Aggregate Root
                            +------------------+
                              │      │      │
                              ▼      ▼      ▼
                         OrderItem Address Money
                                      │
                                      ▼
                                 TrackingId

Ordering Context
        │
        │ publishes events
        ▼
 Payment Context  ─────► Delivery Context ─────► Notification Context
```

---

# The 10 Rules I Want You to Memorize

Don't memorize definitions. Memorize these rules.

### Rule 1

Start with the **business**, never the database.

---

### Rule 2

Find the **business rules** before designing classes.

---

### Rule 3

Business rules define **aggregate boundaries**.

---

### Rule 4

Every aggregate has exactly **one Aggregate Root**.

---

### Rule 5

Everything inside an aggregate changes **together**.

---

### Rule 6

Reference other aggregates **by ID**, not by object.

---

### Rule 7

Only Aggregate Roots have **Repositories**.

---

### Rule 8

Value Objects have **no identity** and are immutable.

---

### Rule 9

Business logic lives in the **Domain**, not Controllers or Services.

---

### Rule 10

Bounded Contexts communicate through **Domain Events**, not direct dependencies.

---

# Your DDD Mental Algorithm

This is the algorithm I use when I receive a new project.

```text
Requirement
      │
      ▼
Understand the Business
      │
      ▼
Find Business Capabilities
      │
      ▼
Create Bounded Contexts
      │
      ▼
Find Business Concepts
      │
      ▼
Entity or Value Object?
      │
      ▼
Which things change together?
      │
      ▼
Create Aggregate
      │
      ▼
Choose Aggregate Root
      │
      ▼
Write Business Rules
      │
      ▼
Discover Behaviors
      │
      ▼
Publish Domain Events
      │
      ▼
Design Repositories
      │
      ▼
Write Code
```

---

## From the next session onward, we'll stop studying DDD in isolation.

We'll use **your actual project**:

```
food-ordering-system
    └── order-service
```

We'll design and implement it module by module. Every package, interface, aggregate, repository, and service will come from this algorithm instead of being invented arbitrarily. By the end, you'll not only know **what** a DDD project looks like—you'll understand **why** every class exists.