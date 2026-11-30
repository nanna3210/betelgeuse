---
notion_page_id: 3f5db6aa-17a8-8145-b6e6-f5f9d48b34a5
---
```json
Partition: 0   Offset: 2   Key: {"schema":{"type":"string","optional":false,"name":"io.debezium.data.Uuid","version":1},"payload":"2cddc9bd-4467-4871-961f-80783c0e4373"}   Timestamp: 2026-08-27 06:17:03.480 Headers: id: a0e5d35d-d658-4399-8be8-416e84437247

 [](http://localhost:9000/topic/outbox.event.OrderCreated/allmessages#)

{
   "schema": {
      "type": "string",
      "optional": false
   },
   "payload": "{\"orderId\":\"2cddc9bd-4467-4871-961f-80783c0e4373\",\"customerId\":\"123e4567-e89b-55d3-a455-555614176210\",\"amount\":5550.00}"
}
```

What you’re seeing now is the **transformed outbox event** after your producer sent it into Kafka — and it looks different from the raw Debezium envelope because the **Outbox SMT (EventRouter)** is active.

## 🔎 Breaking down your message

- **Partition / Offset / Key** → Kafka metadata showing where the message landed.
    
- **Key** →
    
    json
    
    ```
    {"schema":{"type":"string","optional":false,"name":"io.debezium.data.Uuid","version":1},"payload":"2cddc9bd-4467-4871-961f-80783c0e4373"}
    ```
    
    → This is the Kafka message key, derived from your `aggregate_id` column.
    
- **Headers** → Kafka headers, here carrying the `id`.
    
- **Payload** →
    
    json
    
    ```
    {
      "schema": {
        "type": "string",
        "optional": false
      },
      "payload": "{\"orderId\":\"2cddc9bd-4467-4871-961f-80783c0e4373\",\"customerId\":\"123e4567-e89b-55d3-a455-555614176210\",\"amount\":5550.00}"
    }
    ```
    
    → This is the **business event** extracted from your `payload` column in the `outbox_event` table. → Notice it’s now a clean JSON string with just the event data (`orderId`, `customerId`, `amount`).
    

## ✅ Why it looks like this

- The Outbox SMT took the original CDC envelope and reshaped it.
    
- It routed the event into a topic based on `event_type` (e.g., `orderdb.OrderCreated`).
    
- It set the Kafka message key to `aggregate_id`.
    
- It set the Kafka message value to the contents of the `payload` column.
    

## 🎯 Key takeaway

- This is exactly the **simplified event format** you wanted — no more giant Debezium envelope.
    
- Your microservices can now consume clean business events directly from Kafka topics like `orderdb.OrderCreated`.
    
- The Outbox pattern is working: DB writes → outbox table → Debezium → Kafka → simplified event.
    

Would you like me to show you a **before vs after comparison** (Debezium Outbox EventRouter output example) so you can clearly see how the raw CDC envelope transforms into this clean event message?

Got it — now the picture is clear. Your **Spring Boot producer** is sending a strongly‑typed `OrderCreatedEvent` object into Kafka (`KafkaTemplate<String, OrderCreatedEvent>`), but what you’re _seeing in Kafka_ looks like a Debezium‑style JSON with `"schema"` and `"payload"`. Let’s untangle why:

## 🔎 What’s happening

1. **Producer side**
    
    java
    
    ```
    kafkaTemplate.send("order-events", event.orderId().toString(), event);
    ```
    
    - Key → `event.orderId().toString()` (a UUID string).
        
    - Value → `OrderCreatedEvent` (your POJO/record).
        
    - Spring Kafka serializes this using whatever you configured in `application.yml`. If you used `JsonSerializer`, it becomes JSON.
        
2. **Consumer side (what you saw)** The message in Kafka shows:
    
    json
    
    ```
    {
      "schema": { "type": "string", "optional": false },
      "payload": "{\"orderId\":\"...\",\"customerId\":\"...\",\"amount\":5550.00}"
    }
    ```
    
    - This is **Debezium’s Outbox SMT format**.
        
    - It wraps your payload column (`payload`) as a JSON string inside `"payload"`.
        
    - The `"schema"` block is part of Kafka Connect’s schema‑aware serialization (when using Avro/JSON Schema with Connect).
        
3. **Why mismatch?**
    
    - Your producer writes directly to `order-events`.
        
    - Debezium connector reads from Postgres `outbox_event` and writes to topics like `orderdb.OrderCreated`.
        
    - The message you pasted is **not from your producer directly**, but from Debezium’s connector output after applying the Outbox transform.
        

## ✅ Key insight

- Your producer inserts into the **outbox table** in Postgres.
    
- Debezium connector picks it up, applies the Outbox SMT, and publishes into Kafka.
    
- That’s why the Kafka message looks different — it’s Debezium’s transformed event, not the raw Spring Kafka producer message.
    

## 🎯 What to do next

- If you want **clean JSON payloads** (without `"schema"` wrappers), configure the connector to use `value.converter=org.apache.kafka.connect.json.JsonConverter` with `schemas.enable=false`.
    
- Then consumers will see:
    
    json
    
    ```
    {
      "orderId": "2cddc9bd-4467-4871-961f-80783c0e4373",
      "customerId": "123e4567-e89b-55d3-a455-555614176210",
      "amount": 5550.00
    }
    ```
    
    instead of the schema/payload envelope.
    

## 🧠 Takeaway

- Your **Spring Boot producer** is fine — it just writes events into the outbox table.
    
- The **Debezium connector** is what shapes the Kafka message format.
    
- To simplify the consumer view, tweak the connector’s converter settings.
    

Would you like me to show you the **exact connector config snippet** (Debezium JSON converter without schema) so you can remove the `"schema"` wrapper and get plain JSON payloads in Kafka?