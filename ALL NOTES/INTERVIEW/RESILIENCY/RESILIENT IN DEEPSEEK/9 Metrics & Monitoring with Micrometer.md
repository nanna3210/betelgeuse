---
notion_page_id: 3f5db6aa-17a8-81c2-a5ca-c52a44f5684b
---
# Phase 4: Metrics & Monitoring with Micrometer 📈

## Part 2: Custom Metrics, Prometheus & Business Monitoring

Let's implement comprehensive **Metrics & Monitoring** in our banking application for deep visibility into system performance!

---

## 🎯 What We'll Cover Today

1. **Micrometer Fundamentals**
2. **Custom Business Metrics**
3. **Prometheus Integration**
4. **Metrics Aggregation**
5. **Alerting Rules**
6. **Grafana Dashboards**

---

## 📊 Metrics Architecture

```mermaid
graph TB
    subgraph "Application Layer"
        App[Spring Boot Application]
        
        subgraph "Metrics Sources"
            System[System Metrics<br/>CPU, Memory, GC]
            Business[Business Metrics<br/>Transactions, Payments]
            Custom[Custom Metrics<br/>Order Rates, Fraud]
            HTTP[HTTP Metrics<br/>Requests, Latency]
            Integration[Integration Metrics<br/>DB, Redis, Kafka]
        end
    end
    
    subgraph "Metrics Collection"
        Micrometer[Micrometer<br/>Metrics Registry]
        Prometheus[Prometheus<br/>Pull Metrics]
    end
    
    subgraph "Visualization"
        Grafana[Grafana Dashboards]
        AlertManager[AlertManager<br/>Alerts]
    end
    
    System --> Micrometer
    Business --> Micrometer
    Custom --> Micrometer
    HTTP --> Micrometer
    Integration --> Micrometer
    
    Micrometer -->|Expose| Prometheus
    Prometheus -->|Scrape| Micrometer
    
    Prometheus -->|Query| Grafana
    Prometheus -->|Alert| AlertManager
    
    style Micrometer fill:#4ECDC4
    style Prometheus fill:#45B7D1
    style Grafana fill:#96CEB4
    style AlertManager fill:#FF6B6B
```

---

## 🏦 Banking Metrics Implementation

### 1. Core Metrics Configuration

#### MetricsConfig.java
```java
package com.banking.order.metrics;

import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.binder.MeterBinder;
import io.micrometer.core.instrument.binder.jvm.ClassLoaderMetrics;
import io.micrometer.core.instrument.binder.jvm.JvmGcMetrics;
import io.micrometer.core.instrument.binder.jvm.JvmMemoryMetrics;
import io.micrometer.core.instrument.binder.jvm.JvmThreadMetrics;
import io.micrometer.core.instrument.binder.system.DiskMetrics;
import io.micrometer.core.instrument.binder.system.FileDescriptorMetrics;
import io.micrometer.core.instrument.binder.system.ProcessorMetrics;
import io.micrometer.core.instrument.binder.system.UptimeMetrics;
import io.micrometer.prometheus.PrometheusMeterRegistry;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class MetricsConfig {
    
    /**
     * DEFAULT SYSTEM METRICS
     * Automatically registered
     */
    @Bean
    public MeterBinder jvmMemoryMetrics() {
        return new JvmMemoryMetrics();
    }
    
    @Bean
    public MeterBinder jvmGcMetrics() {
        return new JvmGcMetrics();
    }
    
    @Bean
    public MeterBinder jvmThreadMetrics() {
        return new JvmThreadMetrics();
    }
    
    @Bean
    public MeterBinder processorMetrics() {
        return new ProcessorMetrics();
    }
    
    @Bean
    public MeterBinder uptimeMetrics() {
        return new UptimeMetrics();
    }
    
    @Bean
    public MeterBinder classLoaderMetrics() {
        return new ClassLoaderMetrics();
    }
    
    @Bean
    public MeterBinder diskMetrics() {
        return new DiskMetrics();
    }
    
    @Bean
    public MeterBinder fileDescriptorMetrics() {
        return new FileDescriptorMetrics();
    }
}
```

---

### 2. Business Metrics Service

#### BusinessMetricsService.java
```java
package com.banking.order.metrics;

import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.DistributionSummary;
import io.micrometer.core.instrument.Gauge;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * BUSINESS METRICS SERVICE
 * Tracks business-specific metrics for the banking application
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class BusinessMetricsService {
    
    private final MeterRegistry meterRegistry;
    
    // Business counters
    private Counter totalOrdersCounter;
    private Counter successfulOrdersCounter;
    private Counter failedOrdersCounter;
    private Counter fraudRejectedCounter;
    private Counter paymentFailedCounter;
    private Counter rateLimitedCounter;
    private Counter circuitBreakerOpenCounter;
    
    // Timers for business operations
    private Timer orderProcessingTimer;
    private Timer paymentProcessingTimer;
    private Timer fraudCheckTimer;
    
    // Distribution summaries
    private DistributionSummary orderAmountSummary;
    private DistributionSummary paymentAmountSummary;
    
    // Gauges for current state
    private final AtomicLong currentActiveOrders = new AtomicLong(0);
    private final AtomicLong currentActivePayments = new AtomicLong(0);
    private final ConcurrentHashMap<String, AtomicLong> customerOrderCount = new ConcurrentHashMap<>();
    
    @PostConstruct
    public void init() {
        initializeCounters();
        initializeTimers();
        initializeDistributionSummaries();
        initializeGauges();
    }
    
    /**
     * INITIALIZE COUNTERS
     */
    private void initializeCounters() {
        totalOrdersCounter = Counter.builder("orders.total")
            .description("Total number of orders processed")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        successfulOrdersCounter = Counter.builder("orders.successful")
            .description("Number of successfully processed orders")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        failedOrdersCounter = Counter.builder("orders.failed")
            .description("Number of failed orders")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        fraudRejectedCounter = Counter.builder("orders.fraud.rejected")
            .description("Number of orders rejected due to fraud")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        paymentFailedCounter = Counter.builder("payments.failed")
            .description("Number of failed payment attempts")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        rateLimitedCounter = Counter.builder("requests.rate.limited")
            .description("Number of rate limited requests")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        circuitBreakerOpenCounter = Counter.builder("circuitbreaker.open.events")
            .description("Number of times circuit breaker opened")
            .tag("service", "order-service")
            .register(meterRegistry);
    }
    
    /**
     * INITIALIZE TIMERS
     */
    private void initializeTimers() {
        orderProcessingTimer = Timer.builder("order.processing.duration")
            .description("Time taken to process orders")
            .publishPercentiles(0.5, 0.95, 0.99)
            .publishPercentileHistogram()
            .sla(Duration.ofMillis(100), Duration.ofMillis(500), 
                 Duration.ofSeconds(1), Duration.ofSeconds(2))
            .tag("service", "order-service")
            .register(meterRegistry);
        
        paymentProcessingTimer = Timer.builder("payment.processing.duration")
            .description("Time taken to process payments")
            .publishPercentiles(0.5, 0.95, 0.99)
            .publishPercentileHistogram()
            .sla(Duration.ofMillis(200), Duration.ofMillis(500), 
                 Duration.ofSeconds(1), Duration.ofSeconds(3))
            .tag("service", "order-service")
            .register(meterRegistry);
        
        fraudCheckTimer = Timer.builder("fraud.check.duration")
            .description("Time taken to check fraud")
            .publishPercentiles(0.5, 0.95, 0.99)
            .publishPercentileHistogram()
            .sla(Duration.ofMillis(100), Duration.ofMillis(300), Duration.ofMillis(500))
            .tag("service", "order-service")
            .register(meterRegistry);
    }
    
    /**
     * INITIALIZE DISTRIBUTION SUMMARIES
     */
    private void initializeDistributionSummaries() {
        orderAmountSummary = DistributionSummary.builder("order.amount.distribution")
            .description("Distribution of order amounts")
            .baseUnit("USD")
            .sla(100, 500, 1000, 5000, 10000, 50000)
            .publishPercentiles(0.5, 0.75, 0.95, 0.99)
            .publishPercentileHistogram()
            .tag("service", "order-service")
            .register(meterRegistry);
        
        paymentAmountSummary = DistributionSummary.builder("payment.amount.distribution")
            .description("Distribution of payment amounts")
            .baseUnit("USD")
            .sla(100, 500, 1000, 5000, 10000, 50000)
            .publishPercentiles(0.5, 0.75, 0.95, 0.99)
            .publishPercentileHistogram()
            .tag("service", "order-service")
            .register(meterRegistry);
    }
    
    /**
     * INITIALIZE GAUGES
     */
    private void initializeGauges() {
        Gauge.builder("orders.active.current", currentActiveOrders, AtomicLong::get)
            .description("Current number of active orders")
            .tag("service", "order-service")
            .register(meterRegistry);
        
        Gauge.builder("payments.active.current", currentActivePayments, AtomicLong::get)
            .description("Current number of active payments")
            .tag("service", "order-service")
            .register(meterRegistry);
    }
    
    /**
     * RECORD ORDER PROCESSING
     */
    public void recordOrder(OrderRequest request, OrderResponse response, long durationMs) {
        // Increment counters
        totalOrdersCounter.increment();
        
        if (response.getStatus() == OrderStatus.COMPLETED) {
            successfulOrdersCounter.increment();
        } else if (response.getStatus() == OrderStatus.FRAUD_REJECTED) {
            fraudRejectedCounter.increment();
            failedOrdersCounter.increment();
        } else if (response.getStatus() == OrderStatus.PAYMENT_FAILED) {
            paymentFailedCounter.increment();
            failedOrdersCounter.increment();
        } else if (response.getStatus() == OrderStatus.RATE_LIMITED) {
            rateLimitedCounter.increment();
            failedOrdersCounter.increment();
        } else {
            failedOrdersCounter.increment();
        }
        
        // Record duration
        orderProcessingTimer.record(Duration.ofMillis(durationMs));
        
        // Record amount
        orderAmountSummary.record(request.getAmount().doubleValue());
        
        // Update customer metrics
        String customerId = request.getCustomerId();
        customerOrderCount.computeIfAbsent(customerId, k -> new AtomicLong(0)).incrementAndGet();
        
        // Update active orders gauge
        currentActiveOrders.decrementAndGet();
    }
    
    /**
     * RECORD PAYMENT PROCESSING
     */
    public void recordPayment(PaymentRequest request, PaymentResponse response, long durationMs) {
        paymentProcessingTimer.record(Duration.ofMillis(durationMs));
        
        if (response.isSuccess()) {
            paymentAmountSummary.record(request.getAmount().doubleValue());
        } else {
            paymentFailedCounter.increment();
        }
        
        currentActivePayments.decrementAndGet();
    }
    
    /**
     * RECORD FRAUD CHECK
     */
    public void recordFraudCheck(FraudCheckRequest request, FraudCheckResponse response, long durationMs) {
        fraudCheckTimer.record(Duration.ofMillis(durationMs));
    }
    
    /**
     * START ORDER PROCESSING
     */
    public void startOrderProcessing() {
        currentActiveOrders.incrementAndGet();
    }
    
    /**
     * START PAYMENT PROCESSING
     */
    public void startPaymentProcessing() {
        currentActivePayments.incrementAndGet();
    }
    
    /**
     * RECORD CIRCUIT BREAKER EVENT
     */
    public void recordCircuitBreakerOpen(String serviceName) {
        circuitBreakerOpenCounter.increment();
        log.warn("🚨 Circuit breaker opened for service: {}", serviceName);
    }
    
    /**
     * RECORD RATE LIMIT EVENT
     */
    public void recordRateLimit(String clientId) {
        rateLimitedCounter.increment();
        log.warn("🚫 Rate limit exceeded for client: {}", clientId);
    }
    
    /**
     * RECORD FRAUD EVENT
     */
    public void recordFraudEvent(String customerId, BigDecimal amount) {
        fraudRejectedCounter.increment();
        log.warn("🚨 Fraud detected - Customer: {}, Amount: ${}", customerId, amount);
    }
    
    /**
     * SCHEDULED METRICS REPORT
     * Logs metrics summary periodically
     */
    @Scheduled(fixedDelay = 60000)
    public void logMetricsSummary() {
        log.info("📊 Metrics Summary:");
        log.info("  Total Orders: {}", totalOrdersCounter.count());
        log.info("  Successful Orders: {}", successfulOrdersCounter.count());
        log.info("  Failed Orders: {}", failedOrdersCounter.count());
        log.info("  Fraud Rejected: {}", fraudRejectedCounter.count());
        log.info("  Payment Failed: {}", paymentFailedCounter.count());
        log.info("  Rate Limited: {}", rateLimitedCounter.count());
        log.info("  Circuit Breaker Opens: {}", circuitBreakerOpenCounter.count());
        log.info("  Active Orders: {}", currentActiveOrders.get());
        log.info("  Active Payments: {}", currentActivePayments.get());
        
        // Log top customers
        log.info("  Top Customers:");
        customerOrderCount.entrySet().stream()
            .sorted((e1, e2) -> e2.getValue().intValue() - e1.getValue().intValue())
            .limit(5)
            .forEach(entry -> log.info("    {}: {} orders", entry.getKey(), entry.getValue().get()));
    }
}
```

---

### 3. Custom Metrics Annotations

#### MetricsAnnotations.java
```java
package com.banking.order.metrics;

import io.micrometer.core.annotation.Counted;
import io.micrometer.core.annotation.Timed;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * CUSTOM METRICS ANNOTATIONS
 * Easy metrics collection via AOP
 */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Counted(value = "orders.processed", 
         extraTags = {"service", "order-service"},
         description = "Count of processed orders")
public @interface CountOrder {
}

@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Timed(value = "orders.processing.duration",
       extraTags = {"service", "order-service"},
       description = "Time spent processing orders",
       percentiles = {0.5, 0.95, 0.99})
public @interface TimeOrder {
}

@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Counted(value = "payments.processed",
         extraTags = {"service", "payment-service"},
         description = "Count of processed payments")
public @interface CountPayment {
}

@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Timed(value = "payments.processing.duration",
       extraTags = {"service", "payment-service"},
       description = "Time spent processing payments",
       percentiles = {0.5, 0.95, 0.99})
public @interface TimePayment {
}
```

---

### 4. Service with Metrics Integration

#### OrderServiceWithMetrics.java
```java
package com.banking.order.service;

import com.banking.order.metrics.BusinessMetricsService;
import com.banking.order.metrics.CountOrder;
import com.banking.order.metrics.TimeOrder;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Tags;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.UUID;

@Service
@Slf4j
@RequiredArgsConstructor
public class OrderServiceWithMetrics {
    
    private final BusinessMetricsService metricsService;
    private final MeterRegistry meterRegistry;
    private final PaymentServiceClient paymentServiceClient;
    private final FraudServiceClient fraudServiceClient;
    
    /**
     * PROCESS ORDER WITH COMPREHENSIVE METRICS
     */
    @CountOrder
    @TimeOrder
    public OrderResponse processOrderWithMetrics(OrderRequest request) {
        String orderId = UUID.randomUUID().toString();
        Instant start = Instant.now();
        
        // Start metrics tracking
        metricsService.startOrderProcessing();
        
        try {
            log.info("🔄 Processing order with metrics: {}", orderId);
            
            // Record order amount distribution
            meterRegistry.summary("order.amount", 
                Tags.of("service", "order-service", "type", "incoming"))
                .record(request.getAmount().doubleValue());
            
            // STEP 1: Fraud Check with metrics
            long fraudStart = System.currentTimeMillis();
            boolean isFraudulent = performFraudCheck(request);
            long fraudDuration = System.currentTimeMillis() - fraudStart;
            
            metricsService.recordFraudCheck(
                FraudCheckRequest.builder()
                    .customerId(request.getCustomerId())
                    .amount(request.getAmount())
                    .build(),
                FraudCheckResponse.builder()
                    .isFraudulent(isFraudulent)
                    .build(),
                fraudDuration
            );
            
            if (isFraudulent) {
                metricsService.recordFraudEvent(request.getCustomerId(), request.getAmount());
                return OrderResponse.builder()
                    .orderId(orderId)
                    .status(OrderStatus.FRAUD_REJECTED)
                    .message("Order rejected due to fraud")
                    .build();
            }
            
            // STEP 2: Payment Processing with metrics
            metricsService.startPaymentProcessing();
            long paymentStart = System.currentTimeMillis();
            PaymentResponse paymentResponse = processPayment(request);
            long paymentDuration = System.currentTimeMillis() - paymentStart;
            
            metricsService.recordPayment(
                PaymentRequest.builder()
                    .orderId(orderId)
                    .customerId(request.getCustomerId())
                    .amount(request.getAmount())
                    .build(),
                paymentResponse,
                paymentDuration
            );
            
            if (!paymentResponse.isSuccess()) {
                return OrderResponse.builder()
                    .orderId(orderId)
                    .status(OrderStatus.PAYMENT_FAILED)
                    .message("Payment failed: " + paymentResponse.getErrorMessage())
                    .build();
            }
            
            // STEP 3: Record success
            long totalDuration = System.currentTimeMillis() - start.toEpochMilli();
            OrderResponse response = OrderResponse.builder()
                .orderId(orderId)
                .status(OrderStatus.COMPLETED)
                .paymentReference(paymentResponse.getPaymentId())
                .message("Order processed successfully")
                .build();
            
            metricsService.recordOrder(request, response, totalDuration);
            
            // Record success rate
            meterRegistry.counter("orders.success.rate",
                Tags.of("service", "order-service", "status", "success"))
                .increment();
            
            return response;
            
        } catch (Exception e) {
            log.error("Order processing failed: {}", e.getMessage(), e);
            
            // Record failure
            OrderResponse errorResponse = OrderResponse.builder()
                .orderId(orderId)
                .status(OrderStatus.FAILED)
                .message("Order processing failed: " + e.getMessage())
                .build();
            
            long totalDuration = System.currentTimeMillis() - start.toEpochMilli();
            metricsService.recordOrder(request, errorResponse, totalDuration);
            
            // Record failure rate
            meterRegistry.counter("orders.success.rate",
                Tags.of("service", "order-service", "status", "failed"))
                .increment();
            
            throw e;
        }
    }
    
    private boolean performFraudCheck(OrderRequest request) {
        // Fraud check implementation
        return false;
    }
    
    private PaymentResponse processPayment(OrderRequest request) {
        // Payment processing implementation
        return PaymentResponse.builder()
            .success(true)
            .paymentId(UUID.randomUUID().toString())
            .build();
    }
}
```

---

### 5. Metrics Endpoint Controller

#### MetricsController.java
```java
package com.banking.order.controller;

import com.banking.order.metrics.BusinessMetricsService;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.search.Search;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/metrics")
@RequiredArgsConstructor
@Slf4j
public class MetricsController {
    
    private final MeterRegistry meterRegistry;
    private final BusinessMetricsService metricsService;
    
    /**
     * GET CUSTOM METRICS
     */
    @GetMapping("/business")
    public Map<String, Object> getBusinessMetrics() {
        Map<String, Object> metrics = new HashMap<>();
        
        // Get counters
        metrics.put("totalOrders", getCounterValue("orders.total"));
        metrics.put("successfulOrders", getCounterValue("orders.successful"));
        metrics.put("failedOrders", getCounterValue("orders.failed"));
        metrics.put("fraudRejected", getCounterValue("orders.fraud.rejected"));
        metrics.put("paymentFailed", getCounterValue("payments.failed"));
        metrics.put("rateLimited", getCounterValue("requests.rate.limited"));
        metrics.put("circuitBreakerOpens", getCounterValue("circuitbreaker.open.events"));
        
        // Get summary statistics
        metrics.put("orderAmountAverage", getSummaryAverage("order.amount.distribution"));
        metrics.put("paymentAmountAverage", getSummaryAverage("payment.amount.distribution"));
        
        // Get timer statistics
        metrics.put("orderProcessingP95", getTimerPercentile("order.processing.duration", 0.95));
        metrics.put("paymentProcessingP95", getTimerPercentile("payment.processing.duration", 0.95));
        
        return metrics;
    }
    
    /**
     * GET ALL METRICS
     */
    @GetMapping("/all")
    public Map<String, Object> getAllMetrics() {
        Map<String, Object> allMetrics = new HashMap<>();
        
        Search search = meterRegistry.find(".*");
        search.counters().forEach(counter -> 
            allMetrics.put(counter.getId().getName(), counter.count())
        );
        
        return allMetrics;
    }
    
    /**
     * RESET METRICS
     */
    @PostMapping("/reset")
    public Map<String, String> resetMetrics() {
        log.info("🔄 Resetting metrics");
        // In production, you'd implement proper reset logic
        return Map.of("status", "Metrics reset initiated");
    }
    
    private double getCounterValue(String name) {
        return meterRegistry.find(name).counter().count();
    }
    
    private double getSummaryAverage(String name) {
        return meterRegistry.find(name).summary().mean();
    }
    
    private double getTimerPercentile(String name, double percentile) {
        return meterRegistry.find(name).timer().max(percentile);
    }
}
```

---

### 6. Prometheus Configuration

#### application-prometheus.yml
```yaml
# Prometheus Configuration
management:
  metrics:
    export:
      prometheus:
        enabled: true
        descriptions: true
        step: 1m
  endpoints:
    web:
      exposure:
        include: prometheus,health,info,metrics
    prometheus:
      enabled: true

# Prometheus Scrape Configuration (prometheus.yml)
# global:
#   scrape_interval: 15s
#   evaluation_interval: 15s
# scrape_configs:
#   - job_name: 'order-service'
#     metrics_path: '/actuator/prometheus'
#     static_configs:
#       - targets: ['order-service:8081']
#   - job_name: 'payment-service'
#     metrics_path: '/actuator/prometheus'
#     static_configs:
#       - targets: ['payment-service:8082']
```

---

## 📈 Prometheus Queries & Alerts

### prometheus-rules.yml
```yaml
groups:
  - name: order_service_alerts
    rules:
      # HIGH ORDER FAILURE RATE
      - alert: HighOrderFailureRate
        expr: |
          rate(orders_total{status="failed"}[5m])
          /
          rate(orders_total[5m]) > 0.2
        for: 2m
        labels:
          severity: critical
          service: order-service
        annotations:
          summary: "High order failure rate detected"
          description: "Order failure rate is {{ $value | humanizePercentage }}% over the last 5 minutes"
          
      # HIGH FRAUD RATE
      - alert: HighFraudRate
        expr: rate(orders_fraud_rejected_total[5m]) > 5
        for: 5m
        labels:
          severity: warning
          service: order-service
        annotations:
          summary: "High fraud rate detected"
          description: "{{ $value }} orders per minute are being rejected for fraud"
          
      # SLOW ORDER PROCESSING
      - alert: SlowOrderProcessing
        expr: |
          histogram_quantile(0.95, 
            rate(order_processing_duration_seconds_bucket[5m])
          ) > 2
        for: 5m
        labels:
          severity: warning
          service: order-service
        annotations:
          summary: "Slow order processing detected"
          description: "95th percentile order processing time is {{ $value }}s"
          
      # PAYMENT FAILURE SPIKE
      - alert: PaymentFailureSpike
        expr: rate(payments_failed_total[5m]) > 10
        for: 3m
        labels:
          severity: critical
          service: payment-service
        annotations:
          summary: "Payment failure spike detected"
          description: "Payment failures are spiking at {{ $value }} per minute"
          
      # CIRCUIT BREAKER OPEN
      - alert: CircuitBreakerOpen
        expr: circuitbreaker_open_events_total > 0
        for: 1m
        labels:
          severity: critical
          service: order-service
        annotations:
          summary: "Circuit breaker opened"
          description: "Circuit breaker has opened for service {{ $labels.service }}"
          
      # HIGH MEMORY USAGE
      - alert: HighMemoryUsage
        expr: |
          (jvm_memory_used_bytes{area="heap"} 
           / jvm_memory_max_bytes{area="heap"}) * 100 > 85
        for: 5m
        labels:
          severity: warning
          service: order-service
        annotations:
          summary: "High memory usage"
          description: "Heap memory usage is at {{ $value | humanizePercentage }}%"
          
      # RATE LIMIT EXCEEDED
      - alert: RateLimitExceeded
        expr: rate(requests_rate_limited_total[5m]) > 20
        for: 5m
        labels:
          severity: warning
          service: order-service
        annotations:
          summary: "Rate limit exceeded frequently"
          description: "{{ $value }} requests per minute are being rate limited"
```

---

### 7. Grafana Dashboard Configuration

#### grafana-dashboard.json
```json
{
  "title": "Banking Microservices Monitoring",
  "panels": [
    {
      "title": "Order Processing Rate",
      "targets": [
        {
          "expr": "rate(orders_total[5m])",
          "legendFormat": "{{status}}"
        }
      ],
      "type": "graph",
      "gridPos": {"h": 8, "w": 12, "x": 0, "y": 0}
    },
    {
      "title": "Order Processing Duration (P95)",
      "targets": [
        {
          "expr": "histogram_quantile(0.95, rate(order_processing_duration_seconds_bucket[5m]))",
          "legendFormat": "Processing Time"
        }
      ],
      "type": "graph",
      "gridPos": {"h": 8, "w": 12, "x": 12, "y": 0}
    },
    {
      "title": "Business Metrics",
      "targets": [
        {
          "expr": "orders_total",
          "legendFormat": "Total Orders"
        },
        {
          "expr": "orders_successful",
          "legendFormat": "Successful Orders"
        },
        {
          "expr": "orders_fraud_rejected",
          "legendFormat": "Fraud Rejected"
        }
      ],
      "type": "stat",
      "gridPos": {"h": 4, "w": 24, "x": 0, "y": 8}
    },
    {
      "title": "Order Amount Distribution",
      "targets": [
        {
          "expr": "histogram_quantile(0.5, rate(order_amount_distribution_bucket[5m]))",
          "legendFormat": "P50"
        },
        {
          "expr": "histogram_quantile(0.95, rate(order_amount_distribution_bucket[5m]))",
          "legendFormat": "P95"
        },
        {
          "expr": "histogram_quantile(0.99, rate(order_amount_distribution_bucket[5m]))",
          "legendFormat": "P99"
        }
      ],
      "type": "graph",
      "gridPos": {"h": 8, "w": 12, "x": 0, "y": 12}
    },
    {
      "title": "System Resources",
      "targets": [
        {
          "expr": "process_cpu_usage",
          "legendFormat": "CPU Usage"
        },
        {
          "expr": "jvm_memory_used_bytes / jvm_memory_max_bytes",
          "legendFormat": "Memory Usage"
        }
      ],
      "type": "graph",
      "gridPos": {"h": 8, "w": 12, "x": 12, "y": 12}
    },
    {
      "title": "Service Health",
      "targets": [
        {
          "expr": "health_status{status='UP'}",
          "legendFormat": "UP"
        },
        {
          "expr": "health_status{status='DOWN'}",
          "legendFormat": "DOWN"
        }
      ],
      "type": "stat",
      "gridPos": {"h": 4, "w": 24, "x": 0, "y": 20}
    }
  ]
}
```

---

## 📊 Metrics Flow Diagram

```mermaid
graph TB
    subgraph "Metrics Collection"
        App[Application]
        MRegistry[Micrometer Registry]
        Counters[Counters]
        Timers[Timers]
        Summaries[Distribution Summaries]
        Gauges[Gauges]
    end
    
    subgraph "Export & Scrape"
        Prometheus[Prometheus Server]
        Scrape[Scrape Endpoint<br/>/actuator/prometheus]
        Storage[Time Series DB]
    end
    
    subgraph "Visualization"
        Grafana[Grafana]
        Dashboard[Dashboards]
        Alerts[Alert Manager]
    end
    
    App --> MRegistry
    MRegistry --> Counters
    MRegistry --> Timers
    MRegistry --> Summaries
    MRegistry --> Gauges
    
    Counters --> Scrape
    Timers --> Scrape
    Summaries --> Scrape
    Gauges --> Scrape
    
    Prometheus --> Scrape
    Scrape --> Storage
    Storage --> Prometheus
    
    Grafana --> Prometheus
    Alerts --> Prometheus
```

---

## 🧪 Testing Metrics

### MetricsTest.java
```java
package com.banking.order.metrics;

import com.banking.order.model.OrderRequest;
import com.banking.order.service.OrderServiceWithMetrics;
import io.micrometer.core.instrument.MeterRegistry;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
public class MetricsTest {
    
    @Autowired
    private OrderServiceWithMetrics orderService;
    
    @Autowired
    private MeterRegistry meterRegistry;
    
    @Autowired
    private BusinessMetricsService metricsService;
    
    @Test
    public void testMetricsRecording() {
        // Process some orders
        for (int i = 0; i < 10; i++) {
            OrderRequest request = OrderRequest.builder()
                .customerId("CUST-" + i)
                .amount(new BigDecimal("100" + i))
                .cardNumber("4111111111111111")
                .cvv("123")
                .expiryDate("12/25")
                .build();
            
            orderService.processOrderWithMetrics(request);
        }
        
        // Verify metrics
        double totalOrders = meterRegistry.find("orders.total").counter().count();
        assertThat(totalOrders).isEqualTo(10);
        
        double successfulOrders = meterRegistry.find("orders.successful").counter().count();
        assertThat(successfulOrders).isGreaterThan(0);
    }
    
    @Test
    public void testConcurrentMetrics() throws Exception {
        ExecutorService executor = Executors.newFixedThreadPool(10);
        CompletableFuture[] futures = new CompletableFuture[20];
        
        for (int i = 0; i < 20; i++) {
            final int index = i;
            futures[i] = CompletableFuture.runAsync(() -> {
                OrderRequest request = OrderRequest.builder()
                    .customerId("CONC-" + index)
                    .amount(new BigDecimal("500"))
                    .cardNumber("4111111111111111")
                    .cvv("123")
                    .expiryDate("12/25")
                    .build();
                
                orderService.processOrderWithMetrics(request);
            }, executor);
        }
        
        CompletableFuture.allOf(futures).get(10, TimeUnit.SECONDS);
        
        // Verify metrics under load
        double totalOrders = meterRegistry.find("orders.total").counter().count();
        assertThat(totalOrders).isGreaterThanOrEqualTo(20);
    }
    
    @Test
    public void testMetricsSummary() {
        // Test the metrics summary logging
        metricsService.logMetricsSummary();
        // Verify no exceptions were thrown
    }
}
```

---

## 📈 **Key Metrics to Monitor**

| Category | Metric | Purpose | Alert Threshold |
|----------|--------|---------|-----------------|
| **Business** | Order Success Rate | Transaction health | < 90% |
| **Business** | Fraud Rate | Security | > 5/min |
| **Performance** | Order Processing Time | Latency | P95 > 2s |
| **Performance** | Payment Processing Time | Latency | P95 > 3s |
| **Errors** | Payment Failure Rate | Reliability | > 10/min |
| **Errors** | Circuit Breaker Opens | System health | > 0 |
| **Resources** | Memory Usage | Capacity | > 85% |
| **Resources** | CPU Usage | Capacity | > 80% |
| **Traffic** | Request Rate | Load | > 100/sec |
| **Throttling** | Rate Limit Exceeded | Abuse | > 20/min |

---

## 🎯 **Next Up: Logging Strategies**

We'll cover:
1. **Structured Logging**
2. **Correlation IDs**
3. **Log Aggregation**
4. **Log Analysis**
5. **Centralized Logging**

**Shall I continue with Logging Strategies?** 🚀