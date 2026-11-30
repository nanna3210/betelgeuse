---
notion_page_id: 3f5db6aa-17a8-8159-b2cb-c556a2d7fa95
---
Perfect, Nav — let’s walk through how the **Saga design pattern** looks in **real Spring Boot code**. Unlike 2PC, Saga breaks a distributed transaction into **local transactions** with compensations.

---

## ⚙️ Saga Pattern in Microservices

### 1. The Scenario

Imagine three services:

- **PaymentService** → reserves money.
- **OrderService** → creates an order.
- **InventoryService** → reduces stock.

If Inventory fails, Payment must **compensate** (refund money).

---

### 2. Local Transaction Example (Payment Service)

```java
@Service
public class PaymentService {

    @Transactional
    public void reserveMoney(Long userId, Double amount) {
        // deduct balance
        UserAccount account = accountRepo.findById(userId).orElseThrow();
        account.setBalance(account.getBalance() - amount);
        accountRepo.save(account);

        // publish event to Kafka/RabbitMQ
        eventPublisher.publish(new MoneyReservedEvent(userId, amount));
    }

    // Compensation
    @Transactional
    public void refundMoney(Long userId, Double amount) {
        UserAccount account = accountRepo.findById(userId).orElseThrow();
        account.setBalance(account.getBalance() + amount);
        accountRepo.save(account);
    }
}
```

---

### 3. Local Transaction Example (Order Service)

```java
@Service
public class OrderService {

    @Transactional
    public void createOrder(Long userId, String item) {
        Order order = new Order(userId, item, "PENDING");
        orderRepo.save(order);

        // publish event
        eventPublisher.publish(new OrderCreatedEvent(order.getId(), userId, item));
    }

    // Compensation
    @Transactional
    public void cancelOrder(Long orderId) {
        Order order = orderRepo.findById(orderId).orElseThrow();
        order.setStatus("CANCELLED");
        orderRepo.save(order);
    }
}
```

---

### 4. Local Transaction Example (Inventory Service)

```java
@Service
public class InventoryService {

    @Transactional
    public void reduceStock(String item) {
        Inventory inv = inventoryRepo.findByItem(item).orElseThrow();
        if (inv.getQuantity() <= 0) {
            throw new RuntimeException("Out of stock!");
        }
        inv.setQuantity(inv.getQuantity() - 1);
        inventoryRepo.save(inv);

        // publish event
        eventPublisher.publish(new StockReducedEvent(item));
    }

    // Compensation
    @Transactional
    public void restoreStock(String item) {
        Inventory inv = inventoryRepo.findByItem(item).orElseThrow();
        inv.setQuantity(inv.getQuantity() + 1);
        inventoryRepo.save(inv);
    }
}
```

---

## 🧠 Key Insight

- Each service commits **locally**.
- Events (via Kafka/RabbitMQ) trigger the next step.
- If a step fails, compensating transactions are triggered.
- This avoids global locks and blocking, unlike 2PC.

---

## 📊 Saga Flow (Orchestration Example)

```mermaid
sequenceDiagram
    participant Client
    participant PaymentService
    participant OrderService
    participant InventoryService

    Client->>PaymentService: Reserve money
    PaymentService-->>OrderService: MoneyReservedEvent
    OrderService->>InventoryService: OrderCreatedEvent
    InventoryService-->>OrderService: StockReducedEvent
    OrderService-->>Client: Order Confirmed

    Note over InventoryService,OrderService: If stock fails → Compensation triggered
    InventoryService-->>OrderService: Failure
    OrderService->>PaymentService: Cancel order + Refund money
```

---

👉 Do you want me to show you the **difference between Saga Orchestration vs Saga Choreography** in code (central coordinator vs event-driven flow)? That’s the next logical step to see how teams implement it in Spring Boot.