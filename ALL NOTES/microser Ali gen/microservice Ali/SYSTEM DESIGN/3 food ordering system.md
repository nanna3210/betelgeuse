---
notion_page_id: 3f5db6aa-17a8-811f-884a-c78973a53b9e
---
Perfect. This is going to be our **DDD Design Document**. Think of it like a document written by the Lead Architect before any code is written.

> **Project:** Food Ordering System (Swiggy/Zomato-like)
> 
> **Methodology:** Domain-Driven Design (DDD) + Hexagonal Architecture + Event-Driven Microservices

---

# 1. Business Requirements

## Functional Requirements

### Customer

- Register/Login
    
- Browse Restaurants
    
- Browse Menu
    
- Place Order
    
- Cancel Order
    
- Pay for Order
    
- Track Order
    
- View Order History
    

---

### Restaurant

- Register Restaurant
    
- Manage Menu
    
- Accept Order
    
- Reject Order
    
- Prepare Food
    
- Mark Ready
    

---

### Delivery

- Accept Delivery Request
    
- Pick Up Food
    
- Deliver Food
    

---

### Payment

- Process Payment
    
- Refund Payment
    

---

### Notification

- Notify Customer
    
- Notify Restaurant
    
- Notify Delivery Partner
    

---

# 2. Ubiquitous Language

This is the language every developer, tester, BA and architect will use.

|Business Term|Meaning|
|---|---|
|Customer|Person placing orders|
|Restaurant|Food provider|
|Product|Food item|
|Menu|Collection of Products|
|Order|Customer purchase|
|Order Item|Single product in an order|
|Payment|Financial transaction|
|Delivery|Transportation of food|
|Tracking|Current order state|

---

# 3. Event Storming

Everything important that happens in the system.

```text
CustomerRegistered

RestaurantRegistered

ProductAdded

ProductPriceChanged

OrderCreated

OrderValidated

PaymentRequested

PaymentCompleted

PaymentFailed

OrderApproved

OrderRejected

FoodPrepared

DriverAssigned

OrderPickedUp

OrderDelivered

OrderCancelled

RefundCompleted
```

Notice every event is in **past tense**.

---

# 4. Discover Business Capabilities

Instead of one huge application

```
FoodOrderingSystem
```

we discover six businesses.

```
Food Ordering Company

│
├── Customer Management
├── Restaurant Management
├── Ordering
├── Payment
├── Delivery
└── Notification
```

These become our **Bounded Contexts**.

---

# 5. Bounded Contexts

## Customer Context

Responsible for

```
Customer

Addresses

Reward Points

Profile
```

---

## Restaurant Context

Responsible for

```
Restaurant

Menu

Product

Availability
```

---

## Ordering Context

Responsible for

```
Order

OrderItem

Tracking

Pricing
```

---

## Payment Context

Responsible for

```
Payment

Transaction

Refund
```

---

## Delivery Context

Responsible for

```
Delivery

Driver

Route
```

---

## Notification Context

Responsible for

```
Email

SMS

Push Notification
```

---

# 6. Context Map

```text
                  Customer Context
                          │
                          │
                          ▼
                 Ordering Context
                  /      |       \
                 /       |        \
                ▼        ▼         ▼
        Restaurant   Payment   Delivery
             │          │          │
             └──────────┴──────────┘
                    Notification
```

The Ordering Context is the core domain. Everything else supports it.

---

# 7. Aggregate Discovery

Now we zoom into each bounded context.

---

## Customer Context

```
Customer Aggregate
```

Aggregate Root

```
Customer
```

Contains

```
Customer
Address
RewardPoints
```

---

## Restaurant Context

```
Restaurant Aggregate
```

Aggregate Root

```
Restaurant
```

Contains

```
Restaurant
Product
Menu
```

---

## Ordering Context

```
Order Aggregate
```

Aggregate Root

```
Order
```

Contains

```
Order
OrderItem
ProductSnapshot
```

---

## Payment Context

```
Payment Aggregate
```

Aggregate Root

```
Payment
```

Contains

```
Payment
Transaction
```

---

## Delivery Context

```
Delivery Aggregate
```

Aggregate Root

```
Delivery
```

Contains

```
Delivery
DriverAssignment
```

---

# 8. Complete Domain Model

Now we discover every Entity and Value Object.

---

## Customer Aggregate

### Aggregate Root

```
Customer
```

### Fields

```java
CustomerId id
String name
Email email
Phone phone
CustomerStatus status
List<Address> addresses
RewardPoints rewardPoints
```

### Entities

```
Customer
```

### Value Objects

```
CustomerId

Email

Phone

Address

RewardPoints
```

---

## Restaurant Aggregate

### Aggregate Root

```
Restaurant
```

### Fields

```java
RestaurantId id
String name
Address address
RestaurantStatus status
OpeningHours openingHours
List<Product> products
```

### Product Entity

```java
ProductId id
String name
Money price
boolean available
Category category
```

### Value Objects

```
RestaurantId

ProductId

Money

Address

OpeningHours
```

---

## Order Aggregate

This is the heart of the system.

### Aggregate Root

```
Order
```

Fields

```java
OrderId id

CustomerId customerId

RestaurantId restaurantId

StreetAddress deliveryAddress

TrackingId trackingId

OrderStatus status

Money totalPrice

List<OrderItem> orderItems

List<String> failureMessages

Instant createdAt
```

---

### OrderItem

```java
OrderItemId id

ProductSnapshot product

int quantity

Money unitPrice

Money subTotal
```

---

### Product Snapshot

```java
ProductId id

String name

Money price
```

Notice

This is **NOT**

Restaurant Product.

It is copied during ordering.

---

### Value Objects

```
OrderId

TrackingId

StreetAddress

Money

OrderStatus

CustomerId

RestaurantId
```

---

## Payment Aggregate

```java
Payment

PaymentId

OrderId

Money amount

PaymentStatus

TransactionId

Instant paidAt
```

---

## Delivery Aggregate

```java
Delivery

DeliveryId

OrderId

DriverId

DeliveryStatus

PickupTime

DeliveredTime
```

---

# 9. Aggregate Relationship Diagram

This is one of the most important diagrams in DDD.

```text
                  Customer Aggregate
                  +----------------+
                  |   Customer     |
                  +----------------+
                         |
                  CustomerId
                         |
                         |
                         ▼
                +----------------------+
                |   Order Aggregate    |
                |----------------------|
                | Order (Root)         |
                |----------------------|
                | OrderItem            |
                | Product Snapshot     |
                +----------------------+
                         |
             RestaurantId|
                         |
                         ▼
              +----------------------+
              | Restaurant Aggregate |
              |----------------------|
              | Restaurant (Root)    |
              | Product              |
              +----------------------+
                         |
                         |
                         ▼
               +-------------------+
               | Payment Aggregate |
               +-------------------+
                         |
                         ▼
              +-------------------+
              | Delivery Aggregate|
              +-------------------+
```

Notice carefully:

The **Order Aggregate does not contain a Restaurant object**.

It contains only

```
RestaurantId
```

Similarly

```
CustomerId
```

instead of Customer.

This keeps aggregates independent.

---

## Why this design?

This entire model follows three fundamental DDD principles:

1. **Each aggregate protects its own business invariants.**
    
    - `Order` guarantees valid order states.
        
    - `Restaurant` guarantees valid menu and availability.
        
    - `Customer` guarantees customer profile rules.
        
2. **Aggregates reference each other only by identity**, reducing coupling and allowing independent transactions.
    
3. **The Ordering Context is the core domain**, while Payment, Delivery, and Notification react to events from it rather than sharing internal state.
    

---

## Next Response (Part 2)

In the next part we'll complete the design with:

- Complete UML class diagrams (methods included)
    
- Every business rule (50+ invariants)
    
- Every aggregate behavior
    
- Domain Events
    
- Repository interfaces
    
- Domain Services
    
- Application Services
    
- Command/Query objects
    
- Sequence diagrams (Place Order, Pay Order, Cancel Order)
    
- Saga orchestration
    
- Kafka event flow
    
- Complete multi-module Maven project structure
    

After those two parts, you'll have a document very close to what a senior architect would produce before implementation.