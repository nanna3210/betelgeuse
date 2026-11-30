---
notion_page_id: 3f5db6aa-17a8-8164-9e92-ec5240c1db5a
---
Yes — I understand the change, and **for the current stage it is a perfectly reasonable approach**.

```java
public class OrderEventConsumer {  
    @KafkaListener(topics = "outbox.event.OrderCreated", groupId = "payment-service")  
    public void consume(String message) throws Exception {  
       ObjectMapper mapper = new ObjectMapper();  
       JsonNode root = mapper.readTree(message);  
  
       String payload;  
       if (root.isTextual()) {  
          payload = root.asText();  
       } else if (root.hasNonNull("payload")) {  
          payload = root.get("payload").asText();  
       } else {  
          payload = message;  
       }       OrderCreatedEvent event = mapper.readValue(payload, OrderCreatedEvent.class);  
       log.info("Received OrderCreatedEvent: {}", event);  
    }  
}
```

```yaml
spring:  
  application:  
    name: payment-service  
  kafka:  
    bootstrap-servers: localhost:9092  
    consumer:  
      group-id: payment-service  
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer  
      value-deserializer: org.apache.kafka.common.serialization.StringDeserializer  
  
bootui:  
  enabled: ON  
  
server:  
  port: 8081
```









Your Payment Service is now deliberately treating the Kafka value as a raw `String` and then controlling the JSON deserialization yourself.

So your current flow is:

```text
Kafka
  │
  │ value = JSON/String
  ↓
StringDeserializer
  │
  ↓
OrderEventConsumer
  │
  ↓
ObjectMapper
  │
  ↓
OrderCreatedEvent
```

instead of:

```text
Kafka
  │
  ↓
JacksonJsonDeserializer
  │
  ↓
OrderCreatedEvent
```

### Your current configuration

```yaml
key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
value-deserializer: org.apache.kafka.common.serialization.StringDeserializer
```

And then:

```java
@KafkaListener(
        topics = "outbox.event.OrderCreated",
        groupId = "payment-service"
)
public void consume(String message) throws Exception {
```

followed by your manual conversion:

```java
OrderCreatedEvent event =
        mapper.readValue(payload, OrderCreatedEvent.class);
```

---

## Why I actually like this for our learning project

It makes something very visible that is otherwise hidden by Spring:

```text
Kafka message
     ↓
raw bytes
     ↓
deserializer
     ↓
Java object
```

You're currently doing the last part yourself:

```text
String
 ↓
ObjectMapper
 ↓
OrderCreatedEvent
```

So you can clearly see that **Kafka doesn't know anything about `OrderCreatedEvent`**. Kafka only transports bytes. The consumer decides how those bytes become an application object.

---

## One thing I would change later

You currently have:

```java
ObjectMapper mapper = new ObjectMapper();
```

inside the listener.

For a production Spring Boot application, we should **not create a new `ObjectMapper` for every message**.

Eventually we'll do:

```java
@Component
@RequiredArgsConstructor
public class OrderEventConsumer {

    private final ObjectMapper objectMapper;

    @KafkaListener(
            topics = "outbox.event.OrderCreated",
            groupId = "payment-service"
    )
    public void consume(String message) throws Exception {

        OrderCreatedEvent event =
                objectMapper.readValue(
                        message,
                        OrderCreatedEvent.class
                );

        log.info(
                "Received OrderCreatedEvent: {}",
                event
        );
    }
}
```

Spring Boot will manage the `ObjectMapper`.

**But don't change it yet.** Your current implementation is useful for what we're learning.

---

# One other important observation

This part:

```java
if (root.isTextual()) {
    payload = root.asText();
} else if (root.hasNonNull("payload")) {
    payload = root.get("payload").asText();
} else {
    payload = message;
}
```

is essentially making your consumer tolerant of different message shapes:

```text
Case 1
"{"orderId":"..."}"
       ↓
extract text


Case 2
{
   "payload": "{\"orderId\":\"...\"}"
}
       ↓
extract payload


Case 3
{
   "orderId": "...",
   ...
}
       ↓
use message directly
```

That's why your consumer is successfully handling the message we're currently producing.

However, **we shouldn't keep this defensive parsing as our final design**. Later we'll establish one well-defined event contract and make the consumer expect exactly that contract.

That is much closer to an industry implementation.

---

# I'll use this as our current baseline

So from now on, our project state is:

```text
                 Order Service
                      │
                      ↓
                 PostgreSQL
                 /         \
                ↓           ↓
             orders      outbox_event
                            │
                            ↓
                           WAL
                            │
                            ↓
                        Debezium
                            │
                            ↓
                   Outbox Event Router
                            │
                            ↓
              outbox.event.OrderCreated
                            │
                            ↓
                    Payment Service
                            │
                            ↓
                     StringDeserializer
                            │
                            ↓
                       ObjectMapper
                            │
                            ↓
                  OrderCreatedEvent
```

And **Payment Service still has no database**.

That's exactly where we should be.

---

# Next: Lecture 10 — Payment Database

Now we're ready to take the next major step.

We'll introduce:

```text
Order DB                         Payment DB
   │                                │
   ↓                                ↓
Order Service ───── Kafka ───→ Payment Service
```

We'll create a real `payments` table and make Payment Service react to `OrderCreatedEvent`.

Then we'll deliberately create the next failure:

```text
Order created
     ↓
Outbox created
     ↓
Kafka event
     ↓
Payment Service
     ↓
Payment DB transaction
     ↓
FAILURE
```

And we'll start dealing with **idempotency and local transaction boundaries in the consumer**.

That will set us up for the actual **Saga** later.