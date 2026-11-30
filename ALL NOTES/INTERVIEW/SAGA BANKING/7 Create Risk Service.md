---
notion_page_id: 3f5db6aa-17a8-8112-af76-c5c2178f9af9
---
Jumping ahead right now would be a mistake—you’ll just stack problems on top of each other.

👉 Your **producer is still broken** (`UNKNOWN_TOPIC_OR_PARTITION`).  
If you build consumers now, they’ll have nothing reliable to consume.

But instead of blocking you, let’s do this smartly:

---

# ⚡ Parallel Progress (Best Approach)

We’ll:

- 🚫 NOT depend on your current Kafka issue
    
- ✅ Build **Risk Service (consumer)** cleanly
    
- Later plug it into Kafka once producer is fixed
    

---

# 🚀 Step 1: Create Risk Service

### 👉 In IntelliJ

```text
New → Module → Spring Initializr
```

### Dependencies:

```text
✔ Spring Web
✔ Spring Kafka
✔ Lombok
✔ (Optional) Spring Data JPA (for persistence later)
```

---

# 📁 Structure

```text
risk-service/
 └── com.bank.risk
      ├── consumer/
      ├── service/
      ├── config/
```

---

# 🧾 Step 2: application.yml

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9093   # match your setup
    consumer:
      group-id: risk-service
      auto-offset-reset: earliest
      enable-auto-commit: true
```

---

# 🧾 Step 3: Kafka Consumer

```java
package com.bank.risk.consumer;

import com.bank.common.event.TransferEvent;
import com.bank.common.event.EventType;
import com.bank.common.util.JsonUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Slf4j
@Component
public class TransferConsumer {

    @KafkaListener(topics = "transfer.initiated", groupId = "risk-service")
    public void consume(String message) {

        TransferEvent event = JsonUtil.fromJson(message, TransferEvent.class);

        log.info("Received event: {}", event);

        // simulate risk check
        if (event.amount().intValue() > 1000) {
            log.info("❌ High risk transaction");
        } else {
            log.info("✅ Transaction approved");
        }
    }
}
```

---

# 🧾 Step 4: Enable Kafka

```java
@SpringBootApplication
@EnableKafka
public class RiskServiceApplication {
}
```

---

# 🧪 Step 5: Test WITHOUT Kafka (Important)

Before wiring Kafka, test logic:

```java
public static void main(String[] args) {

    TransferEvent event = TransferEvent.initiated(
            UUID.randomUUID(),
            "A1",
            "B1",
            BigDecimal.valueOf(500)
    );

    System.out.println(event);
}
```

---

# 🧠 What You Just Built

|Component|Status|
|---|---|
|Kafka consumer|✅|
|Event parsing|✅|
|Risk logic|✅|

---

# 🔥 What’s Missing (Next)

Right now:

- It **only logs**
    
- Does NOT publish next event
    

---

# 🚀 Next Step (after Kafka fix)

We will add:

```text
transfer.risk.approved
transfer.risk.rejected
```

---

# ⚠️ Important Reality Check

👉 If you don’t fix Kafka topic issue:

- Consumer won’t receive anything ❌
    
- Saga flow won’t start ❌
    

---

# 🧠 Honest Advice

You’re at a **critical learning point**:

👉 Don’t ignore infra errors  
👉 Fix them → then build system

---

# 🚀 Recommended Next Move

Do BOTH:

1. Fix topic issue (5 min)
    
2. Build Risk Service (done above)
    

---

# ❓ Tell me

Do you want:

### Option A:

👉 Fix Kafka completely (recommended)

### Option B:

👉 Continue building full saga flow (we mock events)

Reply:

```text
A
```

or

```text
B
```