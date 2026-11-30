# Inbox and Outbox Flow in This Project

This note explains how `outbox` and `inbox` work in this repository using the actual order and payment flow.

## Core Idea

- `outbox` is for events a service **produces**
- `inbox` is for events a service **consumes**
- `outbox` helps publish events reliably
- `inbox` helps avoid processing the same event twice

## Your Project Flow

### 1. Order is created

In `order-service`, the `createOrder(...)` method:

- saves the new order in the `orders` table
- creates an `OrderCreatedEvent`
- writes that event to the `outbox_event` table

This is the producer-side outbox step.

### 2. OrderCreated is published

An outbox publisher reads the `outbox_event` row and sends `OrderCreated` to Kafka.

### 3. Payment service consumes OrderCreated

`payment-service` receives the event and:

- creates a payment
- saves the payment in its database
- writes `PaymentCompletedEvent` or `PaymentFailedEvent` to its own `outbox_event` table

### 4. Payment event is published

Another outbox publisher reads the payment outbox row and sends the payment result to Kafka.

### 5. Order service consumes PaymentCompleted

When `order-service` receives `PaymentCompletedEvent`, it should:

- check whether the event `eventId` already exists in `inbox_event`
- if it already exists, ignore the message
- if it does not exist, confirm the order
- save the event in `inbox_event`

This makes the consumer idempotent.

## Why Inbox Is Needed

Kafka can deliver the same event more than once.

Without an inbox table:

- the same payment event could confirm the order twice
- a crash after confirming the order but before finishing the handler could cause the same event to be processed again

With an inbox table:

- the service remembers which event IDs were already handled
- duplicates are safely ignored

## Mermaid Diagram

```mermaid
flowchart TD
    A[Customer creates order] --> B[order-service createOrder()]
    B --> C[Save Order in orders table]
    C --> D[Write OrderCreatedEvent to outbox_event]
    D --> E[Outbox publisher]
    E --> F[Kafka: OrderCreated]
    F --> G[payment-service consumes event]
    G --> H[Create payment]
    H --> I[Write PaymentCompleted or PaymentFailed to outbox_event]
    I --> J[Outbox publisher]
    J --> K[Kafka: PaymentCompleted / PaymentFailed]
    K --> L[order-service consumes PaymentCompleted]
    L --> M[Check inbox_event for eventId]
    M --> N{Already processed?}
    N -- Yes --> O[Ignore duplicate]
    N -- No --> P[Confirm order]
    P --> Q[Save eventId in inbox_event]
```

## PaymentCompleted Only

![](http://localhost:63342/markdownPreview/1408769968/)

```mermaid
sequenceDiagram
    participant C as Customer
    participant O as order-service
    participant K1 as Kafka
    participant P as payment-service
    participant K2 as Kafka

    C->>O: Create order
    O->>O: Save order
    O->>O: Write OrderCreatedEvent to outbox_event
    O->>K1: Publish OrderCreatedEvent
    K1->>P: Deliver OrderCreatedEvent
    P->>P: Create payment
    P->>P: Write PaymentCompletedEvent to outbox_event
    P->>K2: Publish PaymentCompletedEvent
    K2->>O: Deliver PaymentCompletedEvent
    O->>O: Check inbox_event for eventId
    alt Event already processed
        O->>O: Ignore duplicate
    else New event
        O->>O: Confirm order
        O->>O: Save eventId in inbox_event
    end
```

## Short Version

- `order-service` writes `OrderCreatedEvent` to **outbox**
- `payment-service` writes `PaymentCompletedEvent` or `PaymentFailedEvent` to **outbox**
- `order-service` writes consumed payment events to **inbox**
- inbox protects against duplicate Kafka delivery