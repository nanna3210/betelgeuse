---
notion_page_id: 3f5db6aa-17a8-81ec-8d66-e8c057e08773
---
Great point, Nav — let’s break down why the **outbox event payload is stored as a** `String` and how it gets back to a proper object after CDC.

## 🔎 Why store payload as `String`

- The **outbox table** is just a persistence mechanism. It doesn’t need to know the Java class structure.
    
- Storing the payload as a `String` (usually JSON) makes it:
    
    - **Flexible** → you can store any event type without changing the schema.
        
    - **Serializable** → JSON is easy to write into a text column.
        
    - **Language‑agnostic** → Debezium and Kafka don’t care about Java classes, they just forward JSON.
        

Example row in `outbox_events`:

sql

```
id: 1
aggregate_id: 123e4567-e89b-12d3-a456-426614174000
type: OrderCreatedEvent
payload: {"orderId":"123e4567-e89b-12d3-a456-426614174000","customerId":"...","amount":5200.00}
status: NEW
created_at: 2026-08-26 20:58:00
```

## ✅ How CDC + Kafka handle it

1. **Order Service**
    
    - Saves `Order` and `OutboxEvent` in one transaction.
        
    - `payload` column contains JSON string.
        
2. **Debezium (CDC)**
    
    - Watches the outbox table.
        
    - When a new row appears, it streams the JSON payload into Kafka.
        
    - Kafka message value = the JSON string.
        
3. **Consumer (Payment Service)**
    
    - Receives the Kafka message.
        
    - Deserializes JSON back into a Java object using Jackson (or similar).
        
    - Example:
        
        java
        
        ```
        @KafkaListener(topics = "order-events")
        public void consume(String message) {
            OrderCreatedEvent event = objectMapper.readValue(message, OrderCreatedEvent.class);
            log.info("Received event: {}", event);
        }
        ```
        

## 🎯 Key Takeaway

- **Outbox stores payload as JSON string** → simple, flexible, schema‑agnostic.
    
- **CDC forwards JSON to Kafka** → no coupling to Java classes.
    
- **Consumers deserialize JSON back into objects** → you regain strong typing at the edges.
    

So the `String payload` is just a transport format. The **real event object** is reconstructed later by deserializing that JSON.

Would you like me to sketch a **step‑by‑step diagram** (Outbox JSON lifecycle) showing how the event flows from Java object → JSON string → DB row → Kafka message → back to Java object? That would make the round‑trip crystal clear.