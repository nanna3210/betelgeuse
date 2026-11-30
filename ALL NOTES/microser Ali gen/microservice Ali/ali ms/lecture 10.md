---
notion_page_id: 3f5db6aa-17a8-81ca-be24-d7ee659ac797
---
# Project Structure

## High-Level Architecture

This repository is a multi-module Maven project for a food ordering system. The code is split into a shared `common` module and an `order-service` module that contains the order domain, application service, data access, messaging, and container layers.

```mermaid
flowchart TB
    Root[food-ordering-system]
    Root --> Common[common]
    Root --> OrderService[order-service]

    Common --> CommonDomain[common-domain]

    OrderService --> OrderContainer[order-container]
    OrderService --> OrderMessaging[order-messaging]
    OrderService --> OrderApplication[order-application]
    OrderService --> OrderDataAccess[order-dataaccess]
    OrderService --> OrderDomain[order-domain]

    OrderDomain --> DomainCore[order-domain-core]
    OrderDomain --> ApplicationService[order-application-service]
```

## Module Responsibilities

### `common/common-domain`
Shared building blocks used across services.

### `order-service/order-domain/order-domain-core`
Core order business model, domain rules, domain events, and order-specific value objects.

### `order-service/order-domain/order-application-service`
Application-facing ports, DTOs, and repository/message abstractions for the order use cases.

### `order-service/order-application`
Application bootstrapping layer.

### `order-service/order-dataaccess`
Persistence implementation layer.

### `order-service/order-messaging`
Messaging integration layer.

### `order-service/order-container`
Runtime/container bootstrap layer.

## Class Responsibilities

## Common Domain

### `com.food.ordering.system.domain.entity.BaseEntity`
Base class for entities that own an identity.
- Stores the entity `id`
- Provides `equals` and `hashCode` based on identity
- Gives a common parent for all entities and aggregate roots

### `com.food.ordering.system.domain.entity.AggregateRoot`
Marker base class for aggregate roots.
- Extends `BaseEntity`
- Communicates that the entity is an aggregate boundary

### `com.food.ordering.system.domain.valueObjects.BaseId`
Base class for strongly typed identifier value objects.
- Wraps the raw identifier value
- Provides equality and hash code by value
- Prevents using plain primitives or strings where a typed ID is better

### `com.food.ordering.system.domain.valueObjects.CustomerId`
Typed identifier for a customer.

### `com.food.ordering.system.domain.valueObjects.OrderId`
Typed identifier for an order in the shared domain.

### `com.food.ordering.system.domain.valueObjects.ProductId`
Typed identifier for a product.

### `com.food.ordering.system.domain.valueObjects.RestaurantId`
Typed identifier for a restaurant.

### `com.food.ordering.system.domain.valueObjects.Money`
Money value object used for prices and calculations.
- Stores the amount as `BigDecimal`
- Supports `add`, `substract`, and `multiply`
- Normalizes arithmetic results to scale 2
- Exposes comparison helpers such as `isGreaterThanZero`

### `com.food.ordering.system.domain.valueObjects.OrderStatus`
Shared order lifecycle states.
- `PENDING`
- `PAID`
- `APPROVED`
- `CANCELLING`
- `CANCELLED`

### `com.food.ordering.system.domain.valueObjects.PaymentStatus`
Payment lifecycle states.
- `COMPLETED`
- `CANCELLED`
- `FAILED`

### `com.food.ordering.system.domain.valueObjects.OrderApprovalStatus`
Restaurant approval states.
- `APPROVED`
- `REJECTED`

### `com.food.ordering.system.domain.DomainConstants`
Shared constants used across the system, including the UTC time zone identifier.

### `com.food.ordering.system.domain.excepttion.DomainException`
Base runtime exception for domain-level failures.

### `com.food.ordering.system.domain.events.DomainEvent`
Common contract for domain events published by aggregates and services.

### `com.food.ordering.system.domain.events.publisher.DomainEventPublisher`
Generic publishing contract for domain events.

## Order Domain Core

### `com.food.ordering.system.order.service.domain.entitty.Customer`
Order-side customer aggregate placeholder.
- Extends `AggregateRoot<CustomerId>`
- Represents the customer in the order domain model

### `com.food.ordering.system.order.service.domain.entitty.Product`
Order-side product entity.
- Holds the product identity, name, and price
- Can be updated with confirmed product data from the restaurant

### `com.food.ordering.system.order.service.domain.entitty.Restaurant`
Restaurant aggregate used during order validation.
- Stores the restaurant identity
- Holds the restaurant product list
- Tracks whether the restaurant is active

### `com.food.ordering.system.order.service.domain.entitty.OrderItem`
Line item inside an order aggregate.
- Stores product, quantity, price, and subtotal
- Initializes itself with the parent order id and item id
- Validates that item price and subtotal are consistent

### `com.food.ordering.system.order.service.domain.entitty.Order`
Main order aggregate and the center of the order business rules.
- Holds customer, restaurant, address, total price, items, tracking id, and status
- Validates initial state, total price, and order item prices
- Supports lifecycle transitions: initialize, pay, approve, cancel
- Collects failure messages when cancellation is initiated or completed

### `com.food.ordering.system.order.service.domain.event.OrderEvent`
Base event for order-related domain events.
- Carries the order that triggered the event
- Stores the event creation timestamp

### `com.food.ordering.system.order.service.domain.event.OrderCreatedEvent`
Event emitted when an order is successfully validated and initiated.

### `com.food.ordering.system.order.service.domain.event.OrderPaidEvent`
Event emitted when an order is marked as paid.

### `com.food.ordering.system.order.service.domain.event.OrderCancelledEvent`
Event emitted when an order enters cancellation flow or is cancelled.

### `com.food.ordering.system.order.service.domain.OrderDomainService`
Domain service contract for order lifecycle orchestration.
- Validates and initiates orders
- Processes payment state changes
- Approves or cancels orders
- Hides workflow rules from application code

### `com.food.ordering.system.order.service.domain.OrderDomainServiceImpl`
Concrete order domain service implementation.
- Validates restaurant availability
- Copies confirmed product data from restaurant to order items
- Delegates state transitions to the aggregate
- Emits order domain events after key transitions

### `com.food.ordering.system.order.service.domain.exception.OrderDomainException`
Order-specific runtime exception for business rule violations.

### `com.food.ordering.system.order.service.domain.valueObject.OrderId`
Order identifier used inside the order domain module.

### `com.food.ordering.system.order.service.domain.valueObject.OrderItemId`
Identifier for an order item within an order.

### `com.food.ordering.system.order.service.domain.valueObject.TrackingId`
Public tracking identifier used to query order status.

### `com.food.ordering.system.order.service.domain.valueObject.StreetAddress`
Immutable address value object for delivery location.
- Stores street, postal code, and city
- Defines equality based on address fields

## Application Service Layer

### `com.food.ordering.system.order.service.domain.ports.input.OrderApplicationService`
Primary use-case entry point for the order service.
- Creates orders
- Tracks orders

### `com.food.ordering.system.order.service.domain.ports.output.repository.CustomerRepository`
Repository contract for loading and persisting customers.

### `com.food.ordering.system.order.service.domain.ports.output.repository.OrderRepository`
Repository contract for saving and retrieving orders.

### `com.food.ordering.system.order.service.domain.ports.output.repository.RestaurantRepository`
Repository contract for loading restaurant data needed during order validation.

### `com.food.ordering.system.order.service.domain.ports.input.message.listener.customer.CustomerMessageListener`
Inbound message listener for customer events.
- Handles customer creation events

### `com.food.ordering.system.order.service.domain.ports.input.message.listener.payment.PaymentResponseMessageListener`
Inbound message listener for payment events.
- Handles payment completed events
- Handles payment cancelled events

### `com.food.ordering.system.order.service.domain.ports.input.message.listener.restaurantapproval.RestaurantApprovalResponseMessageListener`
Inbound message listener for restaurant approval events.
- Handles order approval events
- Handles order rejection events

### `com.food.ordering.system.order.service.domain.ports.output.message.publisher.payment.OrderCreatedPaymentRequestMessagePublisher`
Outbound publisher for notifying the payment service when an order is created.

### `com.food.ordering.system.order.service.domain.ports.output.message.publisher.payment.OrderCancelledPaymentRequestMessagePublisher`
Outbound publisher for notifying the payment service when an order is cancelled.

### `com.food.ordering.system.order.service.domain.ports.output.message.publisher.restaurantapproval.OrderPaidRestaurantRequestMessagePublisher`
Outbound publisher for notifying the restaurant approval flow after payment.

## Application DTOs

### `com.food.ordering.system.order.service.domain.dto.create.CreateOrderCommand`
Command object for creating a new order.
- Captures customer id, restaurant id, total price, items, and delivery address
- Validated with Jakarta validation constraints

### `com.food.ordering.system.order.service.domain.dto.create.CreateOrderResponse`
Response returned after order creation.
- Contains tracking id, order status, and message

### `com.food.ordering.system.order.service.domain.dto.create.OrderAddress`
Address payload used when creating an order.
- Stores street, postal code, and city
- Adds validation limits for field lengths

### `com.food.ordering.system.order.service.domain.dto.create.OrderItem`
Create-order line item payload.
- Captures product id, quantity, price, and subtotal

### `com.food.ordering.system.order.service.domain.dto.message.CustomerModel`
Customer payload used by message consumers/producers.
- Carries customer identity and profile fields

### `com.food.ordering.system.order.service.domain.dto.message.PaymentResponse`
Payment event payload from the payment service.
- Carries identifiers, price, timestamp, payment status, and failure messages

### `com.food.ordering.system.order.service.domain.dto.message.RestaurantApprovalResponse`
Restaurant approval payload from the restaurant workflow.
- Carries identifiers, timestamp, approval status, and failure messages

### `com.food.ordering.system.order.service.domain.dto.track.TrackOrderQuery`
Query object used to request order tracking data.

### `com.food.ordering.system.order.service.domain.dto.track.TrackOrderResponse`
Response object returned when tracking an order.
- Contains tracking id, order status, and failure messages

## Notes

- The repository currently contains a few generated `target` artifacts. They are build outputs and are not part of the source model described above.
- Some packages use `entitty` in the path name. That appears to be a package naming typo, but the document reflects the current source tree as-is.
