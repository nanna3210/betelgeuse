---
notion_page_id: 3f5db6aa-17a8-81b6-b843-ea2b99515b0d
---
The **outbox pattern** is a well‑known way to solve exactly the problem you just hit: when you save something in the database and also need to publish an event (to Kafka, RabbitMQ, etc.), but you don’t want the two operations to be tightly coupled.

## 🔎 The Problem Without Outbox

- In your current design, the DB insert and Kafka publish happen in the same transaction.
    
- If Kafka is down, the publish fails → Spring rolls back the DB insert → you lose the order.
    
- If you catch the exception, you risk having the order saved but no event published → inconsistent state.
    

## ✅ How the Outbox Pattern Works

1. **Single DB Transaction**
    
    - When you create an order, you save both the order and an “outbox event” record in the same database transaction.
        
    - The outbox table might look like:
        
        sql
        
        ```
        CREATE TABLE outbox_events (
          id UUID PRIMARY KEY,
          aggregate_id UUID,
          type VARCHAR(255),
          payload JSONB,
          status VARCHAR(50),
          created_at TIMESTAMP
        );
        ```
        
2. **Background Publisher**
    
    - A separate process (or scheduled job) reads the outbox table.
        
    - It publishes the event to Kafka.
        
    - Once successful, it marks the outbox record as “sent”.
        
3. **Guarantee**
    
    - Even if Kafka is down at the moment of order creation, the order is still saved.
        
    - The event remains in the outbox table until Kafka is available again.
        
    - No lost events, no rolled‑back orders.
        

## 🎯 Benefits

- **Reliability** → Orders are never lost because of Kafka downtime.
    
- **Consistency** → Every order eventually produces an event.
    
- **Decoupling** → DB commit doesn’t depend on Kafka availability.
    
- **Retry logic** → You can safely retry failed publishes without duplicating orders.
    

## 🛠 Example Flow in Spring Boot

java

```java
@Transactional
public UUID createOrder(UUID customerId, BigDecimal amount) {
    Order order = new Order(customerId, amount, OrderStatus.CREATED);
    orderRepository.save(order);

    OutboxEvent event = new OutboxEvent(
        UUID.randomUUID(),
        order.getId(),
        "OrderCreatedEvent",
        new ObjectMapper().writeValueAsString(new OrderCreatedEvent(order))
    );
    outboxRepository.save(event);

    return order.getId();
}
```

Then a background job:

java

```JAVA
@Scheduled(fixedDelay = 5000)
public void publishOutboxEvents() {
    List<OutboxEvent> events = outboxRepository.findUnsentEvents();
    for (OutboxEvent event : events) {
        try {
            kafkaTemplate.send("order-events", event.getPayload());
            event.markAsSent();
            outboxRepository.save(event);
        } catch (KafkaException e) {
            log.error("Kafka down, will retry later", e);
        }
    }
}
```

## 🎯 Key Takeaway

The outbox pattern ensures that **your DB is always consistent** and **your events are eventually delivered**. It’s the standard solution for microservices where you need both persistence and messaging but don’t want one to block the other.

Would you like me to sketch a **visual diagram** (Outbox pattern flow) showing how the order, outbox table, and Kafka publisher interact step by step? That way you’ll see the lifecycle clearly.