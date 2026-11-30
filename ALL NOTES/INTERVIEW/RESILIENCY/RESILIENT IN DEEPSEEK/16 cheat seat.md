---
notion_page_id: 3f5db6aa-17a8-81d5-9894-f56f76b3675e
---
# 🏆 Spring Boot Microservice Resiliency - Complete Cheat Sheet

## 📋 Quick Reference Guide

---

## 1️⃣ Core Concepts

### CAP Theorem
```
Consistency (C)  → All nodes see same data
Availability (A) → Every request gets response
Partition Tolerance (P) → System works despite network failures

Choose 2:
• CP → Banking, HBase
• AP → Cassandra, DynamoDB
• CA → ❌ Impossible in distributed systems
```

### 8 Fallacies of Distributed Computing
```
1. Network is Reliable        → Packets drop, DNS fails
2. Latency is Zero            → Network takes time
3. Bandwidth is Infinite      → Network congestion
4. Network is Secure          → Man-in-middle attacks
5. Topology Doesn't Change    → Services move, scale
6. There is One Administrator → Multiple teams
7. Transport Cost is Zero     → CPU, memory overhead
8. Network is Homogeneous     → Different protocols
```

### Resilience Pyramid
```
Level 5: 👑 Fallback & Degradation
Level 4: 🔄 Retry + Circuit Breaker
Level 3: ⏱️ Timeouts
Level 2: 📊 Monitoring
Level 1: 🎯 Health Checks
Level 0: 🏗️ Good Design (SOLID)
```

---

## 2️⃣ Maven Dependencies

### Core Resilience
```xml
<!-- Circuit Breaker, Rate Limiter, Bulkhead -->
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>

<!-- Spring Retry -->
<dependency>
    <groupId>org.springframework.retry</groupId>
    <artifactId>spring-retry</artifactId>
</dependency>

<!-- AOP Support -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-aop</artifactId>
</dependency>
```

### Observability
```xml
<!-- Distributed Tracing -->
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-sleuth</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-sleuth-zipkin</artifactId>
</dependency>

<!-- Metrics -->
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>

<!-- Logging -->
<dependency>
    <groupId>net.logstash.logback</groupId>
    <artifactId>logstash-logback-encoder</artifactId>
    <version>7.4</version>
</dependency>
```

---

## 3️⃣ Configuration Cheat Sheet

### application.yml - Complete Configuration
```yaml
# ========== RESILIENCE4J ==========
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
        ignoreExceptions:
          - com.banking.common.exceptions.InsufficientFundsException
          
  retry:
    instances:
      paymentService:
        maxAttempts: 3
        waitDuration: 1000ms
        retryExceptions:
          - java.net.ConnectException
          - java.net.SocketTimeoutException
        exponentialBackoffMultiplier: 2
        ignoreExceptions:
          - com.banking.common.exceptions.InsufficientFundsException
          
  ratelimiter:
    instances:
      paymentService:
        limitForPeriod: 10
        limitRefreshPeriod: 1s
        timeoutDuration: 0ms
        
  bulkhead:
    instances:
      paymentService:
        maxConcurrentCalls: 10
        maxWaitDuration: 10ms
        
  timelimiter:
    instances:
      paymentService:
        timeoutDuration: 3000ms

# ========== SPRING CLOUD ==========
spring:
  cloud:
    loadbalancer:
      ribbon:
        enabled: false

# ========== ACTUATOR ==========
management:
  endpoints:
    web:
      exposure:
        include: health,metrics,prometheus,circuitbreakers,info
  endpoint:
    health:
      show-details: always
      probes:
        enabled: true
  metrics:
    export:
      prometheus:
        enabled: true

# ========== LOGGING ==========
logging:
  level:
    io.github.resilience4j: DEBUG
    org.springframework.cloud.sleuth: DEBUG
    com.banking.order: DEBUG
```

---

## 4️⃣ Annotation Cheat Sheet

### Resilience4j Annotations
```java
// ========== CIRCUIT BREAKER ==========
@CircuitBreaker(
    name = "paymentService",
    fallbackMethod = "paymentFallback"
)
public PaymentResponse processPayment() { ... }

public PaymentResponse paymentFallback(Throwable t) { ... }


// ========== RETRY ==========
@Retry(
    name = "paymentService",
    fallbackMethod = "retryFallback"
)
public PaymentResponse processPayment() { ... }

public PaymentResponse retryFallback(Throwable t) { ... }


// ========== RATE LIMITER ==========
@RateLimiter(
    name = "paymentService",
    fallbackMethod = "rateLimitFallback"
)
public PaymentResponse processPayment() { ... }


// ========== BULKHEAD ==========
@Bulkhead(
    name = "paymentService",
    type = Bulkhead.Type.THREADPOOL,
    fallbackMethod = "bulkheadFallback"
)
public CompletableFuture<PaymentResponse> processPayment() { ... }


// ========== TIME LIMITER ==========
@TimeLimiter(
    name = "paymentService",
    fallbackMethod = "timeoutFallback"
)
public CompletableFuture<PaymentResponse> processPayment() { ... }


// ========== COMBINED ==========
@CircuitBreaker(name = "paymentService", fallbackMethod = "fallback")
@Retry(name = "paymentService")
@TimeLimiter(name = "paymentService")
public PaymentResponse processPayment() { ... }
```

### Spring Annotations
```java
// ========== RETRY (Spring) ==========
@Retryable(
    value = {DataAccessException.class},
    maxAttempts = 3,
    backoff = @Backoff(delay = 1000, multiplier = 2)
)
@Transactional
public void processTransaction() { ... }

@Recover
public void recover(DataAccessException e) { ... }


// ========== CACHE ==========
@Cacheable(value = "orders", key = "#orderId")
public Order getOrder(String orderId) { ... }

@CacheEvict(value = "orders", key = "#orderId")
public void updateOrder(String orderId) { ... }


// ========== ASYNC ==========
@Async
public CompletableFuture<Order> processAsync() { ... }


// ========== SCHEDULED ==========
@Scheduled(fixedDelay = 5000)
public void scheduledTask() { ... }
```

---

## 5️⃣ Common Patterns & Code Snippets

### Circuit Breaker Pattern
```java
@Service
public class PaymentService {
    
    @CircuitBreaker(name = "paymentService", fallbackMethod = "fallback")
    public PaymentResponse processPayment(PaymentRequest request) {
        // Primary logic
        return paymentClient.process(request);
    }
    
    // Fallback Method (must have same signature)
    public PaymentResponse fallback(PaymentRequest request, Throwable t) {
        log.warn("Circuit breaker fallback: {}", t.getMessage());
        return PaymentResponse.builder()
            .success(false)
            .errorMessage("Service temporarily unavailable")
            .build();
    }
}
```

### Retry with Exponential Backoff
```java
@Service
public class RetryService {
    
    @Retryable(
        value = {SocketTimeoutException.class},
        maxAttempts = 3,
        backoff = @Backoff(delay = 1000, multiplier = 2)
    )
    public String callExternalService() {
        // May fail with timeout
        return restTemplate.getForObject(url, String.class);
    }
    
    @Recover
    public String recover(SocketTimeoutException e) {
        log.error("All retries failed: {}", e.getMessage());
        return "Fallback response";
    }
}
```

### Bulkhead with Thread Pool
```java
@Service
public class BulkheadService {
    
    @Bulkhead(
        name = "processPool",
        type = Bulkhead.Type.THREADPOOL,
        fallbackMethod = "bulkheadFallback"
    )
    public CompletableFuture<String> processHeavyOperation() {
        return CompletableFuture.supplyAsync(() -> {
            // Heavy CPU/IO operation
            return "Processed";
        });
    }
    
    public CompletableFuture<String> bulkheadFallback(Throwable t) {
        return CompletableFuture.completedFuture("Bulkhead full - fallback");
    }
}
```

### Rate Limiter
```java
@Service
public class RateLimiterService {
    
    @RateLimiter(name = "apiRateLimiter", fallbackMethod = "rateLimitFallback")
    public String callApi(String request) {
        return apiClient.call(request);
    }
    
    public String rateLimitFallback(String request, Throwable t) {
        return "Rate limit exceeded. Try again in 60 seconds.";
    }
}
```

### Health Check
```java
@Component
public class CustomHealthIndicator implements HealthIndicator {
    
    @Override
    public Health health() {
        if (isServiceHealthy()) {
            return Health.up()
                .withDetail("service", "available")
                .withDetail("version", "1.0.0")
                .build();
        }
        return Health.down()
            .withDetail("service", "unavailable")
            .withDetail("error", "Connection failed")
            .build();
    }
}
```

---

## 6️⃣ Observability Cheat Sheet

### Logging with MDC
```java
@Service
@Slf4j
public class OrderService {
    
    public void processOrder(OrderRequest request) {
        // Add to MDC
        MDC.put("correlationId", UUID.randomUUID().toString());
        MDC.put("userId", request.getCustomerId());
        
        log.info("Processing order: {}", request.getOrderId());
        
        try {
            // Business logic
        } finally {
            // Clean up
            MDC.clear();
        }
    }
}
```

### Structured Logging
```java
@Slf4j
@Service
public class StructuredLogger {
    
    public void logBusinessEvent(String event, Map<String, Object> context) {
        Map<String, Object> logEntry = new HashMap<>();
        logEntry.put("event", event);
        logEntry.put("timestamp", Instant.now());
        logEntry.put("context", context);
        logEntry.put("traceId", MDC.get("traceId"));
        
        log.info("BUSINESS_EVENT: {}", objectMapper.writeValueAsString(logEntry));
    }
}
```

### Custom Metrics
```java
@Service
public class MetricsService {
    
    private final MeterRegistry meterRegistry;
    private final Counter orderCounter;
    private final Timer orderTimer;
    
    public MetricsService(MeterRegistry meterRegistry) {
        this.meterRegistry = meterRegistry;
        
        this.orderCounter = Counter.builder("orders.total")
            .description("Total orders processed")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        this.orderTimer = Timer.builder("order.processing.duration")
            .description("Time to process orders")
            .publishPercentiles(0.5, 0.95, 0.99)
            .register(meterRegistry);
    }
    
    public void recordOrder(boolean success, long duration) {
        orderCounter.increment();
        orderTimer.record(duration, TimeUnit.MILLISECONDS);
        
        if (!success) {
            meterRegistry.counter("orders.failed").increment();
        }
    }
}
```

---

## 7️⃣ Database Cheat Sheet

### Connection Pool Configuration
```yaml
# HikariCP Configuration
spring:
  datasource:
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
      idle-timeout: 300000
      max-lifetime: 600000
      connection-timeout: 30000
      validation-timeout: 5000
      leak-detection-threshold: 60000
      connection-test-query: SELECT 1
      pool-name: BankingPool
```

### Read/Write Routing
```java
@Configuration
public class DatabaseConfig {
    
    @Bean
    public DataSource routingDataSource() {
        Map<Object, Object> targetDataSources = new HashMap<>();
        targetDataSources.put("write", masterDataSource());
        targetDataSources.put("read", replicaDataSource());
        
        RoutingDataSource routing = new RoutingDataSource();
        routing.setTargetDataSources(targetDataSources);
        routing.setDefaultTargetDataSource(masterDataSource());
        return routing;
    }
}

// Usage
@Transactional(readOnly = true)  // Routes to replica
public List<Order> findOrders() { ... }

@Transactional  // Routes to master
public Order saveOrder() { ... }
```

### Optimistic Locking
```java
@Entity
public class Order {
    @Version
    private Long version;  // Auto-incremented on update
    
    @Column
    private String status;
}

// Handles concurrent updates automatically
@Transactional
public void updateOrder(String orderId, String status) {
    Order order = orderRepository.findById(orderId);
    order.setStatus(status);  // Version checked on save
    orderRepository.save(order);  // Throws if version changed
}
```

---

## 8️⃣ Deployment Cheat Sheet

### Kubernetes Probes
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
spec:
  template:
    spec:
      containers:
      - name: order-service
        # Liveness Probe - Restart if failed
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8081
          initialDelaySeconds: 30
          periodSeconds: 10
          
        # Readiness Probe - Remove from Service if failed
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8081
          initialDelaySeconds: 20
          periodSeconds: 5
```

### Canary Deployment (Istio)
```yaml
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: order-service
spec:
  hosts:
  - order-service
  http:
  - route:
    - destination:
        host: order-service
        subset: stable
      weight: 90
    - destination:
        host: order-service
        subset: canary
      weight: 10
```

---

## 9️⃣ Quick Commands

### Actuator Endpoints
```bash
# Health Check
curl http://localhost:8081/actuator/health

# Liveness Probe
curl http://localhost:8081/actuator/health/liveness

# Readiness Probe
curl http://localhost:8081/actuator/health/readiness

# Metrics
curl http://localhost:8081/actuator/metrics

# Prometheus Metrics
curl http://localhost:8081/actuator/prometheus

# Circuit Breaker Status
curl http://localhost:8081/actuator/circuitbreakers
```

### Docker Commands
```bash
# Build Image
docker build -t order-service:latest .

# Run Container
docker run -p 8081:8081 order-service:latest

# Docker Healthcheck
docker inspect --format='{{json .State.Health}}' container_name

# View Logs
docker logs -f container_name
```

### Kubernetes Commands
```bash
# Apply Deployment
kubectl apply -f deployment.yaml

# Check Pod Status
kubectl get pods

# Check Service
kubectl get svc

# Check Deployment Status
kubectl rollout status deployment/order-service

# Rollback
kubectl rollout undo deployment/order-service

# Check Logs
kubectl logs -f pod-name

# Describe Pod
kubectl describe pod pod-name

# Port Forward
kubectl port-forward pod-name 8081:8081
```

---

## 🔟 Common Failure Scenarios & Solutions

| Scenario | Pattern | Solution |
|----------|---------|----------|
| **Service Slow** | Timeout | Set `timeoutDuration` |
| **Temporary Network Issue** | Retry | Use `@Retryable` |
| **Service Down** | Circuit Breaker | Configure thresholds |
| **Too Many Requests** | Rate Limiter | Set `limitForPeriod` |
| **Resource Exhaustion** | Bulkhead | Isolate thread pools |
| **Partial Failure** | Fallback | Implement fallback methods |
| **Startup Issues** | Health Check | Configure readiness probe |
| **Memory Leak** | Monitoring | Track heap usage |
| **Distributed Failure** | Saga Pattern | Implement compensation |
| **Security Attack** | Rate Limit | Per-client limits |

---

## 1️⃣1️⃣ Anti-Patterns to Avoid

```mermaid
graph TB
    AP1[❌ Infinite Retry<br/>Without Backoff]
    AP2[❌ Circuit Breaker<br/>Too Sensitive]
    AP3[❌ Timeout Too Short<br/>False Failures]
    AP4[❌ No Fallback<br/>Complete Failure]
    AP5[❌ Too Many Logs<br/>Performance Impact]
    AP6[❌ Caching Everything<br/>Stale Data]
    AP7[❌ No Monitoring<br/>Blind Deployment]
    AP8[❌ Single Database<br/>Single Point Failure]
```

### Solutions:
```
✅ Use Exponential Backoff
✅ Calibrate Circuit Breaker
✅ Set Appropriate Timeouts
✅ Always Implement Fallbacks
✅ Use Structured Logging
✅ Cache Strategically
✅ Monitor Everything
✅ Use Read Replicas
```

---

## 1️⃣2️⃣ Performance Tuning Guide

### Circuit Breaker Tuning
```
Sliding Window Size: 10-20 calls
Failure Rate Threshold: 40-60%
Wait Duration: 10-30 seconds
Half-Open Calls: 3-5 calls
```

### Retry Tuning
```
Max Attempts: 3-5
Initial Delay: 100-1000ms
Backoff Multiplier: 2x
Retry Exceptions: Timeout, Connection refused
```

### Thread Pool Tuning
```
Core Size: 5-10 threads
Max Size: 10-20 threads
Queue Capacity: 10-100
Keep Alive: 60 seconds
```

### Cache Tuning
```
TTL: 5-15 minutes
Max Size: 1000-10000 entries
Eviction: LRU
```

---

## 1️⃣3️⃣ Monitoring Checklist

```mermaid
graph LR
    M1[✅ Health Checks]
    M2[✅ Metrics]
    M3[✅ Logs]
    M4[✅ Traces]
    M5[✅ Alerts]
    M6[✅ Dashboards]
    
    M1 --> M2
    M2 --> M3
    M3 --> M4
    M4 --> M5
    M5 --> M6
```

### Key Metrics to Monitor:
```
1. Request Rate
2. Error Rate
3. Response Time (P50, P95, P99)
4. Circuit Breaker State
5. Bulkhead Usage
6. Rate Limit Violations
7. Database Connection Pool
8. Memory Usage (Heap)
9. CPU Usage
10. Thread Count
11. GC Frequency
12. Cache Hit Rate
```

---

## 1️⃣4️⃣ Production Readiness Checklist

```yaml
Resilience:
  ✅ Timeouts configured
  ✅ Retries with backoff
  ✅ Circuit breakers
  ✅ Bulkheads
  ✅ Rate limiters
  ✅ Fallbacks

Observability:
  ✅ Health checks
  ✅ Metrics
  ✅ Distributed tracing
  ✅ Structured logging
  ✅ Correlation IDs

Database:
  ✅ Connection pool
  ✅ Read replicas
  ✅ Health checks
  ✅ Optimistic locking
  ✅ Query optimization

Deployment:
  ✅ Kubernetes probes
  ✅ Rollback strategy
  ✅ Canary or Blue-Green
  ✅ Feature flags
  ✅ Configuration externalized

Security:
  ✅ Rate limiting
  ✅ API key validation
  ✅ JWT security
  ✅ Input validation
  ✅ Security headers
  ✅ Audit logging

Monitoring:
  ✅ Dashboards
  ✅ Alerts
  ✅ Log aggregation
  ✅ Performance monitoring
  ✅ Business metrics
```

---

## 🎯 **Final Quick Reference**

```mermaid
graph TB
    subgraph "Resilience in One Line"
        T[⏱️ Timeouts: Don't Wait Forever]
        R[🔄 Retries: Try Again Smarter]
        CB[🔌 Circuit Breaker: Fail Fast]
        BH[🏊 Bulkhead: Isolate Resources]
        RL[🚦 Rate Limiter: Control Flow]
        FB[🎯 Fallback: Graceful Degradation]
        HC[💚 Health Checks: Know Status]
        OB[👀 Observability: See Everything]
    end
    
    T --> CB
    R --> CB
    CB --> BH
    BH --> RL
    RL --> FB
    FB --> HC
    HC --> OB
    
    style T fill:#4ECDC4
    style R fill:#45B7D1
    style CB fill:#FF6B6B
    style BH fill:#96CEB4
    style RL fill:#F9CA24
    style FB fill:#DDA0DD
    style HC fill:#90EE90
    style OB fill:#FFB6C1
```

---

## 📚 **Resources & References**

### Official Documentation
```
Spring Cloud Circuit Breaker: 
https://spring.io/projects/spring-cloud-circuitbreaker

Resilience4j: 
https://resilience4j.readme.io/

Spring Cloud Sleuth: 
https://spring.io/projects/spring-cloud-sleuth

Micrometer: 
https://micrometer.io/

Spring Boot Actuator: 
https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html
```

### Key Dependencies
```xml
<!-- Latest versions as of 2026 -->
<properties>
    <spring-boot.version>3.1.5</spring-boot.version>
    <spring-cloud.version>2022.0.4</spring-cloud.version>
    <resilience4j.version>2.1.0</resilience4j.version>
</properties>
```

---

**🎉 You're Now a Spring Boot Microservice Resiliency Expert!**

This cheat sheet covers 90% of what you'll need. Keep it handy for quick reference during development and production troubleshooting!