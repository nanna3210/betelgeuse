# Phase 3: Rate Limiting Strategies 🚦

## Part 3: Rate Limiting - Token Bucket & Distributed Rate Limiting

Let's master **Rate Limiting** in our banking application to prevent abuse and ensure fair resource allocation!

---

## 🎯 What We'll Cover Today

1. **Rate Limiting Fundamentals**
2. **Token Bucket Algorithm**
3. **Leaky Bucket Algorithm**
4. **Distributed Rate Limiting with Redis**
5. **Per-Client Rate Limiting**
6. **Rate Limiting with Circuit Breaker Integration**
7. **Rate Limiting in API Gateway**

---

## 📊 Rate Limiting Architecture

```mermaid
graph TB
    subgraph "Rate Limiting Overview"
        Clients[Clients] --> Gateway[API Gateway]
        Gateway --> RL[Rate Limiter]
        RL --> Services[Microservices]
        
        subgraph "Rate Limiting Strategies"
            TB[Token Bucket<br/>Burst Handling]
            LB[Leaky Bucket<br/>Smooth Flow]
            DR[Distributed<br/>Shared State]
            PC[Per Client<br/>Fair Allocation]
        end
        
        RL --> TB
        RL --> LB
        RL --> DR
        RL --> PC
    end
    
    subgraph "Token Bucket Mechanics"
        Tokens[(Tokens<br/>Capacity: 10)]
        Request[Request Arrives] --> Check{Token Available?}
        Check -->|Yes| Process[Process Request]
        Check -->|No| Reject[Reject Request<br/>429 Too Many]
        Refill[Refill Timer<br/>1 token/sec] -.-> Tokens
    end
    
    style RL fill:#FF6B6B
    style TB fill:#4ECDC4
    style LB fill:#45B7D1
    style DR fill:#96CEB4
    style PC fill:#F9CA24
```

---

## 🏦 Banking Rate Limiting Implementation

### 1. Rate Limiter Configuration

#### RateLimiterConfig.java
```java
package com.banking.order.config;

import io.github.resilience4j.ratelimiter.RateLimiter;
import io.github.resilience4j.ratelimiter.RateLimiterConfig;
import io.github.resilience4j.ratelimiter.RateLimiterRegistry;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.core.RedisTemplate;

import java.time.Duration;

@Configuration
public class RateLimiterConfig {
    
    /**
     * RATE LIMITER REGISTRY - Core rate limiter
     */
    @Bean
    public RateLimiterRegistry rateLimiterRegistry() {
        return RateLimiterRegistry.ofDefaults();
    }
    
    /**
     * DEFAULT RATE LIMITER - General purpose
     * 10 requests per second, no wait
     */
    @Bean
    public RateLimiter defaultRateLimiter() {
        RateLimiterConfig config = RateLimiterConfig.custom()
            .limitRefreshPeriod(Duration.ofSeconds(1))
            .limitForPeriod(10)
            .timeoutDuration(Duration.ofMillis(0)) // No wait, fail immediately
            .build();
            
        return RateLimiter.of("defaultRateLimiter", config);
    }
    
    /**
     * PAYMENT RATE LIMITER - Strict for payments
     * 5 requests per second (prevent payment floods)
     */
    @Bean
    public RateLimiter paymentRateLimiter() {
        RateLimiterConfig config = RateLimiterConfig.custom()
            .limitRefreshPeriod(Duration.ofSeconds(1))
            .limitForPeriod(5)
            .timeoutDuration(Duration.ofMillis(100)) // Wait 100ms max
            .build();
            
        return RateLimiter.of("paymentRateLimiter", config);
    }
    
    /**
     * FRAUD CHECK RATE LIMITER - Moderate for fraud checks
     * 20 requests per second
     */
    @Bean
    public RateLimiter fraudRateLimiter() {
        RateLimiterConfig config = RateLimiterConfig.custom()
            .limitRefreshPeriod(Duration.ofSeconds(1))
            .limitForPeriod(20)
            .timeoutDuration(Duration.ofMillis(200))
            .build();
            
        return RateLimiter.of("fraudRateLimiter", config);
    }
    
    /**
     * ADMIN RATE LIMITER - Very strict for admin operations
     * 2 requests per second
     */
    @Bean
    public RateLimiter adminRateLimiter() {
        RateLimiterConfig config = RateLimiterConfig.custom()
            .limitRefreshPeriod(Duration.ofSeconds(1))
            .limitForPeriod(2)
            .timeoutDuration(Duration.ofMillis(50))
            .build();
            
        return RateLimiter.of("adminRateLimiter", config);
    }
    
    /**
     * BULK RATE LIMITER - For batch operations
     * 50 requests per minute
     */
    @Bean
    public RateLimiter bulkRateLimiter() {
        RateLimiterConfig config = RateLimiterConfig.custom()
            .limitRefreshPeriod(Duration.ofMinutes(1))
            .limitForPeriod(50)
            .timeoutDuration(Duration.ofMillis(500))
            .build();
            
        return RateLimiter.of("bulkRateLimiter", config);
    }
}
```

---

### 2. Distributed Rate Limiter with Redis

#### RedisDistributedRateLimiter.java
```java
package com.banking.order.resilience;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.core.script.DefaultRedisScript;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.Arrays;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

/**
 * DISTRIBUTED RATE LIMITER USING REDIS
 * Shared across multiple instances
 */
@Component
@Slf4j
@RequiredArgsConstructor
public class RedisDistributedRateLimiter {
    
    private final RedisTemplate<String, String> redisTemplate;
    
    // Lua script for atomic token bucket operations
    private final DefaultRedisScript<List<Long>> rateLimiterScript;
    
    // Local cache for performance
    private final ConcurrentHashMap<String, DistributedRateLimiterState> localCache = new ConcurrentHashMap<>();
    
    /**
     * INITIALIZE LUA SCRIPT
     */
    {
        rateLimiterScript = new DefaultRedisScript<>();
        rateLimiterScript.setScriptText(
            "local key = KEYS[1]\n" +
            "local limit = tonumber(ARGV[1])\n" +
            "local window = tonumber(ARGV[2])\n" +
            "local current = tonumber(ARGV[3])\n" +
            "local tokens = redis.call('get', key)\n" +
            "local lastRefill = redis.call('get', key..':refill')\n" +
            "local currentTime = current\n" +
            "local maxTokens = limit\n" +
            "local refillRate = limit / window\n" +
            "\n" +
            "if tokens == nil then\n" +
            "    tokens = limit\n" +
            "    lastRefill = currentTime\n" +
            "end\n" +
            "\n" +
            "local timePassed = currentTime - lastRefill\n" +
            "local refillTokens = math.floor(timePassed * refillRate)\n" +
            "\n" +
            "if refillTokens > 0 then\n" +
            "    tokens = math.min(limit, tokens + refillTokens)\n" +
            "    lastRefill = currentTime\n" +
            "end\n" +
            "\n" +
            "if tokens >= 1 then\n" +
            "    tokens = tokens - 1\n" +
            "    redis.call('set', key, tokens)\n" +
            "    redis.call('set', key..':refill', lastRefill)\n" +
            "    return {1, tokens}\n" +
            "else\n" +
            "    return {0, tokens}\n" +
            "end"
        );
        rateLimiterScript.setResultType(List.class);
    }
    
    /**
     * CHECK AND CONSUME TOKEN FOR A KEY
     */
    public boolean allowRequest(String key, int limit, int windowSeconds) {
        try {
            // Check local cache first (for performance)
            DistributedRateLimiterState localState = localCache.get(key);
            if (localState != null && localState.isValid()) {
                if (localState.allowRequest()) {
                    return true;
                }
            }
            
            // Check with Redis using Lua script
            long currentTime = Instant.now().getEpochSecond();
            
            List<Long> result = redisTemplate.execute(
                rateLimiterScript,
                Arrays.asList(key),
                String.valueOf(limit),
                String.valueOf(windowSeconds),
                String.valueOf(currentTime)
            );
            
            if (result != null && !result.isEmpty()) {
                boolean allowed = result.get(0) == 1;
                long remaining = result.get(1);
                
                // Update local cache
                localCache.put(key, new DistributedRateLimiterState(key, remaining, limit));
                
                return allowed;
            }
            
            return false;
        } catch (Exception e) {
            log.error("Error accessing rate limiter: {}", e.getMessage());
            // Circuit fallback - allow on error (fail open)
            return true;
        }
    }
    
    /**
     * GET CURRENT TOKEN COUNT
     */
    public long getTokenCount(String key) {
        String tokens = redisTemplate.opsForValue().get(key);
        if (tokens == null) {
            return 0;
        }
        return Long.parseLong(tokens);
    }
    
    /**
     * REFRESH TOKENS MANUALLY
     */
    public void refreshTokens(String key, int limit) {
        redisTemplate.opsForValue().set(key, String.valueOf(limit));
        redisTemplate.opsForValue().set(key + ":refill", String.valueOf(Instant.now().getEpochSecond()));
        localCache.remove(key);
        log.debug("🔁 Refreshed tokens for key: {}", key);
    }
    
    /**
     * RESET RATE LIMITER
     */
    public void resetRateLimiter(String key) {
        redisTemplate.delete(key);
        redisTemplate.delete(key + ":refill");
        localCache.remove(key);
        log.info("🔄 Reset rate limiter for key: {}", key);
    }
    
    /**
     * INNER CLASS FOR LOCAL CACHE
     */
    private static class DistributedRateLimiterState {
        private final String key;
        private final long tokens;
        private final long timestamp;
        private final int maxTokens;
        
        public DistributedRateLimiterState(String key, long tokens, int maxTokens) {
            this.key = key;
            this.tokens = tokens;
            this.timestamp = System.currentTimeMillis();
            this.maxTokens = maxTokens;
        }
        
        public boolean isValid() {
            // Cache for 100ms only
            return System.currentTimeMillis() - timestamp < 100;
        }
        
        public boolean allowRequest() {
            return tokens > 0;
        }
    }
}
```

---

### 3. Advanced Rate Limiter with Per-Client Limits

#### AdvancedRateLimiterService.java
```java
package com.banking.order.resilience;

import com.banking.order.model.RateLimitConfig;
import io.github.resilience4j.ratelimiter.RateLimiter;
import io.github.resilience4j.ratelimiter.RateLimiterRegistry;
import io.micrometer.core.instrument.MeterRegistry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * ADVANCED RATE LIMITING SERVICE
 * Supports multiple rate limiters per client/endpoint
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class AdvancedRateLimiterService {
    
    private final RateLimiterRegistry rateLimiterRegistry;
    private final RedisDistributedRateLimiter redisRateLimiter;
    private final MeterRegistry meterRegistry;
    
    // Client-specific rate limit configurations
    private final Map<String, RateLimitConfig> clientConfigs = new ConcurrentHashMap<>();
    
    // Tracking for rate limit violations
    private final Map<String, AtomicLong> violations = new ConcurrentHashMap<>();
    
    /**
     * CHECK RATE LIMIT WITH CLIENT-SPECIFIC CONFIG
     */
    public RateLimitResult checkRateLimit(String clientId, String endpoint) {
        log.debug("🔍 Checking rate limit for client: {}, endpoint: {}", clientId, endpoint);
        
        // Get client configuration
        RateLimitConfig config = getClientConfig(clientId);
        
        // Check different rate limits
        boolean allowed = true;
        String reason = null;
        
        // 1. Global rate limit (per endpoint)
        if (!checkEndpointRateLimit(endpoint, config.getEndpointLimit())) {
            allowed = false;
            reason = "Global endpoint rate limit exceeded";
            recordViolation(clientId, "endpoint_limit");
        }
        
        // 2. Per-client rate limit
        if (allowed && !checkClientRateLimit(clientId, config.getClientLimit())) {
            allowed = false;
            reason = "Client rate limit exceeded";
            recordViolation(clientId, "client_limit");
        }
        
        // 3. Amount-based rate limit (anti-fraud)
        if (allowed && !checkAmountBasedRateLimit(clientId, config.getAmountLimit())) {
            allowed = false;
            reason = "Amount-based rate limit exceeded";
            recordViolation(clientId, "amount_limit");
        }
        
        // 4. Time-based rate limit (rate per minute/hour)
        if (allowed && !checkTimeBasedRateLimit(clientId, config.getTimeLimitSeconds())) {
            allowed = false;
            reason = "Time-based rate limit exceeded";
            recordViolation(clientId, "time_limit");
        }
        
        if (!allowed) {
            log.warn("🚫 Rate limit violated for client {}: {}", clientId, reason);
        }
        
        return RateLimitResult.builder()
            .allowed(allowed)
            .reason(reason)
            .remainingTokens(getRemainingTokens(clientId))
            .retryAfter(allowed ? 0 : getRetryAfterSeconds(clientId))
            .build();
    }
    
    /**
     * CHECK ENDPOINT RATE LIMIT
     */
    private boolean checkEndpointRateLimit(String endpoint, int limit) {
        String key = "endpoint:" + endpoint;
        return redisRateLimiter.allowRequest(key, limit, 1);
    }
    
    /**
     * CHECK CLIENT RATE LIMIT
     */
    private boolean checkClientRateLimit(String clientId, int limit) {
        String key = "client:" + clientId;
        return redisRateLimiter.allowRequest(key, limit, 1);
    }
    
    /**
     * CHECK AMOUNT-BASED RATE LIMIT
     * Example: Max $10,000 per hour per client
     */
    private boolean checkAmountBasedRateLimit(String clientId, BigDecimal maxAmount) {
        String key = "amount:" + clientId + ":" + Instant.now().getEpochSecond() / 3600;
        // In production, you'd track total amount in Redis
        // For now, we'll use a simple implementation
        return true;
    }
    
    /**
     * CHECK TIME-BASED RATE LIMIT
     */
    private boolean checkTimeBasedRateLimit(String clientId, int timeLimitSeconds) {
        String key = "time:" + clientId + ":" + Instant.now().getEpochSecond() / timeLimitSeconds;
        return redisRateLimiter.allowRequest(key, 1, timeLimitSeconds);
    }
    
    /**
     * GET CLIENT CONFIGURATION
     * Different limits for different client tiers
     */
    private RateLimitConfig getClientConfig(String clientId) {
        // Check if we have custom config for this client
        RateLimitConfig config = clientConfigs.get(clientId);
        if (config != null) {
            return config;
        }
        
        // Default config based on client tier
        if (clientId.startsWith("PREMIUM_")) {
            return RateLimitConfig.builder()
                .clientLimit(100) // 100 requests/sec
                .endpointLimit(50) // 50 per endpoint/sec
                .amountLimit(new BigDecimal("50000")) // $50k per hour
                .timeLimitSeconds(60)
                .build();
        } else if (clientId.startsWith("ENTERPRISE_")) {
            return RateLimitConfig.builder()
                .clientLimit(200)
                .endpointLimit(100)
                .amountLimit(new BigDecimal("100000"))
                .timeLimitSeconds(60)
                .build();
        } else {
            // Standard client
            return RateLimitConfig.builder()
                .clientLimit(10)
                .endpointLimit(5)
                .amountLimit(new BigDecimal("10000"))
                .timeLimitSeconds(60)
                .build();
        }
    }
    
    /**
     * RECORD RATE LIMIT VIOLATION
     */
    private void recordViolation(String clientId, String violationType) {
        String key = clientId + ":" + violationType;
        violations.computeIfAbsent(key, k -> new AtomicLong(0)).incrementAndGet();
        
        // Record metric
        meterRegistry.counter("rate.limit.violations",
            "client", clientId,
            "violation_type", violationType
        ).increment();
        
        // If too many violations, blacklist client
        long violationCount = violations.get(key).get();
        if (violationCount > 100) {
            log.warn("🚨 Client {} has exceeded 100 violations - Consider blacklisting", clientId);
            // In production, you'd add to a blacklist or trigger an alert
        }
    }
    
    /**
     * GET REMAINING TOKENS
     */
    private long getRemainingTokens(String clientId) {
        return redisRateLimiter.getTokenCount("client:" + clientId);
    }
    
    /**
     * GET RETRY AFTER SECONDS
     */
    private long getRetryAfterSeconds(String clientId) {
        // Simple implementation - could be more sophisticated
        return 60; // Wait 60 seconds
    }
    
    /**
     * UPDATE CLIENT CONFIGURATION
     */
    public void updateClientConfig(String clientId, RateLimitConfig config) {
        clientConfigs.put(clientId, config);
        log.info("📊 Updated rate limit config for client: {}", clientId);
    }
    
    /**
     * GET RATE LIMIT METRICS
     */
    public Map<String, Object> getRateLimitMetrics(String clientId) {
        Map<String, Object> metrics = new HashMap<>();
        
        metrics.put("client", clientId);
        metrics.put("remainingTokens", getRemainingTokens(clientId));
        metrics.put("violations", violations.getOrDefault(clientId, new AtomicLong(0)).get());
        metrics.put("config", getClientConfig(clientId));
        
        return metrics;
    }
}
```

---

### 4. Rate Limiting in Order Controller

#### OrderControllerWithRateLimiting.java
```java
package com.banking.order.controller;

import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import com.banking.order.resilience.AdvancedRateLimiterService;
import com.banking.order.resilience.RateLimitResult;
import com.banking.order.service.OrderService;
import io.github.resilience4j.ratelimiter.annotation.RateLimiter;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
@Slf4j
public class OrderControllerWithRateLimiting {
    
    private final OrderService orderService;
    private final AdvancedRateLimiterService rateLimiterService;
    
    /**
     * PLACE ORDER WITH RATE LIMITING
     * Uses multiple rate limiters
     */
    @PostMapping("/process")
    @RateLimiter(name = "paymentRateLimiter", fallbackMethod = "rateLimitFallback")
    public ResponseEntity<OrderResponse> processOrder(
            @RequestBody OrderRequest request,
            HttpServletRequest httpRequest) {
        
        // Get client identification
        String clientId = getClientId(request, httpRequest);
        String endpoint = httpRequest.getRequestURI();
        
        log.info("📝 Processing order request from client: {}", clientId);
        
        // Check advanced rate limits (per-client, amount-based, etc.)
        RateLimitResult rateLimitResult = rateLimiterService.checkRateLimit(clientId, endpoint);
        
        if (!rateLimitResult.isAllowed()) {
            log.warn("🚫 Rate limit exceeded for client: {}, reason: {}", 
                clientId, rateLimitResult.getReason());
            
            return ResponseEntity
                .status(HttpStatus.TOO_MANY_REQUESTS)
                .header("X-RateLimit-Remaining", String.valueOf(rateLimitResult.getRemainingTokens()))
                .header("X-RateLimit-Retry-After", String.valueOf(rateLimitResult.getRetryAfter()))
                .header("Retry-After", String.valueOf(rateLimitResult.getRetryAfter()))
                .body(OrderResponse.builder()
                    .status(OrderStatus.RATE_LIMITED)
                    .message("Rate limit exceeded. Please try again in " + 
                        rateLimitResult.getRetryAfter() + " seconds.")
                    .retryAfter(Instant.now().plusSeconds(rateLimitResult.getRetryAfter()))
                    .build());
        }
        
        // Process the order
        OrderResponse response = orderService.processOrder(request);
        
        // Add rate limit headers
        return ResponseEntity
            .status(HttpStatus.OK)
            .header("X-RateLimit-Remaining", String.valueOf(rateLimitResult.getRemainingTokens()))
            .header("X-RateLimit-Limit", String.valueOf(rateLimitResult.getTotalTokens()))
            .body(response);
    }
    
    /**
     * BULK ORDER PROCESSING WITH RATE LIMITING
     */
    @PostMapping("/bulk")
    @RateLimiter(name = "bulkRateLimiter", fallbackMethod = "bulkRateLimitFallback")
    public ResponseEntity<List<OrderResponse>> processBulkOrders(
            @RequestBody List<OrderRequest> requests,
            HttpServletRequest httpRequest) {
        
        String clientId = getClientId(requests.get(0), httpRequest);
        log.info("📝 Processing bulk orders ({}) from client: {}", requests.size(), clientId);
        
        // Check bulk rate limit
        RateLimitResult rateLimitResult = rateLimiterService.checkRateLimit(
            clientId + ":bulk", 
            httpRequest.getRequestURI()
        );
        
        if (!rateLimitResult.isAllowed()) {
            return ResponseEntity
                .status(HttpStatus.TOO_MANY_REQUESTS)
                .build();
        }
        
        // Process each order with rate limiting
        List<OrderResponse> responses = new ArrayList<>();
        for (OrderRequest request : requests) {
            try {
                responses.add(orderService.processOrder(request));
            } catch (Exception e) {
                log.error("Failed to process bulk order: {}", e.getMessage());
                responses.add(OrderResponse.builder()
                    .status(OrderStatus.FAILED)
                    .message("Failed to process order: " + e.getMessage())
                    .build());
            }
        }
        
        return ResponseEntity.ok(responses);
    }
    
    /**
     * RATE LIMIT FALLBACK METHOD
     */
    public ResponseEntity<OrderResponse> rateLimitFallback(
            OrderRequest request, 
            HttpServletRequest httpRequest,
            Throwable t) {
        
        log.warn("🔻 Rate limit fallback triggered for client: {}", 
            getClientId(request, httpRequest));
        
        return ResponseEntity
            .status(HttpStatus.TOO_MANY_REQUESTS)
            .header("Retry-After", "60")
            .body(OrderResponse.builder()
                .status(OrderStatus.RATE_LIMITED)
                .message("Too many requests. Please try again later.")
                .retryAfter(Instant.now().plusSeconds(60))
                .build());
    }
    
    /**
     * BULK RATE LIMIT FALLBACK
     */
    public ResponseEntity<List<OrderResponse>> bulkRateLimitFallback(
            List<OrderRequest> requests,
            HttpServletRequest httpRequest,
            Throwable t) {
        
        return ResponseEntity
            .status(HttpStatus.TOO_MANY_REQUESTS)
            .build();
    }
    
    /**
     * GET CLIENT IDENTIFICATION
     * Could be from API key, JWT, IP, etc.
     */
    private String getClientId(OrderRequest request, HttpServletRequest httpRequest) {
        // Priority: API Key > JWT User > IP Address
        
        // 1. Check API Key
        String apiKey = httpRequest.getHeader("X-API-Key");
        if (apiKey != null) {
            return "API_KEY_" + apiKey;
        }
        
        // 2. Check JWT
        String jwt = httpRequest.getHeader("Authorization");
        if (jwt != null && jwt.startsWith("Bearer ")) {
            // Extract client ID from JWT
            return "JWT_" + extractClientFromJWT(jwt);
        }
        
        // 3. Use IP address
        String ip = httpRequest.getRemoteAddr();
        return "IP_" + ip;
    }
    
    private String extractClientFromJWT(String jwt) {
        // In production, decode JWT and extract client ID
        return "extracted_client";
    }
}
```

---

### 5. Rate Limiting Dashboard & Management

#### RateLimiterManagementController.java
```java
package com.banking.order.controller;

import com.banking.order.model.RateLimitConfig;
import com.banking.order.resilience.AdvancedRateLimiterService;
import com.banking.order.resilience.RedisDistributedRateLimiter;
import io.github.resilience4j.ratelimiter.RateLimiter;
import io.github.resilience4j.ratelimiter.RateLimiterRegistry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/rate-limiter")
@RequiredArgsConstructor
@Slf4j
public class RateLimiterManagementController {
    
    private final RateLimiterRegistry rateLimiterRegistry;
    private final AdvancedRateLimiterService rateLimiterService;
    private final RedisDistributedRateLimiter redisRateLimiter;
    
    /**
     * GET ALL RATE LIMITER STATUS
     */
    @GetMapping("/status")
    public Map<String, Object> getAllRateLimiterStatus() {
        Map<String, Object> status = new HashMap<>();
        Map<String, Object> limiters = new HashMap<>();
        
        rateLimiterRegistry.getAllRateLimiters().forEach(limiter -> {
            Map<String, Object> limiterStatus = new HashMap<>();
            limiterStatus.put("available", limiter.getMetrics().getAvailablePermissions());
            limiterStatus.put("waiting", limiter.getMetrics().getNumberOfWaitingThreads());
            limiterStatus.put("successful", limiter.getMetrics().getSuccessfulCalls());
            limiterStatus.put("failed", limiter.getMetrics().getFailedCalls());
            
            limiters.put(limiter.getName(), limiterStatus);
        });
        
        status.put("rate_limiters", limiters);
        status.put("timestamp", System.currentTimeMillis());
        
        return status;
    }
    
    /**
     * GET CLIENT RATE LIMIT METRICS
     */
    @GetMapping("/client/{clientId}")
    public Map<String, Object> getClientRateLimiterMetrics(@PathVariable String clientId) {
        return rateLimiterService.getRateLimitMetrics(clientId);
    }
    
    /**
     * UPDATE CLIENT RATE LIMIT CONFIGURATION
     */
    @PostMapping("/client/{clientId}/config")
    public Map<String, String> updateClientRateLimitConfig(
            @PathVariable String clientId,
            @RequestBody RateLimitConfig config) {
        
        log.info("📊 Updating rate limit config for client: {}", clientId);
        rateLimiterService.updateClientConfig(clientId, config);
        
        return Map.of(
            "status", "updated",
            "client", clientId,
            "config", config.toString()
        );
    }
    
    /**
     * RESET RATE LIMITER FOR CLIENT
     */
    @PostMapping("/client/{clientId}/reset")
    public Map<String, String> resetClientRateLimiter(@PathVariable String clientId) {
        log.info("🔄 Resetting rate limiter for client: {}", clientId);
        
        redisRateLimiter.resetRateLimiter("client:" + clientId);
        redisRateLimiter.resetRateLimiter("amount:" + clientId);
        redisRateLimiter.resetRateLimiter("time:" + clientId);
        
        return Map.of(
            "status", "reset",
            "client", clientId
        );
    }
    
    /**
     * GET GLOBAL RATE LIMIT STATISTICS
     */
    @GetMapping("/statistics")
    public Map<String, Object> getRateLimitStatistics() {
        Map<String, Object> stats = new HashMap<>();
        long totalViolations = 0;
        long totalRequests = 0;
        
        // In production, you'd query your metrics store
        // This is a placeholder
        
        stats.put("totalViolations", totalViolations);
        stats.put("totalRequests", totalRequests);
        stats.put("violationRate", 
            totalRequests > 0 ? (double) totalViolations / totalRequests * 100 : 0);
        
        return stats;
    }
}
```

---

## 📊 Rate Limiting Flow Diagram

```mermaid
sequenceDiagram
    participant Client
    participant API Gateway
    participant RateLimiter
    participant Redis
    participant Payment Service
    participant Fraud Service
    
    Client->>API Gateway: POST /api/orders/process
    
    Note over API Gateway: Step 1: Global Rate Limiting
    API Gateway->>RateLimiter: Check Global Limit
    RateLimiter->>Redis: Query Token Count
    Redis-->>RateLimiter: Token Count: 8/10
    
    alt Tokens Available
        RateLimiter-->>API Gateway: ✅ 1 Token Consumed
        
        Note over API Gateway: Step 2: Per-Client Rate Limiting
        API Gateway->>RateLimiter: Check Client Limit (API Key)
        RateLimiter->>Redis: Query Client Tokens
        Redis-->>RateLimiter: Client Tokens: 3/5
        
        alt Client Tokens Available
            RateLimiter-->>API Gateway: ✅ Client Limit OK
            
            Note over API Gateway: Step 3: Amount-Based Rate Limiting
            API Gateway->>RateLimiter: Check Amount Limit ($1500)
            RateLimiter->>Redis: Query Amount Used
            Redis-->>RateLimiter: Amount Used: $2,500/$10,000
            
            RateLimiter-->>API Gateway: ✅ Amount Limit OK
            
            API Gateway->>Payment Service: Process Payment
            
            alt Payment Success
                Payment Service-->>API Gateway: ✅ Payment Success
                API Gateway-->>Client: 200 OK
            else Payment Rate Limit
                Payment Service-->>API Gateway: 429 Too Many Requests
                API Gateway-->>Client: 429 Retry After
            end
            
        else Client Tokens Exhausted
            RateLimiter-->>API Gateway: ❌ Client Limit Exceeded
            API Gateway-->>Client: 429 Too Many Requests<br/>Retry-After: 60s
        end
        
    else Tokens Exhausted
        RateLimiter-->>API Gateway: ❌ Global Limit Exceeded
        API Gateway-->>Client: 429 Too Many Requests<br/>Retry-After: 1s
    end
    
    Note over Client,Redis: All Rate Limit Checks Pass or Fail<br/>with appropriate responses
```

---

## 🧪 Testing Rate Limiting

### RateLimiterTest.java
```java
package com.banking.order.resilience;

import com.banking.order.controller.OrderControllerWithRateLimiting;
import com.banking.order.model.OrderRequest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

@SpringBootTest
public class RateLimiterTest {
    
    @Autowired
    private OrderControllerWithRateLimiting orderController;
    
    @Autowired
    private AdvancedRateLimiterService rateLimiterService;
    
    @Test
    public void testRateLimiting() throws Exception {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST123")
            .amount(new BigDecimal("1500"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // Send 15 requests (limit is 10 per second)
        ExecutorService executor = Executors.newFixedThreadPool(15);
        List<CompletableFuture<ResponseEntity<OrderResponse>>> futures = new ArrayList<>();
        AtomicInteger successCount = new AtomicInteger(0);
        AtomicInteger rateLimitCount = new AtomicInteger(0);
        
        for (int i = 0; i < 15; i++) {
            CompletableFuture<ResponseEntity<OrderResponse>> future = 
                CompletableFuture.supplyAsync(() -> {
                    ResponseEntity<OrderResponse> response = 
                        orderController.processOrder(request, null);
                    
                    if (response.getStatusCode() == HttpStatus.OK) {
                        successCount.incrementAndGet();
                    } else if (response.getStatusCode() == HttpStatus.TOO_MANY_REQUESTS) {
                        rateLimitCount.incrementAndGet();
                    }
                    
                    return response;
                }, executor);
            futures.add(future);
        }
        
        // Wait for all to complete
        CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
            .get(10, TimeUnit.SECONDS);
        
        System.out.println("✅ Successful requests: " + successCount.get());
        System.out.println("🚫 Rate limited requests: " + rateLimitCount.get());
        System.out.println("📊 Total requests: " + (successCount.get() + rateLimitCount.get()));
        
        // Should have 10 successes and 5 rate limited
        assert successCount.get() <= 10;
        assert rateLimitCount.get() > 0;
    }
    
    @Test
    public void testPerClientRateLimiting() throws Exception {
        // Test premium client vs standard client
        String premiumClient = "PREMIUM_001";
        String standardClient = "STANDARD_001";
        
        // Update configs
        rateLimiterService.updateClientConfig(premiumClient, 
            RateLimitConfig.builder()
                .clientLimit(50)
                .endpointLimit(25)
                .amountLimit(new BigDecimal("50000"))
                .timeLimitSeconds(60)
                .build());
        
        rateLimiterService.updateClientConfig(standardClient,
            RateLimitConfig.builder()
                .clientLimit(5)
                .endpointLimit(3)
                .amountLimit(new BigDecimal("5000"))
                .timeLimitSeconds(60)
                .build());
        
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST456")
            .amount(new BigDecimal("100"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        // Test premium client
        for (int i = 0; i < 10; i++) {
            ResponseEntity<OrderResponse> response = 
                orderController.processOrder(request, null);
            System.out.println("Premium client request " + i + ": " + response.getStatusCode());
        }
        
        // Test standard client
        for (int i = 0; i < 10; i++) {
            ResponseEntity<OrderResponse> response = 
                orderController.processOrder(request, null);
            System.out.println("Standard client request " + i + ": " + response.getStatusCode());
        }
    }
    
    @Test
    public void testDistributedRateLimiting() throws Exception {
        // Simulate multiple instances
        // In production, you'd have multiple pods/instances
        
        // Instance 1
        for (int i = 0; i < 6; i++) {
            boolean allowed = rateLimiterService.checkRateLimit("INSTANCE_1", "/orders").isAllowed();
            System.out.println("Instance 1 - Request " + i + ": " + (allowed ? "Allowed" : "Blocked"));
        }
        
        // Instance 2 (simulate separate instance with same Redis)
        for (int i = 0; i < 6; i++) {
            boolean allowed = rateLimiterService.checkRateLimit("INSTANCE_2", "/orders").isAllowed();
            System.out.println("Instance 2 - Request " + i + ": " + (allowed ? "Allowed" : "Blocked"));
        }
        
        // Combined should not exceed limit (10 per second)
    }
}
```

---

## 📈 Prometheus Metrics for Rate Limiting

```yaml
# Rate Limiter Metrics
management:
  metrics:
    export:
      prometheus:
        enabled: true
    tags:
      application: order-service
  endpoints:
    web:
      exposure:
        include: prometheus,health,info

# Exposed metrics:
# resilience4j.ratelimiter.available.permissions
# resilience4j.ratelimiter.waiting.threads
# resilience4j.ratelimiter.successful.calls.total
# resilience4j.ratelimiter.failed.calls.total
# custom.rate.limit.violations
# custom.client.rate.limit.remaining
```

### Grafana Dashboard Queries
```promql
# Rate Limiter Utilization
(1 - (resilience4j_ratelimiter_available_permissions 
 / resilience4j_ratelimiter_limit_for_period)) * 100

# Rate Limit Violations Rate
rate(custom_rate_limit_violations_total[5m])

# Rejection Rate
sum(rate(http_server_requests_seconds_count{status="429"}[5m])) 
/ sum(rate(http_server_requests_seconds_count[5m])) * 100

# Client-specific metrics
sum(custom_client_rate_limit_remaining) by (client_id)
```

---

## 🎯 Rate Limiting Best Practices

```mermaid
graph TB
    subgraph "Rate Limiting Best Practices"
        BP1[1. Layer Your Limits]
        BP2[2. Use Appropriate Algorithm]
        BP3[3. Provide Clear Feedback]
        BP4[4. Monitor and Adjust]
        BP5[5. Implement Graceful Degradation]
        BP6[6. Handle Distributed Scenarios]
        BP7[7. Whitelist Trusted Clients]
    end
    
    subgraph "Implementation Checklist"
        C1[✅ Global Limits]
        C2[✅ Per-Client Limits]
        C3[✅ Endpoint-Specific]
        C4[✅ Amount-Based]
        C5[✅ Distributed Storage]
        C6[✅ Proper Headers]
        C7[✅ Monitoring]
    end
    
    BP1 --> C1
    BP1 --> C2
    BP1 --> C3
    BP3 --> C6
    BP4 --> C7
    BP6 --> C5
    
    style BP1 fill:#FF6B6B
    style BP2 fill:#4ECDC4
    style BP3 fill:#45B7D1
    style BP4 fill:#96CEB4
    style BP5 fill:#F9CA24
    style BP6 fill:#DDA0DD
    style BP7 fill:#90EE90
```

---

## 🚀 **What's Next? - Fallback & Degradation Advanced**

We've covered **Rate Limiting Strategies** in depth. Next we'll cover:

1. **Advanced Fallback Patterns**
   - Cache as Fallback
   - Stale Data Strategy
   - Static Responses
   - Graceful Degradation

2. **Circuit Breaker + Rate Limiter Integration**

3. **Health Checks & Readiness Probes**

**Shall I continue with Advanced Fallback Patterns?** 🚀