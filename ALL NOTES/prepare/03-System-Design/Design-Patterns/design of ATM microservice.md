---
notion_page_id: 3f5db6aa-17a8-8132-bd0f-f4fc502c960e
---
Here’s a **production-grade ATM system design** the way it’s discussed in senior backend interviews—covering **microservices, DB design, flows, reliability, and security**.

---

# 🧠 1. What changes from LLD → Production?

A real ATM system is **distributed**, not a single JVM app:

- Multiple ATMs across cities
    
- Centralized bank systems
    
- High security + consistency
    
- Handles failures (network, power, cash mismatch)
    

---

# 🏗️ 2. Microservices Architecture

```mermaid
flowchart LR
ATM[ATM Machine] --> API[API Gateway]

API --> AUTH[Auth Service]
API --> ACC[Account Service]
API --> TXN[Transaction Service]
API --> CASH[Cash Service]
API --> NOTIF[Notification Service]

TXN --> DB[(Transaction DB)]
ACC --> DB2[(Account DB)]
AUTH --> DB3[(Auth DB)]
CASH --> DB4[(ATM Cash DB)]

TXN --> MQ[Kafka / Event Bus]
MQ --> NOTIF
```

---

# 🧩 3. Core Microservices

---

## 🔐 Auth Service

**Responsibility:**

- Validate card + PIN
    
- Issue session token
    

**DB:**

```sql
Card(card_number, hashed_pin, expiry, status)
```

---

## 💰 Account Service

**Responsibility:**

- Balance check
    
- Debit / credit
    

**DB:**

```sql
Account(account_id, balance, status)
```

---

## 🔁 Transaction Service (Core 🔥)

**Responsibility:**

- Orchestrates withdrawal / deposit
    
- Maintains transaction history
    

**DB:**

```sql
Transaction(
  txn_id,
  account_id,
  amount,
  type,
  status,
  created_at
)
```

---

## 🏧 Cash Service

**Responsibility:**

- Tracks ATM cash inventory
    
- Validates cash availability
    

**DB:**

```sql
ATM_Cash(
  atm_id,
  denomination,
  count
)
```

---

## 🔔 Notification Service

**Responsibility:**

- SMS / Email alerts
    

Triggered via event bus (Kafka)

---

# 🔄 4. Withdrawal Flow (Real Production)

```mermaid
sequenceDiagram
participant ATM
participant API
participant AUTH
participant ACC
participant TXN
participant CASH
participant MQ

ATM->>API: Insert Card + PIN
API->>AUTH: Authenticate
AUTH-->>API: Token

ATM->>API: Withdraw Request
API->>TXN: Start Transaction

TXN->>ACC: Check Balance
ACC-->>TXN: OK

TXN->>CASH: Check ATM Cash
CASH-->>TXN: Available

TXN->>ACC: Debit Amount
TXN->>CASH: Deduct Notes

TXN->>MQ: Publish Event
TXN-->>API: Success

API-->>ATM: Dispense Cash
```

---

# 🧠 5. Database Design Strategy

## 🔥 Important: No Single DB

Each service has its **own database** (Microservice principle)

|Service|DB|
|---|---|
|Auth|Card DB|
|Account|Account DB|
|Transaction|Transaction DB|
|Cash|ATM DB|

---

## 🔄 Consistency Approach

Use:

- **Saga Pattern** (for distributed transactions)
    

---

### Example Saga (Withdraw)

1. Debit account
    
2. Deduct ATM cash
    
3. If failure → rollback
    

---

# ⚙️ 6. Event-Driven Architecture

Use Apache Kafka

### Events:

- `TRANSACTION_SUCCESS`
    
- `TRANSACTION_FAILED`
    

---

## Example

```json
{
  "event": "WITHDRAW_SUCCESS",
  "accountId": "123",
  "amount": 5000
}
```

---

# 🔐 7. Security (Very Important)

- PIN stored as **hashed (bcrypt)**
    
- Data encrypted (TLS)
    
- Card details masked
    
- Fraud detection (velocity checks)
    

---

# ⚡ 8. Scalability

- API Gateway handles routing
    
- Services are stateless → scalable
    
- Kafka decouples services
    

---

# 🚨 9. Failure Handling

## Case 1: Cash dispensed but DB failed

👉 Use:

- **Reconciliation jobs**
    
- Logs + audit trails
    

---

## Case 2: Network failure

👉 ATM stores transaction locally → retries later

---

## Case 3: Partial failure

👉 Saga rollback

---

# 💡 10. Real-World Enhancements

- Cardless withdrawal (OTP / UPI)
    
- Geo-based fraud detection
    
- Daily withdrawal limits
    
- ATM health monitoring
    

---

# 🎯 11. Interview Answer (Perfect)

> In a production-grade ATM system, we use a microservices architecture with services like Auth, Account, Transaction, and Cash Service. Each service has its own database and communicates via REST and event streaming tools like Kafka. Distributed transactions are handled using the Saga pattern to ensure consistency. The system is designed for high availability, security, and fault tolerance, with mechanisms like retries, reconciliation, and audit logging.

---

# 🧠 Common & Tricky Interview Questions

### 1. How do you ensure consistency?

✔ Saga pattern + eventual consistency

---

### 2. What if ATM dispenses cash but transaction fails?

✔ Reconciliation + audit logs

---

### 3. Why separate Cash Service?

✔ ATM-level state is different from account state

---

### 4. Why Kafka?

✔ Async communication + decoupling

---

### 5. Can we use 2PC?

❌ Not preferred (slow, blocking)

---

# 🔥 If you want next level

I can go deeper into:

✅ **Spring Boot microservices code for this design**  
✅ **Kafka-based transaction flow implementation**  
✅ **DB schema + JPA entities + APIs**

Just tell me 🚀