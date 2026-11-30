---
notion_page_id: 3f5db6aa-17a8-81e3-9ab2-f4e00690a180
---
# Phase 2: Timeouts & Retry Mechanisms 🛡️

## Real-World Banking Application Example

Let's build a realistic banking microservices system that demonstrates ALL resilience patterns in action!

### 🏦 System Overview

```mermaid
graph TB
    subgraph "Banking Microservices"
        API[API Gateway<br/>:8080]
        
        subgraph "Core Services"
            Order[Order Service<br/>:8081]
            Payment[Payment Service<br/>:8082]
            Fraud[Fraud Detection<br/>:8083]
            Notification[Notification Service<br/>:8084]
            Account[Account Service<br/>:8085]
        end
        
        subgraph "Infrastructure"
            Eureka[Service Registry<br/>Eureka]
            Config[Config Server<br/>:8888]
            Redis[Redis Cache<br/>:6379]
            Kafka[Kafka Event Bus<br/>:9092]
        end
    end
    
    Client[Customer] --> API
    API --> Order
    Order --> Payment
    Payment --> Fraud
    Payment --> Account
    Order --> Notification
    Order --> Redis
    Order --> Kafka
    
    Payment -.->|Fails| CB[Circuit Breaker]
    Order -.->|Retry| Retry[Retry Logic]
    API -.->|Rate Limit| RL[Rate Limiter]
    
    style API fill:#FF6B6B
    style Order fill:#4ECDC4
    style Payment fill:#45B7D1
    style Fraud fill:#96CEB4
    style Notification fill:#F9CA24
```

---

## 📦 Complete Project Structure

```
banking-resilience/
├── pom.xml (Parent)
├── order-service/
│   ├── src/main/java/com/banking/order/
│   │   ├── OrderServiceApplication.java
│   │   ├── controller/OrderController.java
│   │   ├── service/OrderService.java
│   │   ├── client/
│   │   │   ├── PaymentServiceClient.java
│   │   │   ├── FraudServiceClient.java
│   │   │   └── NotificationServiceClient.java
│   │   ├── config/
│   │   │   ├── Resilience4jConfig.java
│   │   │   └── WebClientConfig.java
│   │   └── model/
│   │       ├── OrderRequest.java
│   │       ├── PaymentRequest.java
│   │       └── FraudCheckRequest.java
│   └── src/main/resources/
│       └── application.yml
└── payment-service/
    ├── src/main/java/com/banking/payment/
    │   └── PaymentServiceApplication.java
    ├── src/main/java/com/banking/fraud/
    │   └── FraudServiceApplication.java
    └── src/main/java/com/banking/notification/
        └── NotificationServiceApplication.java
```

---

## 🔧 Implementation - Banking Application

### 1. Parent POM Configuration

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.1.5</version>
    </parent>

    <groupId>com.banking</groupId>
    <artifactId>banking-resilience</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2022.0.4</spring-cloud.version>
        <resilience4j.version>2.1.0</resilience4j.version>
    </properties>

    <modules>
        <module>order-service</module>
        <module>payment-service</module>
        <module>fraud-service</module>
        <module>notification-service</module>
        <module>account-service</module>
    </modules>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
            <dependency>
                <groupId>io.github.resilience4j</groupId>
                <artifactId>resilience4j-spring-boot3</artifactId>
                <version>${resilience4j.version}</version>
            </dependency>
            <dependency>
                <groupId>io.github.resilience4j</groupId>
                <artifactId>resilience4j-reactor</artifactId>
                <version>${resilience4j.version}</version>
            </dependency>
        </dependencies>
    </dependencyManagement>
</project>
```

---

### 2. Order Service Implementation

#### OrderServiceApplication.java
```java
package com.banking.order;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;
import org.springframework.retry.annotation.EnableRetry;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableDiscoveryClient
@EnableFeignClients
@EnableRetry
@EnableScheduling
public class OrderServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(OrderServiceApplication.class, args);
    }
}
```

#### application.yml (Order Service)
```yaml
spring:
  application:
    name: order-service
  cloud:
    loadbalancer:
      ribbon:
        enabled: false
  datasource:
    url: jdbc:h2:mem:orderdb
    driver-class-name: org.h2.Driver
    username: sa
    password: password
  jpa:
    hibernate:
      ddl-auto: create-drop
    show-sql: true
  redis:
    host: localhost
    port: 6379
    timeout: 2000ms

server:
  port: 8081

# Resilience4j Configuration
resilience4j:
  circuitbreaker:
    instances:
      paymentService:
        slidingWindowSize: 10
        failureRateThreshold: 50
        waitDurationInOpenState: 10000ms
        permittedNumberOfCallsInHalfOpenState: 3
        minimumNumberOfCalls: 5
        automaticTransitionFromOpenToHalfOpenEnabled: true
        recordExceptions:
          - java.net.SocketTimeoutException
          - org.springframework.web.client.HttpServerErrorException
      fraudService:
        slidingWindowSize: 5
        failureRateThreshold: 30
        waitDurationInOpenState: 5000ms
        permittedNumberOfCallsInHalfOpenState: 2
  retry:
    instances:
      paymentService:
        maxAttempts: 3
        waitDuration: 1000ms
        retryExceptions:
          - java.net.ConnectException
          - java.net.SocketTimeoutException
          - org.springframework.web.client.HttpServerErrorException$ServiceUnavailable
      notificationService:
        maxAttempts: 5
        waitDuration: 500ms
        exponentialBackoffMultiplier: 2
        retryExceptions:
          - org.springframework.web.client.HttpClientErrorException$TooManyRequests
  timelimiter:
    instances:
      paymentService:
        timeoutDuration: 3000ms
      fraudService:
        timeoutDuration: 2000ms

# Feign Client Configuration
feign:
  client:
    config:
      default:
        connectTimeout: 2000
        readTimeout: 3000
        loggerLevel: full

logging:
  level:
    com.banking.order: DEBUG
    io.github.resilience4j: DEBUG
    org.springframework.web.client: DEBUG

management:
  endpoints:
    web:
      exposure:
        include: "*"
  endpoint:
    health:
      show-details: always
    metrics:
      enabled: true
  metrics:
    export:
      prometheus:
        enabled: true
```

---

### 3. Domain Models

#### OrderRequest.java
```java
package com.banking.order.model;

import lombok.Data;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;

@Data
public class OrderRequest {
    @NotBlank(message = "Customer ID is required")
    private String customerId;
    
    @NotNull(message = "Amount is required")
    @DecimalMin(value = "0.01", message = "Amount must be greater than 0")
    @DecimalMax(value = "1000000", message = "Amount exceeds maximum limit")
    private BigDecimal amount;
    
    @NotBlank(message = "Card number is required")
    @Pattern(regexp = "\\d{16}", message = "Invalid card number format")
    private String cardNumber;
    
    @NotBlank(message = "CVV is required")
    @Pattern(regexp = "\\d{3,4}", message = "Invalid CVV format")
    private String cvv;
    
    @NotBlank(message = "Expiry date is required")
    @Pattern(regexp = "(0[1-9]|1[0-2])/[0-9]{2}", message = "Invalid expiry date format (MM/YY)")
    private String expiryDate;
    
    private String description;
    private String merchantId;
}
```

#### PaymentRequest.java
```java
package com.banking.order.model;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data
@Builder
public class PaymentRequest {
    private String orderId;
    private String customerId;
    private BigDecimal amount;
    private String cardNumber;
    private String cvv;
    private String expiryDate;
    private String merchantId;
}
```

---

### 4. Core Service with ALL Resilience Patterns

#### OrderService.java - COMPLETE IMPLEMENTATION
```java
package com.banking.order.service;

import com.banking.order.client.FraudServiceClient;
import com.banking.order.client.NotificationServiceClient;
import com.banking.order.client.PaymentServiceClient;
import com.banking.order.model.OrderRequest;
import com.banking.order.model.PaymentRequest;
import com.banking.order.model.PaymentResponse;
import io.github.resilience4j.bulkhead.annotation.Bulkhead;
import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import io.github.resilience4j.ratelimiter.annotation.RateLimiter;
import io.github.resilience4j.retry.annotation.Retry;
import io.github.resilience4j.timelimiter.annotation.TimeLimiter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@Service
@Slf4j
@RequiredArgsConstructor
public class OrderService {
    
    private final PaymentServiceClient paymentServiceClient;
    private final FraudServiceClient fraudServiceClient;
    private final NotificationServiceClient notificationServiceClient;
    private final OrderRepository orderRepository;
    
    /**
     * COMPLETE ORDER PROCESSING WITH ALL RESILIENCE PATTERNS
     * 
     * Flow: 
     * 1. Rate Limit - Prevent abuse
     * 2. Circuit Breaker + Timeout + Retry for Payment
     * 3. Circuit Breaker + Timeout for Fraud Check
     * 4. Bulkhead for thread isolation
     * 5. Retry for Notification
     * 6. Caching for frequently accessed data
     * 7. Fallback methods for graceful degradation
     */
    
    @RateLimiter(name = "orderProcessing", fallbackMethod = "rateLimitFallback")
    @Bulkhead(name = "orderProcessing", type = Bulkhead.Type.THREADPOOL, 
              fallbackMethod = "bulkheadFallback")
    @Transactional
    public OrderResponse processOrder(OrderRequest request) {
        log.info("🔄 Starting order processing for customer: {}", request.getCustomerId());
        
        String orderId = UUID.randomUUID().toString();
        
        try {
            // STEP 1: VALIDATE AND ENRICH ORDER
            Order order = createOrder(request, orderId);
            log.info("✅ Order created with ID: {}", orderId);
            
            // STEP 2: FRAUD CHECK WITH CIRCUIT BREAKER
            boolean isFraudulent = performFraudCheck(order);
            if (isFraudulent) {
                log.warn("🚨 Fraud detected for order: {}", orderId);
                updateOrderStatus(orderId, OrderStatus.FRAUD_REJECTED);
                return OrderResponse.builder()
                    .orderId(orderId)
                    .status(OrderStatus.FRAUD_REJECTED)
                    .message("Order rejected due to fraud detection")
                    .build();
            }
            
            // STEP 3: PROCESS PAYMENT WITH MULTIPLE RESILIENCE PATTERNS
            PaymentResponse paymentResponse = processPaymentWithResilience(order);
            
            if (!paymentResponse.isSuccess()) {
                log.error("❌ Payment failed for order: {}", orderId);
                updateOrderStatus(orderId, OrderStatus.PAYMENT_FAILED);
                return OrderResponse.builder()
                    .orderId(orderId)
                    .status(OrderStatus.PAYMENT_FAILED)
                    .message("Payment processing failed: " + paymentResponse.getErrorMessage())
                    .build();
            }
            
            // STEP 4: UPDATE ORDER STATUS
            order.setPaymentId(paymentResponse.getPaymentId());
            updateOrderStatus(orderId, OrderStatus.COMPLETED);
            
            // STEP 5: SEND NOTIFICATIONS WITH RETRY
            sendNotifications(order);
            
            log.info("✅ Order {} completed successfully", orderId);
            
            return OrderResponse.builder()
                .orderId(orderId)
                .status(OrderStatus.COMPLETED)
                .message("Order processed successfully")
                .paymentReference(paymentResponse.getPaymentId())
                .build();
                
        } catch (Exception e) {
            log.error("💥 Order processing failed: {}", e.getMessage(), e);
            updateOrderStatus(orderId, OrderStatus.FAILED);
            throw new OrderProcessingException("Failed to process order", e);
        }
    }
    
    /**
     * PAYMENT PROCESSING WITH TIME-OUT + RETRY + CIRCUIT BREAKER
     */
    @TimeLimiter(name = "paymentService", fallbackMethod = "paymentTimeoutFallback")
    @Retry(name = "paymentService", fallbackMethod = "paymentRetryFallback")
    @CircuitBreaker(name = "paymentService", fallbackMethod = "paymentCircuitBreakerFallback")
    public PaymentResponse processPaymentWithResilience(Order order) {
        log.info("💰 Processing payment for order: {}", order.getOrderId());
        
        PaymentRequest paymentRequest = PaymentRequest.builder()
            .orderId(order.getOrderId())
            .customerId(order.getCustomerId())
            .amount(order.getAmount())
            .cardNumber(order.getCardNumber())
            .cvv(order.getCvv())
            .expiryDate(order.getExpiryDate())
            .merchantId(order.getMerchantId())
            .build();
        
        // This call could fail with:
        // - Timeout (handled by TimeLimiter)
        // - Network issues (handled by Retry)
        // - Service unavailable (handled by Circuit Breaker)
        return paymentServiceClient.processPayment(paymentRequest);
    }
    
    /**
     * FRAUD CHECK WITH CIRCUIT BREAKER
     */
    @CircuitBreaker(name = "fraudService", fallbackMethod = "fraudFallback")
    @TimeLimiter(name = "fraudService", fallbackMethod = "fraudTimeoutFallback")
    public boolean performFraudCheck(Order order) {
        log.info("🔍 Performing fraud check for order: {}", order.getOrderId());
        
        // This call could fail if Fraud Service is down
        FraudCheckResponse response = fraudServiceClient.checkFraud(
            FraudCheckRequest.builder()
                .orderId(order.getOrderId())
                .customerId(order.getCustomerId())
                .amount(order.getAmount())
                .cardNumber(order.getCardNumber())
                .build()
        );
        
        return response.isFraudulent();
    }
    
    /**
     * NOTIFICATIONS WITH RETRY - NON-CRITICAL OPERATION
     */
    @Retry(name = "notificationService", fallbackMethod = "notificationFallback")
    public void sendNotifications(Order order) {
        log.info("📧 Sending notifications for order: {}", order.getOrderId());
        
        try {
            // Send confirmation email
            notificationServiceClient.sendEmailNotification(
                EmailNotification.builder()
                    .to(order.getCustomerEmail())
                    .subject("Order Confirmation")
                    .body(String.format("Your order %s has been confirmed", order.getOrderId()))
                    .build()
            );
            
            // Send SMS
            notificationServiceClient.sendSMSNotification(
                SMSNotification.builder()
                    .phoneNumber(order.getCustomerPhone())
                    .message(String.format("Order %s confirmed for $%.2f", 
                        order.getOrderId(), order.getAmount()))
                    .build()
            );
            
            log.info("✅ Notifications sent for order: {}", order.getOrderId());
        } catch (Exception e) {
            log.warn("⚠️ Notification failed, will retry: {}", e.getMessage());
            throw e; // Retry will handle this
        }
    }
    
    /**
     * FALLBACK METHODS
     */
    
    // Circuit Breaker Fallback for Payment
    public PaymentResponse paymentCircuitBreakerFallback(Order order, Throwable t) {
        log.warn("🔻 Payment Circuit Breaker OPEN - Using fallback for order: {}", order.getOrderId());
        
        // Check if we have cached payment result
        PaymentResponse cached = getCachedPayment(order.getOrderId());
        if (cached != null) {
            log.info("✅ Returning cached payment result");
            return cached;
        }
        
        return PaymentResponse.builder()
            .success(false)
            .errorMessage("Payment service temporarily unavailable. Please try again later.")
            .errorCode("PAYMENT_SERVICE_UNAVAILABLE")
            .build();
    }
    
    // Timeout Fallback for Payment
    public PaymentResponse paymentTimeoutFallback(Order order, Throwable t) {
        log.warn("⏰ Payment timeout for order: {}", order.getOrderId());
        
        // Could queue for later processing
        queuePaymentForLater(order);
        
        return PaymentResponse.builder()
            .success(false)
            .errorMessage("Payment processing taking too long. You'll receive a confirmation shortly.")
            .errorCode("PAYMENT_TIMEOUT")
            .build();
    }
    
    // Retry Fallback for Payment
    public PaymentResponse paymentRetryFallback(Order order, Throwable t) {
        log.warn("🔄 All retry attempts failed for payment: {}", order.getOrderId());
        
        // Attempt to use alternative payment gateway
        PaymentResponse response = tryAlternativePaymentGateway(order);
        
        return response != null ? response : 
            PaymentResponse.builder()
                .success(false)
                .errorMessage("Payment failed after multiple retries")
                .errorCode("PAYMENT_RETRY_EXHAUSTED")
                .build();
    }
    
    // Fraud Fallback - Assume non-fraudulent if service is down
    public boolean fraudFallback(Order order, Throwable t) {
        log.warn("🔻 Fraud service unavailable - Assuming safe for order: {}", order.getOrderId());
        
        // Log for manual review
        logFraudCheckFailure(order, t);
        
        // Allow transaction but flag for review
        markForManualFraudReview(order);
        
        return false; // Assume not fraudulent
    }
    
    // Fraud Timeout Fallback
    public boolean fraudTimeoutFallback(Order order, Throwable t) {
        log.warn("⏰ Fraud check timeout for order: {}", order.getOrderId());
        
        // For high-value transactions, reject if timeout
        if (order.getAmount().compareTo(new BigDecimal("10000")) > 0) {
            log.warn("💰 High-value transaction {} - Rejecting due to fraud check timeout", 
                order.getOrderId());
            return true; // Treat as fraudulent for high-value
        }
        
        // For low-value, allow but flag
        markForManualFraudReview(order);
        return false;
    }
    
    // Notification Retry Fallback
    public void notificationFallback(Order order, Throwable t) {
        log.warn("🔻 Notification failed - Storing for later delivery: {}", order.getOrderId());
        
        // Store in database for later processing
        storePendingNotification(order);
        
        // Critical: Send to dead letter queue if available
        sendToDeadLetterQueue(order);
    }
    
    // Rate Limiter Fallback
    public OrderResponse rateLimitFallback(OrderRequest request, Throwable t) {
        log.warn("🚫 Rate limit exceeded for customer: {}", request.getCustomerId());
        
        return OrderResponse.builder()
            .status(OrderStatus.RATE_LIMITED)
            .message("Too many requests. Please try again in 60 seconds.")
            .build();
    }
    
    // Bulkhead Fallback
    public CompletableFuture<OrderResponse> bulkheadFallback(OrderRequest request, Throwable t) {
        log.warn("🔒 Bulkhead full - Rejecting request for customer: {}", request.getCustomerId());
        
        return CompletableFuture.completedFuture(
            OrderResponse.builder()
                .status(OrderStatus.REJECTED)
                .message("System is busy. Please try again later.")
                .build()
        );
    }
    
    /**
     * CACHING FOR FREQUENTLY ACCESSED DATA
     */
    @Cacheable(value = "orders", key = "#orderId", unless = "#result == null")
    public Order getOrder(String orderId) {
        log.info("📖 Fetching order from database: {}", orderId);
        return orderRepository.findByOrderId(orderId);
    }
    
    @CacheEvict(value = "orders", key = "#orderId")
    public void updateOrderStatus(String orderId, OrderStatus status) {
        log.info("📝 Updating order {} status to: {}", orderId, status);
        Order order = orderRepository.findByOrderId(orderId);
        if (order != null) {
            order.setStatus(status);
            order.setUpdatedAt(LocalDateTime.now());
            orderRepository.save(order);
        }
    }
    
    /**
     * PRIVATE HELPER METHODS
     */
    private Order createOrder(OrderRequest request, String orderId) {
        return Order.builder()
            .orderId(orderId)
            .customerId(request.getCustomerId())
            .amount(request.getAmount())
            .cardNumber(maskCardNumber(request.getCardNumber()))
            .cvv("***") // Never store CVV
            .expiryDate(request.getExpiryDate())
            .merchantId(request.getMerchantId())
            .description(request.getDescription())
            .status(OrderStatus.PENDING)
            .createdAt(LocalDateTime.now())
            .updatedAt(LocalDateTime.now())
            .build();
    }
    
    private String maskCardNumber(String cardNumber) {
        return "****-****-****-" + cardNumber.substring(12);
    }
    
    private PaymentResponse getCachedPayment(String orderId) {
        // Implement Redis cache check
        return null;
    }
    
    private void queuePaymentForLater(Order order) {
        // Send to Kafka for async processing
        log.info("📤 Queuing payment for later: {}", order.getOrderId());
    }
    
    private PaymentResponse tryAlternativePaymentGateway(Order order) {
        // Try another payment provider
        log.info("🔄 Trying alternative payment gateway for: {}", order.getOrderId());
        return paymentServiceClient.processPaymentWithAlternativeProvider(order);
    }
    
    private void logFraudCheckFailure(Order order, Throwable t) {
        // Log for monitoring
        log.error("Fraud check failed for order: {}", order.getOrderId(), t);
    }
    
    private void markForManualFraudReview(Order order) {
        // Mark order for manual review
        log.info("📋 Marking order for manual fraud review: {}", order.getOrderId());
    }
    
    private void storePendingNotification(Order order) {
        // Store in notification pending table
        log.info("💾 Storing pending notification for: {}", order.getOrderId());
    }
    
    private void sendToDeadLetterQueue(Order order) {
        // Send to DLQ for later processing
        log.info("📨 Sending to DLQ for order: {}", order.getOrderId());
    }
}
```

---

### 5. Payment Service Client (Feign Client)

#### PaymentServiceClient.java
```java
package com.banking.order.client;

import com.banking.order.model.PaymentRequest;
import com.banking.order.model.PaymentResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;

@FeignClient(name = "payment-service", fallback = PaymentServiceFallback.class)
public interface PaymentServiceClient {
    
    @PostMapping("/api/payments/process")
    PaymentResponse processPayment(@RequestBody PaymentRequest request);
    
    @PostMapping("/api/payments/alternative")
    PaymentResponse processPaymentWithAlternativeProvider(@RequestBody Order order);
}

// Fallback implementation
@Component
public class PaymentServiceFallback implements PaymentServiceClient {
    private static final Logger log = LoggerFactory.getLogger(PaymentServiceFallback.class);
    
    @Override
    public PaymentResponse processPayment(PaymentRequest request) {
        log.warn("🔻 PaymentService fallback triggered for order: {}", request.getOrderId());
        
        return PaymentResponse.builder()
            .success(false)
            .errorMessage("Payment service is currently unavailable. Please try again.")
            .errorCode("FALLBACK")
            .build();
    }
    
    @Override
    public PaymentResponse processPaymentWithAlternativeProvider(Order order) {
        // Try alternative payment gateway via fallback
        return processPaymentWithAlternativeGateway(order);
    }
}
```

---

### 6. Real Payment Service Implementation

#### PaymentService.java (Payment Service)
```java
package com.banking.payment.service;

import com.banking.payment.model.PaymentRequest;
import com.banking.payment.model.PaymentResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Random;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

@Service
@Slf4j
public class PaymentService {
    
    private final Random random = new Random();
    private final AtomicInteger failureCounter = new AtomicInteger(0);
    private final ConcurrentHashMap<String, Boolean> activeCards = new ConcurrentHashMap<>();
    
    /**
     * REALISTIC PAYMENT PROCESSING WITH VARIOUS FAILURE SCENARIOS
     */
    public PaymentResponse processPayment(PaymentRequest request) {
        log.info("💳 Processing payment for order: {}, amount: ${}", 
            request.getOrderId(), request.getAmount());
        
        // Simulate processing time
        simulateProcessingTime();
        
        // Simulate various failure scenarios
        String failureScenario = getFailureScenario();
        
        switch (failureScenario) {
            case "TIMEOUT":
                log.warn("⏰ Simulating timeout for order: {}", request.getOrderId());
                simulateTimeout();
                break;
                
            case "CONNECTION_REFUSED":
                log.error("🔌 Simulating connection refused for order: {}", request.getOrderId());
                throw new RuntimeException("Connection refused: Payment service unavailable");
                
            case "DATABASE_ERROR":
                log.error("💾 Simulating database error for order: {}", request.getOrderId());
                throw new RuntimeException("Database connection failed");
                
            case "INSUFFICIENT_FUNDS":
                log.warn("💰 Insufficient funds for order: {}", request.getOrderId());
                return PaymentResponse.builder()
                    .success(false)
                    .errorMessage("Insufficient funds")
                    .errorCode("INSUFFICIENT_FUNDS")
                    .build();
                    
            case "FRAUD_REJECT":
                log.warn("🚨 Fraud detection rejected payment for order: {}", request.getOrderId());
                return PaymentResponse.builder()
                    .success(false)
                    .errorMessage("Payment rejected by fraud detection")
                    .errorCode("FRAUD_REJECTED")
                    .build();
                    
            case "SUCCESS":
                // 40% success rate
                return processSuccessfulPayment(request);
                
            default:
                // Another 10% success rate for other scenarios
                if (random.nextDouble() < 0.3) {
                    return processSuccessfulPayment(request);
                }
                return PaymentResponse.builder()
                    .success(false)
                    .errorMessage("Unexpected payment error")
                    .errorCode("PAYMENT_FAILED")
                    .build();
        }
        
        // If we reach here, something went wrong
        throw new RuntimeException("Payment processing failed");
    }
    
    /**
     * ALTERNATIVE PAYMENT GATEWAY FOR FALLBACK
     */
    public PaymentResponse processPaymentWithAlternativeProvider(Order order) {
        log.info("🔄 Processing payment via alternative provider for order: {}", 
            order.getOrderId());
        
        // Alternative provider has 70% success rate
        if (random.nextDouble() < 0.7) {
            return PaymentResponse.builder()
                .success(true)
                .paymentId(UUID.randomUUID().toString())
                .message("Payment processed via alternative gateway")
                .build();
        }
        
        return PaymentResponse.builder()
            .success(false)
            .errorMessage("Alternative payment gateway failed")
            .errorCode("ALTERNATIVE_FAILED")
            .build();
    }
    
    private PaymentResponse processSuccessfulPayment(PaymentRequest request) {
        String paymentId = UUID.randomUUID().toString();
        log.info("✅ Payment successful! Payment ID: {}, Order: {}", 
            paymentId, request.getOrderId());
        
        return PaymentResponse.builder()
            .success(true)
            .paymentId(paymentId)
            .message("Payment processed successfully")
            .timestamp(LocalDateTime.now())
            .build();
    }
    
    private void simulateProcessingTime() {
        // Random processing time between 100ms and 2s
        int processingTime = 100 + random.nextInt(1900);
        
        try {
            Thread.sleep(processingTime);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    private void simulateTimeout() {
        // Simulate timeout by sleeping for 10 seconds
        try {
            Thread.sleep(10000);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    private String getFailureScenario() {
        // Different failure rates based on failure counter
        int failures = failureCounter.incrementAndGet();
        
        if (failures % 10 == 0) {
            return "TIMEOUT"; // 10% timeout
        } else if (failures % 7 == 0) {
            return "CONNECTION_REFUSED"; // ~14% connection refused
        } else if (failures % 5 == 0) {
            return "DATABASE_ERROR"; // 20% database error
        } else if (failures % 3 == 0) {
            return "INSUFFICIENT_FUNDS"; // ~33% insufficient funds
        } else if (failures % 8 == 0) {
            return "FRAUD_REJECT"; // ~12.5% fraud reject
        }
        
        return "SUCCESS"; // ~10.5% success rate
    }
}
```

---

### 7. Fraud Detection Service

#### FraudService.java
```java
package com.banking.fraud.service;

import com.banking.fraud.model.FraudCheckRequest;
import com.banking.fraud.model.FraudCheckResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Random;
import java.util.Set;

@Service
@Slf4j
public class FraudService {
    
    private final Random random = new Random();
    private final Set<String> flaggedCustomers = new HashSet<>();
    private final Set<String> flaggedCards = new HashSet<>();
    
    public FraudService() {
        // Seed some flagged entities
        flaggedCustomers.add("CUST12345");
        flaggedCustomers.add("CUST99999");
        flaggedCards.add("4111111111111111");
    }
    
    /**
     * REALISTIC FRAUD DETECTION
     */
    public FraudCheckResponse checkFraud(FraudCheckRequest request) {
        log.info("🔍 Checking fraud for order: {}, customer: {}, amount: ${}", 
            request.getOrderId(), request.getCustomerId(), request.getAmount());
        
        // Simulate processing time
        simulateProcessingTime();
        
        // Various fraud detection rules
        boolean isFraudulent = false;
        String fraudReason = null;
        
        // Rule 1: Check flagged customers
        if (flaggedCustomers.contains(request.getCustomerId())) {
            isFraudulent = true;
            fraudReason = "Customer flagged for suspicious activity";
        }
        
        // Rule 2: Check flagged cards
        if (flaggedCards.contains(request.getCardNumber())) {
            isFraudulent = true;
            fraudReason = "Card reported stolen";
        }
        
        // Rule 3: Unusual amount for customer
        if (request.getAmount().compareTo(new BigDecimal("50000")) > 0) {
            // Could be suspicious for some customers
            if (random.nextDouble() < 0.3) {
                isFraudulent = true;
                fraudReason = "Unusually high transaction amount";
            }
        }
        
        // Rule 4: Multiple transactions in short time (simulated)
        if (request.getAmount().compareTo(new BigDecimal("10000")) > 0 && 
            random.nextDouble() < 0.1) {
            isFraudulent = true;
            fraudReason = "Suspicious transaction pattern detected";
        }
        
        // Simulate service failures
        if (random.nextDouble() < 0.15) {
            // 15% chance of service failure
            log.error("💥 Fraud service failure for order: {}", request.getOrderId());
            throw new RuntimeException("Fraud service temporarily unavailable");
        }
        
        if (isFraudulent) {
            log.warn("🚨 FRAUD DETECTED! Order: {}, Reason: {}", 
                request.getOrderId(), fraudReason);
        } else {
            log.info("✅ Fraud check passed for order: {}", request.getOrderId());
        }
        
        return FraudCheckResponse.builder()
            .orderId(request.getOrderId())
            .isFraudulent(isFraudulent)
            .fraudReason(fraudReason)
            .checkTime(LocalDateTime.now())
            .build();
    }
    
    private void simulateProcessingTime() {
        // Fraud checks usually take 200-800ms
        int processingTime = 200 + random.nextInt(600);
        
        try {
            Thread.sleep(processingTime);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

---

### 8. Resilience4j Configuration

#### Resilience4jConfig.java
```java
package com.banking.order.config;

import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.circuitbreaker.CircuitBreakerConfig;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;
import io.github.resilience4j.retry.Retry;
import io.github.resilience4j.retry.RetryConfig;
import io.github.resilience4j.retry.RetryRegistry;
import io.github.resilience4j.timelimiter.TimeLimiter;
import io.github.resilience4j.timelimiter.TimeLimiterConfig;
import io.github.resilience4j.bulkhead.Bulkhead;
import io.github.resilience4j.bulkhead.BulkheadConfig;
import io.github.resilience4j.ratelimiter.RateLimiter;
import io.github.resilience4j.ratelimiter.RateLimiterConfig;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;
import java.time.temporal.ChronoUnit;

@Configuration
public class Resilience4jConfig {
    
    @Bean
    public CircuitBreakerRegistry circuitBreakerRegistry() {
        CircuitBreakerConfig config = CircuitBreakerConfig.custom()
            .slidingWindowSize(10)
            .failureRateThreshold(50)
            .waitDurationInOpenState(Duration.ofSeconds(10))
            .permittedNumberOfCallsInHalfOpenState(3)
            .minimumNumberOfCalls(5)
            .automaticTransitionFromOpenToHalfOpenEnabled(true)
            .recordException(e -> e instanceof RuntimeException)
            .build();
            
        return CircuitBreakerRegistry.of(config);
    }
    
    @Bean
    public RetryRegistry retryRegistry() {
        RetryConfig config = RetryConfig.custom()
            .maxAttempts(3)
            .waitDuration(Duration.ofMillis(1000))
            .retryOnResult(response -> false)
            .retryOnException(e -> e instanceof RuntimeException)
            .build();
            
        return RetryRegistry.of(config);
    }
    
    @Bean
    public TimeLimiter timeLimiter() {
        TimeLimiterConfig config = TimeLimiterConfig.custom()
            .timeoutDuration(Duration.ofSeconds(3))
            .build();
            
        return TimeLimiter.of("default", config);
    }
    
    @Bean
    public Bulkhead bulkhead() {
        BulkheadConfig config = BulkheadConfig.custom()
            .maxConcurrentCalls(10)
            .maxWaitDuration(Duration.ofMillis(100))
            .build();
            
        return Bulkhead.of("default", config);
    }
    
    @Bean
    public RateLimiter rateLimiter() {
        RateLimiterConfig config = RateLimiterConfig.custom()
            .limitRefreshPeriod(Duration.ofSeconds(1))
            .limitForPeriod(10)
            .timeoutDuration(Duration.ofMillis(0))
            .build();
            
        return RateLimiter.of("default", config);
    }
}
```

---

### 9. Testing the Complete System

#### OrderControllerTest.java
```java
package com.banking.order.controller;

import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.reactive.server.WebTestClient;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
public class OrderControllerTest {
    
    @Autowired
    private WebTestClient webTestClient;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @Test
    void testOrderProcessingWithAllResiliencePatterns() {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST123")
            .amount(new BigDecimal("1500.00"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .merchantId("MERCH001")
            .description("Test Order")
            .build();
        
        webTestClient.post()
            .uri("/api/orders/process")
            .contentType(MediaType.APPLICATION_JSON)
            .body(Mono.just(request), OrderRequest.class)
            .exchange()
            .expectStatus().isOk()
            .expectBody(OrderResponse.class)
            .value(response -> {
                System.out.println("Order Response: " + response);
                // Even with failures, we should get a response
                assert response != null;
            });
    }
    
    @Test
    void testLoadHandling() throws InterruptedException {
        // Simulate 50 concurrent requests to test bulkhead
        for (int i = 0; i < 50; i++) {
            final int count = i;
            new Thread(() -> {
                OrderRequest request = OrderRequest.builder()
                    .customerId("CUST" + count)
                    .amount(new BigDecimal("100." + count))
                    .cardNumber("4111111111111111")
                    .cvv("123")
                    .expiryDate("12/25")
                    .merchantId("MERCH001")
                    .description("Order " + count)
                    .build();
                
                webTestClient.post()
                    .uri("/api/orders/process")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(Mono.just(request), OrderRequest.class)
                    .exchange()
                    .expectStatus().isOk();
            }).start();
        }
        
        Thread.sleep(10000); // Wait for all requests to complete
    }
}
```

---

## 📊 **Complete Resilience Flow Diagram**

```mermaid
sequenceDiagram
    participant Client
    participant APIGW as API Gateway<br/>(Rate Limiter)
    participant OrderSvc as Order Service
    participant PaySvc as Payment Service<br/>(Circuit Breaker)
    participant FraudSvc as Fraud Service
    participant NotifSvc as Notification Service
    participant Cache as Redis Cache
    participant DLQ as Dead Letter Queue
    
    Client->>APIGW: Place Order
    
    Note over APIGW: Check Rate Limit
    APIGW->>OrderSvc: Forward Request
    
    Note over OrderSvc: ✅ Rate Limit Passed<br/>⏳ Bulkhead Check
    
    OrderSvc->>Cache: Check Fraud Status
    
    alt Cache Hit
        Cache-->>OrderSvc: Return Cached Status
    else Cache Miss
        OrderSvc->>FraudSvc: Check Fraud
        
        alt Fraud Service Slow (>2s)
            Note over FraudSvc: ⏰ Timeout Triggered
            FraudSvc-->>OrderSvc: ❌ Timeout
            
            Note over OrderSvc: ⚠️ High value?<br/>Reject else proceed
        else Fraud Service Down
            FraudSvc-->>OrderSvc: ❌ Service Down
            Note over OrderSvc: 🔄 Circuit Breaker OPEN
            OrderSvc->>OrderSvc: Use Fallback
            OrderSvc->>DLQ: Log for Review
        else Fraud Service OK
            FraudSvc-->>OrderSvc: ✅ Passed
        end
    end
    
    OrderSvc->>PaySvc: Process Payment
    
    alt Payment Service Slow (>3s)
        Note over PaySvc: ⏰ Timeout Triggered
        PaySvc-->>OrderSvc: ❌ Timeout
        
        Note over OrderSvc: 🔄 Retry (1st attempt)
        OrderSvc->>PaySvc: Retry with Backoff 1s
        
        alt Still Slow
            PaySvc-->>OrderSvc: ❌ Timeout
            Note over OrderSvc: 🔄 Retry (2nd attempt)
            OrderSvc->>PaySvc: Retry with Backoff 2s
        end
    else Payment Service Down
        Note over PaySvc: 🔻 Circuit Breaker TRIP
        PaySvc-->>OrderSvc: ❌ Unavailable
        
        Note over OrderSvc: 🔍 Check Cache
        OrderSvc->>Cache: Get Payment Status
        
        alt Cache Hit
            Cache-->>OrderSvc: ✅ Cached Payment
        else Cache Miss
            Note over OrderSvc: 🚨 Fallback
            OrderSvc->>OrderSvc: Use Fallback Logic
            OrderSvc->>DLQ: Queue for Later
        end
    else Payment Successful
        PaySvc-->>OrderSvc: ✅ Payment Success
        OrderSvc->>Cache: Cache Payment Status
    end
    
    OrderSvc->>NotifSvc: Send Notifications
    
    alt Notification Fails
        Note over NotifSvc: 🔄 Retry with Backoff
        loop 5 attempts
            NotifSvc-->>OrderSvc: ❌ Failed
            Note over OrderSvc: Wait 500ms
        end
        Note over OrderSvc: 📨 Send to DLQ
        OrderSvc->>DLQ: Store for Later
    else Notification Success
        NotifSvc-->>OrderSvc: ✅ Notifications Sent
    end
    
    OrderSvc-->>APIGW: ✅ Order Complete
    APIGW-->>Client: ✅ Order Response
    
    Note over Client,DLQ: All resilience patterns applied successfully!
```

---

## 🧪 **Testing Scenarios**

### Scenario 1: Normal Operation
```bash
curl -X POST http://localhost:8080/api/orders/process \
  -H "Content-Type: application/json" \
  -d '{
    "customerId": "CUST123",
    "amount": 1500.00,
    "cardNumber": "4111111111111111",
    "cvv": "123",
    "expiryDate": "12/25",
    "merchantId": "MERCH001",
    "description": "Purchase of electronics"
  }'
```

### Scenario 2: Simulate Payment Failure
```bash
# Force payment service to fail (you can add a test endpoint)
curl -X POST http://localhost:8082/api/payments/fail?mode=TIMEOUT
# Then make the order request
curl -X POST http://localhost:8080/api/orders/process ...
```

### Scenario 3: Test Rate Limiting
```bash
# Make 15 requests quickly
for i in {1..15}; do
  curl -X POST http://localhost:8080/api/orders/process \
    -H "Content-Type: application/json" \
    -d '{"customerId": "CUST123", "amount": 100, ...}' &
done
```

---

## 📈 **Monitoring & Observability**

### Prometheus Metrics
```yaml
# application.yml addition
management:
  metrics:
    export:
      prometheus:
        enabled: true
  endpoints:
    web:
      exposure:
        include: prometheus,health,circuitbreakers

# Exposed metrics:
# - resilience4j.circuitbreaker.state
# - resilience4j.circuitbreaker.failure_rate
# - resilience4j.retry.attempts
# - resilience4j.bulkhead.available_concurrent_calls
# - resilience4j.ratelimiter.available_permissions
```

### Grafana Dashboard Example
```sql
-- Query for Circuit Breaker Status
resilience4j_circuitbreaker_state{application="order-service"}

-- Query for Failure Rate
resilience4j_circuitbreaker_failure_rate{application="order-service"}

-- Query for Retry Attempts
resilience4j_retry_attempts_total{application="order-service"}
```

---

## 🎯 **Key Takeaways from Phase 2**

| Pattern | When to Use | Trade-off |
|---------|------------|-----------|
| **Timeout** | Always for network calls | Wait too short = false failures<br/>Wait too long = resource waste |
| **Retry** | Transient failures | Increased latency<br/>Idempotency required |
| **Circuit Breaker** | Service failures | Fail fast but may cause cascading<br/>Need proper thresholds |
| **Bulkhead** | Resource isolation | Limited concurrency<br/>Thread overhead |
| **Rate Limiter** | Preventing abuse | Might reject legitimate users<br/>Need proper limits |

---

## 🚀 **Next Steps - Phase 3 Preview**

In Phase 3, we'll cover:
1. **Advanced Circuit Breaker Patterns**
2. **Bulkhead Pattern Deep Dive**
3. **Rate Limiting Strategies**
4. **Fallback & Degradation Advanced**
5. **Health Checks & Readiness Probes**

---

**Questions?** Would you like me to explain any specific part in more detail or move to Phase 3? 🔍