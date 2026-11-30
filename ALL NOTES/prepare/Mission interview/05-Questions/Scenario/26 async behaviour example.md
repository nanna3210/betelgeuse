---
notion_page_id: 3f5db6aa-17a8-81a9-8e62-da7dfe93206b
---
aAha 👌 this is a **classic problem in async/event-driven systems**. Let’s walk through it:

---

## ⚡ Scenario

1. `OrderService` → publishes `OrderCreatedEvent`.
    
2. `PaymentService` → picks it up, but payment is still **processing / may fail**.
    
3. `NotificationService` → also consumes `OrderCreatedEvent` → sends email immediately:  
    _“Your order is confirmed!”_
    
4. Later, Payment fails ❌ → but the customer already got the success email.
    

👉 This creates an **inconsistent user experience**.

---

## 🔑 Why Does This Happen?

Because in **event-driven async flows**, multiple services react independently to the **same event**, without knowing the state of others.

---

## 🛠️ Solutions

### 1. **Use Domain-Specific Events**

- Don’t send just `OrderCreatedEvent`.
    
- Split events into **state-specific events**:
    
    - `OrderCreatedEvent` → only means “order placed, waiting for payment”.
        
    - `PaymentCompletedEvent` → means “order paid, now confirmed”.
        
    - `PaymentFailedEvent` → means “order cancelled”.
        

👉 `NotificationService` should **only listen to `PaymentCompletedEvent`**, not `OrderCreatedEvent`.  
That way, it only emails once payment succeeds.

---

### 2. **Orchestrator Pattern (Saga Orchestration)**

- Introduce a central **Orchestrator Service** (like `OrderOrchestrator`).
    
- It controls the flow:
    
    - After Order created → call Payment.
        
    - If Payment succeeds → publish `OrderConfirmed`.
        
    - If Payment fails → publish `OrderCancelled`.
        
- `NotificationService` only reacts to the **final event** (`OrderConfirmed` or `OrderCancelled`).
    

---

### 3. **Event Enrichment**

- Instead of raw events, enrich them with **status** fields.
    
- Example:
    
    ```json
    {
      "orderId": 123,
      "status": "PENDING_PAYMENT"
    }
    ```
    
- Later another event updates:
    
    ```json
    {
      "orderId": 123,
      "status": "PAID"
    }
    ```
    
- Notification waits until status is **PAID**.
    

---

## ✅ Best Practice

Never let downstream services (like Notification) react **too early**.  
Events should be **state-based** or controlled via **orchestration**, so that emails go only after the real success.

---

⚡ In short:

- If Notification sends mail on `OrderCreated` → you risk false positives.
    
- Instead, tie Notification to **`PaymentCompleted` (or `OrderConfirmed`)** event.
    

---

👉 Do you want me to draw a **flow diagram of this saga** (Order → Payment → Notification with success/failure paths)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

