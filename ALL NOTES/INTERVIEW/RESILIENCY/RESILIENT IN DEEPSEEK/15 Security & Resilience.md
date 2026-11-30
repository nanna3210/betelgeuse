---
notion_page_id: 3f5db6aa-17a8-81a4-a4c9-f4bb26972740
---
# Phase 6: Security & Resilience 🔐

## Part 2: Security Hardening, Rate Limiting & JWT Management

Let's implement comprehensive **Security & Resilience** measures for our banking application!

---

## 🎯 What We'll Cover Today

1. **Rate Limiting by Client**
2. **API Key Management & Rotation**
3. **JWT Validation & Timeouts**
4. **Security Headers**
5. **Input Validation & Sanitization**
6. **Security Monitoring & Alerting**

---

## 📊 Security Architecture

```mermaid
graph TB
    subgraph "Security Layers"
        Client[Client Request]
        
        subgraph "Edge Security"
            RateLimit[Rate Limiter<br/>Per Client/IP]
            APIKey[API Key Validation]
            JWT[JWT Validation]
        end
        
        subgraph "Application Security"
            Input[Input Validation]
            Sanitize[Data Sanitization]
            Audit[Audit Logging]
        end
        
        subgraph "Infrastructure Security"
            TLS[TLS/SSL]
            Secrets[Secret Management]
            Network[Network Policies]
        end
    end
    
    Client --> RateLimit
    RateLimit --> APIKey
    APIKey --> JWT
    JWT --> Input
    Input --> Sanitize
    Sanitize --> Audit
    
    style RateLimit fill:#FF6B6B
    style APIKey fill:#4ECDC4
    style JWT fill:#45B7D1
    style Input fill:#96CEB4
    style Sanitize fill:#F9CA24
```

---

## 🏦 Security Implementation

### 1. Advanced Rate Limiting by Client

#### ClientRateLimiter.java
```java
package com.banking.order.security;

import io.github.resilience4j.ratelimiter.RateLimiter;
import io.github.resilience4j.ratelimiter.RateLimiterConfig;
import io.github.resilience4j.ratelimiter.RateLimiterRegistry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * CLIENT RATE LIMITER
 * Per-client rate limiting with different limits for different client tiers
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class ClientRateLimiter {
    
    private final RedisTemplate<String, Object> redisTemplate;
    private final RateLimiterRegistry rateLimiterRegistry;
    
    // Client configurations
    private final ConcurrentHashMap<String, ClientConfig> clientConfigs = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, RateLimitStats> clientStats = new ConcurrentHashMap<>();
    
    public ClientRateLimiter() {
        // Initialize default client configurations
        clientConfigs.put("PREMIUM", ClientConfig.builder()
            .rateLimit(100)
            .timeWindow(1) // 1 second
            .burstLimit(150)
            .build());
        
        clientConfigs.put("ENTERPRISE", ClientConfig.builder()
            .rateLimit(200)
            .timeWindow(1)
            .burstLimit(300)
            .build());
        
        clientConfigs.put("STANDARD", ClientConfig.builder()
            .rateLimit(10)
            .timeWindow(1)
            .burstLimit(15)
            .build());
        
        clientConfigs.put("FREE", ClientConfig.builder()
            .rateLimit(5)
            .timeWindow(1)
            .burstLimit(7)
            .build());
    }
    
    /**
     * CHECK IF REQUEST IS ALLOWED
     */
    public RateLimitResult checkRateLimit(String clientId, String apiKey) {
        // Determine client tier
        String tier = getClientTier(clientId);
        ClientConfig config = clientConfigs.get(tier);
        
        if (config == null) {
            config = clientConfigs.get("STANDARD");
        }
        
        // Check Redis for distributed rate limiting
        String key = "ratelimit:" + clientId + ":" + apiKey;
        long currentTime = Instant.now().getEpochSecond();
        
        // Get current count from Redis
        Long count = redisTemplate.opsForValue().increment(key);
        if (count == 1) {
            // First request, set TTL
            redisTemplate.expire(key, Duration.ofSeconds(config.getTimeWindow()));
        }
        
        // Check if limit exceeded
        if (count > config.getRateLimit()) {
            // Check burst limit
            if (count > config.getBurstLimit()) {
                log.warn("🚫 Rate limit exceeded for client {}: {}/{} (burst limit: {})", 
                    clientId, count, config.getRateLimit(), config.getBurstLimit());
                
                // Record violation
                recordViolation(clientId);
                
                return RateLimitResult.builder()
                    .allowed(false)
                    .limit(config.getRateLimit())
                    .remaining(0)
                    .retryAfter(config.getTimeWindow())
                    .reason("Rate limit exceeded")
                    .build();
            }
            
            // Within burst limit but over normal limit - allow but warn
            log.warn("⚠️ Rate limit warning for client {}: {}/{}", 
                clientId, count, config.getRateLimit());
        }
        
        // Update stats
        updateClientStats(clientId, true);
        
        return RateLimitResult.builder()
            .allowed(true)
            .limit(config.getRateLimit())
            .remaining(Math.max(0, config.getRateLimit() - count))
            .build();
    }
    
    /**
     * GET CLIENT TIER
     */
    private String getClientTier(String clientId) {
        if (clientId.startsWith("PREMIUM_")) {
            return "PREMIUM";
        } else if (clientId.startsWith("ENTERPRISE_")) {
            return "ENTERPRISE";
        } else if (clientId.startsWith("FREE_")) {
            return "FREE";
        }
        return "STANDARD";
    }
    
    /**
     * RECORD VIOLATION
     */
    private void recordViolation(String clientId) {
        clientStats.computeIfAbsent(clientId, k -> new RateLimitStats())
            .incrementViolations();
        
        // Check if client should be blocked
        RateLimitStats stats = clientStats.get(clientId);
        if (stats.getViolations() > 100) {
            // Block client
            blockClient(clientId);
        }
    }
    
    /**
     * BLOCK CLIENT
     */
    private void blockClient(String clientId) {
        log.warn("🚨 Blocking client: {}", clientId);
        redisTemplate.opsForValue().set("blocked:" + clientId, "true", Duration.ofHours(24));
    }
    
    /**
     * UPDATE CLIENT STATS
     */
    private void updateClientStats(String clientId, boolean allowed) {
        clientStats.computeIfAbsent(clientId, k -> new RateLimitStats())
            .incrementRequests(allowed);
    }
    
    /**
     * GET CLIENT STATISTICS
     */
    public Map<String, Object> getClientStats(String clientId) {
        RateLimitStats stats = clientStats.get(clientId);
        if (stats == null) {
            return Map.of("clientId", clientId, "requests", 0);
        }
        
        Map<String, Object> result = new HashMap<>();
        result.put("clientId", clientId);
        result.put("totalRequests", stats.getTotalRequests());
        result.put("allowedRequests", stats.getAllowedRequests());
        result.put("blockedRequests", stats.getBlockedRequests());
        result.put("violations", stats.getViolations());
        result.put("isBlocked", isClientBlocked(clientId));
        return result;
    }
    
    private boolean isClientBlocked(String clientId) {
        return "true".equals(redisTemplate.opsForValue().get("blocked:" + clientId));
    }
}
```

### 2. API Key Management

#### ApiKeyManager.java
```java
package com.banking.order.security;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/**
 * API KEY MANAGER
 * Manages API keys with rotation and validation
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class ApiKeyManager {
    
    private final RedisTemplate<String, Object> redisTemplate;
    private final BCryptPasswordEncoder passwordEncoder;
    
    private final ConcurrentHashMap<String, ApiKeyInfo> apiKeys = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, ApiKeyAudit> auditLog = new ConcurrentHashMap<>();
    
    /**
     * GENERATE API KEY
     */
    public ApiKeyResponse generateApiKey(String clientId, String tier, Duration validity) {
        String apiKey = generateSecureKey();
        String hashedKey = passwordEncoder.encode(apiKey);
        
        ApiKeyInfo keyInfo = ApiKeyInfo.builder()
            .clientId(clientId)
            .tier(tier)
            .apiKey(hashedKey)
            .createdAt(Instant.now())
            .expiresAt(Instant.now().plus(validity))
            .lastUsed(null)
            .isActive(true)
            .build();
        
        // Store in Redis
        String key = "apikey:" + clientId + ":" + apiKey;
        redisTemplate.opsForValue().set(key, keyInfo, validity);
        
        // Store in memory cache
        apiKeys.put(clientId + ":" + apiKey, keyInfo);
        
        log.info("🔑 Generated API key for client: {}", clientId);
        
        return ApiKeyResponse.builder()
            .apiKey(apiKey)
            .clientId(clientId)
            .tier(tier)
            .validity(validity)
            .build();
    }
    
    /**
     * VALIDATE API KEY
     */
    public ValidationResult validateApiKey(String apiKey, String clientId) {
        String key = "apikey:" + clientId + ":" + apiKey;
        
        // Check Redis
        ApiKeyInfo keyInfo = (ApiKeyInfo) redisTemplate.opsForValue().get(key);
        
        if (keyInfo == null) {
            // Check memory cache
            keyInfo = apiKeys.get(clientId + ":" + apiKey);
        }
        
        if (keyInfo == null) {
            log.warn("❌ API key not found for client: {}", clientId);
            auditLog.put(clientId + ":" + Instant.now(), ApiKeyAudit.builder()
                .clientId(clientId)
                .action("VALIDATION_FAILED")
                .reason("KEY_NOT_FOUND")
                .timestamp(Instant.now())
                .build());
            return ValidationResult.failure("API key not found");
        }
        
        // Check if expired
        if (keyInfo.getExpiresAt().isBefore(Instant.now())) {
            log.warn("❌ API key expired for client: {}", clientId);
            auditLog.put(clientId + ":" + Instant.now(), ApiKeyAudit.builder()
                .clientId(clientId)
                .action("VALIDATION_FAILED")
                .reason("KEY_EXPIRED")
                .timestamp(Instant.now())
                .build());
            return ValidationResult.failure("API key has expired");
        }
        
        // Check if active
        if (!keyInfo.isActive()) {
            log.warn("❌ API key inactive for client: {}", clientId);
            return ValidationResult.failure("API key is inactive");
        }
        
        // Update last used
        keyInfo.setLastUsed(Instant.now());
        redisTemplate.opsForValue().set(key, keyInfo);
        
        // Audit successful validation
        auditLog.put(clientId + ":" + Instant.now(), ApiKeyAudit.builder()
            .clientId(clientId)
            .action("VALIDATION_SUCCESS")
            .timestamp(Instant.now())
            .build());
        
        return ValidationResult.success(keyInfo);
    }
    
    /**
     * ROTATE API KEY
     */
    public ApiKeyResponse rotateApiKey(String clientId, String oldApiKey, Duration validity) {
        log.info("🔄 Rotating API key for client: {}", clientId);
        
        // Validate old key
        ValidationResult validation = validateApiKey(oldApiKey, clientId);
        if (!validation.isValid()) {
            throw new SecurityException("Invalid old API key");
        }
        
        // Deactivate old key
        deactivateApiKey(clientId, oldApiKey);
        
        // Generate new key
        ApiKeyResponse newKey = generateApiKey(clientId, validation.getKeyInfo().getTier(), validity);
        
        auditLog.put(clientId + ":" + Instant.now(), ApiKeyAudit.builder()
            .clientId(clientId)
            .action("KEY_ROTATED")
            .reason("Manual rotation")
            .timestamp(Instant.now())
            .build());
        
        return newKey;
    }
    
    /**
     * DEACTIVATE API KEY
     */
    public void deactivateApiKey(String clientId, String apiKey) {
        String key = "apikey:" + clientId + ":" + apiKey;
        ApiKeyInfo keyInfo = (ApiKeyInfo) redisTemplate.opsForValue().get(key);
        
        if (keyInfo != null) {
            keyInfo.setActive(false);
            redisTemplate.opsForValue().set(key, keyInfo);
        }
        
        apiKeys.remove(clientId + ":" + apiKey);
        
        log.info("🔒 API key deactivated for client: {}", clientId);
    }
    
    /**
     * SCHEDULED API KEY CLEANUP
     * Runs every hour
     */
    @Scheduled(fixedDelay = 3600000)
    public void cleanupExpiredKeys() {
        log.info("🧹 Cleaning up expired API keys");
        
        // Implementation to cleanup expired keys
        // This would scan Redis and remove expired keys
    }
    
    private String generateSecureKey() {
        return "bk_" + UUID.randomUUID().toString().replace("-", "");
    }
    
    /**
     * GET API KEY AUDIT LOG
     */
    public List<ApiKeyAudit> getAuditLog(String clientId) {
        return auditLog.entrySet().stream()
            .filter(entry -> entry.getKey().startsWith(clientId))
            .map(Map.Entry::getValue)
            .sorted(Comparator.comparing(ApiKeyAudit::getTimestamp).reversed())
            .limit(100)
            .collect(Collectors.toList());
    }
}
```

### 3. JWT Security Service

#### JwtSecurityService.java
```java
package com.banking.order.security;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * JWT SECURITY SERVICE
 * Manages JWT tokens with advanced security features
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class JwtSecurityService {
    
    private final SecretKey secretKey = Keys.secretKeyFor(SignatureAlgorithm.HS512);
    
    // Token blacklist for logout/invalidation
    private final ConcurrentHashMap<String, TokenBlacklist> blacklist = new ConcurrentHashMap<>();
    
    // Token tracking for monitoring
    private final ConcurrentHashMap<String, TokenInfo> tokenInfo = new ConcurrentHashMap<>();
    
    /**
     * GENERATE JWT TOKEN
     */
    public String generateToken(String userId, String clientId, Map<String, Object> claims) {
        Instant now = Instant.now();
        Instant expiry = now.plus(Duration.ofHours(24)); // 24 hours
        
        String token = Jwts.builder()
            .setSubject(userId)
            .setIssuer("banking-app")
            .setIssuedAt(Date.from(now))
            .setExpiration(Date.from(expiry))
            .claim("clientId", clientId)
            .claim("roles", claims.getOrDefault("roles", "USER"))
            .claim("scope", claims.getOrDefault("scope", "READ_WRITE"))
            .signWith(secretKey)
            .compact();
        
        // Track token
        tokenInfo.put(token, TokenInfo.builder()
            .userId(userId)
            .clientId(clientId)
            .createdAt(now)
            .expiresAt(expiry)
            .lastUsed(now)
            .build());
        
        log.info("🔑 Generated JWT for user: {}, client: {}", userId, clientId);
        return token;
    }
    
    /**
     * VALIDATE JWT TOKEN
     */
    public JwtValidationResult validateToken(String token) {
        try {
            // Check blacklist
            if (isTokenBlacklisted(token)) {
                log.warn("❌ Token is blacklisted");
                return JwtValidationResult.failure("Token has been revoked");
            }
            
            // Parse and validate
            Claims claims = Jwts.parserBuilder()
                .setSigningKey(secretKey)
                .build()
                .parseClaimsJws(token)
                .getBody();
            
            // Check expiration
            if (claims.getExpiration().before(new Date())) {
                log.warn("❌ Token has expired");
                blacklistToken(token, "EXPIRED");
                return JwtValidationResult.failure("Token has expired");
            }
            
            // Update last used
            updateTokenUsage(token);
            
            // Build result
            return JwtValidationResult.success(claims);
            
        } catch (ExpiredJwtException e) {
            log.warn("❌ Expired JWT: {}", e.getMessage());
            blacklistToken(token, "EXPIRED");
            return JwtValidationResult.failure("Token expired");
            
        } catch (MalformedJwtException e) {
            log.warn("❌ Malformed JWT: {}", e.getMessage());
            return JwtValidationResult.failure("Invalid token format");
            
        } catch (SignatureException e) {
            log.warn("❌ Invalid JWT signature: {}", e.getMessage());
            return JwtValidationResult.failure("Invalid token signature");
            
        } catch (Exception e) {
            log.error("❌ JWT validation error: {}", e.getMessage());
            return JwtValidationResult.failure("Token validation failed");
        }
    }
    
    /**
     * BLACKLIST TOKEN
     */
    public void blacklistToken(String token, String reason) {
        blacklist.put(token, TokenBlacklist.builder()
            .token(token)
            .reason(reason)
            .timestamp(Instant.now())
            .duration(Duration.ofHours(24))
            .build());
        
        log.info("🔒 Token blacklisted: {}", reason);
    }
    
    /**
     * CHECK IF TOKEN IS BLACKLISTED
     */
    private boolean isTokenBlacklisted(String token) {
        TokenBlacklist entry = blacklist.get(token);
        if (entry == null) {
            return false;
        }
        
        // Check if blacklist entry has expired
        if (entry.getTimestamp().plus(entry.getDuration()).isBefore(Instant.now())) {
            blacklist.remove(token);
            return false;
        }
        
        return true;
    }
    
    /**
     * UPDATE TOKEN USAGE
     */
    private void updateTokenUsage(String token) {
        TokenInfo info = tokenInfo.get(token);
        if (info != null) {
            info.setLastUsed(Instant.now());
            info.setUsageCount(info.getUsageCount() + 1);
            
            // Check if token is being abused
            if (info.getUsageCount() > 1000) {
                log.warn("⚠️ Token {} used {} times - possible abuse", 
                    token.substring(0, 10), info.getUsageCount());
                blacklistToken(token, "ABUSE");
                tokenInfo.remove(token);
            }
        }
    }
    
    /**
     * REFRESH JWT TOKEN
     */
    public String refreshToken(String oldToken, Map<String, Object> claims) {
        // Validate old token
        JwtValidationResult validation = validateToken(oldToken);
        if (!validation.isValid()) {
            throw new SecurityException("Invalid token for refresh");
        }
        
        // Blacklist old token
        blacklistToken(oldToken, "REFRESHED");
        
        // Generate new token
        String userId = validation.getClaims().getSubject();
        String clientId = validation.getClaims().get("clientId", String.class);
        
        return generateToken(userId, clientId, claims);
    }
    
    /**
     * GET TOKEN STATISTICS
     */
    public Map<String, Object> getTokenStatistics() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("activeTokens", tokenInfo.size());
        stats.put("blacklistedTokens", blacklist.size());
        stats.put("recentActivities", tokenInfo.entrySet().stream()
            .limit(10)
            .collect(Collectors.toMap(Map.Entry::getKey, 
                e -> Map.of(
                    "userId", e.getValue().getUserId(),
                    "lastUsed", e.getValue().getLastUsed(),
                    "usageCount", e.getValue().getUsageCount()
                ))));
        return stats;
    }
}
```

### 4. Security Headers Filter

#### SecurityHeadersFilter.java
```java
package com.banking.order.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.io.IOException;

/**
 * SECURITY HEADERS FILTER
 * Adds security headers to all responses
 */
@Component
@Slf4j
public class SecurityHeadersFilter implements Filter {
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, 
                        FilterChain chain) throws IOException {
        
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        
        // Content Security Policy
        httpResponse.setHeader("Content-Security-Policy", 
            "default-src 'self'; " +
            "script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; " +
            "style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; " +
            "img-src 'self' data:; " +
            "font-src 'self' https://cdn.jsdelivr.net; " +
            "connect-src 'self' https://api.banking.com;");
        
        // Strict Transport Security
        httpResponse.setHeader("Strict-Transport-Security", 
            "max-age=31536000; includeSubDomains; preload");
        
        // X-Frame-Options
        httpResponse.setHeader("X-Frame-Options", "DENY");
        
        // X-Content-Type-Options
        httpResponse.setHeader("X-Content-Type-Options", "nosniff");
        
        // X-XSS-Protection
        httpResponse.setHeader("X-XSS-Protection", "1; mode=block");
        
        // Referrer Policy
        httpResponse.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
        
        // Permissions Policy
        httpResponse.setHeader("Permissions-Policy", 
            "geolocation=(), " +
            "microphone=(), " +
            "camera=(), " +
            "payment=(), " +
            "usb=()");
        
        // Cache Control
        httpResponse.setHeader("Cache-Control", 
            "no-cache, no-store, must-revalidate");
        
        // Pragma
        httpResponse.setHeader("Pragma", "no-cache");
        
        // X-Request-ID (echo back)
        String requestId = httpRequest.getHeader("X-Request-ID");
        if (requestId != null) {
            httpResponse.setHeader("X-Request-ID", requestId);
        }
        
        // Server Header Removal
        httpResponse.setHeader("Server", "");
        httpResponse.setHeader("X-Powered-By", "");
        
        chain.doFilter(request, response);
    }
}
```

### 5. Input Validation Service

#### InputValidationService.java
```java
package com.banking.order.security;

import com.banking.order.model.OrderRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.regex.Pattern;

/**
 * INPUT VALIDATION SERVICE
 * Validates and sanitizes all inputs
 */
@Service
@Slf4j
public class InputValidationService {
    
    // Validation patterns
    private static final Pattern UUID_PATTERN = 
        Pattern.compile("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$");
    private static final Pattern CARD_PATTERN = 
        Pattern.compile("^[0-9]{16}$");
    private static final Pattern CVV_PATTERN = 
        Pattern.compile("^[0-9]{3,4}$");
    private static final Pattern DATE_PATTERN = 
        Pattern.compile("^(0[1-9]|1[0-2])/[0-9]{2}$");
    private static final Pattern EMAIL_PATTERN = 
        Pattern.compile("^[A-Za-z0-9+_.-]+@(.+)$");
    private static final Pattern PHONE_PATTERN = 
        Pattern.compile("^\\+?[0-9]{10,15}$");
    
    /**
     * VALIDATE ORDER REQUEST
     */
    public ValidationResult validateOrderRequest(OrderRequest request) {
        ValidationResult result = new ValidationResult();
        
        // Validate customer ID
        if (request.getCustomerId() == null || request.getCustomerId().isEmpty()) {
            result.addError("customerId", "Customer ID is required");
        }
        
        // Validate amount
        if (request.getAmount() == null) {
            result.addError("amount", "Amount is required");
        } else if (request.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            result.addError("amount", "Amount must be greater than 0");
        } else if (request.getAmount().compareTo(new BigDecimal("1000000")) > 0) {
            result.addError("amount", "Amount exceeds maximum limit");
        }
        
        // Validate card number
        if (request.getCardNumber() == null || request.getCardNumber().isEmpty()) {
            result.addError("cardNumber", "Card number is required");
        } else if (!CARD_PATTERN.matcher(request.getCardNumber()).matches()) {
            result.addError("cardNumber", "Invalid card number format");
        }
        
        // Validate CVV
        if (request.getCvv() == null || request.getCvv().isEmpty()) {
            result.addError("cvv", "CVV is required");
        } else if (!CVV_PATTERN.matcher(request.getCvv()).matches()) {
            result.addError("cvv", "Invalid CVV format");
        }
        
        // Validate expiry date
        if (request.getExpiryDate() == null || request.getExpiryDate().isEmpty()) {
            result.addError("expiryDate", "Expiry date is required");
        } else if (!DATE_PATTERN.matcher(request.getExpiryDate()).matches()) {
            result.addError("expiryDate", "Invalid expiry date format (MM/YY)");
        } else {
            // Check if expired
            if (isExpired(request.getExpiryDate())) {
                result.addError("expiryDate", "Card has expired");
            }
        }
        
        // Validate email (if provided)
        if (request.getCustomerEmail() != null && !request.getCustomerEmail().isEmpty()) {
            if (!EMAIL_PATTERN.matcher(request.getCustomerEmail()).matches()) {
                result.addError("customerEmail", "Invalid email format");
            }
        }
        
        // Validate phone (if provided)
        if (request.getCustomerPhone() != null && !request.getCustomerPhone().isEmpty()) {
            if (!PHONE_PATTERN.matcher(request.getCustomerPhone()).matches()) {
                result.addError("customerPhone", "Invalid phone format");
            }
        }
        
        // Sanitize inputs
        sanitizeOrderRequest(request);
        
        return result;
    }
    
    /**
     * SANITIZE ORDER REQUEST
     * Remove dangerous characters
     */
    private void sanitizeOrderRequest(OrderRequest request) {
        if (request.getDescription() != null) {
            // Remove special characters
            String sanitized = request.getDescription()
                .replaceAll("[<>'\"&]", "")
                .trim();
            request.setDescription(sanitized);
        }
        
        if (request.getCustomerId() != null) {
            // Remove whitespace
            request.setCustomerId(request.getCustomerId().trim());
        }
    }
    
    /**
     * CHECK IF CARD IS EXPIRED
     */
    private boolean isExpired(String expiryDate) {
        String[] parts = expiryDate.split("/");
        int month = Integer.parseInt(parts[0]);
        int year = Integer.parseInt(parts[1]) + 2000;
        
        java.time.YearMonth expiry = java.time.YearMonth.of(year, month);
        java.time.YearMonth now = java.time.YearMonth.now();
        
        return expiry.isBefore(now);
    }
    
    /**
     * VALIDATE UUID
     */
    public boolean isValidUUID(String uuid) {
        return uuid != null && UUID_PATTERN.matcher(uuid).matches();
    }
    
    /**
     * SANITIZE STRING INPUT
     */
    public String sanitize(String input) {
        if (input == null) {
            return null;
        }
        return input
            .replaceAll("[<>'\"&]", "")
            .trim()
            .substring(0, Math.min(input.length(), 1000));
    }
}
```

### 6. Security Monitoring Service

#### SecurityMonitoringService.java
```java
package com.banking.order.security;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * SECURITY MONITORING SERVICE
 * Monitors security events and alerts on anomalies
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class SecurityMonitoringService {
    
    private final MeterRegistry meterRegistry;
    
    // Security event tracking
    private final ConcurrentHashMap<String, SecurityEvent> events = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, AtomicLong> eventCounts = new ConcurrentHashMap<>();
    
    // Anomaly detection thresholds
    private static final long MAX_FAILED_ATTEMPTS = 10;
    private static final Duration ALERT_WINDOW = Duration.ofMinutes(5);
    
    /**
     * RECORD SECURITY EVENT
     */
    public void recordSecurityEvent(String eventType, String userId, String details) {
        String eventId = eventType + ":" + userId + ":" + Instant.now();
        
        SecurityEvent event = SecurityEvent.builder()
            .eventId(eventId)
            .eventType(eventType)
            .userId(userId)
            .details(details)
            .timestamp(Instant.now())
            .build();
        
        events.put(eventId, event);
        
        // Increment event count
        eventCounts.computeIfAbsent(eventType, k -> new AtomicLong(0)).incrementAndGet();
        
        // Record metric
        meterRegistry.counter("security.events",
            "type", eventType,
            "userId", userId
        ).increment();
        
        // Check for anomalies
        detectAnomaly(eventType, userId);
    }
    
    /**
     * DETECT ANOMALY
     */
    private void detectAnomaly(String eventType, String userId) {
        // Count recent events
        long recentCount = events.values().stream()
            .filter(e -> e.getEventType().equals(eventType))
            .filter(e -> e.getUserId().equals(userId))
            .filter(e -> Duration.between(e.getTimestamp(), Instant.now())
                .compareTo(ALERT_WINDOW) < 0)
            .count();
        
        if (recentCount > MAX_FAILED_ATTEMPTS) {
            log.warn("🚨 ANOMALY DETECTED: {} events of type {} for user {} in {} minutes", 
                recentCount, eventType, userId, ALERT_WINDOW.toMinutes());
            
            // Trigger alert
            triggerAlert(eventType, userId, recentCount);
        }
    }
    
    /**
     * TRIGGER ALERT
     */
    private void triggerAlert(String eventType, String userId, long count) {
        String alertId = "ALERT:" + eventType + ":" + userId + ":" + Instant.now();
        
        // Log alert
        log.warn("⚠️ Security Alert: {} - {} events detected for user {}", 
            eventType, count, userId);
        
        // Increment alert counter
        meterRegistry.counter("security.alerts",
            "type", eventType,
            "userId", userId
        ).increment();
        
        // In production, send to:
        // - Slack channel
        // - PagerDuty
        // - Email
        // - SIEM system
    }
    
    /**
     * SCHEDULED SECURITY SCAN
     * Runs every 5 minutes
     */
    @Scheduled(fixedDelay = 300000)
    public void securityScan() {
        log.info("🔍 Running security scan");
        
        // Check for suspicious patterns
        checkSuspiciousActivity();
        
        // Clean up old events
        cleanupOldEvents();
        
        // Generate security report
        generateSecurityReport();
    }
    
    private void checkSuspiciousActivity() {
        // Check for multiple failed auth attempts
        // Check for unusual IP addresses
        // Check for abnormal request patterns
    }
    
    private void cleanupOldEvents() {
        // Remove events older than 7 days
        Instant cutoff = Instant.now().minus(Duration.ofDays(7));
        events.entrySet().removeIf(entry -> 
            entry.getValue().getTimestamp().isBefore(cutoff));
    }
    
    private void generateSecurityReport() {
        Map<String, Object> report = new HashMap<>();
        report.put("totalEvents", events.size());
        report.put("eventCounts", eventCounts);
        report.put("timestamp", Instant.now());
        
        log.info("📊 Security Report: {}", report);
    }
}
```

---

## 🧪 Security Testing

### SecurityTest.java
```java
package com.banking.order.test;

import com.banking.order.model.OrderRequest;
import com.banking.order.security.ApiKeyManager;
import com.banking.order.security.ClientRateLimiter;
import com.banking.order.security.JwtSecurityService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class SecurityTest {
    
    @Autowired
    private ClientRateLimiter rateLimiter;
    
    @Autowired
    private ApiKeyManager apiKeyManager;
    
    @Autowired
    private JwtSecurityService jwtService;
    
    @Test
    public void testRateLimiting() {
        String clientId = "STANDARD_123";
        String apiKey = "test-key";
        
        // Test rate limiting
        for (int i = 0; i < 15; i++) {
            RateLimitResult result = rateLimiter.checkRateLimit(clientId, apiKey);
            System.out.println("Request " + i + ": " + (result.isAllowed() ? "ALLOWED" : "BLOCKED"));
        }
        
        // Check statistics
        Map<String, Object> stats = rateLimiter.getClientStats(clientId);
        System.out.println("Rate limit stats: " + stats);
    }
    
    @Test
    public void testApiKeyGeneration() throws Exception {
        // Generate API key
        ApiKeyResponse response = apiKeyManager.generateApiKey(
            "TEST_CLIENT", 
            "PREMIUM", 
            Duration.ofDays(30)
        );
        
        System.out.println("Generated API Key: " + response);
        
        // Validate API key
        ValidationResult validation = apiKeyManager.validateApiKey(
            response.getApiKey(), 
            "TEST_CLIENT"
        );
        
        System.out.println("API Key validation: " + validation);
        assert validation.isValid();
        
        // Rotate API key
        ApiKeyResponse newKey = apiKeyManager.rotateApiKey(
            "TEST_CLIENT",
            response.getApiKey(),
            Duration.ofDays(30)
        );
        
        System.out.println("Rotated API Key: " + newKey);
        
        // Old key should be invalid
        validation = apiKeyManager.validateApiKey(
            response.getApiKey(), 
            "TEST_CLIENT"
        );
        System.out.println("Old key validation: " + validation);
        assert !validation.isValid();
    }
    
    @Test
    public void testJwtSecurity() {
        // Generate token
        String token = jwtService.generateToken("user123", "client456", 
            Map.of("roles", "ADMIN", "scope", "READ_WRITE"));
        
        System.out.println("Generated JWT: " + token);
        
        // Validate token
        JwtValidationResult validation = jwtService.validateToken(token);
        System.out.println("JWT validation: " + validation);
        assert validation.isValid();
        
        // Refresh token
        String newToken = jwtService.refreshToken(token, Map.of("refresh", true));
        System.out.println("Refreshed JWT: " + newToken);
        
        // Old token should be invalid
        validation = jwtService.validateToken(token);
        System.out.println("Old token validation: " + validation);
        assert !validation.isValid();
    }
    
    @Test
    public void testInputValidation() {
        OrderRequest request = OrderRequest.builder()
            .customerId("<script>alert('xss')</script>")
            .amount(new BigDecimal("-100"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .description("Test <b>Order</b>")
            .build();
        
        ValidationResult result = inputValidationService.validateOrderRequest(request);
        System.out.println("Validation result: " + result);
        
        // Check sanitization
        System.out.println("Sanitized customerId: " + request.getCustomerId());
        System.out.println("Sanitized description: " + request.getDescription());
    }
    
    @Test
    public void testConcurrentSecurity() throws Exception {
        CompletableFuture[] futures = new CompletableFuture[50];
        
        for (int i = 0; i < 50; i++) {
            final int index = i;
            futures[i] = CompletableFuture.runAsync(() -> {
                // Test rate limiting
                String clientId = "CONC_" + (index % 5);
                RateLimitResult result = rateLimiter.checkRateLimit(clientId, "test-key");
                System.out.println("Request " + index + ": " + result);
                
                // Test API key
                String apiKey = apiKeyManager.generateApiKey("CONC_" + index, 
                    "STANDARD", Duration.ofDays(1)).getApiKey();
                System.out.println("Generated key for " + index);
            });
        }
        
        CompletableFuture.allOf(futures).get(30, TimeUnit.SECONDS);
    }
}
```

---

## 🎯 **Key Takeaways - Security & Resilience**

| Security Measure | Purpose | Implementation |
|------------------|---------|----------------|
| **Rate Limiting** | Prevent abuse | Per-client limits |
| **API Key Rotation** | Key lifecycle management | Scheduled rotation |
| **JWT Validation** | Secure authentication | Token validation |
| **Security Headers** | Prevent attacks | HTTP headers |
| **Input Validation** | Prevent injection | Sanitization |
| **Security Monitoring** | Detect threats | Event tracking |

---

## 📊 Complete Resilience & Security Stack

```mermaid
graph TB
    subgraph "Complete Resilience Stack"
        subgraph "Phase 1-2: Core Resilience"
            TO[Timeouts]
            RT[Retry]
            CB[Circuit Breaker]
        end
        
        subgraph "Phase 3: Advanced Patterns"
            BH[Bulkhead]
            RL[Rate Limiting]
            FB[Fallback]
            HC[Health Checks]
        end
        
        subgraph "Phase 4: Observability"
            Tr[Tracing]
            Me[Metrics]
            Lo[Logging]
        end
        
        subgraph "Phase 5: Production"
            PT[Performance]
            CH[Chaos]
            DP[Deployment]
            DB[Database]
        end
        
        subgraph "Phase 6: Security"
            Sec[Security]
            Auth[Authentication]
            Audit[Audit]
        end
    end
    
    TO --> CB
    RT --> CB
    CB --> BH
    BH --> RL
    RL --> FB
    FB --> HC
    
    HC --> Tr
    Tr --> Me
    Me --> Lo
    
    Lo --> PT
    PT --> CH
    CH --> DP
    DP --> DB
    
    DB --> Sec
    Sec --> Auth
    Auth --> Audit
    
    style Sec fill:#FF6B6B
    style Auth fill:#4ECDC4
    style Audit fill:#45B7D1
```

---

## 🚀 **What's Next?**

We've completed our journey through:

1. ✅ **Phase 1:** Foundation & Core Concepts
2. ✅ **Phase 2:** Timeout, Retry & Circuit Breaker
3. ✅ **Phase 3:** Advanced Patterns (Bulkhead, Rate Limiting, Fallback, Health Checks)
4. ✅ **Phase 4:** Observability (Tracing, Metrics, Logging)
5. ✅ **Phase 5:** Production Hardening (Performance, Chaos, Deployment, Database)
6. ✅ **Phase 6:** Design Patterns & Security (Event-Driven, Saga, Security)

---

## 📚 **Complete Mastery Checklist**

```mermaid
graph LR
    subgraph "Mastery Complete"
        M1[✅ Core Concepts]
        M2[✅ Implementation Patterns]
        M3[✅ Advanced Patterns]
        M4[✅ Observability]
        M5[✅ Production Hardening]
        M6[✅ Security & Best Practices]
    end
    
    M1 --> M2
    M2 --> M3
    M3 --> M4
    M4 --> M5
    M5 --> M6
    
    M6 --> Ready[🏆 Ready for Production!]
    
    style Ready fill:#90EE90
```

---

## 🏆 **Final Summary**

You now have a complete understanding of Spring Boot Microservice Resiliency including:

### Core Concepts
- Distributed Systems & CAP Theorem
- 8 Fallacies of Distributed Computing
- Resilience Pyramid

### Implementation Patterns
- Timeouts & Retries
- Circuit Breaker (Advanced)
- Bulkhead Isolation
- Rate Limiting
- Fallback & Degradation
- Health Checks

### Observability
- Distributed Tracing (Sleuth/Zipkin)
- Metrics (Micrometer/Prometheus)
- Logging (Structured/ELK)

### Production Hardening
- Performance Testing
- Chaos Engineering
- Deployment Strategies
- Database Resilience

### Advanced Patterns
- Event-Driven Resilience
- Saga Pattern
- Security & Authentication
- Best Practices & Anti-patterns

---

**🎉 Congratulations! You're now a Spring Boot Microservice Resiliency Expert!**

Would you like me to create a **comprehensive cheat sheet** or **quick reference guide** for all the patterns we've covered? Or is there any specific topic you'd like me to elaborate on? 🚀