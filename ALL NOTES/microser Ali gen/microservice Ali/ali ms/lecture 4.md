---
notion_page_id: 3f5db6aa-17a8-81ab-ae9a-c5dadf6ef2e3
---
This diagram is one of the best ways to understand **Clean Architecture** in a Spring Boot application. Let's walk through it from **left to right** and then trace a real request through the system.

---
![screenshot 2026-08-07 032847.png](.assets/obsidian-1796022676920/microser-Ali-gen-microservice-Ali-ali-ms-pics-Screenshot-2026-08-07-032847.png)
# The Big Picture

```text
                     Spring Boot Application
                            │
      ┌──────────────────────────────────────────┐
      │                                          │
      │           Business Logic (Core)          │
      │                                          │
      └──────────────────────────────────────────┘
           ▲                         ▲
           │                         │
     Input Ports               Output Ports
           ▲                         ▲
           │                         │
 REST Controller          Database / Kafka / APIs
```

The most important rule is:

> **Everything depends on the Domain Layer. The Domain Layer depends on nothing outside itself.**

---

# 1. Spring Boot Container

```text
Container
Spring Boot
```

Spring Boot is simply the runtime container.

It is responsible for:

- Dependency Injection
    
- Bean creation
    
- REST endpoints
    
- Transactions
    
- Scheduling
    
- Configuration
    

Notice something important:

> **Spring Boot is NOT your business logic.**

Think of it like this:

```text
Spring Boot
     │
Runs your application

NOT

Your application itself
```

---

# 2. UI

```text
UI

REST Client
```

This could be

- Angular
    
- React
    
- Mobile App
    
- Postman
    
- Another Microservice
    

Suppose Angular sends

```http
POST /orders
```

The UI knows nothing about business logic.

It only knows HTTP.

---

# 3. API Layer (Primary Adapter)

```text
API Layer

REST Controllers
```

The controller is called a

**Primary Adapter**

because it **drives** the application.

Example

```java
@RestController
class OrderController {

    private final CreateOrderUseCase useCase;

    @PostMapping("/orders")
    public OrderResponse create(
            @RequestBody CreateOrderRequest request) {

        return useCase.create(request);

    }
}
```

Notice something.

Controller depends on

```text
CreateOrderUseCase
```

NOT

```text
OrderService
```

Why?

Because Controller should know only the interface.

That interface is the

> **Input Port**

---

# What is an Input Port?

The diagram says

```text
Domain Layer Interface

(Input Port)
```

Think of it like a **door** into your business logic.

Example

```java
public interface CreateOrderUseCase {

    Order create(CreateOrderCommand command);

}
```

Anyone can use this

- Controller
    
- CLI
    
- Scheduler
    
- Test
    

without knowing implementation.

---

# 4. Domain Layer

This is the heart.

```text
Business Logic
```

Everything important lives here.

For example

```text
Calculate Discount

Validate Order

Transfer Money

Calculate Tax

Reserve Inventory
```

This layer should NOT know

- Spring
    
- JPA
    
- Kafka
    
- PostgreSQL
    
- Redis
    

Only business.

Example

```java
public class CreateOrderService
        implements CreateOrderUseCase {

}
```

Inside

```java
if(stock == 0)
    throw new OutOfStockException();

calculateDiscount();

calculateTax();
```

That is business logic.

---

## Why is it called "Independent & Stable"?

Because business rules change less frequently than technology.

Technology changes

```text
MySQL

↓

MongoDB

↓

PostgreSQL
```

Business rule

```text
Premium customers get 20% discount
```

doesn't care about databases.

---

# 5. Data Layer

```text
Data Layer

RDBMS
```

This contains

```text
Spring Data JPA

Hibernate

Repositories

SQL
```

Notice the arrow.

The diagram says

```text
Dependency Inversion (DIP)
```

Let's understand this.

---

## Traditional Architecture

```text
Service

↓

JpaRepository
```

Service directly depends on JPA.

Bad.

---

## Clean Architecture

Instead

```text
Domain

↓

OrderRepository (Interface)

↓

JpaOrderRepository
```

Example

Domain

```java
public interface OrderRepository {

    Order save(Order order);

}
```

Adapter

```java
@Repository
public class JpaOrderRepository
       implements OrderRepository {

}
```

Notice

Business logic never imports

```java
JpaRepository
```

Only interface.

---

# What is an Output Port?

The diagram says

```text
Data Layer Interface

(Output Port)
```

This is another interface.

Example

```java
public interface OrderRepository {

    Order save(Order order);

}
```

Business logic says

> "Someone save this."

It doesn't care who.

---

# Database Adapter

The diagram says

```text
implements
```

Meaning

```java
interface OrderRepository
```

implemented by

```java
JpaOrderRepository
```

Like

```text
OrderRepository

▲

JpaOrderRepository
```

Tomorrow

```text
MongoRepository
```

can replace it.

Business logic stays untouched.

---

# External Service

Suppose you call

```text
Payment Service

Shipping Service

Inventory Service
```

Don't do

```java
RestTemplate
```

inside business logic.

Instead

Create

```java
public interface PaymentGateway {

    PaymentResult pay(...);

}
```

Business logic calls

```java
paymentGateway.pay(...)
```

Implementation

```java
StripeGateway

PayPalGateway

RazorpayGateway
```

are adapters.

---

# Messaging Component

Exactly same idea.

Suppose after placing order

you publish Kafka event.

Wrong approach

```java
@Service
class OrderService{

    KafkaTemplate.send(...)

}
```

Business logic now depends on Kafka.

---

Instead

Output Port

```java
public interface OrderEventPublisher {

    publish(OrderCreatedEvent event);

}
```

Implementation

```java
KafkaOrderPublisher
```

Business logic

```java
publisher.publish(event);
```

It doesn't know Kafka exists.

Tomorrow

RabbitMQ

AWS SNS

ActiveMQ

can replace Kafka.

---

# Why is this Dependency Injection?

Spring Boot injects

```text
OrderRepository
```

with

```text
JpaOrderRepository
```

Example

```java
@Service
public class CreateOrderService
implements CreateOrderUseCase{

    private final OrderRepository repository;

}
```

Spring injects

```java
JpaOrderRepository
```

because it implements

```java
OrderRepository
```

Business logic never creates objects itself.

---

# Why Dependency Inversion Principle (DIP)?

This arrow is the most important one.

Normally

```text
Business

↓

Database
```

Clean Architecture reverses it.

```text
Business

↑

Repository Interface

↓

Jpa Repository
```

Meaning

Database depends on Business contracts.

Business does NOT depend on database.

---

# Complete Request Flow

Suppose user creates an order.

```text
Angular

↓

POST /orders

↓

OrderController

↓

CreateOrderUseCase
(Input Port)

↓

CreateOrderService
(Business Logic)

↓

OrderRepository
(Output Port)

↓

JpaOrderRepository
(Adapter)

↓

MySQL
```

Then

```text
CreateOrderService

↓

OrderEventPublisher
(Output Port)

↓

KafkaPublisher
(Adapter)

↓

Kafka
```

Then

```text
CreateOrderService

↓

PaymentGateway
(Output Port)

↓

StripeGateway

↓

Stripe API
```

Notice that the business logic only talks to **interfaces**. It never knows whether the implementations use MySQL, PostgreSQL, Kafka, RabbitMQ, Stripe, or another technology.

---

# How this maps to a Spring Boot project

A typical project structure would look like this:

```text
src/main/java
└── com.example.orders
    ├── adapter
    │   ├── in
    │   │   └── web
    │   │       └── OrderController.java
    │   └── out
    │       ├── persistence
    │       │   └── JpaOrderRepository.java
    │       ├── messaging
    │       │   └── KafkaOrderPublisher.java
    │       └── payment
    │           └── StripePaymentGateway.java
    │
    ├── application
    │   ├── port
    │   │   ├── in
    │   │   │   └── CreateOrderUseCase.java
    │   │   └── out
    │   │       ├── OrderRepository.java
    │   │       ├── OrderEventPublisher.java
    │   │       └── PaymentGateway.java
    │   └── service
    │       └── CreateOrderService.java
    │
    ├── domain
    │   ├── Order.java
    │   └── OrderItem.java
    │
    └── config
        └── BeanConfiguration.java
```

This structure is what you'll commonly see in enterprise Spring Boot applications that implement **Clean Architecture** or **Hexagonal Architecture**.

Since you've been learning **Spring Boot, JPA, Kafka, and microservices**, the next useful step is to build a **complete Order Service** from scratch using this architecture, showing every class and interface (`Controller → Input Port → Use Case → Output Ports → JPA Adapter → Kafka Adapter`) so you can see how all these pieces work together in a real project.