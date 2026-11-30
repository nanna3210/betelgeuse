---
notion_page_id: 3f5db6aa-17a8-81e9-8a18-cad60e290d8e
---
# Phase 3: Advanced Fallback & Degradation Strategies 🎯

## Part 4: Fallback Patterns - Cache, Stale Data & Graceful Degradation

Let's master **Advanced Fallback Strategies** in our banking application to ensure graceful degradation when things go wrong!

---

## 🎯 What We'll Cover Today

1. **Fallback Pattern Fundamentals**
2. **Cache as Fallback Strategy**
3. **Stale Data with TTL Management**
4. **Static & Dynamic Fallback Responses**
5. **Graceful Degradation Chain**
6. **Circuit Breaker + Fallback Integration**
7. **Fallback Monitoring & Alerts**

---

## 📊 Fallback Architecture Overview

```mermaid
graph TB
    subgraph "Fallback Hierarchy"
        Primary[Primary Service Call]
        Primary --> Cache1{Check Cache}
        Cache1 -->|Hit| ReturnCache[Return Cached Response]
        Cache1 -->|Miss| Fallback1[Fallback Level 1]
        Fallback1 --> Stale{Check Stale Cache}
        Stale -->|Available| ReturnStale[Return Stale Data + Warning]
        Stale -->|Unavailable| Fallback2[Fallback Level 2]
        Fallback2 --> Default[Return Default Response]
        Default --> Queue[Queue for Replay]
    end
    
    subgraph "Fallback Types"
        FT1[Static Fallback<br/>Fixed Response]
        FT2[Dynamic Fallback<br/>Calculated Response]
        FT3[Cached Fallback<br/>Stored Response]
        FT4[Stale Data<br/>Expired Cache]
        FT5[Degraded Service<br/>Reduced Functionality]
        FT6[Queue for Later<br/>Async Processing]
    end
    
    style Primary fill:#FF6B6B
    style Cache1 fill:#4ECDC4
    style Fallback1 fill:#45B7D1
    style Stale fill:#96CEB4
    style Fallback2 fill:#F9CA24
```

---

## 🏦 Banking Fallback Implementation

### 1. Advanced Cache as Fallback

#### CacheFallbackService.java
```java
package com.banking.order.resilience;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.Cache;
import org.springframework.cache.CacheManager;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

/**
 * ADVANCED CACHE FALLBACK SERVICE
 * Manages multiple cache levels for fallback
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class CacheFallbackService {
    
    private final RedisTemplate<String, Object> redisTemplate;
    private final CacheManager cacheManager;
    private final ObjectMapper objectMapper;
    
    // Multi-level cache
    private final ConcurrentHashMap<String, CacheEntry> memoryCache = new ConcurrentHashMap<>();
    
    /**
     * STORE IN MULTI-LEVEL CACHE
     */
    public void storeWithFallback(String key, Object value, Duration ttl) {
        log.debug("💾 Storing value in cache: {}", key);
        
        // Level 1: Memory Cache (fastest)
        memoryCache.put(key, CacheEntry.builder()
            .value(value)
            .timestamp(Instant.now())
            .ttl(ttl)
            .build());
        
        // Level 2: Redis Cache (distributed)
        redisTemplate.opsForValue().set(
            "cache:" + key, 
            value, 
            ttl.getSeconds(), 
            TimeUnit.SECONDS
        );
        
        // Level 3: Spring Cache (for Spring caching annotations)
        Cache cache = cacheManager.getCache("fallbackCache");
        if (cache != null) {
            cache.put(key, value);
        }
    }
    
    /**
     * RETRIEVE WITH FALLBACK
     * Tries multiple cache levels
     */
    public Optional<Object> getWithFallback(String key) {
        // Level 1: Memory Cache
        CacheEntry memoryEntry = memoryCache.get(key);
        if (memoryEntry != null && !memoryEntry.isExpired()) {
            log.debug("📖 Cache HIT (Memory): {}", key);
            return Optional.of(memoryEntry.getValue());
        }
        
        // Level 2: Redis Cache
        Object redisValue = redisTemplate.opsForValue().get("cache:" + key);
        if (redisValue != null) {
            log.debug("📖 Cache HIT (Redis): {}", key);
            // Promote to memory cache
            memoryCache.put(key, CacheEntry.builder()
                .value(redisValue)
                .timestamp(Instant.now())
                .ttl(Duration.ofMinutes(5))
                .build());
            return Optional.of(redisValue);
        }
        
        // Level 3: Spring Cache
        Cache cache = cacheManager.getCache("fallbackCache");
        if (cache != null) {
            Cache.ValueWrapper wrapper = cache.get(key);
            if (wrapper != null) {
                log.debug("📖 Cache HIT (Spring): {}", key);
                return Optional.of(wrapper.get());
            }
        }
        
        log.debug("📖 Cache MISS: {}", key);
        return Optional.empty();
    }
    
    /**
     * GET STALE DATA WITH AGE CHECK
     */
    public StaleDataResponse getStaleData(String key, Duration maxAge) {
        Optional<Object> value = getWithFallback(key);
        
        if (value.isPresent()) {
            CacheEntry entry = memoryCache.get(key);
            if (entry != null) {
                Duration age = Duration.between(entry.getTimestamp(), Instant.now());
                boolean isStale = age.compareTo(maxAge) > 0;
                
                return StaleDataResponse.builder()
                    .data(value.get())
                    .isStale(isStale)
                    .age(age)
                    .timestamp(entry.getTimestamp())
                    .build();
            }
        }
        
        return StaleDataResponse.builder()
            .data(null)
            .isStale(true)
            .build();
    }
    
    /**
     * REFRESH STALE CACHE
     */
    public void refreshStaleCache(String key, Object newValue) {
        log.info("🔄 Refreshing stale cache: {}", key);
        storeWithFallback(key, newValue, Duration.ofMinutes(10));
    }
    
    /**
     * INNER CLASS FOR CACHE ENTRY
     */
    private static class CacheEntry {
        private final Object value;
        private final Instant timestamp;
        private final Duration ttl;
        
        public boolean isExpired() {
            return Duration.between(timestamp, Instant.now()).compareTo(ttl) > 0;
        }
    }
}
```

---

### 2. Comprehensive Fallback Service

#### AdvancedFallbackService.java
```java
package com.banking.order.resilience;

import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import io.github.resilience4j.retry.annotation.Retry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/**
 * ADVANCED FALLBACK SERVICE
 * Implements multiple fallback strategies
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class AdvancedFallbackService {
    
    private final CacheFallbackService cacheFallbackService;
    private final PaymentServiceClient paymentServiceClient;
    private final FraudServiceClient fraudServiceClient;
    private final AccountServiceClient accountServiceClient;
    
    // Static fallback responses
    private final Map<String, Object> staticFallbacks = new ConcurrentHashMap<>();
    
    // Track fallback metrics
    private final Map<String, AtomicLong> fallbackUsage = new ConcurrentHashMap<>();
    
    /**
     * PROCESS ORDER WITH MULTI-LEVEL FALLBACK
     */
    @CircuitBreaker(name = "orderProcessing", fallbackMethod = "multiLevelFallback")
    @Retry(name = "orderProcessing", fallbackMethod = "retryFallback")
    public OrderResponse processOrderWithFallback(OrderRequest request) {
        log.info("🔄 Processing order with multi-level fallback: {}", request.getCustomerId());
        
        // Primary path
        return processOrder(request);
    }
    
    /**
     * MULTI-LEVEL FALLBACK CHAIN
     * Tries multiple fallback strategies in sequence
     */
    public OrderResponse multiLevelFallback(OrderRequest request, Throwable t) {
        log.warn("🔻 Primary processing failed: {}", t.getMessage());
        recordFallbackUsage("multi_level_fallback");
        
        // FALLBACK LEVEL 1: Cache with fresh data
        Optional<Object> cachedData = cacheFallbackService.getWithFallback(
            "order:" + request.getCustomerId()
        );
        
        if (cachedData.isPresent()) {
            log.info("✅ Fallback Level 1: Using cached data");
            return convertToOrderResponse(cachedData.get());
        }
        
        // FALLBACK LEVEL 2: Stale data (even if expired)
        StaleDataResponse staleData = cacheFallbackService.getStaleData(
            "order:" + request.getCustomerId(),
            Duration.ofHours(24)
        );
        
        if (staleData.getData() != null) {
            log.warn("⚠️ Fallback Level 2: Using stale data (age: {})", staleData.getAge());
            
            // Refresh cache asynchronously
            refreshCacheAsync(request);
            
            OrderResponse response = convertToOrderResponse(staleData.getData());
            response.setWarning("Based on cached data from " + staleData.getTimestamp());
            response.setStale(true);
            
            return response;
        }
        
        // FALLBACK LEVEL 3: Reduced functionality (partial processing)
        OrderResponse reducedResponse = processReducedFunctionality(request);
        if (reducedResponse != null) {
            log.info("✅ Fallback Level 3: Using reduced functionality");
            return reducedResponse;
        }
        
        // FALLBACK LEVEL 4: Static fallback
        OrderResponse staticResponse = getStaticFallback(request);
        if (staticResponse != null) {
            log.info("✅ Fallback Level 4: Using static fallback");
            return staticResponse;
        }
        
        // FALLBACK LEVEL 5: Default response with queue for later
        log.warn("⚠️ Fallback Level 5: Using default response and queuing for replay");
        queueOrderForReplay(request);
        
        return OrderResponse.builder()
            .status(OrderStatus.QUEUED)
            .message("Order received. We'll process and confirm shortly.")
            .queuedAt(LocalDateTime.now())
            .estimatedProcessingTime(LocalDateTime.now().plusMinutes(10))
            .build();
    }
    
    /**
     * REDUCED FUNCTIONALITY PROCESSING
     * Process without fraud check, limited payment validation
     */
    private OrderResponse processReducedFunctionality(OrderRequest request) {
        log.info("🔻 Processing with reduced functionality");
        recordFallbackUsage("reduced_functionality");
        
        try {
            // Skip fraud check
            // Skip complex payment validation
            // Just process basic payment
            
            // Simulate basic payment processing
            String paymentId = "PAY-" + System.currentTimeMillis();
            
            return OrderResponse.builder()
                .orderId("ORD-" + System.currentTimeMillis())
                .status(OrderStatus.PROCESSED_WITH_DEGRADATION)
                .message("Order processed with reduced validation. Manual review may be required.")
                .paymentReference(paymentId)
                .warning("Fraud check skipped due to system unavailability")
                .build();
                
        } catch (Exception e) {
            log.error("Reduced functionality processing failed: {}", e.getMessage());
            return null;
        }
    }
    
    /**
     * STATIC FALLBACK
     * Pre-configured responses for specific scenarios
     */
    private OrderResponse getStaticFallback(OrderRequest request) {
        recordFallbackUsage("static_fallback");
        
        // Check if we have a static response for this customer type
        String customerType = determineCustomerType(request);
        String key = "fallback:" + customerType;
        
        Object staticResponse = staticFallbacks.get(key);
        if (staticResponse != null) {
            return (OrderResponse) staticResponse;
        }
        
        // Default static responses
        if (request.getAmount().compareTo(new BigDecimal("10000")) > 0) {
            // High-value transactions need human review
            return OrderResponse.builder()
                .status(OrderStatus.PENDING_REVIEW)
                .message("High-value transaction requires manual verification")
                .requiresHumanReview(true)
                .build();
        }
        
        return null;
    }
    
    /**
     * RETRY FALLBACK
     * Called when all retries fail
     */
    public OrderResponse retryFallback(OrderRequest request, Throwable t) {
        log.warn("🔻 All retry attempts failed: {}", t.getMessage());
        recordFallbackUsage("retry_fallback");
        
        // Check if we have a cached response
        Optional<Object> cached = cacheFallbackService.getWithFallback(
            "order:" + request.getCustomerId()
        );
        
        if (cached.isPresent()) {
            return convertToOrderResponse(cached.get());
        }
        
        // Fall through to multi-level fallback
        return multiLevelFallback(request, t);
    }
    
    /**
     * QUEUE ORDER FOR REPLAY
     * Store in database for later processing
     */
    private void queueOrderForReplay(OrderRequest request) {
        log.info("📤 Queuing order for replay: {}", request.getCustomerId());
        
        // Store in database with QUEUED status
        // Order will be picked up by a scheduled job
        Order queuedOrder = Order.builder()
            .orderId("ORD-" + System.currentTimeMillis())
            .customerId(request.getCustomerId())
            .amount(request.getAmount())
            .status(OrderStatus.QUEUED)
            .queuedAt(LocalDateTime.now())
            .retryCount(0)
            .build();
        
        // Save to database
        // orderRepository.save(queuedOrder);
    }
    
    /**
     * REFRESH CACHE ASYNCHRONOUSLY
     */
    private void refreshCacheAsync(OrderRequest request) {
        CompletableFuture.runAsync(() -> {
            try {
                log.info("🔄 Refreshing cache for: {}", request.getCustomerId());
                OrderResponse freshData = processOrder(request);
                cacheFallbackService.storeWithFallback(
                    "order:" + request.getCustomerId(),
                    freshData,
                    Duration.ofMinutes(10)
                );
            } catch (Exception e) {
                log.error("Failed to refresh cache: {}", e.getMessage());
            }
        });
    }
    
    /**
     * RECORD FALLBACK USAGE
     */
    private void recordFallbackUsage(String fallbackType) {
        fallbackUsage.computeIfAbsent(fallbackType, k -> new AtomicLong(0))
            .incrementAndGet();
        log.debug("📊 Fallback usage: {} = {}", fallbackType, 
            fallbackUsage.get(fallbackType).get());
    }
    
    /**
     * CONVERT TO ORDER RESPONSE
     */
    private OrderResponse convertToOrderResponse(Object data) {
        // Convert cached data to OrderResponse
        // In production, you'd have proper serialization
        if (data instanceof OrderResponse) {
            return (OrderResponse) data;
        }
        
        // Fallback conversion
        return OrderResponse.builder()
            .status(OrderStatus.COMPLETED)
            .message("Order processed from cached data")
            .build();
    }
    
    private String determineCustomerType(OrderRequest request) {
        // Determine customer tier from request
        return "STANDARD";
    }
}
```

---

### 3. Graceful Degradation with Feature Flags

#### FeatureFlagService.java
```java
package com.banking.order.resilience;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * FEATURE FLAG SERVICE
 * Enables graceful degradation by toggling features
 */
@Service
@Slf4j
public class FeatureFlagService {
    
    // Feature flags
    private final Map<String, AtomicBoolean> features = new ConcurrentHashMap<>();
    
    // Feature configurations with fallback values
    private final Map<String, Object> featureConfigs = new ConcurrentHashMap<>();
    
    public FeatureFlagService() {
        // Initialize default features
        features.put("payment.processing", new AtomicBoolean(true));
        features.put("fraud.detection", new AtomicBoolean(true));
        features.put("notification.email", new AtomicBoolean(true));
        features.put("notification.sms", new AtomicBoolean(true));
        features.put("report.generation", new AtomicBoolean(true));
        features.put("cache.use", new AtomicBoolean(true));
        features.put("async.processing", new AtomicBoolean(true));
        features.put("audit.logging", new AtomicBoolean(true));
    }
    
    /**
     * CHECK IF FEATURE IS ENABLED
     */
    public boolean isFeatureEnabled(String featureName) {
        AtomicBoolean flag = features.get(featureName);
        if (flag == null) {
            return false; // Feature not found - disabled
        }
        return flag.get();
    }
    
    /**
     * ENABLE/DISABLE FEATURE
     */
    public void setFeature(String featureName, boolean enabled) {
        AtomicBoolean flag = features.computeIfAbsent(featureName, 
            k -> new AtomicBoolean(enabled));
        flag.set(enabled);
        
        log.info("🔧 Feature '{}' set to: {}", featureName, enabled);
    }
    
    /**
     * GET FEATURE CONFIGURATION
     */
    public <T> T getFeatureConfig(String featureName, String configKey, T defaultValue) {
        String key = featureName + "." + configKey;
        return (T) featureConfigs.getOrDefault(key, defaultValue);
    }
    
    /**
     * SET FEATURE CONFIGURATION
     */
    public void setFeatureConfig(String featureName, String configKey, Object value) {
        featureConfigs.put(featureName + "." + configKey, value);
        log.info("⚙️ Feature config '{}' set to: {}", featureName + "." + configKey, value);
    }
    
    /**
     * CHECK IF SYSTEM IS DEGRADED
     */
    public boolean isSystemDegraded() {
        // If critical features are disabled, system is degraded
        return !isFeatureEnabled("payment.processing") ||
               !isFeatureEnabled("fraud.detection");
    }
    
    /**
     * GET DEGRADATION LEVEL
     * 0 = Normal, 1 = Minor Degradation, 2 = Major Degradation, 3 = Critical
     */
    public int getDegradationLevel() {
        int level = 0;
        
        if (!isFeatureEnabled("payment.processing")) {
            level = 3; // Critical
        } else if (!isFeatureEnabled("fraud.detection")) {
            level = 2; // Major
        } else if (!isFeatureEnabled("notification.email")) {
            level = 1; // Minor
        }
        
        return level;
    }
}
```

---

### 4. Degradation-Aware Order Service

#### DegradationAwareOrderService.java
```java
package com.banking.order.service;

import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import com.banking.order.resilience.AdvancedFallbackService;
import com.banking.order.resilience.FeatureFlagService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

/**
 * DEGRADATION AWARE ORDER SERVICE
 * Adapts behavior based on system degradation level
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class DegradationAwareOrderService {
    
    private final FeatureFlagService featureFlagService;
    private final AdvancedFallbackService fallbackService;
    private final PaymentServiceClient paymentServiceClient;
    private final FraudServiceClient fraudServiceClient;
    private final NotificationServiceClient notificationServiceClient;
    
    /**
     * PROCESS ORDER WITH DEGRADATION AWARENESS
     */
    public OrderResponse processOrderWithDegradation(OrderRequest request) {
        log.info("🔄 Processing order with degradation awareness");
        
        int degradationLevel = featureFlagService.getDegradationLevel();
        log.info("📊 System degradation level: {}", degradationLevel);
        
        switch (degradationLevel) {
            case 0:
                // Normal operation - full processing
                return processOrderFull(request);
                
            case 1:
                // Minor degradation - skip non-critical
                return processOrderMinorDegradation(request);
                
            case 2:
                // Major degradation - skip critical but keep payment
                return processOrderMajorDegradation(request);
                
            case 3:
                // Critical degradation - minimal processing
                return processOrderCriticalDegradation(request);
                
            default:
                return fallbackService.multiLevelFallback(request, 
                    new RuntimeException("Unknown degradation level"));
        }
    }
    
    /**
     * FULL PROCESSING - All features enabled
     */
    private OrderResponse processOrderFull(OrderRequest request) {
        log.info("✅ Processing with full features");
        
        // All checks
        boolean isFraudulent = fraudServiceClient.checkFraud(request);
        if (isFraudulent) {
            return rejectOrder(request, "Fraud detected");
        }
        
        PaymentResponse payment = paymentServiceClient.processPayment(request);
        if (!payment.isSuccess()) {
            return failOrder(request, payment.getErrorMessage());
        }
        
        sendNotifications(request);
        
        return successOrder(request, payment.getPaymentId());
    }
    
    /**
     * MINOR DEGRADATION - Skip notifications
     */
    private OrderResponse processOrderMinorDegradation(OrderRequest request) {
        log.info("⚠️ Processing with minor degradation (no notifications)");
        
        // Skip fraud check if fraud detection disabled
        if (featureFlagService.isFeatureEnabled("fraud.detection")) {
            boolean isFraudulent = fraudServiceClient.checkFraud(request);
            if (isFraudulent) {
                return rejectOrder(request, "Fraud detected");
            }
        }
        
        PaymentResponse payment = paymentServiceClient.processPayment(request);
        if (!payment.isSuccess()) {
            return failOrder(request, payment.getErrorMessage());
        }
        
        // Skip notifications if disabled
        if (featureFlagService.isFeatureEnabled("notification.email")) {
            sendNotifications(request);
        } else {
            log.info("📧 Notifications skipped (feature disabled)");
            // Store notifications for later
            storeNotificationsForLater(request);
        }
        
        return successOrder(request, payment.getPaymentId(), 
            "Notifications delayed due to system degradation");
    }
    
    /**
     * MAJOR DEGRADATION - Skip fraud, use payment only
     */
    private OrderResponse processOrderMajorDegradation(OrderRequest request) {
        log.info("⚠️ Processing with major degradation (skip fraud check)");
        
        // Payment only - skip fraud
        PaymentResponse payment = paymentServiceClient.processPayment(request);
        if (!payment.isSuccess()) {
            // Try fallback payment
            payment = processPaymentWithFallback(request);
        }
        
        if (!payment.isSuccess()) {
            return failOrder(request, "Payment failed after multiple attempts");
        }
        
        // Mark for fraud review
        markForFraudReview(request);
        
        return successOrder(request, payment.getPaymentId(),
            "Order processed with limited validation. Subject to fraud review.");
    }
    
    /**
     * CRITICAL DEGRADATION - Minimal processing, queue for later
     */
    private OrderResponse processOrderCriticalDegradation(OrderRequest request) {
        log.warn("🚨 Processing with critical degradation (minimal processing)");
        
        // Store order for later processing
        String orderId = storeOrderForLater(request);
        
        return OrderResponse.builder()
            .orderId(orderId)
            .status(OrderStatus.QUEUED)
            .message("System experiencing high load. Order queued for processing.")
            .estimatedProcessingTime(LocalDateTime.now().plusHours(1))
            .degradationLevel(3)
            .build();
    }
    
    /**
     * PROCESS PAYMENT WITH FALLBACK
     */
    private PaymentResponse processPaymentWithFallback(OrderRequest request) {
        log.info("🔄 Trying payment with fallback");
        
        // Try alternative payment gateway
        try {
            return paymentServiceClient.processPaymentWithAlternativeProvider(request);
        } catch (Exception e) {
            log.error("Alternative payment failed: {}", e.getMessage());
            
            // Queue for later
            queuePaymentForLater(request);
            
            return PaymentResponse.builder()
                .success(false)
                .errorMessage("Payment queued for later processing")
                .errorCode("PAYMENT_QUEUED")
                .build();
        }
    }
    
    /**
     * HELPER METHODS
     */
    private OrderResponse rejectOrder(OrderRequest request, String reason) {
        return OrderResponse.builder()
            .orderId(UUID.randomUUID().toString())
            .status(OrderStatus.REJECTED)
            .message(reason)
            .build();
    }
    
    private OrderResponse failOrder(OrderRequest request, String reason) {
        return OrderResponse.builder()
            .orderId(UUID.randomUUID().toString())
            .status(OrderStatus.FAILED)
            .message("Order failed: " + reason)
            .build();
    }
    
    private OrderResponse successOrder(OrderRequest request, String paymentId) {
        return successOrder(request, paymentId, null);
    }
    
    private OrderResponse successOrder(OrderRequest request, String paymentId, String warning) {
        return OrderResponse.builder()
            .orderId(UUID.randomUUID().toString())
            .status(OrderStatus.COMPLETED)
            .paymentReference(paymentId)
            .message("Order processed successfully" + (warning != null ? " - " + warning : ""))
            .warning(warning)
            .build();
    }
    
    private void sendNotifications(OrderRequest request) {
        try {
            notificationServiceClient.sendEmail(request.getCustomerEmail(), 
                "Order Confirmation", "Your order has been processed");
            
            notificationServiceClient.sendSMS(request.getCustomerPhone(), 
                "Order " + request.getOrderId() + " confirmed");
        } catch (Exception e) {
            log.error("Notification failed: {}", e.getMessage());
        }
    }
    
    private void markForFraudReview(OrderRequest request) {
        log.info("📋 Marking order for fraud review: {}", request.getCustomerId());
    }
    
    private String storeOrderForLater(OrderRequest request) {
        String orderId = "ORD-" + System.currentTimeMillis();
        log.info("💾 Storing order for later processing: {}", orderId);
        return orderId;
    }
    
    private void storeNotificationsForLater(OrderRequest request) {
        log.info("💾 Storing notifications for later: {}", request.getCustomerId());
    }
    
    private void queuePaymentForLater(OrderRequest request) {
        log.info("📤 Queuing payment for later: {}", request.getCustomerId());
    }
}
```

---

### 5. Fallback Monitoring & Management

#### FallbackManagementController.java
```java
package com.banking.order.controller;

import com.banking.order.resilience.FeatureFlagService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/fallback")
@RequiredArgsConstructor
@Slf4j
public class FallbackManagementController {
    
    private final FeatureFlagService featureFlagService;
    
    /**
     * GET DEGRADATION STATUS
     */
    @GetMapping("/status")
    public Map<String, Object> getDegradationStatus() {
        Map<String, Object> status = new HashMap<>();
        
        status.put("degradationLevel", featureFlagService.getDegradationLevel());
        status.put("isSystemDegraded", featureFlagService.isSystemDegraded());
        status.put("features", getFeatureStatus());
        
        return status;
    }
    
    /**
     * GET FEATURE STATUS
     */
    private Map<String, Boolean> getFeatureStatus() {
        Map<String, Boolean> features = new HashMap<>();
        features.put("payment.processing", 
            featureFlagService.isFeatureEnabled("payment.processing"));
        features.put("fraud.detection", 
            featureFlagService.isFeatureEnabled("fraud.detection"));
        features.put("notification.email", 
            featureFlagService.isFeatureEnabled("notification.email"));
        features.put("notification.sms", 
            featureFlagService.isFeatureEnabled("notification.sms"));
        features.put("report.generation", 
            featureFlagService.isFeatureEnabled("report.generation"));
        features.put("cache.use", 
            featureFlagService.isFeatureEnabled("cache.use"));
        features.put("async.processing", 
            featureFlagService.isFeatureEnabled("async.processing"));
        features.put("audit.logging", 
            featureFlagService.isFeatureEnabled("audit.logging"));
        return features;
    }
    
    /**
     * TOGGLE FEATURE
     */
    @PostMapping("/feature/{featureName}")
    public Map<String, Object> toggleFeature(
            @PathVariable String featureName,
            @RequestParam boolean enabled) {
        
        log.info("🔧 Toggling feature '{}' to: {}", featureName, enabled);
        
        featureFlagService.setFeature(featureName, enabled);
        
        // Calculate new degradation level
        int degradationLevel = featureFlagService.getDegradationLevel();
        
        return Map.of(
            "feature", featureName,
            "enabled", enabled,
            "degradationLevel", degradationLevel
        );
    }
    
    /**
     * EMERGENCY DEGRADATION MODE
     * Immediately degrades system to specified level
     */
    @PostMapping("/emergency/{level}")
    public Map<String, Object> setEmergencyDegradation(@PathVariable int level) {
        log.warn("🚨 Emergency degradation mode set to level: {}", level);
        
        // Disable features based on degradation level
        switch (level) {
            case 1:
                featureFlagService.setFeature("notification.email", false);
                featureFlagService.setFeature("notification.sms", false);
                break;
            case 2:
                featureFlagService.setFeature("fraud.detection", false);
                featureFlagService.setFeature("notification.email", false);
                featureFlagService.setFeature("notification.sms", false);
                break;
            case 3:
                featureFlagService.setFeature("payment.processing", false);
                featureFlagService.setFeature("fraud.detection", false);
                featureFlagService.setFeature("notification.email", false);
                featureFlagService.setFeature("notification.sms", false);
                break;
            default:
                featureFlagService.setFeature("notification.email", true);
                featureFlagService.setFeature("notification.sms", true);
                featureFlagService.setFeature("fraud.detection", true);
                featureFlagService.setFeature("payment.processing", true);
        }
        
        return Map.of(
            "status", "Emergency degradation applied",
            "level", level,
            "features", getFeatureStatus()
        );
    }
}
```

---

## 📊 Fallback Flow Diagram

```mermaid
sequenceDiagram
    participant Client
    participant Service as Order Service
    participant CB as Circuit Breaker
    participant Cache
    participant Payment
    participant Fraud
    participant Queue
    
    Client->>Service: Place Order
    
    Service->>CB: Check Circuit
    
    alt Circuit Closed
        Service->>Payment: Process Payment
        
        alt Payment Success
            Service->>Fraud: Check Fraud
            Fraud-->>Service: Not Fraudulent
            Service-->>Client: ✅ Order Success
        else Payment Fails
            Payment-->>Service: ❌ Timeout
            
            Service->>Cache: Check Cache Level 1
            
            alt Cache Hit
                Cache-->>Service: ✅ Cached Data
                Service-->>Client: ✅ Cached Response
            else Cache Miss
                Service->>Cache: Check Stale Data Level 2
                
                alt Stale Data Available
                    Cache-->>Service: ✅ Stale Data (24hr old)
                    Service->>Queue: Refresh Cache Async
                    Service-->>Client: ⚠️ Warning: Stale Data
                else No Cache
                    Service->>Service: Reduced Functionality Level 3
                    Service-->>Client: ⚠️ Degraded Service
                end
            end
        end
        
    else Circuit Open
        CB-->>Service: ❌ Circuit Open
        
        Service->>Cache: Check Cache
        Cache-->>Service: ✅ Cached Data
        
        alt Cache Available
            Service-->>Client: ✅ Cached Response
        else No Cache
            Service->>Service: Static Fallback Level 4
            Service-->>Client: ℹ️ Static Response
        end
    end
    
    Note over Client,Queue: Fallback Levels:<br/>1. Fresh Cache<br/>2. Stale Data<br/>3. Reduced Functionality<br/>4. Static Response<br/>5. Queue for Later
```

---

## 🧪 Testing Fallback Strategies

### FallbackTest.java
```java
package com.banking.order.resilience;

import com.banking.order.model.OrderRequest;
import com.banking.order.service.DegradationAwareOrderService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class FallbackTest {
    
    @Autowired
    private DegradationAwareOrderService orderService;
    
    @Autowired
    private FeatureFlagService featureFlagService;
    
    @Autowired
    private AdvancedFallbackService fallbackService;
    
    @Test
    public void testAllFallbackLevels() {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST123")
            .amount(new BigDecimal("1500"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // Test with different degradation levels
        for (int level = 0; level <= 3; level++) {
            System.out.println("\n=== Testing Degradation Level " + level + " ===");
            
            // Set degradation level
            setDegradationLevel(level);
            
            // Process order
            OrderResponse response = orderService.processOrderWithDegradation(request);
            
            System.out.println("Response: " + response);
            System.out.println("Status: " + response.getStatus());
            System.out.println("Message: " + response.getMessage());
        }
    }
    
    @Test
    public void testMultiLevelFallback() throws Exception {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST456")
            .amount(new BigDecimal("2000"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // First, cache some data
        fallbackService.cacheOrderData(request);
        
        // Then try to process with failures
        OrderResponse response = fallbackService.processOrderWithFallback(request);
        
        System.out.println("Multi-level fallback response: " + response);
        assert response != null;
    }
    
    @Test
    public void testStaleDataFallback() {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST789")
            .amount(new BigDecimal("1000"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // Simulate stale cache
        fallbackService.simulateStaleCache(request);
        
        // Process with fallback
        OrderResponse response = fallbackService.processOrderWithFallback(request);
        
        System.out.println("Stale data response: " + response);
        assert response.isStale();
        assert response.getWarning() != null;
    }
    
    @Test
    public void testFeatureToggleFallback() {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST101")
            .amount(new BigDecimal("3000"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // Test with fraud detection disabled
        featureFlagService.setFeature("fraud.detection", false);
        OrderResponse response1 = orderService.processOrderWithDegradation(request);
        System.out.println("Without fraud detection: " + response1);
        
        // Test with payment processing disabled
        featureFlagService.setFeature("payment.processing", false);
        OrderResponse response2 = orderService.processOrderWithDegradation(request);
        System.out.println("Without payment processing: " + response2);
        
        // Reset features
        featureFlagService.setFeature("fraud.detection", true);
        featureFlagService.setFeature("payment.processing", true);
    }
    
    @Test
    public void testEmergencyDegradation() {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST202")
            .amount(new BigDecimal("5000"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // Apply emergency degradation
        setDegradationLevel(3);
        
        // Process order
        OrderResponse response = orderService.processOrderWithDegradation(request);
        
        System.out.println("Emergency degradation response: " + response);
        assert response.getStatus() == OrderStatus.QUEUED;
        
        // Reset
        setDegradationLevel(0);
    }
    
    private void setDegradationLevel(int level) {
        switch (level) {
            case 0:
                featureFlagService.setFeature("payment.processing", true);
                featureFlagService.setFeature("fraud.detection", true);
                featureFlagService.setFeature("notification.email", true);
                featureFlagService.setFeature("notification.sms", true);
                break;
            case 1:
                featureFlagService.setFeature("payment.processing", true);
                featureFlagService.setFeature("fraud.detection", true);
                featureFlagService.setFeature("notification.email", false);
                featureFlagService.setFeature("notification.sms", false);
                break;
            case 2:
                featureFlagService.setFeature("payment.processing", true);
                featureFlagService.setFeature("fraud.detection", false);
                featureFlagService.setFeature("notification.email", false);
                featureFlagService.setFeature("notification.sms", false);
                break;
            case 3:
                featureFlagService.setFeature("payment.processing", false);
                featureFlagService.setFeature("fraud.detection", false);
                featureFlagService.setFeature("notification.email", false);
                featureFlagService.setFeature("notification.sms", false);
                break;
        }
    }
}
```

---

## 📈 Fallback Metrics & Monitoring

### FallbackMetrics.java
```java
package com.banking.order.resilience;

import io.micrometer.core.instrument.MeterRegistry;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Component
@Slf4j
@RequiredArgsConstructor
public class FallbackMetrics {
    
    private final MeterRegistry meterRegistry;
    
    // Track fallback statistics
    private final Map<String, AtomicLong> fallbackCounts = new ConcurrentHashMap<>();
    private final Map<String, AtomicLong> fallbackSuccesses = new ConcurrentHashMap<>();
    private final Map<String, AtomicLong> fallbackFailures = new ConcurrentHashMap<>();
    
    @PostConstruct
    public void init() {
        // Initialize metrics
        registerMetric("cache.hit");
        registerMetric("cache.miss");
        registerMetric("stale.data.used");
        registerMetric("reduced.functionality.used");
        registerMetric("static.fallback.used");
        registerMetric("queue.fallback.used");
        registerMetric("fallback.success");
        registerMetric("fallback.failure");
    }
    
    private void registerMetric(String name) {
        meterRegistry.gauge("fallback." + name, 
            fallbackCounts.computeIfAbsent(name, k -> new AtomicLong(0)));
    }
    
    public void recordFallback(String type, boolean success) {
        fallbackCounts.computeIfAbsent(type, k -> new AtomicLong(0)).incrementAndGet();
        
        if (success) {
            fallbackSuccesses.computeIfAbsent(type, k -> new AtomicLong(0)).incrementAndGet();
        } else {
            fallbackFailures.computeIfAbsent(type, k -> new AtomicLong(0)).incrementAndGet();
        }
        
        log.debug("📊 Fallback recorded: type={}, success={}", type, success);
    }
    
    @Scheduled(fixedDelay = 60000)
    public void logFallbackStats() {
        log.info("📊 Fallback Statistics:");
        fallbackCounts.forEach((type, count) -> {
            long successes = fallbackSuccesses.getOrDefault(type, new AtomicLong(0)).get();
            long failures = fallbackFailures.getOrDefault(type, new AtomicLong(0)).get();
            double successRate = count.get() > 0 ? (double) successes / count.get() * 100 : 0;
            
            log.info("  {}: total={}, success={}, failure={}, rate={}%", 
                type, count.get(), successes, failures, successRate);
        });
    }
    
    public Map<String, Object> getFallbackStats() {
        Map<String, Object> stats = new HashMap<>();
        fallbackCounts.forEach((type, count) -> {
            Map<String, Object> typeStats = new HashMap<>();
            typeStats.put("total", count.get());
            typeStats.put("success", fallbackSuccesses.getOrDefault(type, new AtomicLong(0)).get());
            typeStats.put("failure", fallbackFailures.getOrDefault(type, new AtomicLong(0)).get());
            stats.put(type, typeStats);
        });
        return stats;
    }
}
```

---

## 🎯 **Key Takeaways - Advanced Fallback**

| Fallback Level | Strategy | Use Case | Trade-off |
|---------------|----------|----------|-----------|
| **Level 1** | Fresh Cache | Recent data available | Cache consistency |
| **Level 2** | Stale Data | Historical data acceptable | Data freshness |
| **Level 3** | Reduced Functionality | Partial processing acceptable | Incomplete features |
| **Level 4** | Static Response | No data available | Generic response |
| **Level 5** | Queue for Later | Eventual consistency | Delayed response |

### Best Practices:
1. **Layered Fallbacks** - Multiple levels increase resilience
2. **Feature Flags** - Enable graceful degradation
3. **Cache Strategically** - Cache what matters most
4. **Stale Data with Warning** - Better than nothing
5. **Monitor Fallback Usage** - Know when things degrade
6. **Test Fallback Scenarios** - Ensure they work when needed
7. **Static Fallbacks** - Prepare for complete failure
8. **Queue for Replay** - Never lose data

---

## 🚀 **What's Next? - Health Checks & Readiness Probes**

We've covered **Advanced Fallback Patterns** in depth. Next we'll cover:

1. **Health Checks Implementation**
2. **Readiness & Liveness Probes**
3. **Custom Health Indicators**
4. **Kubernetes Integration**
5. **Health Check Aggregation**

**Shall I continue with Health Checks & Readiness Probes?** 🚀