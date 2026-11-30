---
notion_page_id: 3f5db6aa-17a8-8110-b2c2-ea7d9ac82559
---
I actually think that's the best way for you to learn.

From our previous conversations, I know you're someone who likes to understand **the reasoning first** before writing code. DDD rewards that approach.

Here's the learning path I propose:

> **We will design 10 systems exactly like an architect would.**
> 
> For each one, we'll go from business requirements → domain model → aggregates → entities → value objects → domain events → repositories → services. **No code initially.**

By the time we finish the 10th system, you'll be able to look at any business problem and model it yourself.

---

# The DDD Design Template

Every system we design will follow exactly this template.

```text
1. Understand the Business
2. Ubiquitous Language
3. Actors
4. Use Cases
5. Business Rules
6. Bounded Contexts
7. Aggregates
8. Entities
9. Value Objects
10. Aggregate Behaviors
11. Domain Events
12. Repositories
13. Domain Services
14. Final Domain Diagram
```

Notice we haven't written a single line of Java.

---

# System 1 — Food Ordering System

Let's design it completely.

---

# 1. Business Understanding

Business Goal:

> Customers order food from restaurants.

Simple?

Actually there are many businesses involved.

```text
Customer

↓

Restaurant

↓

Payment

↓

Kitchen

↓

Delivery

↓

Notification
```

Each one has different responsibilities.

---

# 2. Ubiquitous Language

This is the shared vocabulary used by developers and business experts.

## Nouns

```text
Customer

Restaurant

Menu

Product

Order

Order Item

Payment

Delivery

Driver

Coupon

Address

Money

Tracking

Review

Notification
```

---

## Verbs

```text
Register Customer

Browse Restaurant

Browse Menu

Place Order

Accept Order

Reject Order

Pay Order

Prepare Food

Assign Driver

Pickup Order

Deliver Order

Cancel Order

Refund Payment

Rate Restaurant
```

Notice these verbs will later become methods.

---

# 3. Actors

```text
Customer

Restaurant Owner

Kitchen Staff

Delivery Partner

Payment Gateway

Admin
```

---

# 4. Use Cases

Customer

```text
Register

Login

Browse Restaurants

Browse Menu

Place Order

Cancel Order

Track Order

Pay

Review Restaurant
```

Restaurant

```text
Add Product

Update Product

Deactivate Product

Accept Order

Reject Order

Prepare Order
```

Delivery

```text
Accept Delivery

Pickup Order

Deliver Order
```

Admin

```text
Manage Restaurants

Suspend Customer

Refund Orders
```

---

# 5. Business Rules

Now the important part.

## Customer Rules

```text
Customer must be registered.

Customer cannot place empty order.

Customer must have delivery address.

Customer cannot order from blocked account.
```

---

## Restaurant Rules

```text
Restaurant must be active.

Restaurant must contain ordered products.

Restaurant products must be available.

Restaurant cannot accept more orders than capacity.

Restaurant can reject order.
```

---

## Order Rules

```text
Order must contain at least one item.

Order total equals sum of item totals.

Paid order cannot be modified.

Delivered order cannot be cancelled.

Cancelled order cannot become approved.

Order belongs to one customer.

Order belongs to one restaurant.

TrackingId generated once.

Status follows lifecycle.

Price immutable after payment.
```

---

## Payment Rules

```text
Cannot pay twice.

Payment amount must equal order amount.

Refund only after successful payment.

Failed payment keeps order pending.
```

---

## Delivery Rules

```text
Driver assigned once.

Delivered order cannot return to preparing.

Cancelled order cannot be delivered.
```

---

Already we have nearly **30 business rules**.

Those rules drive the design.

---

# 6. Bounded Contexts

Now split the business.

```text
Ordering Context

Restaurant Context

Customer Context

Payment Context

Delivery Context

Notification Context
```

Each has its own model.

---

# 7. Aggregates

Now ask

> What must stay consistent together?

---

## Customer Aggregate

```
Customer
```

Contains

```text
Customer

Addresses

Reward Points

Preferences
```

Aggregate Root

```
Customer
```

---

## Restaurant Aggregate

```
Restaurant
```

Contains

```text
Restaurant

Products

Opening Hours
```

Aggregate Root

```
Restaurant
```

---

## Order Aggregate

This is the most important one.

Contains

```text
Order

Order Item

Product Snapshot
```

Aggregate Root

```
Order
```

---

## Payment Aggregate

Contains

```text
Payment

Transaction
```

Aggregate Root

```
Payment
```

---

## Delivery Aggregate

Contains

```text
Delivery

Driver Assignment

Delivery Tracking
```

Aggregate Root

```
Delivery
```

---

# 8. Entities

Now identify everything that has identity.

## Customer

```java
CustomerId customerId
String name
Email email
Phone phone
CustomerStatus status
List<Address> addresses
RewardPoints rewardPoints
```

---

## Restaurant

```java
RestaurantId restaurantId
String name
RestaurantStatus status
Address location
List<Product> menu
OpeningHours openingHours
```

---

## Product

```java
ProductId productId
String name
String description
Money price
Boolean available
Category category
```

---

## Order

```java
OrderId orderId
CustomerId customerId
RestaurantId restaurantId
TrackingId trackingId
Address deliveryAddress
OrderStatus status
Money totalPrice
List<OrderItem> items
List<String> failureMessages
Instant createdAt
```

---

## OrderItem

```java
OrderItemId orderItemId
ProductSnapshot product
Quantity quantity
Money unitPrice
Money subtotal
```

---

## Payment

```java
PaymentId paymentId
OrderId orderId
Money amount
PaymentStatus status
TransactionId transactionId
Instant paidAt
```

---

## Delivery

```java
DeliveryId deliveryId
OrderId orderId
DriverId driverId
DeliveryStatus status
Instant pickupTime
Instant deliveredTime
```

---

# 9. Value Objects

Notice these don't live independently.

```text
Money

Address

Email

Phone

Quantity

Percentage

TrackingId

CustomerId

OrderId

RestaurantId

ProductId

PaymentId

DriverId

TransactionId
```

Value Objects are usually immutable.

---

# 10. Aggregate Behaviors

Now we stop thinking about setters.

We think about business actions.

---

## Customer

```text
register()

addAddress()

changePhone()

earnRewardPoints()

redeemRewardPoints()

block()

activate()
```

---

## Restaurant

```text
activate()

deactivate()

addProduct()

removeProduct()

changePrice()

markProductAvailable()

markProductUnavailable()

acceptOrder()

rejectOrder()
```

---

## Order

```text
create()

addItem()

removeItem()

changeQuantity()

calculateTotal()

pay()

approve()

cancel()

startPreparing()

markReady()

assignTracking()

validate()
```

Notice these methods sound like business language.

---

## Payment

```text
process()

authorize()

capture()

refund()

fail()
```

---

## Delivery

```text
assignDriver()

pickup()

deliver()

cancelDelivery()
```

---

# 11. Domain Events

These are facts.

Customer

```text
CustomerRegistered
CustomerBlocked
```

Restaurant

```text
RestaurantActivated
RestaurantDeactivated
ProductAdded
ProductPriceChanged
```

Order

```text
OrderCreated
OrderPaid
OrderApproved
OrderCancelled
OrderPrepared
OrderDelivered
```

Payment

```text
PaymentCompleted
PaymentFailed
RefundProcessed
```

Delivery

```text
DriverAssigned
OrderPickedUp
OrderDelivered
```

---

# 12. Repositories

Repositories exist **only for Aggregate Roots**.

```text
CustomerRepository

RestaurantRepository

OrderRepository

PaymentRepository

DeliveryRepository
```

Not

```text
OrderItemRepository

MoneyRepository

AddressRepository
```

Because those are inside aggregates.

---

# 13. Domain Services

Some business operations don't naturally belong to a single aggregate because they coordinate multiple aggregates.

Examples:

```text
OrderPlacementService
- Validates customer
- Validates restaurant
- Validates menu
- Creates Order

PricingService
- Calculates discounts
- Taxes
- Coupons

PaymentDomainService
- Verifies payable amount
- Creates payment request

DeliveryAssignmentService
- Finds available driver

RestaurantValidationService
- Ensures restaurant can fulfill the order
```

---

# 14. Final Domain Model (Conceptual)

```text
                   Food Ordering System

               +-------------------------+
               |      Customer           |
               | Aggregate Root          |
               +-------------------------+
                          |
                          | places
                          v
               +-------------------------+
               |        Order            |
               | Aggregate Root          |
               +-------------------------+
                |           |
                | contains  |
                v           v
          OrderItem    Product Snapshot

                          |
                          | references
                          v
               +-------------------------+
               |      Restaurant         |
               | Aggregate Root          |
               +-------------------------+
                          |
                          v
                       Product

                          |
                          v
               +-------------------------+
               |       Payment           |
               | Aggregate Root          |
               +-------------------------+

                          |
                          v
               +-------------------------+
               |       Delivery          |
               | Aggregate Root          |
               +-------------------------+
```

---

## This is how we'll continue

This food ordering system is our **foundation**. Every concept in DDD appears here: entities, value objects, aggregates, aggregate roots, repositories, domain services, invariants, and domain events.

For the next systems—banking, e-commerce, ride sharing, library management, hospital management, hotel booking, etc.—we'll use the **same 14-step process**. Over time, you'll notice that the domain model emerges naturally from understanding the business, rather than from thinking about classes or database tables. That's the core habit DDD is trying to teach.