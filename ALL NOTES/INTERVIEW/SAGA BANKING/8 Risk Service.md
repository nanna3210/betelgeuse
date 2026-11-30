---
notion_page_id: 3f5db6aa-17a8-8155-bb70-dde053563fa2
---
Great—now the fun part actually starts 🔥  
Let’s properly **connect Risk Service to Kafka and make it part of the saga flow**.

---

# 🎯 What Risk Service Will Do

```text
Consume → transfer.initiated
Process → risk check
Produce → transfer.risk.approved OR transfer.risk.rejected
```

---

# 🧱 Step 1: Add Dependencies

In `risk-service/pom.xml`:

```xml
<dependencies>

    <!-- Kafka -->
    <dependency>
        <groupId>org.springframework.kafka</groupId>
        <artifactId>spring-kafka</artifactId>
    </dependency>

    <!-- Common module -->
    <dependency>
        <groupId>com.bank</groupId>
        <artifactId>common</artifactId>
        <version>1.0-SNAPSHOT</version>
    </dependency>

    <!-- Lombok -->
    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
    </dependency>

</dependencies>
```

---

# ⚙️ Step 2: application.yml

⚠️ Use the correct port (you changed earlier)

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9093

    consumer:
      group-id: risk-service
      auto-offset-reset: earliest
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.apache.kafka.common.serialization.StringDeserializer

    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.apache.kafka.common.serialization.StringSerializer
```

---

# 🧾 Step 3: Kafka Config (Optional but clean)

```java
@Configuration
@EnableKafka
public class KafkaConfig {
}
```

---

# 🧠 Step 4: Risk Logic Service

```java
package com.bank.risk.service;

import com.bank.common.event.TransferEvent;
import org.springframework.stereotype.Service;

@Service
public class RiskService {

    public boolean isHighRisk(TransferEvent event) {
        return event.amount().intValue() > 1000;
    }
}
```

---

# 🔥 Step 5: Consumer + Producer (CORE)

```java
package com.bank.risk.consumer;

import com.bank.common.config.KafkaTopics;
import com.bank.common.event.EventType;
import com.bank.common.event.TransferEvent;
import com.bank.common.util.JsonUtil;
import com.bank.risk.service.RiskService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class TransferConsumer {

    private final RiskService riskService;
    private final KafkaTemplate<String, String> kafkaTemplate;

    @KafkaListener(topics = "transfer.initiated", groupId = "risk-service")
    public void consume(String message) {

        TransferEvent event = JsonUtil.fromJson(message, TransferEvent.class);

        log.info("📥 Received event: {}", event);

        boolean highRisk = riskService.isHighRisk(event);

        TransferEvent nextEvent;

        if (highRisk) {
            log.warn("❌ High risk transaction detected");

            nextEvent = new TransferEvent(
                    event.sagaId(),
                    event.customerId(),
                    event.sourceAccount(),
                    event.destinationAccount(),
                    event.amount(),
                    event.currency(),
                    EventType.TRANSFER_RISK_REJECTED,
                    "HIGH_RISK",
                    java.time.Instant.now(),
                    event.version(),
                    event.metadata()
            );

            kafkaTemplate.send(
                    KafkaTopics.TRANSFER_RISK_REJECTED,
                    JsonUtil.toJson(nextEvent)
            );

        } else {
            log.info("✅ Transaction approved");

            nextEvent = new TransferEvent(
                    event.sagaId(),
                    event.customerId(),
                    event.sourceAccount(),
                    event.destinationAccount(),
                    event.amount(),
                    event.currency(),
                    EventType.TRANSFER_RISK_APPROVED,
                    null,
                    java.time.Instant.now(),
                    event.version(),
                    event.metadata()
            );

            kafkaTemplate.send(
                    KafkaTopics.TRANSFER_RISK_APPROVED,
                    JsonUtil.toJson(nextEvent)
            );
        }
    }
}
```

---

# 🧪 Step 6: Run Everything

### Start:

- Kafka ✅
    
- Order Service ✅
    
- Risk Service ✅
    

---

# 🧪 Step 7: Test Flow

```bash
POST /transfers
```

---

# 🎯 Expected Logs (Risk Service)

```text
📥 Received event: ...
✅ Transaction approved
```

OR

```text
❌ High risk transaction detected
```

---

# 🔄 Event Flow Now

```text
Order Service → transfer.initiated
        ↓
Risk Service → transfer.risk.approved / rejected
```

---

# 🧠 What You Just Built

|Feature|Status|
|---|---|
|Kafka Consumer|✅|
|Kafka Producer|✅|
|Event transformation|✅|
|Business logic|✅|

---

# 🔥 Important Insight

👉 This is now a **Choreography Saga step**

- No central orchestrator ❌
    
- Services react to events ✅
    

---

# ⚠️ Common Mistakes

❌ Wrong topic name  
❌ Wrong port (9092 vs 9093)  
❌ JSON parsing failure  
❌ Not starting both services

---

# 🚀 Next Step

Now we continue saga:

## 🔥 Payment Service

It will:

- Consume `transfer.risk.approved`
    
- Debit account
    
- Publish next event
    

---

# ❓ Tell me

Did you see:

```text
Received event in Risk Service
```

Reply:

```text
yes
```

Then we build:  
🔥 **Payment Service (next step in saga)**