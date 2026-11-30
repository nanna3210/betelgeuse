---
notion_page_id: 3f5db6aa-17a8-81df-88cf-e73ceb7598f7
---
# Phase 6: Design Patterns & Best Practices 🎯

## Part 1: Event-Driven Resilience & Saga Pattern

Let's implement **Event-Driven Resilience** and the **Saga Pattern** in our banking application for distributed transactions!

---

## 🎯 What We'll Cover Today

1. **Event-Driven Architecture Fundamentals**
2. **Saga Pattern Implementation**
3. **Event Sourcing**
4. **Message Broker Resilience**
5. **Dead Letter Queue Management**
6. **Eventual Consistency Patterns**

---

## 📊 Event-Driven Architecture

```mermaid
graph TB
    subgraph "Event-Driven Microservices"
        Order[Order Service]
        Payment[Payment Service]
        Fraud[Fraud Service]
        Notification[Notification Service]
        Account[Account Service]
    end
    
    subgraph "Message Broker"
        Kafka[Apache Kafka]
        Topic1[order-events]
        Topic2[payment-events]
        Topic3[fraud-events]
        Topic4[notification-events]
    end
    
    subgraph "Event Processing"
        DLQ[Dead Letter Queue]
        Retry[Retry Handler]
        Consumer[Event Consumer]
    end
    
    Order -->|Publish| Topic1
    Topic1 -->|Consume| Payment
    Topic1 -->|Consume| Fraud
    
    Payment -->|Publish| Topic2
    Topic2 -->|Consume| Notification
    Topic2 -->|Consume| Account
    
    Fraud -->|Publish| Topic3
    Topic3 -->|Consume| Notification
    
    Consumer --> Retry
    Retry -->|Failed| DLQ
    DLQ -->|Replay| Consumer
    
    style Kafka fill:#FF6B6B
    style DLQ fill:#FFD93D
    style Retry fill:#4ECDC4
```

---

## 🏦 Event-Driven Implementation

### 1. Event Models

#### OrderEvent.java
```java
package com.banking.order.event;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Data
@Builder
public class OrderEvent {
    private String eventId;
    private String eventType;
    private String aggregateId;
    private String orderId;
    private String customerId;
    private BigDecimal amount;
    private String status;
    private LocalDateTime timestamp;
    private String source;
    private Map<String, Object> metadata;
    
    public static OrderEvent orderCreated(Order order) {
        return OrderEvent.builder()
            .eventId(UUID.randomUUID().toString())
            .eventType("ORDER_CREATED")
            .aggregateId(order.getOrderId())
            .orderId(order.getOrderId())
            .customerId(order.getCustomerId())
            .amount(order.getAmount())
            .status("CREATED")
            .timestamp(LocalDateTime.now())
            .source("order-service")
            .metadata(Map.of(
                "version", "1.0",
                "environment", System.getenv("SPRING_PROFILES_ACTIVE")
            ))
            .build();
    }
    
    public static OrderEvent orderProcessed(Order order) {
        return OrderEvent.builder()
            .eventId(UUID.randomUUID().toString())
            .eventType("ORDER_PROCESSED")
            .aggregateId(order.getOrderId())
            .orderId(order.getOrderId())
            .customerId(order.getCustomerId())
            .amount(order.getAmount())
            .status("PROCESSED")
            .timestamp(LocalDateTime.now())
            .source("order-service")
            .metadata(Map.of(
                "paymentId", order.getPaymentId(),
                "processingTime", order.getUpdatedAt()
            ))
            .build();
    }
    
    public static OrderEvent orderFailed(String orderId, String customerId, 
                                        BigDecimal amount, String reason) {
        return OrderEvent.builder()
            .eventId(UUID.randomUUID().toString())
            .eventType("ORDER_FAILED")
            .aggregateId(orderId)
            .orderId(orderId)
            .customerId(customerId)
            .amount(amount)
            .status("FAILED")
            .timestamp(LocalDateTime.now())
            .source("order-service")
            .metadata(Map.of(
                "reason", reason,
                "failureTime", LocalDateTime.now()
            ))
            .build();
    }
}

@Data
@Builder
public class PaymentEvent {
    private String eventId;
    private String eventType;
    private String paymentId;
    private String orderId;
    private String customerId;
    private BigDecimal amount;
    private boolean success;
    private String errorMessage;
    private LocalDateTime timestamp;
    private String source;
}
```

### 2. Event Publisher Service

#### EventPublisherService.java
```java
package com.banking.order.event;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.support.SendResult;
import org.springframework.retry.annotation.Backoff;
import org.springframework.retry.annotation.Retryable;
import org.springframework.stereotype.Service;

import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;

@Service
@Slf4j
@RequiredArgsConstructor
public class EventPublisherService {
    
    private final KafkaTemplate<String, Object> kafkaTemplate;
    private final ObjectMapper objectMapper;
    
    // Event tracking
    private final ConcurrentHashMap<String, EventStatus> eventStatus = new ConcurrentHashMap<>();
    private final AtomicLong totalEvents = new AtomicLong(0);
    private final AtomicLong failedEvents = new AtomicLong(0);
    
    /**
     * PUBLISH ORDER EVENT WITH RETRY
     */
    @Retryable(
        value = {Exception.class},
        maxAttempts = 3,
        backoff = @Backoff(delay = 1000, multiplier = 2)
    )
    public CompletableFuture<SendResult<String, Object>> publishOrderEvent(OrderEvent event) {
        log.info("📤 Publishing order event: {}", event.getEventType());
        totalEvents.incrementAndGet();
        
        String topic = "order-events";
        String key = event.getOrderId();
        
        // Track event
        eventStatus.put(event.getEventId(), EventStatus.builder()
            .eventId(event.getEventId())
            .status("PENDING")
            .timestamp(LocalDateTime.now())
            .retryCount(0)
            .build());
        
        return kafkaTemplate.send(topic, key, event)
            .whenComplete((result, throwable) -> {
                if (throwable != null) {
                    failedEvents.incrementAndGet();
                    log.error("❌ Failed to publish event: {}", event.getEventId(), throwable);
                    
                    eventStatus.computeIfPresent(event.getEventId(), (k, v) -> {
                        v.setStatus("FAILED");
                        v.setErrorMessage(throwable.getMessage());
                        v.setRetryCount(v.getRetryCount() + 1);
                        return v;
                    });
                    
                    // Send to DLQ if retry exhausted
                    if (eventStatus.get(event.getEventId()).getRetryCount() >= 3) {
                        sendToDeadLetterQueue(event, throwable);
                    }
                } else {
                    log.info("✅ Event published successfully: {}", event.getEventId());
                    eventStatus.computeIfPresent(event.getEventId(), (k, v) -> {
                        v.setStatus("SUCCESS");
                        v.setCompletedAt(LocalDateTime.now());
                        return v;
                    });
                }
            });
    }
    
    /**
     * PUBLISH PAYMENT EVENT
     */
    public CompletableFuture<SendResult<String, Object>> publishPaymentEvent(PaymentEvent event) {
        log.info("📤 Publishing payment event: {}", event.getEventType());
        totalEvents.incrementAndGet();
        
        String topic = "payment-events";
        String key = event.getOrderId();
        
        return kafkaTemplate.send(topic, key, event)
            .whenComplete((result, throwable) -> {
                if (throwable != null) {
                    failedEvents.incrementAndGet();
                    log.error("❌ Failed to publish payment event: {}", event.getEventId(), throwable);
                } else {
                    log.info("✅ Payment event published: {}", event.getEventId());
                }
            });
    }
    
    /**
     * SEND TO DEAD LETTER QUEUE
     */
    private void sendToDeadLetterQueue(OrderEvent event, Throwable throwable) {
        log.warn("📨 Sending event to DLQ: {}", event.getEventId());
        
        DeadLetterMessage dlqMessage = DeadLetterMessage.builder()
            .originalEvent(event)
            .errorMessage(throwable.getMessage())
            .timestamp(LocalDateTime.now())
            .retryCount(eventStatus.get(event.getEventId()).getRetryCount())
            .build();
        
        kafkaTemplate.send("order-events-dlq", event.getOrderId(), dlqMessage)
            .whenComplete((result, t) -> {
                if (t != null) {
                    log.error("❌ Failed to send to DLQ: {}", event.getEventId(), t);
                } else {
                    log.info("✅ Event sent to DLQ: {}", event.getEventId());
                }
            });
    }
    
    /**
     * GET EVENT STATUS
     */
    public Map<String, Object> getEventStatus() {
        Map<String, Object> status = new HashMap<>();
        status.put("totalEvents", totalEvents.get());
        status.put("failedEvents", failedEvents.get());
        status.put("successRate", totalEvents.get() > 0 ? 
            (double) (totalEvents.get() - failedEvents.get()) / totalEvents.get() * 100 : 100);
        status.put("recentEvents", eventStatus.entrySet().stream()
            .limit(10)
            .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue)));
        return status;
    }
}
```

### 3. Saga Orchestrator

#### SagaOrchestrator.java
```java
package com.banking.order.saga;

import com.banking.order.event.OrderEvent;
import com.banking.order.event.PaymentEvent;
import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

/**
 * SAGA ORCHESTRATOR
 * Coordinates distributed transactions across services
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class SagaOrchestrator {
    
    private final EventPublisherService eventPublisher;
    private final PaymentServiceClient paymentClient;
    private final FraudServiceClient fraudClient;
    private final NotificationServiceClient notificationClient;
    
    private final ConcurrentHashMap<String, SagaState> sagaStates = new ConcurrentHashMap<>();
    
    /**
     * START SAGA TRANSACTION
     * Orchestrates order processing across multiple services
     */
    public OrderResponse executeSaga(OrderRequest request) {
        String sagaId = UUID.randomUUID().toString();
        log.info("🎯 Starting saga: {}", sagaId);
        
        // Initialize saga state
        SagaState state = SagaState.builder()
            .sagaId(sagaId)
            .orderId(request.getOrderId())
            .customerId(request.getCustomerId())
            .amount(request.getAmount())
            .status("STARTED")
            .startTime(LocalDateTime.now())
            .steps(new ArrayList<>())
            .build();
        
        sagaStates.put(sagaId, state);
        
        try {
            // STEP 1: Create Order
            log.info("📝 Step 1: Creating order");
            state.addStep("ORDER_CREATION", "PENDING");
            Order order = createOrder(request);
            state.setOrderId(order.getOrderId());
            state.updateStep("ORDER_CREATION", "COMPLETED");
            
            // Publish order created event
            OrderEvent orderEvent = OrderEvent.orderCreated(order);
            eventPublisher.publishOrderEvent(orderEvent);
            
            // STEP 2: Fraud Check
            log.info("🔍 Step 2: Fraud check");
            state.addStep("FRAUD_CHECK", "PENDING");
            boolean isFraudulent = performFraudCheck(request);
            
            if (isFraudulent) {
                log.warn("🚨 Fraud detected - Compensating");
                state.updateStep("FRAUD_CHECK", "FAILED");
                compensateSaga(state, "Fraud detected");
                return OrderResponse.builder()
                    .orderId(order.getOrderId())
                    .status("FRAUD_REJECTED")
                    .message("Order rejected due to fraud")
                    .build();
            }
            state.updateStep("FRAUD_CHECK", "COMPLETED");
            
            // STEP 3: Process Payment
            log.info("💰 Step 3: Processing payment");
            state.addStep("PAYMENT", "PENDING");
            PaymentResponse paymentResponse = processPayment(request);
            
            if (!paymentResponse.isSuccess()) {
                log.error("❌ Payment failed - Compensating");
                state.updateStep("PAYMENT", "FAILED");
                compensateSaga(state, "Payment failed: " + paymentResponse.getErrorMessage());
                return OrderResponse.builder()
                    .orderId(order.getOrderId())
                    .status("PAYMENT_FAILED")
                    .message("Payment failed: " + paymentResponse.getErrorMessage())
                    .build();
            }
            state.updateStep("PAYMENT", "COMPLETED");
            state.setPaymentId(paymentResponse.getPaymentId());
            
            // Publish payment event
            PaymentEvent paymentEvent = PaymentEvent.builder()
                .paymentId(paymentResponse.getPaymentId())
                .orderId(order.getOrderId())
                .customerId(request.getCustomerId())
                .amount(request.getAmount())
                .success(true)
                .timestamp(LocalDateTime.now())
                .source("payment-service")
                .build();
            eventPublisher.publishPaymentEvent(paymentEvent);
            
            // STEP 4: Send Notifications
            log.info("📧 Step 4: Sending notifications");
            state.addStep("NOTIFICATION", "PENDING");
            sendNotifications(order);
            state.updateStep("NOTIFICATION", "COMPLETED");
            
            // STEP 5: Update Order Status
            log.info("✅ Step 5: Completing order");
            state.addStep("ORDER_COMPLETION", "PENDING");
            updateOrderStatus(order.getOrderId(), "COMPLETED");
            state.updateStep("ORDER_COMPLETION", "COMPLETED");
            
            // Saga completed successfully
            state.setStatus("COMPLETED");
            state.setEndTime(LocalDateTime.now());
            sagaStates.put(sagaId, state);
            
            log.info("✅ Saga {} completed successfully", sagaId);
            
            return OrderResponse.builder()
                .orderId(order.getOrderId())
                .status("COMPLETED")
                .paymentReference(paymentResponse.getPaymentId())
                .message("Order processed successfully")
                .build();
                
        } catch (Exception e) {
            log.error("💥 Saga failed: {}", sagaId, e);
            compensateSaga(state, e.getMessage());
            throw new SagaException("Saga execution failed", e);
        }
    }
    
    /**
     * COMPENSATE SAGA
     * Rollback operations in reverse order
     */
    private void compensateSaga(SagaState state, String reason) {
        log.warn("🔄 Compensating saga: {}", state.getSagaId());
        
        state.setStatus("COMPENSATING");
        state.setErrorMessage(reason);
        
        // Compensate in reverse order
        List<String> steps = state.getSteps().stream()
            .map(SagaStep::getName)
            .collect(Collectors.toList());
        
        Collections.reverse(steps);
        
        for (String step : steps) {
            try {
                compensateStep(step, state);
                log.info("✅ Compensated step: {}", step);
            } catch (Exception e) {
                log.error("❌ Failed to compensate step: {}", step, e);
                // Log but continue with other compensations
            }
        }
        
        state.setStatus("COMPENSATED");
        state.setEndTime(LocalDateTime.now());
        sagaStates.put(state.getSagaId(), state);
    }
    
    /**
     * COMPENSATE INDIVIDUAL STEP
     */
    private void compensateStep(String step, SagaState state) {
        switch (step) {
            case "PAYMENT":
                // Refund payment
                refundPayment(state);
                break;
            case "ORDER_CREATION":
                // Cancel order
                cancelOrder(state);
                break;
            case "NOTIFICATION":
                // Send failure notification
                sendFailureNotification(state);
                break;
            case "FRAUD_CHECK":
                // Log fraud check failure
                logFraudCompensation(state);
                break;
            default:
                log.warn("No compensation defined for step: {}", step);
        }
    }
    
    private void refundPayment(SagaState state) {
        log.info("💸 Refunding payment: {}", state.getPaymentId());
        paymentClient.refundPayment(state.getPaymentId());
    }
    
    private void cancelOrder(SagaState state) {
        log.info("❌ Cancelling order: {}", state.getOrderId());
        updateOrderStatus(state.getOrderId(), "CANCELLED");
    }
    
    private void sendFailureNotification(SagaState state) {
        log.info("📧 Sending failure notification for order: {}", state.getOrderId());
        notificationClient.sendFailureNotification(state.getCustomerId(), state.getOrderId());
    }
    
    private void logFraudCompensation(SagaState state) {
        log.info("📋 Logging fraud compensation for: {}", state.getOrderId());
        // Log for auditing
    }
    
    // Helper methods
    private Order createOrder(OrderRequest request) {
        // Implementation
        return new Order();
    }
    
    private boolean performFraudCheck(OrderRequest request) {
        // Implementation
        return false;
    }
    
    private PaymentResponse processPayment(OrderRequest request) {
        // Implementation
        return PaymentResponse.builder().success(true).build();
    }
    
    private void sendNotifications(Order order) {
        // Implementation
    }
    
    private void updateOrderStatus(String orderId, String status) {
        // Implementation
    }
}
```

### 4. Event Consumer Service

#### EventConsumerService.java
```java
package com.banking.order.event;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.annotation.RetryableTopic;
import org.springframework.kafka.retrytopic.DltStrategy;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
@Slf4j
@RequiredArgsConstructor
public class EventConsumerService {
    
    private final ObjectMapper objectMapper;
    private final OrderService orderService;
    
    private final ConcurrentHashMap<String, EventProcessingStatus> processingStatus = new ConcurrentHashMap<>();
    private final AtomicLong processedEvents = new AtomicLong(0);
    private final AtomicLong failedEvents = new AtomicLong(0);
    
    /**
     * CONSUME ORDER EVENTS
     */
    @KafkaListener(
        topics = "order-events",
        groupId = "order-service-group",
        concurrency = "3"
    )
    @RetryableTopic(
        attempts = "3",
        backoff = @Backoff(delay = 1000, multiplier = 2),
        dltStrategy = DltStrategy.FAIL_ON_ERROR,
        autoCreateTopics = "false",
        numPartitions = "3"
    )
    public void consumeOrderEvent(String message) {
        try {
            log.info("📥 Received order event: {}", message);
            processedEvents.incrementAndGet();
            
            OrderEvent event = objectMapper.readValue(message, OrderEvent.class);
            
            // Process event based on type
            switch (event.getEventType()) {
                case "ORDER_CREATED":
                    handleOrderCreated(event);
                    break;
                case "ORDER_PROCESSED":
                    handleOrderProcessed(event);
                    break;
                case "ORDER_FAILED":
                    handleOrderFailed(event);
                    break;
                default:
                    log.warn("Unknown event type: {}", event.getEventType());
            }
            
            // Track processing
            processingStatus.put(event.getEventId(), EventProcessingStatus.builder()
                .eventId(event.getEventId())
                .status("PROCESSED")
                .processedAt(LocalDateTime.now())
                .build());
            
        } catch (Exception e) {
            failedEvents.incrementAndGet();
            log.error("❌ Failed to process event: {}", e.getMessage(), e);
            throw new RuntimeException("Event processing failed", e);
        }
    }
    
    /**
     * CONSUME FROM DEAD LETTER QUEUE
     */
    @KafkaListener(
        topics = "order-events-dlq",
        groupId = "order-service-dlq-group"
    )
    public void consumeDeadLetterQueue(String message) {
        log.warn("📨 Processing DLQ message: {}", message);
        
        try {
            DeadLetterMessage dlqMessage = objectMapper.readValue(message, DeadLetterMessage.class);
            
            // Replay the event
            String originalEvent = objectMapper.writeValueAsString(dlqMessage.getOriginalEvent());
            consumeOrderEvent(originalEvent);
            
            log.info("✅ DLQ message processed successfully");
            
        } catch (Exception e) {
            log.error("❌ Failed to process DLQ message: {}", e.getMessage(), e);
            // Manual intervention required
            notifyManualIntervention(message, e);
        }
    }
    
    private void handleOrderCreated(OrderEvent event) {
        log.info("📝 Handling ORDER_CREATED: {}", event.getOrderId());
        orderService.handleOrderCreated(event);
    }
    
    private void handleOrderProcessed(OrderEvent event) {
        log.info("✅ Handling ORDER_PROCESSED: {}", event.getOrderId());
        orderService.handleOrderProcessed(event);
    }
    
    private void handleOrderFailed(OrderEvent event) {
        log.error("❌ Handling ORDER_FAILED: {}", event.getOrderId());
        orderService.handleOrderFailed(event);
    }
    
    private void notifyManualIntervention(String message, Exception e) {
        log.error("🚨 Manual intervention required for DLQ message: {}", message);
        // Send notification to operations team
    }
}
```

### 5. Dead Letter Queue Management

#### DeadLetterQueueManager.java
```java
package com.banking.order.resilience;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
@Slf4j
@RequiredArgsConstructor
public class DeadLetterQueueManager {
    
    private final KafkaTemplate<String, Object> kafkaTemplate;
    
    private final ConcurrentHashMap<String, DLQEntry> dlqEntries = new ConcurrentHashMap<>();
    private final AtomicLong totalDLQEntries = new AtomicLong(0);
    private final AtomicLong processedDLQEntries = new AtomicLong(0);
    
    /**
     * ADD ENTRY TO DLQ
     */
    public void addToDLQ(String eventId, Object event, Throwable error) {
        DLQEntry entry = DLQEntry.builder()
            .eventId(eventId)
            .event(event)
            .errorMessage(error.getMessage())
            .timestamp(LocalDateTime.now())
            .retryCount(0)
            .status("PENDING")
            .build();
        
        dlqEntries.put(eventId, entry);
        totalDLQEntries.incrementAndGet();
        
        log.warn("📨 Added to DLQ: {}", eventId);
    }
    
    /**
     * PROCESS DLQ ENTRIES
     * Runs every 5 minutes
     */
    @Scheduled(fixedDelay = 300000)
    public void processDLQ() {
        log.info("🔄 Processing DLQ entries");
        
        dlqEntries.values().stream()
            .filter(entry -> entry.getStatus().equals("PENDING"))
            .filter(entry -> Duration.between(entry.getTimestamp(), LocalDateTime.now())
                .getSeconds() > 60) // Wait 1 minute before retry
            .forEach(entry -> {
                try {
                    // Retry processing
                    retryProcessing(entry);
                    
                    // Mark as processed
                    entry.setStatus("PROCESSED");
                    entry.setProcessedAt(LocalDateTime.now());
                    processedDLQEntries.incrementAndGet();
                    
                    log.info("✅ DLQ entry processed: {}", entry.getEventId());
                    
                } catch (Exception e) {
                    log.error("❌ Failed to process DLQ entry: {}", entry.getEventId(), e);
                    
                    // Increment retry count
                    entry.setRetryCount(entry.getRetryCount() + 1);
                    
                    if (entry.getRetryCount() >= 5) {
                        // Manual intervention required
                        entry.setStatus("MANUAL_REQUIRED");
                        log.error("🚨 Manual intervention required for: {}", entry.getEventId());
                        notifyManualIntervention(entry);
                    }
                }
            });
    }
    
    private void retryProcessing(DLQEntry entry) {
        // Replay the event
        log.info("🔄 Retrying DLQ entry: {}", entry.getEventId());
        // Implementation depends on event type
    }
    
    private void notifyManualIntervention(DLQEntry entry) {
        // Send alert to operations team
        log.warn("📧 Manual intervention required for DLQ entry: {}", entry.getEventId());
    }
    
    /**
     * GET DLQ STATISTICS
     */
    public Map<String, Object> getDLQStatistics() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalEntries", totalDLQEntries.get());
        stats.put("processedEntries", processedDLQEntries.get());
        stats.put("pendingEntries", dlqEntries.values().stream()
            .filter(e -> e.getStatus().equals("PENDING"))
            .count());
        stats.put("manualRequired", dlqEntries.values().stream()
            .filter(e -> e.getStatus().equals("MANUAL_REQUIRED"))
            .count());
        return stats;
    }
}
```

---

## 📊 Saga Pattern Flow

```mermaid
sequenceDiagram
    participant Client
    participant Orchestrator as Saga Orchestrator
    participant Order as Order Service
    participant Fraud as Fraud Service
    participant Payment as Payment Service
    participant Notif as Notification Service
    participant Compensation as Compensation Handler
    
    Client->>Orchestrator: Start Saga
    
    Orchestrator->>Order: Step 1: Create Order
    Order-->>Orchestrator: Order Created
    
    Orchestrator->>Fraud: Step 2: Fraud Check
    Fraud-->>Orchestrator: Not Fraudulent
    
    Orchestrator->>Payment: Step 3: Process Payment
    Payment-->>Orchestrator: Payment Success
    
    Orchestrator->>Notif: Step 4: Send Notification
    Notif-->>Orchestrator: Notification Sent
    
    Orchestrator->>Order: Step 5: Complete Order
    Order-->>Orchestrator: Order Completed
    
    Orchestrator-->>Client: Saga Complete
    
    alt Payment Fails
        Payment-->>Orchestrator: ❌ Payment Failed
        Orchestrator->>Compensation: Compensate Saga
        
        Compensation->>Order: Cancel Order
        Compensation->>Notif: Send Failure Notification
        
        Orchestrator-->>Client: Saga Failed
    end
```

---

## 🧪 Testing Event-Driven Resilience

### EventDrivenTest.java
```java
package com.banking.order.test;

import com.banking.order.event.EventConsumerService;
import com.banking.order.event.EventPublisherService;
import com.banking.order.event.OrderEvent;
import com.banking.order.saga.SagaOrchestrator;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class EventDrivenTest {
    
    @Autowired
    private SagaOrchestrator sagaOrchestrator;
    
    @Autowired
    private EventPublisherService eventPublisher;
    
    @Autowired
    private EventConsumerService eventConsumer;
    
    @Test
    public void testSagaSuccess() {
        OrderRequest request = createTestRequest();
        OrderResponse response = sagaOrchestrator.executeSaga(request);
        
        System.out.println("Saga response: " + response);
        assert response.getStatus().equals("COMPLETED");
    }
    
    @Test
    public void testSagaCompensation() {
        OrderRequest request = createTestRequest();
        request.setAmount(new BigDecimal("20000")); // High amount triggers fraud
        
        OrderResponse response = sagaOrchestrator.executeSaga(request);
        
        System.out.println("Saga compensation response: " + response);
        assert response.getStatus().equals("FRAUD_REJECTED");
    }
    
    @Test
    public void testEventPublishing() throws Exception {
        OrderEvent event = OrderEvent.builder()
            .eventId(UUID.randomUUID().toString())
            .eventType("ORDER_CREATED")
            .orderId("ORD-123")
            .customerId("CUST-456")
            .amount(new BigDecimal("1500"))
            .timestamp(LocalDateTime.now())
            .source("test")
            .build();
        
        CompletableFuture<?> future = eventPublisher.publishOrderEvent(event);
        future.get(5, TimeUnit.SECONDS);
        
        // Check event status
        Map<String, Object> status = eventPublisher.getEventStatus();
        System.out.println("Event status: " + status);
    }
    
    @Test
    public void testDLQProcessing() throws Exception {
        // Simulate failed event
        OrderEvent event = createTestEvent();
        
        // This should fail and go to DLQ
        eventPublisher.publishOrderEvent(event);
        
        // Wait for DLQ processing
        Thread.sleep(300000); // 5 minutes
        
        // Check DLQ statistics
        Map<String, Object> dlqStats = dlqManager.getDLQStatistics();
        System.out.println("DLQ Statistics: " + dlqStats);
    }
    
    @Test
    public void testConcurrentSagas() throws Exception {
        List<CompletableFuture<Void>> futures = new ArrayList<>();
        
        for (int i = 0; i < 10; i++) {
            final int index = i;
            CompletableFuture<Void> future = CompletableFuture.runAsync(() -> {
                OrderRequest request = createTestRequest();
                request.setCustomerId("CONC-" + index);
                OrderResponse response = sagaOrchestrator.executeSaga(request);
                System.out.println("Concurrent saga " + index + ": " + response.getStatus());
            });
            futures.add(future);
        }
        
        CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
            .get(30, TimeUnit.SECONDS);
    }
    
    private OrderRequest createTestRequest() {
        return OrderRequest.builder()
            .customerId("CUST-123")
            .amount(new BigDecimal("1500.00"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .description("Test Order")
            .build();
    }
    
    private OrderEvent createTestEvent() {
        return OrderEvent.builder()
            .eventId(UUID.randomUUID().toString())
            .eventType("ORDER_CREATED")
            .orderId("ORD-" + System.currentTimeMillis())
            .customerId("CUST-123")
            .amount(new BigDecimal("1500"))
            .timestamp(LocalDateTime.now())
            .source("test")
            .build();
    }
}
```

---

## 🎯 **Key Takeaways - Event-Driven Resilience**

| Pattern | Purpose | Implementation |
|---------|---------|----------------|
| **Event Sourcing** | Track all changes | Event Publishing |
| **Saga Pattern** | Distributed transactions | Orchestrator |
| **Dead Letter Queue** | Handle failed messages | Kafka DLQ |
| **Eventual Consistency** | Accept temporary inconsistency | Async Processing |
| **Compensation** | Rollback on failure | Saga Compensation |

### Best Practices:
1. **Design for Failure** - Assume events will fail
2. **Use Idempotency** - Handle duplicate events
3. **Monitor Sagas** - Track distributed transactions
4. **Dead Letter Queue** - Handle failures gracefully
5. **Retry with Backoff** - Avoid overwhelming systems
6. **Async Where Possible** - Improve performance
7. **Eventual Consistency** - Accept temporary inconsistency
8. **Compensation Logic** - Rollback on failure

---

## 🚀 **Next Up: Security & Resilience**

We'll cover:
1. **Rate Limiting by Client**
2. **API Key Rotation**
3. **JWT Validation Timeouts**
4. **Security Hardening**

**Shall I continue?** 🚀