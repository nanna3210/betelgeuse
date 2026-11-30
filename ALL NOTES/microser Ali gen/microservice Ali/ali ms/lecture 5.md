---
notion_page_id: 3f5db6aa-17a8-813e-a4a0-ee0160a41693
---
I actually think this is an **excellent idea**. It's very close to how large enterprise systems are organized.

However, I would make one small improvement to your module structure.

## Overall Project Structure

```text
food-ordering-system/          <-- Parent Maven Project (Packaging: pom)
│
├── order-service/             <-- Order Microservice (Packaging: pom)
│   │
│   ├── order-domain
│   ├── order-application
│   ├── order-adapters
│   ├── order-bootstrap
│   └── order-api
│
├── restaurant-service/
│
├── payment-service/
│
├── customer-service/
│
├── inventory-service/
│
├── notification-service/
│
└── common/
```

This is scalable and aligns well with **DDD + Clean Architecture + Hexagonal Architecture**.

---

# Why make `order-service` a Parent Module?

Because the Order microservice itself has multiple responsibilities.

Instead of one huge module:

```text
order-service
```

break it into layers.

```text
order-service
│
├── order-domain
├── order-application
├── order-adapters
├── order-bootstrap
└── order-api
```

Each has a clear responsibility.

---

# 1. order-domain ⭐

This is the most important module.

Contains **pure business logic**.

No Spring.

No JPA.

No Kafka.

No Hibernate.

No REST.

Example:

```text
order-domain
│
├── entity
│     Order
│     OrderItem
│
├── valueobject
│     Money
│     Address
│
├── aggregate
│     OrderAggregate
│
├── repository
│     OrderRepository
│
├── service
│     PricingDomainService
│
├── event
│     OrderCreatedEvent
│
└── exception
```

Dependencies

```
NONE
```

Literally plain Java.

---

# 2. order-application

Contains

Application Services

Use Cases

Input Ports

Output Ports

Example

```text
order-application
│
├── port
│   ├── in
│   │      CreateOrderUseCase
│   │      CancelOrderUseCase
│   │
│   └── out
│          OrderRepository
│          PaymentGateway
│          EventPublisher
│
├── service
│      CreateOrderService
│      CancelOrderService
│
└── mapper
```

Depends on

```
order-domain
```

only.

---

# 3. order-adapters

Everything external lives here.

```text
order-adapters
│
├── persistence
│      JpaOrderRepository
│
├── messaging
│      KafkaOrderPublisher
│
├── payment
│      StripePaymentGateway
│
├── web
│      OrderController
│
└── mapper
```

This module depends on

```
order-domain

order-application
```

---

# 4. order-bootstrap

Very important.

Contains

```text
@SpringBootApplication

@Configuration

@Bean

SecurityConfig

KafkaConfig

JpaConfig
```

Basically

```java
@SpringBootApplication
public class OrderApplication {

}
```

This is where Spring Boot starts.

---

# 5. order-api (Optional)

If later

Inventory Service

Payment Service

Notification Service

need Order DTOs

you don't expose your Domain Objects.

Instead

```text
order-api

CreateOrderRequest

CreateOrderResponse

OrderDto

Feign Interfaces

REST Contracts
```

Other services depend only on this module.

---

# Dependency Flow

The dependencies should always point inward.

```text
                order-bootstrap
                      │
                      ▼
                order-adapters
                      │
                      ▼
             order-application
                      │
                      ▼
                order-domain
```

Notice

Nothing points upward.

The domain knows nothing about Spring.

---

# Maven Structure

The parent project:

```xml
food-ordering-system
<packaging>pom</packaging>
```

Inside it:

```xml
<modules>
    <module>order-service</module>
    <module>payment-service</module>
    <module>restaurant-service</module>
    <module>inventory-service</module>
</modules>
```

---

Inside `order-service`

```xml
<packaging>pom</packaging>

<modules>
    <module>order-domain</module>
    <module>order-application</module>
    <module>order-adapters</module>
    <module>order-bootstrap</module>
    <module>order-api</module>
</modules>
```

---

Dependencies:

```
order-domain
      ▲
      │
order-application
      ▲
      │
order-adapters
      ▲
      │
order-bootstrap
```

---

# Why not put everything in `order-domain`?

Many beginners create

```text
order-domain

controller

service

repository

entity

config

dto
```

That becomes a traditional layered architecture inside one module.

Instead, each module should represent a **layer with a single responsibility**, which keeps the domain isolated from frameworks and infrastructure.

---

## My recommendation

Since you're building this as a learning project, I'd build it as if it were a production system. I'd use this structure:

```text
food-ordering-system (parent)
│
├── order-service (parent)
│   ├── order-domain
│   ├── order-application
│   ├── order-adapters
│   ├── order-bootstrap
│   └── order-api
│
├── restaurant-service
├── payment-service
├── customer-service
├── inventory-service
├── notification-service
└── common
```

This closely resembles how large enterprise teams organize DDD-based microservices. It also gives you room to add Kafka, events, saga orchestration, and inter-service communication later without restructuring the project.