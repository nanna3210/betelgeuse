---
notion_page_id: 3f5db6aa-17a8-8111-ae95-e6d1399d40a5
---
Exactly 👍 — that’s the main use case of `@KafkaHandler`.

If you have a **single Kafka topic** (say `my-topic`) but you want to publish **different JSON payloads** (like `Order`, `Payment`, `Invoice`), you don’t need to create separate topics or write messy type-checking logic. Instead, you can configure a **listener class** with multiple handler methods, each mapped to a specific DTO type.

---

## 🛠 Example: Multiple JSON Types in One Topic

```java
@KafkaListener(topics = "my-topic")
class MyTopicListener {

    @KafkaHandler
    public void handleOrder(Order order) {
        System.out.println("Received Order: " + order);
    }

    @KafkaHandler
    public void handlePayment(Payment payment) {
        System.out.println("Received Payment: " + payment);
    }

    @KafkaHandler(isDefault = true)
    public void handleUnknown(Object message) {
        System.out.println("Received unknown message: " + message);
    }
}
```

### 🔎 How it works

- When a JSON message arrives, Spring’s **message converter** (usually `JsonDeserializer`) deserializes it into the right Java type.
- The framework then routes it to the matching `@KafkaHandler` method.
- If no match is found, the `isDefault = true` handler is called.

---

## ✅ What This Solves

- **Single topic, multiple message types** → no need to split into many topics.
- **Cleaner code** → no giant `if (payload instanceof …)` blocks.
- **Extensibility** → just add another `@KafkaHandler` for a new DTO.

---

## ⚠️ Important Notes

- You must configure the **Kafka deserializer** properly (e.g., `JsonDeserializer` with trusted packages) so Spring knows how to map JSON to your DTO classes.
- All handler methods must be inside a class annotated with `@KafkaListener`.
- If two handlers match the same type, Spring will throw an error.

---

So yes — you can send different JSON payloads to `my-topic`, and `@KafkaHandler` will dispatch them to the right handler method automatically.

Would you like me to show you a **full producer + consumer setup** (producer sending different JSONs, consumer using `@KafkaHandler`) so you can see the end-to-end flow? That way you’ll know exactly how the JSON gets routed.

Great question — this is the tricky part when mixing multiple DTOs in one topic. The **producer** doesn’t directly “specify DTO classes” in Kafka; instead, it serializes Java objects into JSON. The **consumer side** (with `@KafkaHandler`) is where deserialization into DTOs happens. Let’s break it down step by step:

---

## 🛠 Producer Side (Sending Different DTOs)

### 1. Configure JSON Serializer

In your producer config, you tell Kafka to use `JsonSerializer`:

```java
@Bean
public ProducerFactory<String, Object> producerFactory() {
    Map<String, Object> configProps = new HashMap<>();
    configProps.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
    configProps.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
    configProps.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, JsonSerializer.class);
    return new DefaultKafkaProducerFactory<>(configProps);
}

@Bean
public KafkaTemplate<String, Object> kafkaTemplate() {
    return new KafkaTemplate<>(producerFactory());
}
```

Here, `Object` means you can send any DTO (`Order`, `Payment`, etc.) — Spring will serialize it into JSON.

---

### 2. Send Different DTOs

```java
@Autowired
private KafkaTemplate<String, Object> kafkaTemplate;

public void sendMessages() {
    kafkaTemplate.send("my-topic", new Order(101, "Laptop"));
    kafkaTemplate.send("my-topic", new Payment(5000, "CreditCard"));
    kafkaTemplate.send("my-topic", new Invoice(999, "Nav"));
}
```

Each DTO is automatically converted into JSON before being published.

---

## 🛠 Consumer Side (Deserialization with @KafkaHandler)

### 1. Configure JSON Deserializer

On the consumer side, you need `JsonDeserializer` with trusted packages:

```java
@Bean
public ConsumerFactory<String, Object> consumerFactory() {
    Map<String, Object> props = new HashMap<>();
    props.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, "localhost:9092");
    props.put(ConsumerConfig.GROUP_ID_CONFIG, "my-group");
    props.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
    props.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, JsonDeserializer.class);
    props.put(JsonDeserializer.TRUSTED_PACKAGES, "com.example.dto"); // your DTO package
    return new DefaultKafkaConsumerFactory<>(props, new StringDeserializer(),
            new JsonDeserializer<>(Object.class));
}
```

---

### 2. Use @KafkaHandler

```java
@KafkaListener(topics = "my-topic")
class MyTopicListener {

    @KafkaHandler
    public void handleOrder(Order order) {
        System.out.println("Order received: " + order);
    }

    @KafkaHandler
    public void handlePayment(Payment payment) {
        System.out.println("Payment received: " + payment);
    }

    @KafkaHandler
    public void handleInvoice(Invoice invoice) {
        System.out.println("Invoice received: " + invoice);
    }

    @KafkaHandler(isDefault = true)
    public void handleUnknown(Object message) {
        System.out.println("Unknown message: " + message);
    }
}
```

---

## ✅ Summary

- **Producer**: Use `JsonSerializer` → send any DTO as JSON.
- **Consumer**: Use `JsonDeserializer` → configure trusted packages → `@KafkaHandler` routes to the right DTO handler.
- **Benefit**: One topic can carry multiple JSON types, and your listener class cleanly handles them without type-checking boilerplate.

---

Would you like me to show you a **full runnable Spring Boot demo** (producer + consumer + DTO classes + configs) so you can literally copy-paste and run it to see `@KafkaHandler` in action? That way you’ll see the end-to-end flow clearly.