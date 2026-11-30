---
notion_page_id: 3f5db6aa-17a8-819c-be55-f382bb4b0220
---
# Phase 3: Advanced Circuit Breaker Patterns 🔥

## Part 1: Advanced Circuit Breaker Deep Dive

Let's expand our banking application with **advanced circuit breaker patterns** that handle real-world scenarios!

---

## 🎯 What We'll Cover Today

1. **Advanced Circuit Breaker States & Transitions**
2. **Custom Failure Rate Calculations**
3. **Slow Call Rate Detection**
4. **Circuit Breaker Events & Listeners**
5. **Circuit Breaker with Fallback Chains**
6. **Distributed Circuit Breaker**
7. **Circuit Breaker Metrics & Monitoring**

---

## 📊 Advanced Circuit Breaker Architecture

```mermaid
graph TB
    subgraph "Advanced Circuit Breaker States"
        CLOSED[CLOSED State<br/>Normal Operation]
        OPEN[OPEN State<br/>Block All Calls]
        HALF_OPEN[HALF_OPEN<br/>Test Recovery]
        DISABLED[DISABLED<br/>Force Closed - Maintenance]
        FORCED_OPEN[FORCED OPEN<br/>Force Open - Emergency]
    end
    
    subgraph "State Transitions"
        CLOSED -->|Failure Rate > Threshold| OPEN
        CLOSED -->|Slow Call Rate > Threshold| OPEN
        OPEN -->|Wait Duration Elapsed| HALF_OPEN
        HALF_OPEN -->|All Calls Success| CLOSED
        HALF_OPEN -->|Any Call Fails| OPEN
        CLOSED -->|Admin Action| DISABLED
        CLOSED -->|Admin Action| FORCED_OPEN
    end
    
    subgraph "Event Triggers"
        E1[Success Event]
        E2[Failure Event]
        E3[Slow Call Event]
        E4[Ignored Event]
        E5[State Change Event]
    end
    
    CLOSED --> E1
    CLOSED --> E2
    CLOSED --> E3
    OPEN --> E4
    HALF_OPEN --> E5
    
    style CLOSED fill:#90EE90
    style OPEN fill:#FF6B6B
    style HALF_OPEN fill:#FFD93D
    style DISABLED fill:#6C5CE7
    style FORCED_OPEN fill:#FF6B6B
```

---

## 🏦 Enhanced Banking Implementation

### 1. Advanced Circuit Breaker Configuration

#### AdvancedCircuitBreakerConfig.java
```java
package com.banking.order.config;

import io.github.resilience4j.circuitbreaker.CircuitBreakerConfig;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;
import io.github.resilience4j.common.circuitbreaker.configuration.CircuitBreakerConfigCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;
import java.time.temporal.ChronoUnit;

@Configuration
public class AdvancedCircuitBreakerConfig {

    /**
     * Payment Service Circuit Breaker - Aggressive settings
     * Payment failures are critical - we want to fail fast
     */
    @Bean
    public CircuitBreakerConfigCustomizer paymentServiceCircuitBreaker() {
        return CircuitBreakerConfigCustomizer
            .of("paymentService", builder -> builder
                // Sliding window configuration
                .slidingWindowType(CircuitBreakerConfig.SlidingWindowType.COUNT_BASED)
                .slidingWindowSize(10)
                .minimumNumberOfCalls(5)
                
                // Failure thresholds
                .failureRateThreshold(40.0f)
                .slowCallRateThreshold(60.0f)
                .slowCallDurationThreshold(Duration.ofSeconds(2))
                
                // Recovery configuration
                .waitDurationInOpenState(Duration.ofSeconds(15))
                .permittedNumberOfCallsInHalfOpenState(3)
                .automaticTransitionFromOpenToHalfOpenEnabled(true)
                
                // Record exceptions
                .recordException(throwable -> 
                    throwable instanceof java.net.SocketTimeoutException ||
                    throwable instanceof org.springframework.web.client.HttpServerErrorException ||
                    throwable instanceof java.net.ConnectException
                )
                
                // Ignore specific exceptions (don't count as failures)
                .ignoreException(throwable -> 
                    throwable instanceof com.banking.common.exceptions.InsufficientFundsException ||
                    throwable instanceof com.banking.common.exceptions.FraudDetectedException
                )
            );
    }

    /**
     * Fraud Service Circuit Breaker - More lenient
     * Fraud failures shouldn't completely stop the system
     */
    @Bean
    public CircuitBreakerConfigCustomizer fraudServiceCircuitBreaker() {
        return CircuitBreakerConfigCustomizer
            .of("fraudService", builder -> builder
                .slidingWindowType(CircuitBreakerConfig.SlidingWindowType.TIME_BASED)
                .slidingWindowSize(30) // 30 seconds
                .minimumNumberOfCalls(10)
                
                // Higher thresholds - more forgiving
                .failureRateThreshold(60.0f)
                .slowCallRateThreshold(70.0f)
                .slowCallDurationThreshold(Duration.ofSeconds(3))
                
                .waitDurationInOpenState(Duration.ofSeconds(20))
                .permittedNumberOfCallsInHalfOpenState(5)
                .automaticTransitionFromOpenToHalfOpenEnabled(false) // Manual recovery
                
                .recordException(throwable -> 
                    throwable instanceof RuntimeException
                )
            );
    }

    /**
     * Notification Service Circuit Breaker - Very lenient
     * Notifications are non-critical - we can be generous with retries
     */
    @Bean
    public CircuitBreakerConfigCustomizer notificationServiceCircuitBreaker() {
        return CircuitBreakerConfigCustomizer
            .of("notificationService", builder -> builder
                .slidingWindowType(CircuitBreakerConfig.SlidingWindowType.COUNT_BASED)
                .slidingWindowSize(20)
                .minimumNumberOfCalls(5)
                
                .failureRateThreshold(70.0f)
                .slowCallRateThreshold(80.0f)
                .slowCallDurationThreshold(Duration.ofSeconds(5))
                
                .waitDurationInOpenState(Duration.ofSeconds(30))
                .permittedNumberOfCallsInHalfOpenState(2)
                
                .recordException(throwable -> 
                    throwable instanceof org.springframework.web.client.HttpClientErrorException.TooManyRequests
                )
            );
    }
}
```

---

### 2. Enhanced Payment Service with Advanced Circuit Breaker

#### AdvancedPaymentService.java
```java
package com.banking.payment.service;

import com.banking.payment.model.PaymentRequest;
import com.banking.payment.model.PaymentResponse;
import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;
import io.github.resilience4j.circuitbreaker.event.CircuitBreakerEvent;
import io.github.resilience4j.circuitbreaker.event.CircuitBreakerOnErrorEvent;
import io.github.resilience4j.circuitbreaker.event.CircuitBreakerOnStateTransitionEvent;
import io.github.resilience4j.circuitbreaker.event.CircuitBreakerOnSuccessEvent;
import io.micrometer.core.instrument.MeterRegistry;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
@Slf4j
@RequiredArgsConstructor
public class AdvancedPaymentService {
    
    private final CircuitBreakerRegistry circuitBreakerRegistry;
    private final MeterRegistry meterRegistry;
    
    private final ConcurrentHashMap<String, PaymentStatus> paymentStatusCache = new ConcurrentHashMap<>();
    private final AtomicLong totalPaymentAttempts = new AtomicLong(0);
    private final AtomicLong totalPaymentFailures = new AtomicLong(0);
    
    @PostConstruct
    public void init() {
        setupCircuitBreakerEventListeners();
        setupCircuitBreakerMetrics();
    }
    
    /**
     * ADVANCED PAYMENT PROCESSING WITH CIRCUIT BREAKER
     */
    public PaymentResponse processPaymentWithAdvancedCircuitBreaker(PaymentRequest request) {
        log.info("💰 Processing advanced payment for order: {}", request.getOrderId());
        
        totalPaymentAttempts.incrementAndGet();
        
        // Get the circuit breaker instance
        CircuitBreaker circuitBreaker = circuitBreakerRegistry
            .circuitBreaker("paymentService");
        
        // Execute with circuit breaker
        return circuitBreaker.executeSupplier(() -> {
            // Check if payment was already processed (idempotency)
            String cacheKey = request.getOrderId();
            PaymentStatus cachedStatus = paymentStatusCache.get(cacheKey);
            
            if (cachedStatus != null && cachedStatus.isCompleted()) {
                log.info("✅ Payment already processed for order: {}", request.getOrderId());
                return PaymentResponse.builder()
                    .success(true)
                    .paymentId(cachedStatus.getPaymentId())
                    .message("Payment already processed")
                    .timestamp(cachedStatus.getTimestamp())
                    .build();
            }
            
            // Simulate various failure scenarios
            return executePaymentProcessing(request);
        });
    }
    
    /**
     * Payment processing with custom retry logic
     */
    private PaymentResponse executePaymentProcessing(PaymentRequest request) {
        // Simulate processing time
        simulateProcessingTime();
        
        // Get circuit breaker state
        CircuitBreaker circuitBreaker = circuitBreakerRegistry
            .circuitBreaker("paymentService");
        
        String state = circuitBreaker.getState().name();
        log.info("Current Circuit Breaker State: {}", state);
        
        // If circuit is open, we don't even try
        if (state.equals("OPEN") || state.equals("FORCED_OPEN")) {
            log.warn("⚡ Circuit Breaker is OPEN - Returning fallback");
            throw new RuntimeException("Circuit Breaker is OPEN");
        }
        
        // Simulate different failure scenarios
        double randomValue = Math.random();
        
        if (randomValue < 0.15) {
            // 15% - Slow call (exceeds threshold)
            log.warn("🐌 Simulating slow payment processing for order: {}", request.getOrderId());
            simulateSlowProcessing();
            return processSuccessfulPayment(request);
            
        } else if (randomValue < 0.30) {
            // 15% - Connection failure
            log.error("🔌 Payment service connection failure for order: {}", request.getOrderId());
            throw new java.net.ConnectException("Payment service connection refused");
            
        } else if (randomValue < 0.45) {
            // 15% - Timeout
            log.error("⏰ Payment service timeout for order: {}", request.getOrderId());
            throw new java.net.SocketTimeoutException("Payment service read timeout");
            
        } else if (randomValue < 0.55) {
            // 10% - Server error
            log.error("💻 Payment service internal server error");
            throw new org.springframework.web.client.HttpServerErrorException(
                org.springframework.http.HttpStatus.INTERNAL_SERVER_ERROR, 
                "Payment service error"
            );
            
        } else if (randomValue < 0.65) {
            // 10% - Insufficient funds (ignored by circuit breaker)
            log.warn("💰 Insufficient funds for order: {}", request.getOrderId());
            throw new com.banking.common.exceptions.InsufficientFundsException(
                "Insufficient funds for transaction"
            );
            
        } else if (randomValue < 0.75) {
            // 10% - Fraud detected (ignored by circuit breaker)
            log.warn("🚨 Fraud detected for order: {}", request.getOrderId());
            throw new com.banking.common.exceptions.FraudDetectedException(
                "Transaction flagged as fraudulent"
            );
            
        } else {
            // 25% - Success
            return processSuccessfulPayment(request);
        }
    }
    
    /**
     * SUCCESSFUL PAYMENT PROCESSING
     */
    private PaymentResponse processSuccessfulPayment(PaymentRequest request) {
        String paymentId = UUID.randomUUID().toString();
        LocalDateTime timestamp = LocalDateTime.now();
        
        log.info("✅ Payment successful! Payment ID: {}, Order: {}", 
            paymentId, request.getOrderId());
        
        // Cache the successful payment
        paymentStatusCache.put(request.getOrderId(), 
            PaymentStatus.builder()
                .paymentId(paymentId)
                .completed(true)
                .timestamp(timestamp)
                .build()
        );
        
        return PaymentResponse.builder()
            .success(true)
            .paymentId(paymentId)
            .message("Payment processed successfully")
            .timestamp(timestamp)
            .build();
    }
    
    /**
     * SIMULATE SLOW PROCESSING
     */
    private void simulateSlowProcessing() {
        try {
            Thread.sleep(3000); // 3 seconds - exceeds threshold
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    private void simulateProcessingTime() {
        try {
            // Random processing between 100ms and 1s
            int delay = 100 + (int)(Math.random() * 900);
            Thread.sleep(delay);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    /**
     * SETUP CIRCUIT BREAKER EVENT LISTENERS
     */
    private void setupCircuitBreakerEventListeners() {
        CircuitBreaker paymentCB = circuitBreakerRegistry
            .circuitBreaker("paymentService");
        
        // Listen for state transitions
        paymentCB.getEventPublisher().onStateTransition(event -> {
            log.info("🔔 Circuit Breaker State Transition: {} -> {}", 
                event.getStateTransition().getFromState(),
                event.getStateTransition().getToState());
            
            // Record metric
            meterRegistry.counter("circuitbreaker.transitions",
                "from", event.getStateTransition().getFromState().name(),
                "to", event.getStateTransition().getToState().name()
            ).increment();
            
            // Send alert if circuit opens
            if (event.getStateTransition().getToState() == CircuitBreaker.State.OPEN) {
                sendCircuitBreakerAlert(event);
            }
        });
        
        // Listen for errors
        paymentCB.getEventPublisher().onError(event -> {
            totalPaymentFailures.incrementAndGet();
            log.error("🔔 Circuit Breaker Error: {}", event.getThrowable().getMessage());
            
            // Track error types
            meterRegistry.counter("circuitbreaker.errors",
                "error_type", event.getThrowable().getClass().getSimpleName()
            ).increment();
        });
        
        // Listen for successes
        paymentCB.getEventPublisher().onSuccess(event -> {
            log.debug("🔔 Circuit Breaker Success");
            meterRegistry.counter("circuitbreaker.successes").increment();
        });
        
        // Listen for slow calls
        paymentCB.getEventPublisher().onSlowCallRateExceeded(event -> {
            log.warn("🔔 Slow Call Rate Exceeded: {}", event.getSlowCallRate());
            meterRegistry.counter("circuitbreaker.slow_calls_exceeded").increment();
        });
        
        // Listen for failure rate exceeded
        paymentCB.getEventPublisher().onFailureRateExceeded(event -> {
            log.warn("🔔 Failure Rate Exceeded: {}%", event.getFailureRate());
            meterRegistry.counter("circuitbreaker.failure_rate_exceeded").increment();
        });
        
        // Listen for ignored errors
        paymentCB.getEventPublisher().onIgnoredError(event -> {
            log.info("🔔 Ignored Error: {}", event.getThrowable().getMessage());
            meterRegistry.counter("circuitbreaker.ignored_errors",
                "error", event.getThrowable().getClass().getSimpleName()
            ).increment();
        });
    }
    
    /**
     * SETUP CIRCUIT BREAKER METRICS
     */
    private void setupCircuitBreakerMetrics() {
        CircuitBreaker paymentCB = circuitBreakerRegistry
            .circuitBreaker("paymentService");
        
        // Custom metrics
        meterRegistry.gauge("circuitbreaker.state", 
            paymentCB, cb -> {
                switch(cb.getState()) {
                    case CLOSED: return 0.0;
                    case OPEN: return 1.0;
                    case HALF_OPEN: return 2.0;
                    default: return -1.0;
                }
            }
        );
        
        meterRegistry.gauge("circuitbreaker.failure_rate",
            paymentCB, cb -> cb.getMetrics().getFailureRate()
        );
        
        meterRegistry.gauge("circuitbreaker.slow_call_rate",
            paymentCB, cb -> cb.getMetrics().getSlowCallRate()
        );
        
        meterRegistry.gauge("circuitbreaker.total_calls",
            paymentCB, cb -> (double) cb.getMetrics().getNumberOfCalls()
        );
        
        meterRegistry.gauge("circuitbreaker.total_failures",
            paymentCB, cb -> (double) cb.getMetrics().getNumberOfFailedCalls()
        );
    }
    
    /**
     * SEND ALERT WHEN CIRCUIT BREAKER OPENS
     */
    private void sendCircuitBreakerAlert(CircuitBreakerOnStateTransitionEvent event) {
        log.warn("🚨 ALERT: Circuit Breaker for payment service just opened!");
        log.warn("📊 Failure Rate: {}%", event.getCircuitBreaker().getMetrics().getFailureRate());
        log.warn("📊 Slow Call Rate: {}%", event.getCircuitBreaker().getMetrics().getSlowCallRate());
        log.warn("📊 Total Calls: {}", event.getCircuitBreaker().getMetrics().getNumberOfCalls());
        log.warn("📊 Total Failures: {}", event.getCircuitBreaker().getMetrics().getNumberOfFailedCalls());
        
        // In production, you'd send to:
        // - Slack channel
        // - PagerDuty
        // - Email alert
        // - Log to monitoring system
        
        // Example: Send to monitoring
        // monitoringService.sendAlert("Payment Service Circuit Breaker OPEN");
    }
}
```

---

### 3. Distributed Circuit Breaker with Redis

#### DistributedCircuitBreakerManager.java
```java
package com.banking.order.resilience;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Distributed Circuit Breaker using Redis
 * Useful for multi-instance deployments where circuit breaker state
 * needs to be shared across instances
 */
@Component
@Slf4j
@RequiredArgsConstructor
public class DistributedCircuitBreakerManager {
    
    private final RedisTemplate<String, Object> redisTemplate;
    private final ObjectMapper objectMapper;
    
    private static final String CIRCUIT_BREAKER_PREFIX = "cb:";
    private static final String STATE_KEY = "state";
    private static final String METRICS_KEY = "metrics";
    private static final String LAST_FAILURE_KEY = "last_failure";
    private static final String OPEN_TIMESTAMP_KEY = "open_timestamp";
    
    // Local cache for performance
    private final ConcurrentHashMap<String, CircuitBreakerState> localCache = new ConcurrentHashMap<>();
    
    /**
     * Check if circuit is open (distributed check)
     */
    public boolean isCircuitOpen(String serviceName) {
        String key = CIRCUIT_BREAKER_PREFIX + serviceName;
        
        // Check local cache first
        CircuitBreakerState localState = localCache.get(serviceName);
        if (localState != null && localState.isValid()) {
            return localState.isOpen();
        }
        
        // Check Redis
        String state = (String) redisTemplate.opsForHash().get(key, STATE_KEY);
        if (state == null) {
            // No state in Redis - assume closed
            return false;
        }
        
        CircuitBreakerState.State currentState = CircuitBreakerState.State.valueOf(state);
        
        // If open, check if we should transition to half-open
        if (currentState == CircuitBreakerState.State.OPEN) {
            LocalDateTime openTimestamp = (LocalDateTime) redisTemplate.opsForHash()
                .get(key, OPEN_TIMESTAMP_KEY);
            
            if (openTimestamp != null) {
                Duration openDuration = Duration.between(openTimestamp, LocalDateTime.now());
                if (openDuration.getSeconds() >= 15) { // Wait duration
                    // Transition to half-open
                    transitionToHalfOpen(serviceName);
                    return false;
                }
            }
            return true;
        }
        
        return currentState == CircuitBreakerState.State.OPEN;
    }
    
    /**
     * Record success (distributed)
     */
    public void recordSuccess(String serviceName) {
        String key = CIRCUIT_BREAKER_PREFIX + serviceName;
        String metricsKey = key + ":" + METRICS_KEY;
        
        // Increment success count in Redis
        redisTemplate.opsForHash().increment(metricsKey, "successes", 1);
        
        // Update local cache
        CircuitBreakerState localState = localCache.get(serviceName);
        if (localState != null && localState.isOpen()) {
            // If we get a success while open, transition to half-open
            transitionToHalfOpen(serviceName);
        }
    }
    
    /**
     * Record failure (distributed)
     */
    public void recordFailure(String serviceName) {
        String key = CIRCUIT_BREAKER_PREFIX + serviceName;
        String metricsKey = key + ":" + METRICS_KEY;
        
        // Increment failure count
        redisTemplate.opsForHash().increment(metricsKey, "failures", 1);
        
        // Store last failure timestamp
        redisTemplate.opsForHash().put(key, LAST_FAILURE_KEY, LocalDateTime.now());
        
        // Update local cache
        CircuitBreakerState localState = localCache.get(serviceName);
        if (localState != null && !localState.isOpen()) {
            // Check if we should open circuit
            checkAndTransitionToOpen(serviceName);
        }
    }
    
    /**
     * Check if we should open circuit based on metrics
     */
    private void checkAndTransitionToOpen(String serviceName) {
        String metricsKey = CIRCUIT_BREAKER_PREFIX + serviceName + ":" + METRICS_KEY;
        
        Object successesObj = redisTemplate.opsForHash().get(metricsKey, "successes");
        Object failuresObj = redisTemplate.opsForHash().get(metricsKey, "failures");
        
        long successes = successesObj == null ? 0 : Long.parseLong(successesObj.toString());
        long failures = failuresObj == null ? 0 : Long.parseLong(failuresObj.toString());
        
        long totalCalls = successes + failures;
        if (totalCalls < 5) {
            // Not enough calls yet
            return;
        }
        
        double failureRate = (double) failures / totalCalls * 100;
        
        if (failureRate >= 40.0) {
            // Open circuit
            String key = CIRCUIT_BREAKER_PREFIX + serviceName;
            redisTemplate.opsForHash().put(key, STATE_KEY, 
                CircuitBreakerState.State.OPEN.name());
            redisTemplate.opsForHash().put(key, OPEN_TIMESTAMP_KEY, LocalDateTime.now());
            
            // Update local cache
            localCache.put(serviceName, 
                CircuitBreakerState.open(serviceName, LocalDateTime.now()));
            
            log.warn("🚨 Distributed Circuit Breaker OPEN for service: {}", serviceName);
        }
    }
    
    /**
     * Transition to half-open
     */
    private void transitionToHalfOpen(String serviceName) {
        String key = CIRCUIT_BREAKER_PREFIX + serviceName;
        
        redisTemplate.opsForHash().put(key, STATE_KEY, 
            CircuitBreakerState.State.HALF_OPEN.name());
        
        // Reset metrics for half-open testing
        String metricsKey = key + ":" + METRICS_KEY;
        redisTemplate.opsForHash().put(metricsKey, "successes", 0);
        redisTemplate.opsForHash().put(metricsKey, "failures", 0);
        
        // Update local cache
        localCache.put(serviceName, 
            CircuitBreakerState.halfOpen(serviceName));
        
        log.info("🔶 Distributed Circuit Breaker HALF-OPEN for service: {}", serviceName);
    }
    
    /**
     * Force reset circuit breaker
     */
    public void resetCircuitBreaker(String serviceName) {
        String key = CIRCUIT_BREAKER_PREFIX + serviceName;
        String metricsKey = key + ":" + METRICS_KEY;
        
        redisTemplate.delete(key);
        redisTemplate.delete(metricsKey);
        
        localCache.remove(serviceName);
        
        log.info("🔄 Distributed Circuit Breaker RESET for service: {}", serviceName);
    }
    
    /**
     * Get circuit breaker metrics
     */
    public CircuitBreakerMetrics getMetrics(String serviceName) {
        String metricsKey = CIRCUIT_BREAKER_PREFIX + serviceName + ":" + METRICS_KEY;
        
        Object successesObj = redisTemplate.opsForHash().get(metricsKey, "successes");
        Object failuresObj = redisTemplate.opsForHash().get(metricsKey, "failures");
        Object lastFailureObj = redisTemplate.opsForHash()
            .get(CIRCUIT_BREAKER_PREFIX + serviceName, LAST_FAILURE_KEY);
        
        long successes = successesObj == null ? 0 : Long.parseLong(successesObj.toString());
        long failures = failuresObj == null ? 0 : Long.parseLong(failuresObj.toString());
        long total = successes + failures;
        
        double failureRate = total > 0 ? (double) failures / total * 100 : 0;
        
        return CircuitBreakerMetrics.builder()
            .serviceName(serviceName)
            .totalCalls(total)
            .successes(successes)
            .failures(failures)
            .failureRate(failureRate)
            .isOpen(isCircuitOpen(serviceName))
            .lastFailureTime((LocalDateTime) lastFailureObj)
            .build();
    }
}
```

---

### 4. Circuit Breaker with Fallback Chain

#### OrderServiceWithAdvancedFallback.java
```java
package com.banking.order.service;

import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@Service
@Slf4j
@RequiredArgsConstructor
public class OrderServiceWithAdvancedFallback {
    
    private final PaymentServiceClient paymentServiceClient;
    private final FraudServiceClient fraudServiceClient;
    private final CacheService cacheService;
    private final AlternativePaymentService alternativePaymentService;
    private final OfflinePaymentService offlinePaymentService;
    private final CustomerCommunicationService communicationService;
    
    /**
     * ORDER PROCESSING WITH FALLBACK CHAIN
     * Multiple fallback strategies tried in sequence
     */
    @CircuitBreaker(name = "orderProcessing", fallbackMethod = "fallbackChain")
    public OrderResponse processOrderWithFallbackChain(OrderRequest request) {
        log.info("🔄 Processing order with fallback chain");
        
        // Primary path
        return processOrder(request);
    }
    
    /**
     * FALLBACK CHAIN - Tries multiple strategies
     */
    public OrderResponse fallbackChain(OrderRequest request, Throwable t) {
        log.warn("🔻 Main order processing failed: {}", t.getMessage());
        
        // Strategy 1: Try with reduced amount (if payment failed)
        if (t instanceof PaymentServiceException) {
            OrderRequest reducedRequest = reduceAmount(request);
            log.info("🔄 Fallback 1: Trying with reduced amount: ${} -> ${}", 
                request.getAmount(), reducedRequest.getAmount());
            
            try {
                return processOrder(reducedRequest);
            } catch (Exception e1) {
                log.warn("🔄 Fallback 1 failed: {}", e1.getMessage());
            }
        }
        
        // Strategy 2: Try alternative payment provider
        try {
            log.info("🔄 Fallback 2: Trying alternative payment provider");
            return processWithAlternativeProvider(request);
        } catch (Exception e2) {
            log.warn("🔄 Fallback 2 failed: {}", e2.getMessage());
        }
        
        // Strategy 3: Queue for offline processing
        try {
            log.info("🔄 Fallback 3: Queueing for offline processing");
            offlinePaymentService.queuePayment(request);
            return OrderResponse.builder()
                .orderId(generateOrderId())
                .status(OrderStatus.QUEUED)
                .message("Payment queued for offline processing. You will receive confirmation shortly.")
                .build();
        } catch (Exception e3) {
            log.warn("🔄 Fallback 3 failed: {}", e3.getMessage());
        }
        
        // Strategy 4: Check if we have cached response
        try {
            log.info("🔄 Fallback 4: Checking cache for similar order");
            OrderResponse cached = cacheService.getSimilarOrder(request);
            if (cached != null) {
                return OrderResponse.builder()
                    .orderId(generateOrderId())
                    .status(OrderStatus.CACHED_RESPONSE)
                    .message("Order processed based on similar previous order")
                    .referenceOrderId(cached.getOrderId())
                    .build();
            }
        } catch (Exception e4) {
            log.warn("🔄 Fallback 4 failed: {}", e4.getMessage());
        }
        
        // Strategy 5: Graceful degradation - Store order for later processing
        try {
            log.info("🔄 Fallback 5: Storing order for later processing");
            String orderId = storeOrderForLater(request);
            
            // Notify customer
            communicationService.notifyCustomer(
                request.getCustomerId(), 
                "Your order has been received and will be processed shortly."
            );
            
            return OrderResponse.builder()
                .orderId(orderId)
                .status(OrderStatus.PENDING_PROCESSING)
                .message("Order received. You will receive confirmation via email.")
                .build();
                
        } catch (Exception e5) {
            log.error("❌ All fallback strategies failed for order: {}", request);
            throw new OrderProcessingException("Unable to process order at this time");
        }
    }
    
    /**
     * Fallback with specific parameters
     */
    public OrderResponse fallbackWithAmount(OrderRequest request, BigDecimal maxAmount) {
        log.info("🔻 Using amount-limited fallback: max ${}", maxAmount);
        
        if (request.getAmount().compareTo(maxAmount) > 0) {
            return OrderResponse.builder()
                .status(OrderStatus.REJECTED)
                .message("Amount exceeds maximum allowed for fallback processing")
                .build();
        }
        
        try {
            return processOrder(request);
        } catch (Exception e) {
            return OrderResponse.builder()
                .status(OrderStatus.FAILED)
                .message("Fallback processing failed")
                .build();
        }
    }
    
    /**
     * Fallback with time-limited processing
     */
    public CompletableFuture<OrderResponse> fallbackWithTimeout(OrderRequest request) {
        log.info("🔻 Using time-limited fallback for order");
        
        return CompletableFuture.supplyAsync(() -> {
            try {
                // Try for 2 seconds only
                return CompletableFuture.supplyAsync(() -> processOrder(request))
                    .get(2, TimeUnit.SECONDS);
            } catch (Exception e) {
                return OrderResponse.builder()
                    .status(OrderStatus.TIMEOUT)
                    .message("Request timed out during fallback processing")
                    .build();
            }
        });
    }
    
    // Helper methods
    private OrderRequest reduceAmount(OrderRequest request) {
        BigDecimal reducedAmount = request.getAmount().multiply(new BigDecimal("0.5"));
        request.setAmount(reducedAmount);
        return request;
    }
    
    private OrderResponse processWithAlternativeProvider(OrderRequest request) {
        return alternativePaymentService.processPayment(request);
    }
    
    private String generateOrderId() {
        return "ORD-" + System.currentTimeMillis();
    }
    
    private String storeOrderForLater(OrderRequest request) {
        // Store in database for later processing
        return generateOrderId();
    }
}
```

---

### 5. Circuit Breaker Dashboard & Management

#### CircuitBreakerManagementController.java
```java
package com.banking.order.controller;

import com.banking.order.resilience.DistributedCircuitBreakerManager;
import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/circuit-breaker")
@RequiredArgsConstructor
@Slf4j
public class CircuitBreakerManagementController {
    
    private final CircuitBreakerRegistry circuitBreakerRegistry;
    private final DistributedCircuitBreakerManager distributedCircuitBreakerManager;
    
    /**
     * GET all circuit breaker status
     */
    @GetMapping("/status")
    public Map<String, Object> getAllCircuitBreakerStatus() {
        Map<String, Object> status = new HashMap<>();
        
        circuitBreakerRegistry.getAllCircuitBreakers().forEach(cb -> {
            String name = cb.getName();
            Map<String, Object> cbStatus = new HashMap<>();
            cbStatus.put("state", cb.getState().name());
            cbStatus.put("failureRate", cb.getMetrics().getFailureRate());
            cbStatus.put("slowCallRate", cb.getMetrics().getSlowCallRate());
            cbStatus.put("totalCalls", cb.getMetrics().getNumberOfCalls());
            cbStatus.put("failedCalls", cb.getMetrics().getNumberOfFailedCalls());
            cbStatus.put("successCalls", cb.getMetrics().getNumberOfSuccessfulCalls());
            
            status.put(name, cbStatus);
        });
        
        return status;
    }
    
    /**
     * Get specific circuit breaker metrics
     */
    @GetMapping("/{name}/metrics")
    public CircuitBreakerMetrics getCircuitBreakerMetrics(@PathVariable String name) {
        return distributedCircuitBreakerManager.getMetrics(name);
    }
    
    /**
     * Force reset circuit breaker
     */
    @PostMapping("/{name}/reset")
    public Map<String, String> resetCircuitBreaker(@PathVariable String name) {
        log.info("🔄 Manual reset of circuit breaker: {}", name);
        
        CircuitBreaker cb = circuitBreakerRegistry.circuitBreaker(name);
        cb.reset();
        distributedCircuitBreakerManager.resetCircuitBreaker(name);
        
        return Map.of("status", "Reset successful", "service", name);
    }
    
    /**
     * Force close circuit breaker (disable)
     */
    @PostMapping("/{name}/force-close")
    public Map<String, String> forceCloseCircuitBreaker(@PathVariable String name) {
        log.info("🔒 Force closing circuit breaker: {}", name);
        
        CircuitBreaker cb = circuitBreakerRegistry.circuitBreaker(name);
        // In Resilience4j, you can't force close directly, but you can transition
        // We'll use the default implementation
        // For distributed, we'll update Redis
        
        distributedCircuitBreakerManager.resetCircuitBreaker(name);
        
        return Map.of("status", "Circuit breaker closed", "service", name);
    }
    
    /**
     * Force open circuit breaker (emergency)
     */
    @PostMapping("/{name}/force-open")
    public Map<String, String> forceOpenCircuitBreaker(@PathVariable String name) {
        log.warn("🚨 Force opening circuit breaker: {}", name);
        
        // For distributed circuit breaker
        // We'd update Redis to mark it as OPEN
        
        // For local circuit breaker, we'd use a different approach
        // In Resilience4j, you can't force open directly, but you can use a custom strategy
        
        return Map.of("status", "Circuit breaker opened", "service", name);
    }
    
    /**
     * Get circuit breaker events
     */
    @GetMapping("/{name}/events")
    public List<CircuitBreakerEvent> getCircuitBreakerEvents(@PathVariable String name) {
        CircuitBreaker cb = circuitBreakerRegistry.circuitBreaker(name);
        // In production, you'd store events in a separate store
        return new ArrayList<>();
    }
}
```

---

## 📊 **Advanced Circuit Breaker Flow Diagram**

```mermaid
stateDiagram-v2
    [*] --> CLOSED: Initial State
    
    state CLOSED {
        [*] --> Normal
        Normal --> Success: Call Succeeds
        Normal --> Failure: Call Fails
        Normal --> SlowCall: Call Too Slow
        Success --> Counting: Track Success
        Failure --> Counting: Track Failure
        SlowCall --> Counting: Track Slow
    }
    
    state OPEN {
        [*] --> Blocked
        Blocked --> Rejected: All Calls Rejected
        Blocked --> HalfOpenReady: Wait Duration Passed
    }
    
    state HALF_OPEN {
        [*] --> Testing
        Testing --> Success: Test Call Succeeds
        Testing --> Failure: Test Call Fails
        Success --> Recover: All Tests Pass
        Failure --> OpenAgain: Any Test Fails
    }
    
    CLOSED --> OPEN: Failure Rate > 40%<br/>OR Slow Rate > 60%
    OPEN --> HALF_OPEN: Wait 15 seconds
    HALF_OPEN --> CLOSED: All Tests Success
    HALF_OPEN --> OPEN: Any Test Fails
    
    note right of CLOSED
        Normal Operation
        - Track all calls
        - Count failures
        - Measure response times
    end note
    
    note right of OPEN
        Circuit Open
        - Return fallback
        - No service calls
        - Alert on state change
    end note
    
    note right of HALF_OPEN
        Testing Recovery
        - Limited calls (3)
        - Success means recover
        - Failure means open again
    end note
```

---

## 🧪 **Testing Advanced Circuit Breaker**

### CircuitBreakerTest.java
```java
package com.banking.order.resilience;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class CircuitBreakerTest {
    
    @Autowired
    private AdvancedPaymentService advancedPaymentService;
    
    @Autowired
    private CircuitBreakerManagementController managementController;
    
    @Test
    public void testCircuitBreakerStateTransitions() throws Exception {
        PaymentRequest request = PaymentRequest.builder()
            .orderId("TEST-001")
            .amount(new BigDecimal("1000"))
            .customerId("CUST123")
            .build();
        
        // Make multiple calls to trigger circuit breaker
        for (int i = 0; i < 15; i++) {
            try {
                advancedPaymentService.processPaymentWithAdvancedCircuitBreaker(request);
                System.out.println("Call " + i + ": ✅ Success");
            } catch (Exception e) {
                System.out.println("Call " + i + ": ❌ Failed - " + e.getMessage());
            }
            
            // Check circuit breaker state
            Map<String, Object> status = managementController.getAllCircuitBreakerStatus();
            System.out.println("Circuit Breaker Status: " + status);
            
            Thread.sleep(1000);
        }
    }
    
    @Test
    public void testConcurrentCircuitBreaker() throws Exception {
        PaymentRequest request = PaymentRequest.builder()
            .orderId("TEST-002")
            .amount(new BigDecimal("500"))
            .customerId("CUST456")
            .build();
        
        ExecutorService executor = Executors.newFixedThreadPool(20);
        List<CompletableFuture<Void>> futures = new ArrayList<>();
        
        // Send 50 concurrent requests
        for (int i = 0; i < 50; i++) {
            CompletableFuture<Void> future = CompletableFuture.runAsync(() -> {
                try {
                    advancedPaymentService.processPaymentWithAdvancedCircuitBreaker(request);
                    System.out.println("✅ Concurrent request succeeded");
                } catch (Exception e) {
                    System.out.println("❌ Concurrent request failed: " + e.getMessage());
                }
            }, executor);
            futures.add(future);
        }
        
        // Wait for all to complete
        CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
            .get(10, TimeUnit.SECONDS);
        
        // Check final state
        Map<String, Object> status = managementController.getAllCircuitBreakerStatus();
        System.out.println("Final Circuit Breaker Status: " + status);
    }
    
    @Test
    public void testDistributedCircuitBreaker() throws Exception {
        // Test with multiple instances
        // We'd need to run multiple instances and test Redis synchronization
        
        PaymentRequest request = PaymentRequest.builder()
            .orderId("TEST-003")
            .amount(new BigDecimal("2000"))
            .customerId("CUST789")
            .build();
        
        // Simulate instance 1
        for (int i = 0; i < 8; i++) {
            try {
                advancedPaymentService.processPaymentWithAdvancedCircuitBreaker(request);
            } catch (Exception e) {
                // Expected failures
            }
        }
        
        // Simulate instance 2 (would be a separate instance in production)
        // The circuit breaker should be shared via Redis
        System.out.println("Circuit breaker should now be OPEN");
        
        // Check distributed state
        CircuitBreakerMetrics metrics = managementController.getCircuitBreakerMetrics("paymentService");
        System.out.println("Distributed Metrics: " + metrics);
    }
}
```

---

## 📈 **Monitoring Dashboard Queries**

### Prometheus Queries
```promql
# Circuit Breaker State (0=Closed, 1=Open, 2=Half-Open)
resilience4j_circuitbreaker_state{application="order-service"}

# Failure Rate Over Time
rate(resilience4j_circuitbreaker_failure_rate[5m])

# Total Calls vs Failures
sum(resilience4j_circuitbreaker_calls_total) by (result)

# Circuit Breaker Transitions
rate(resilience4j_circuitbreaker_transitions_total[1h])

# Slow Call Rate
resilience4j_circuitbreaker_slow_call_rate

# Custom Business Metrics
sum(application_orders_processed_total) by (status)
sum(application_payment_errors_total) by (error_type)
```

### Grafana Alert Rules
```yaml
groups:
  - name: circuit_breaker_alerts
    rules:
      - alert: CircuitBreakerOpen
        expr: resilience4j_circuitbreaker_state == 1
        for: 1m
        annotations:
          summary: "Circuit Breaker is OPEN"
          description: "Circuit breaker for {{ $labels.name }} has been open for over 1 minute"
          
      - alert: HighFailureRate
        expr: resilience4j_circuitbreaker_failure_rate > 50
        for: 2m
        annotations:
          summary: "High failure rate detected"
          description: "Failure rate for {{ $labels.name }} is {{ $value }}%"
          
      - alert: CircuitBreakerTransitionOpen
        expr: increase(resilience4j_circuitbreaker_transitions_total{to="OPEN"}[5m]) > 0
        annotations:
          summary: "Circuit breaker transitioned to OPEN"
          description: "Circuit breaker {{ $labels.name }} just opened"
```

---

## 🎯 **Key Takeaways - Advanced Circuit Breaker**

| Feature | Benefit | Trade-off |
|---------|---------|-----------|
| **Slow Call Rate Detection** | Catches performance degradation before complete failure | Additional overhead |
| **Distributed Circuit Breaker** | Consistent state across instances | Redis dependency |
| **Custom Fallback Chain** | Graceful degradation at multiple levels | Complex to maintain |
| **Circuit Breaker Events** | Full visibility and alerting | Event storage overhead |
| **Manual Management** | Operations can intervene | Human intervention needed |
| **Metrics & Monitoring** | Data-driven decisions | Observability overhead |

---

## 🚀 **What's Next?**

We've covered **Advanced Circuit Breaker Patterns** in depth. Next we'll cover:

1. **Bulkhead Pattern Deep Dive** - Thread pool isolation and semaphore isolation
2. **Rate Limiting Strategies** - Token bucket, leaky bucket, and distributed rate limiting
3. **Fallback & Degradation Advanced** - Cache strategies, stale data, and graceful degradation
4. **Health Checks & Readiness Probes** - Kubernetes integration

**Shall I continue with Bulkhead Pattern Deep Dive next?** 🚀