---
notion_page_id: 3f5db6aa-17a8-8175-a948-f7c06b5ac8c3
---
Perfect—now we’ll turn your working consumer into a **production-style consumer with Retry + Dead Letter Topic (DLT)**.

I’ll give you a **clean, minimal, working setup** using Spring Kafka’s built-in retry support (no overengineering).

---

# 🚀 What We’re Building

```text
order-topic → (fail) → retry topics → (fail) → order-topic-dlt
```

---

# 🧠 Step 1: Add Retry Annotation

Spring Kafka gives you this 🔥:

```java
@RetryableTopic
```

---

# ✅ Update Your Consumer

```java
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.annotation.RetryableTopic;
import org.springframework.kafka.retrytopic.TopicSuffixingStrategy;
import org.springframework.retry.annotation.Backoff;
import org.springframework.stereotype.Service;

@Service
public class OrderConsumer {

    @RetryableTopic(
        attempts = "3",  // total attempts (1 original + 2 retries)
        backoff = @Backoff(delay = 2000), // 2 sec delay
        topicSuffixingStrategy = TopicSuffixingStrategy.SUFFIX_WITH_INDEX_VALUE,
        dltTopicSuffix = "-dlt"
    )
    @KafkaListener(topics = "order-topic", groupId = "order-group")
    public void consume(OrderEvent order) {

        System.out.println("Processing: " + order);

        // Simulate failure
        if (order.getQuantity() < 0) {
            throw new RuntimeException("Invalid order");
        }

        System.out.println("SUCCESS: " + order);
    }
}
```

---

# 🧠 What This Does

If message fails:

```text
order-topic
   ↓
order-topic-retry-0
   ↓
order-topic-retry-1
   ↓
order-topic-dlt
```

---

# 🚀 Step 2: Add DLT Consumer (VERY IMPORTANT)

You should **always listen to DLT**

```java
@KafkaListener(topics = "order-topic-dlt", groupId = "order-group")
public void consumeDLT(OrderEvent order) {

    System.out.println("🔥 DLT RECEIVED: " + order);

    // You can:
    // - log
    // - store in DB
    // - alert
}
```

---

# 🧠 Step 3: Config (Minimal)

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9092

    consumer:
      group-id: order-group
      auto-offset-reset: earliest

    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer

    listener:
      ack-mode: record
```

---

# 🧪 Step 4: Test It

---

## ✅ Send VALID message

```json
{
  "orderId": "1",
  "product": "Laptop",
  "quantity": 2
}
```

👉 Output:

```text
Processing...
SUCCESS
```

---

## ❌ Send INVALID message

```json
{
  "orderId": "2",
  "product": "Phone",
  "quantity": -1
}
```

---

## 🔥 Observe Logs

```text
Processing...
Retry 1...
Retry 2...
→ DLT RECEIVED 🔥
```

---

# 🧠 What’s Happening Internally

Spring Kafka:

1. Creates retry topics automatically
    
2. Moves message between topics
    
3. Tracks retry attempts
    
4. Sends to DLT after failure
    

---

# 📊 Topics Created Automatically

You’ll see in Kafka UI:

```text
order-topic
order-topic-retry-0
order-topic-retry-1
order-topic-dlt
```

---

# ⚠️ Important Notes

---

## 🔴 1. Don’t Catch Exception

❌ Wrong:

```java
try {
   ...
} catch(Exception e) {}
```

👉 This prevents retry

---

## ✅ Correct:

```java
throw new RuntimeException(...)
```

---

## 🔴 2. No Manual Ack Needed Here

Retry framework manages offsets automatically

---

# 🔥 Production Tips

---

## Add logging

```java
System.out.println("Attempt processing: " + order);
```

---

## Add alerts in DLT

```text
DLT = something is WRONG → alert team
```

---

# 🎯 What You Just Built

- Retry mechanism ✅
    
- Backoff strategy ✅
    
- Dead Letter Topic ✅
    
- Failure isolation ✅
    

👉 This is **real production Kafka pattern**

---

# 🚀 Next Level (Optional)

We can extend this to:

👉 Retry only for specific exceptions  
👉 Different backoff (exponential)  
👉 Retry + Database transaction  
👉 Retry + Kafka Streams

---

# 🚀 Next Step

Say:

👉 **“combine retry + DLT with Avro”**  
👉 OR  
👉 **“real production failure scenario design”**

Now you’re officially in **advanced Kafka engineering zone** 🔥