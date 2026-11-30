---
notion_page_id: 3f5db6aa-17a8-815d-858d-c96347133910
---
Good—this is the right way to actually _learn it deeply_.  
We’ll build this like a real system, **step-by-step**, not dump everything at once.

---

# 🚀 Plan (Incremental Build)

We’ll build in this order:

### 🟢 Phase 1 (Foundation)

1. Common module (events + DTOs)
    
2. Kafka + Docker setup
    
3. Order Service (start saga)
    

### 🟡 Phase 2 (Core Flow)

4. Risk Service
    
5. Payment Service (with idempotency)
    
6. Ledger Service
    

### 🔴 Phase 3 (Advanced)

7. Saga state persistence
    
8. Compensation logic
    
9. Outbox pattern
    
10. Resiliency (retry + DLQ)
    

---

# 🎯 TODAY: Step 1 — Common Module

👉 This is the **backbone** of all services  
All services will use same event model

---

## 📦 Create Module: `common`

### 📁 Structure

```text
common/
 └── src/main/java/com/bank/common/
      ├── event/
      ├── util/
      └── config/
```

---

## 🧾 1. TransferEvent

```java
package com.bank.common.event;

import lombok.*;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TransferEvent {

    private String sagaId;
    private EventType type;

    private String fromAccount;
    private String toAccount;
    private double amount;

    private String reason; // for failures
}
```

---

## 🧾 2. EventType Enum

```java
package com.bank.common.event;

public enum EventType {

    INIT,

    RISK_PASSED,
    RISK_FAILED,

    DEBIT_DONE,
    DEBIT_FAILED,

    CREDIT_DONE,
    CREDIT_FAILED,

    LEDGER_DONE,

    COMPLETED,
    FAILED
}
```

---

## 🧾 3. Kafka Topics

```java
package com.bank.common.config;

public class KafkaTopics {

    public static final String TRANSFER = "transfer-events";
    public static final String DLQ = "transfer-dlq";
}
```

---

## 🧾 4. JSON Utility

```java
package com.bank.common.util;

import com.fasterxml.jackson.databind.ObjectMapper;

public class JsonUtil {

    private static final ObjectMapper mapper = new ObjectMapper();

    public static String toJson(Object obj) {
        try {
            return mapper.writeValueAsString(obj);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    public static <T> T fromJson(String json, Class<T> clazz) {
        try {
            return mapper.readValue(json, clazz);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
```

---

# 📦 Maven Dependency (common/pom.xml)

```xml
<dependencies>
    <dependency>
        <groupId>com.fasterxml.jackson.core</groupId>
        <artifactId>jackson-databind</artifactId>
    </dependency>

    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
        <optional>true</optional>
    </dependency>
</dependencies>
```

---

# ✅ Outcome of Step 1

You now have:

- Shared event contract ✅
    
- Shared Kafka topic names ✅
    
- JSON serialization utility ✅
    

👉 This ensures all services speak the **same language**

---

# ⚠️ Important Rule

> NEVER change event structure randomly  
> 👉 Version it properly in real systems

---

# 🧠 Quick Check (Do This)

Test serialization:

```java
public static void main(String[] args) {

    TransferEvent event = TransferEvent.builder()
            .sagaId("123")
            .type(EventType.INIT)
            .fromAccount("A1")
            .toAccount("B1")
            .amount(100)
            .build();

    String json = JsonUtil.toJson(event);
    System.out.println(json);

    TransferEvent back = JsonUtil.fromJson(json, TransferEvent.class);
    System.out.println(back);
}
```

---

# 🚀 Next Step

👉 We will now move to:

## 🔥 Step 2: Kafka + Docker Setup

- Run Kafka locally
    
- Create topic
    
- Test producer/consumer
    

---

# ❓ Before moving on

Tell me:

👉 Have you created the `common` module successfully?

Once you say **“done”**, we’ll move to:  
👉 Kafka setup + first running service 🔥