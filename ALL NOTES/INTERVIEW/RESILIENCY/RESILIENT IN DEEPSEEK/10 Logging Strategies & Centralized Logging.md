---
notion_page_id: 3f5db6aa-17a8-81df-b23e-d37ed907eb8b
---
# Phase 4: Logging Strategies & Centralized Logging 📝

## Part 3: Structured Logging, Correlation & ELK Stack

Let's implement comprehensive **Logging Strategies** in our banking application for complete observability!

---

## 🎯 What We'll Cover Today

1. **Structured Logging Fundamentals**
2. **Log Correlation with Tracing**
3. **Log Levels & Categories**
4. **ELK Stack Integration**
5. **Log Analysis & Dashboards**
6. **Performance & Security Logging**

---

## 📊 Logging Architecture

```mermaid
graph TB
    subgraph "Application Layer"
        App1[Order Service]
        App2[Payment Service]
        App3[Fraud Service]
        App4[Notification Service]
    end
    
    subgraph "Log Collection"
        Filebeat1[Filebeat<br/>Order Logs]
        Filebeat2[Filebeat<br/>Payment Logs]
        Filebeat3[Filebeat<br/>Fraud Logs]
        Filebeat4[Filebeat<br/>Notification Logs]
    end
    
    subgraph "Log Processing"
        Kafka[Kafka<br/>Log Buffer]
        Logstash[Logstash<br/>Parse & Enrich]
    end
    
    subgraph "Storage & Search"
        Elasticsearch[Elasticsearch<br/>Index & Store]
        Kibana[Kibana<br/>Visualization]
    end
    
    App1 -->|JSON Logs| Filebeat1
    App2 -->|JSON Logs| Filebeat2
    App3 -->|JSON Logs| Filebeat3
    App4 -->|JSON Logs| Filebeat4
    
    Filebeat1 --> Kafka
    Filebeat2 --> Kafka
    Filebeat3 --> Kafka
    Filebeat4 --> Kafka
    
    Kafka --> Logstash
    Logstash --> Elasticsearch
    Elasticsearch --> Kibana
    
    style App1 fill:#4ECDC4
    style App2 fill:#45B7D1
    style App3 fill:#96CEB4
    style App4 fill:#F9CA24
    style Elasticsearch fill:#FF6B6B
    style Kibana fill:#DDA0DD
```

---

## 🏦 Banking Application Logging Implementation

### 1. Logging Configuration

#### logback-spring.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
    <!-- Include default Spring Boot configuration -->
    <include resource="org/springframework/boot/logging/logback/base.xml"/>
    
    <!-- JSON Layout for structured logging -->
    <appender name="JSON_CONSOLE" class="ch.qos.logback.core.ConsoleAppender">
        <encoder class="net.logstash.logback.encoder.LoggingEventCompositeJsonEncoder">
            <providers>
                <!-- Include standard MDC fields -->
                <mdc/>
                
                <!-- Include trace/span IDs -->
                <mdc>
                    <includeMdcKeyName>traceId</includeMdcKeyName>
                    <includeMdcKeyName>spanId</includeMdcKeyName>
                    <includeMdcKeyName>parentId</includeMdcKeyName>
                    <includeMdcKeyName>baggage</includeMdcKeyName>
                </mdc>
                
                <!-- Include standard fields -->
                <timestamp>
                    <fieldName>timestamp</fieldName>
                    <pattern>yyyy-MM-dd'T'HH:mm:ss.SSSZ</pattern>
                </timestamp>
                
                <version/>
                <threadName/>
                <loggerName>
                    <fieldName>logger</fieldName>
                </loggerName>
                <logLevel>
                    <fieldName>level</fieldName>
                </logLevel>
                <message/>
                <stackTrace/>
                
                <!-- Custom fields -->
                <arguments>
                    <includeNonStructuredArguments>false</includeNonStructuredArguments>
                </arguments>
                
                <!-- Context fields -->
                <context>
                    <includeContext>true</includeContext>
                </context>
            </providers>
            
            <!-- Custom JSON field mapping -->
            <jsonGeneratorDecorator class="net.logstash.logback.decorate.PrettyPrintingJsonGeneratorDecorator"/>
        </encoder>
    </appender>
    
    <!-- File appender for JSON logs -->
    <appender name="JSON_FILE" class="ch.qos.logback.core.rolling.RollingFileAppender">
        <file>${LOG_PATH:-logs}/order-service.json</file>
        <rollingPolicy class="ch.qos.logback.core.rolling.TimeBasedRollingPolicy">
            <fileNamePattern>${LOG_PATH:-logs}/order-service-%d{yyyy-MM-dd}.json.gz</fileNamePattern>
            <maxHistory>30</maxHistory>
            <totalSizeCap>10GB</totalSizeCap>
        </rollingPolicy>
        <encoder class="net.logstash.logback.encoder.LoggingEventCompositeJsonEncoder">
            <providers>
                <mdc/>
                <timestamp/>
                <version/>
                <threadName/>
                <loggerName/>
                <logLevel/>
                <message/>
                <stackTrace/>
            </providers>
        </encoder>
    </appender>
    
    <!-- File appender for plain logs (human readable) -->
    <appender name="PLAIN_FILE" class="ch.qos.logback.core.rolling.RollingFileAppender">
        <file>${LOG_PATH:-logs}/order-service.log</file>
        <rollingPolicy class="ch.qos.logback.core.rolling.TimeBasedRollingPolicy">
            <fileNamePattern>${LOG_PATH:-logs}/order-service-%d{yyyy-MM-dd}.log.gz</fileNamePattern>
            <maxHistory>30</maxHistory>
            <totalSizeCap>10GB</totalSizeCap>
        </rollingPolicy>
        <encoder>
            <pattern>%d{yyyy-MM-dd HH:mm:ss.SSS} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>
    
    <!-- Log levels -->
    <logger name="com.banking.order" level="DEBUG" additivity="false">
        <appender-ref ref="JSON_CONSOLE"/>
        <appender-ref ref="JSON_FILE"/>
        <appender-ref ref="PLAIN_FILE"/>
    </logger>
    
    <logger name="org.springframework.web" level="INFO"/>
    <logger name="org.springframework.cloud.sleuth" level="DEBUG"/>
    <logger name="io.github.resilience4j" level="DEBUG"/>
    
    <!-- Root logger -->
    <root level="INFO">
        <appender-ref ref="JSON_CONSOLE"/>
        <appender-ref ref="JSON_FILE"/>
        <appender-ref ref="PLAIN_FILE"/>
    </root>
</configuration>
```

### 2. Structured Logging Service

#### StructuredLogger.java
```java
package com.banking.order.logging;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.MDC;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * STRUCTURED LOGGING SERVICE
 * Provides structured logging with consistent fields
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class StructuredLogger {
    
    private final ObjectMapper objectMapper;
    
    /**
     * LOG BUSINESS EVENT
     */
    public void logBusinessEvent(String eventType, String message, Map<String, Object> context) {
        LogEntry logEntry = LogEntry.builder()
            .timestamp(Instant.now())
            .level("INFO")
            .logger("BUSINESS")
            .eventType(eventType)
            .message(message)
            .context(context)
            .correlationId(MDC.get("correlation-id"))
            .traceId(MDC.get("traceId"))
            .spanId(MDC.get("spanId"))
            .build();
        
        log.info("BUSINESS_EVENT: {}", toJson(logEntry));
    }
    
    /**
     * LOG ORDER EVENT
     */
    public void logOrderEvent(String orderId, String status, String customerId, 
                              BigDecimal amount, Map<String, Object> details) {
        Map<String, Object> context = new HashMap<>();
        context.put("orderId", orderId);
        context.put("status", status);
        context.put("customerId", customerId);
        context.put("amount", amount);
        context.put("details", details);
        
        logBusinessEvent("ORDER_" + status.toUpperCase(), 
            String.format("Order %s status changed to %s", orderId, status), 
            context);
    }
    
    /**
     * LOG PAYMENT EVENT
     */
    public void logPaymentEvent(String paymentId, String orderId, String status,
                               BigDecimal amount, Map<String, Object> details) {
        Map<String, Object> context = new HashMap<>();
        context.put("paymentId", paymentId);
        context.put("orderId", orderId);
        context.put("status", status);
        context.put("amount", amount);
        context.put("details", details);
        
        logBusinessEvent("PAYMENT_" + status.toUpperCase(),
            String.format("Payment %s for order %s: %s", paymentId, orderId, status),
            context);
    }
    
    /**
     * LOG FRAUD EVENT
     */
    public void logFraudEvent(String orderId, String customerId, BigDecimal amount,
                             String reason, int riskScore) {
        Map<String, Object> context = new HashMap<>();
        context.put("orderId", orderId);
        context.put("customerId", customerId);
        context.put("amount", amount);
        context.put("reason", reason);
        context.put("riskScore", riskScore);
        context.put("timestamp", Instant.now());
        
        logBusinessEvent("FRAUD_DETECTED",
            String.format("Fraud detected for order %s (risk score: %d)", orderId, riskScore),
            context);
    }
    
    /**
     * LOG PERFORMANCE EVENT
     */
    public void logPerformanceEvent(String operation, long durationMs, 
                                   Map<String, Object> tags) {
        Map<String, Object> context = new HashMap<>();
        context.put("operation", operation);
        context.put("durationMs", durationMs);
        context.put("threshold", tags.getOrDefault("threshold", "N/A"));
        context.put("timestamp", Instant.now());
        
        if (durationMs > 2000) {
            logBusinessEvent("PERFORMANCE_WARNING",
                String.format("Slow operation: %s took %dms", operation, durationMs),
                context);
        } else {
            logBusinessEvent("PERFORMANCE",
                String.format("Operation %s completed in %dms", operation, durationMs),
                context);
        }
    }
    
    /**
     * LOG SECURITY EVENT
     */
    public void logSecurityEvent(String eventType, String message, 
                                 String userId, String ipAddress,
                                 Map<String, Object> details) {
        Map<String, Object> context = new HashMap<>();
        context.put("userId", userId);
        context.put("ipAddress", ipAddress);
        context.put("details", details);
        context.put("timestamp", Instant.now());
        
        logBusinessEvent("SECURITY_" + eventType.toUpperCase(),
            String.format("Security event: %s (user: %s)", message, userId),
            context);
    }
    
    /**
     * LOG RESILIENCE EVENT
     */
    public void logResilienceEvent(String type, String service, String action,
                                  String result, Map<String, Object> metrics) {
        Map<String, Object> context = new HashMap<>();
        context.put("type", type);
        context.put("service", service);
        context.put("action", action);
        context.put("result", result);
        context.put("metrics", metrics);
        context.put("timestamp", Instant.now());
        
        logBusinessEvent("RESILIENCE_" + type.toUpperCase(),
            String.format("Resilience event: %s action for service %s: %s", 
                type, service, result),
            context);
    }
    
    /**
     * CONVERT TO JSON
     */
    private String toJson(Object object) {
        try {
            return objectMapper.writeValueAsString(object);
        } catch (Exception e) {
            return object.toString();
        }
    }
}
```

### 3. Log Entry Model

#### LogEntry.java
```java
package com.banking.order.logging;

import lombok.Builder;
import lombok.Data;

import java.time.Instant;
import java.util.Map;

@Data
@Builder
public class LogEntry {
    private Instant timestamp;
    private String level;
    private String logger;
    private String eventType;
    private String message;
    private Map<String, Object> context;
    
    // Correlation fields
    private String correlationId;
    private String traceId;
    private String spanId;
    private String parentId;
    
    // Additional context
    private String service;
    private String host;
    private String environment;
    private String version;
}
```

### 4. Logging Aspect for Automatic Logging

#### LoggingAspect.java
```java
package com.banking.order.logging;

import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.slf4j.MDC;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

/**
 * LOGGING ASPECT
 * Automatically logs method entry/exit with parameters
 */
@Aspect
@Component
@Slf4j
@RequiredArgsConstructor
public class LoggingAspect {
    
    private final ObjectMapper objectMapper;
    private final StructuredLogger structuredLogger;
    
    /**
     * LOG ORDER SERVICE METHODS
     */
    @Around("execution(* com.banking.order.service.OrderService.*(..))")
    public Object logOrderService(ProceedingJoinPoint joinPoint) throws Throwable {
        String methodName = joinPoint.getSignature().getName();
        String className = joinPoint.getTarget().getClass().getSimpleName();
        
        // Log entry
        Map<String, Object> entryContext = new HashMap<>();
        entryContext.put("method", methodName);
        entryContext.put("class", className);
        entryContext.put("timestamp", Instant.now());
        
        // Extract and log parameters
        Object[] args = joinPoint.getArgs();
        for (int i = 0; i < args.length; i++) {
            if (args[i] instanceof OrderRequest) {
                OrderRequest request = (OrderRequest) args[i];
                entryContext.put("customerId", request.getCustomerId());
                entryContext.put("amount", request.getAmount());
                entryContext.put("orderType", "NEW_ORDER");
            }
        }
        
        log.info("🔵 Method Entry: {}.{}", className, methodName);
        structuredLogger.logBusinessEvent("METHOD_ENTRY", 
            String.format("Entering %s.%s", className, methodName), 
            entryContext);
        
        long startTime = System.currentTimeMillis();
        try {
            Object result = joinPoint.proceed();
            
            // Log exit
            long duration = System.currentTimeMillis() - startTime;
            Map<String, Object> exitContext = new HashMap<>();
            exitContext.put("duration", duration);
            exitContext.put("success", true);
            
            if (result instanceof OrderResponse) {
                OrderResponse response = (OrderResponse) result;
                exitContext.put("orderId", response.getOrderId());
                exitContext.put("status", response.getStatus());
            }
            
            log.info("✅ Method Exit: {}.{} ({}ms)", className, methodName, duration);
            structuredLogger.logBusinessEvent("METHOD_EXIT",
                String.format("Exiting %s.%s (success)", className, methodName),
                exitContext);
            
            // Log performance if slow
            if (duration > 2000) {
                structuredLogger.logPerformanceEvent(
                    String.format("%s.%s", className, methodName),
                    duration,
                    Map.of("threshold", "2s")
                );
            }
            
            return result;
            
        } catch (Exception e) {
            // Log error
            long duration = System.currentTimeMillis() - startTime;
            Map<String, Object> errorContext = new HashMap<>();
            errorContext.put("duration", duration);
            errorContext.put("error", e.getMessage());
            errorContext.put("errorType", e.getClass().getSimpleName());
            
            log.error("❌ Method Error: {}.{} - {}", className, methodName, e.getMessage(), e);
            structuredLogger.logBusinessEvent("METHOD_ERROR",
                String.format("Error in %s.%s: %s", className, methodName, e.getMessage()),
                errorContext);
            
            throw e;
        }
    }
    
    /**
     * LOG PAYMENT SERVICE METHODS
     */
    @Around("execution(* com.banking.order.client.PaymentServiceClient.*(..))")
    public Object logPaymentClient(ProceedingJoinPoint joinPoint) throws Throwable {
        String methodName = joinPoint.getSignature().getName();
        long startTime = System.currentTimeMillis();
        
        try {
            Object result = joinPoint.proceed();
            long duration = System.currentTimeMillis() - startTime;
            
            structuredLogger.logPerformanceEvent(
                "PaymentClient." + methodName,
                duration,
                Map.of("success", true)
            );
            
            return result;
            
        } catch (Exception e) {
            long duration = System.currentTimeMillis() - startTime;
            structuredLogger.logPerformanceEvent(
                "PaymentClient." + methodName,
                duration,
                Map.of("success", false, "error", e.getMessage())
            );
            throw e;
        }
    }
}
```

### 5. Correlation ID Filter

#### CorrelationIdFilter.java
```java
package com.banking.order.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.MDC;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.util.UUID;

/**
 * CORRELATION ID FILTER
 * Adds correlation ID for request tracing across services
 */
@Component
@Slf4j
public class CorrelationIdFilter implements Filter {
    
    private static final String CORRELATION_ID_HEADER = "X-Correlation-ID";
    private static final String MDC_CORRELATION_ID = "correlation-id";
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, 
                        FilterChain chain) throws IOException {
        
        try {
            HttpServletRequest httpRequest = (HttpServletRequest) request;
            
            // Extract or generate correlation ID
            String correlationId = httpRequest.getHeader(CORRELATION_ID_HEADER);
            if (correlationId == null || correlationId.isEmpty()) {
                correlationId = UUID.randomUUID().toString();
            }
            
            // Add to MDC
            MDC.put(MDC_CORRELATION_ID, correlationId);
            
            // Add response header
            if (response instanceof HttpServletResponse) {
                ((HttpServletResponse) response).setHeader(CORRELATION_ID_HEADER, correlationId);
            }
            
            // Log request with correlation ID
            log.info("📝 Incoming Request: {} {} (Correlation ID: {})",
                httpRequest.getMethod(),
                httpRequest.getRequestURI(),
                correlationId);
            
            chain.doFilter(request, response);
            
        } finally {
            // Clear MDC
            MDC.remove(MDC_CORRELATION_ID);
        }
    }
}
```

### 6. Service Implementation with Logging

#### OrderServiceWithLogging.java
```java
package com.banking.order.service;

import com.banking.order.logging.StructuredLogger;
import com.banking.order.model.OrderRequest;
import com.banking.order.model.OrderResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.MDC;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Service
@Slf4j
@RequiredArgsConstructor
public class OrderServiceWithLogging {
    
    private final StructuredLogger structuredLogger;
    private final PaymentServiceClient paymentServiceClient;
    private final FraudServiceClient fraudServiceClient;
    
    /**
     * PROCESS ORDER WITH COMPREHENSIVE LOGGING
     */
    public OrderResponse processOrderWithLogging(OrderRequest request) {
        String orderId = UUID.randomUUID().toString();
        String correlationId = MDC.get("correlation-id");
        
        // Set correlation ID for this request
        Map<String, Object> context = new HashMap<>();
        context.put("orderId", orderId);
        context.put("correlationId", correlationId);
        context.put("customerId", request.getCustomerId());
        context.put("amount", request.getAmount());
        context.put("startTime", Instant.now());
        
        log.info("🔄 Starting order processing: {}", orderId);
        structuredLogger.logBusinessEvent("ORDER_START", 
            String.format("Starting order %s for customer %s", 
                orderId, request.getCustomerId()), 
            context);
        
        try {
            // STEP 1: Validate order
            log.debug("Validating order: {}", orderId);
            validateOrder(request);
            structuredLogger.logBusinessEvent("ORDER_VALIDATED",
                String.format("Order %s validated", orderId),
                context);
            
            // STEP 2: Fraud check with logging
            log.info("🔍 Checking fraud for order: {}", orderId);
            Map<String, Object> fraudContext = new HashMap<>(context);
            fraudContext.put("fraudCheckTime", Instant.now());
            
            boolean isFraudulent = performFraudCheck(request);
            if (isFraudulent) {
                log.warn("🚨 Fraud detected for order: {}", orderId);
                structuredLogger.logFraudEvent(
                    orderId,
                    request.getCustomerId(),
                    request.getAmount(),
                    "Fraud detection triggered",
                    75
                );
                
                return OrderResponse.builder()
                    .orderId(orderId)
                    .status(OrderStatus.FRAUD_REJECTED)
                    .message("Order rejected due to fraud detection")
                    .build();
            }
            log.info("✅ Fraud check passed for order: {}", orderId);
            structuredLogger.logBusinessEvent("FRAUD_CHECK_PASSED",
                String.format("Fraud check passed for order %s", orderId),
                context);
            
            // STEP 3: Process payment with logging
            log.info("💰 Processing payment for order: {}", orderId);
            Map<String, Object> paymentContext = new HashMap<>(context);
            paymentContext.put("paymentStartTime", Instant.now());
            
            long paymentStart = System.currentTimeMillis();
            PaymentResponse paymentResponse = processPayment(request);
            long paymentDuration = System.currentTimeMillis() - paymentStart;
            
            structuredLogger.logPaymentEvent(
                paymentResponse.getPaymentId(),
                orderId,
                paymentResponse.isSuccess() ? "SUCCESS" : "FAILED",
                request.getAmount(),
                Map.of("duration", paymentDuration, "timestamp", Instant.now())
            );
            
            if (!paymentResponse.isSuccess()) {
                log.error("❌ Payment failed for order: {}", orderId);
                structuredLogger.logBusinessEvent("PAYMENT_FAILED",
                    String.format("Payment failed for order %s: %s", 
                        orderId, paymentResponse.getErrorMessage()),
                    context);
                
                return OrderResponse.builder()
                    .orderId(orderId)
                    .status(OrderStatus.PAYMENT_FAILED)
                    .message("Payment failed: " + paymentResponse.getErrorMessage())
                    .build();
            }
            log.info("✅ Payment successful for order: {}", orderId);
            
            // STEP 4: Complete order
            OrderResponse response = OrderResponse.builder()
                .orderId(orderId)
                .status(OrderStatus.COMPLETED)
                .paymentReference(paymentResponse.getPaymentId())
                .message("Order processed successfully")
                .build();
            
            context.put("completionTime", Instant.now());
            structuredLogger.logOrderEvent(
                orderId,
                "COMPLETED",
                request.getCustomerId(),
                request.getAmount(),
                Map.of(
                    "paymentId", paymentResponse.getPaymentId(),
                    "completionTime", Instant.now()
                )
            );
            
            log.info("✅ Order {} completed successfully", orderId);
            return response;
            
        } catch (Exception e) {
            log.error("💥 Order processing failed: {}", orderId, e);
            structuredLogger.logBusinessEvent("ORDER_FAILED",
                String.format("Order %s failed: %s", orderId, e.getMessage()),
                context);
            
            return OrderResponse.builder()
                .orderId(orderId)
                .status(OrderStatus.FAILED)
                .message("Order processing failed: " + e.getMessage())
                .build();
        }
    }
    
    private void validateOrder(OrderRequest request) {
        log.debug("Validating order request: {}", request);
        
        // Validation logic
        if (request.getAmount() == null || request.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            log.warn("Invalid amount: {}", request.getAmount());
            throw new IllegalArgumentException("Invalid amount");
        }
        
        if (request.getCustomerId() == null || request.getCustomerId().isEmpty()) {
            log.warn("Missing customer ID");
            throw new IllegalArgumentException("Customer ID is required");
        }
        
        log.debug("Order validation successful");
    }
    
    private boolean performFraudCheck(OrderRequest request) {
        // Fraud check implementation
        log.debug("Fraud check for customer: {}", request.getCustomerId());
        return false;
    }
    
    private PaymentResponse processPayment(OrderRequest request) {
        // Payment processing implementation
        log.debug("Processing payment for amount: {}", request.getAmount());
        return PaymentResponse.builder()
            .success(true)
            .paymentId(UUID.randomUUID().toString())
            .build();
    }
}
```

---

## 📊 Log Aggregation Configuration

### filebeat.yml (Filebeat Configuration)
```yaml
# Filebeat Configuration for Log Shipping
filebeat.inputs:
  - type: container
    paths:
      - /var/lib/docker/containers/*/*.log
    json:
      keys_under_root: true
      add_error_key: true
      message_key: log
    processors:
      - add_kubernetes_metadata:
          host: ${NODE_NAME}
          matchers:
          - logs_path:
              logs_path: "/var/log/containers/"

  - type: filestream
    enabled: true
    paths:
      - /var/log/order-service/*.json
    parsers:
      - ndjson:
          target: ""
    fields:
      service: order-service
      environment: production
    fields_under_root: true

# Output to Kafka
output.kafka:
  hosts: ["kafka:9092"]
  topic: "application-logs"
  codec.json:
    pretty: false

# Output to Elasticsearch (for testing)
# output.elasticsearch:
#   hosts: ["elasticsearch:9200"]
#   index: "order-service-%{+yyyy.MM.dd}"
```

### logstash.conf (Logstash Configuration)
```ruby
# Logstash Configuration for Log Processing
input {
  kafka {
    bootstrap_servers => "kafka:9092"
    topics => ["application-logs"]
    consumer_threads => 5
    decorate_events => true
    codec => json
  }
}

filter {
  # Parse timestamp
  date {
    match => ["timestamp", "ISO8601"]
    target => "@timestamp"
  }
  
  # Extract business fields
  if [eventType] {
    mutate {
      add_field => { "event_category" => "%{eventType}" }
    }
  }
  
  # Extract correlation IDs
  if [correlation-id] {
    mutate {
      add_field => { "correlation_id" => "%{[correlation-id]}" }
    }
  }
  
  # Add service metadata
  if [service] {
    mutate {
      add_field => { "service_name" => "%{service}" }
    }
  }
  
  # Parse context fields
  if [context] {
    json {
      source => "context"
      target => "context_parsed"
    }
  }
  
  # Extract order information
  if [context][orderId] {
    mutate {
      add_field => { "order_id" => "%{[context][orderId]}" }
    }
  }
  
  # Extract customer information
  if [context][customerId] {
    mutate {
      add_field => { "customer_id" => "%{[context][customerId]}" }
    }
  }
  
  # Remove sensitive data
  mutate {
    remove_field => ["context.password", "context.cvv", "context.cardNumber"]
  }
  
  # Add geolocation for IP addresses
  if [ipAddress] {
    geoip {
      source => "ipAddress"
      target => "geoip"
    }
  }
}

output {
  elasticsearch {
    hosts => ["elasticsearch:9200"]
    index => "logs-order-service-%{+YYYY.MM.dd}"
    document_type => "_doc"
    user => "elastic"
    password => "changeme"
  }
  
  # Debug output
  stdout {
    codec => rubydebug
  }
}
```

### kibana.yml (Kibana Configuration)
```yaml
# Kibana Configuration
server:
  name: kibana
  host: "0.0.0.0"
  port: 5601

elasticsearch:
  hosts: ["http://elasticsearch:9200"]
  username: "elastic"
  password: "changeme"

xpack:
  security:
    enabled: true
  monitoring:
    enabled: true
  graph:
    enabled: true
  ml:
    enabled: true
```

---

## 📊 Log Analysis & Dashboards

### Kibana Dashboard Configuration

#### logs-dashboard.ndjson
```json
[
  {
    "type": "dashboard",
    "attributes": {
      "title": "Banking Application Logs Dashboard",
      "panels": [
        {
          "id": "1",
          "type": "visualization",
          "panelConfig": {
            "title": "Log Volume Over Time",
            "visualization": "line",
            "query": "{\"query\":{\"match_all\":{}}}"
          }
        },
        {
          "id": "2",
          "type": "visualization",
          "panelConfig": {
            "title": "Log Levels Distribution",
            "visualization": "pie",
            "query": "{\"query\":{\"match_all\":{}}}"
          }
        },
        {
          "id": "3",
          "type": "visualization",
          "panelConfig": {
            "title": "Error Logs by Service",
            "visualization": "bar",
            "query": "{\"query\":{\"bool\":{\"must\":[{\"match\":{\"level\":\"ERROR\"}}]}}}"
          }
        },
        {
          "id": "4",
          "type": "visualization",
          "panelConfig": {
            "title": "Business Events Timeline",
            "visualization": "timeline",
            "query": "{\"query\":{\"match\":{\"eventType\":\"*\"}}}"
          }
        },
        {
          "id": "5",
          "type": "search",
          "panelConfig": {
            "title": "Recent Error Logs",
            "query": "{\"query\":{\"bool\":{\"must\":[{\"match\":{\"level\":\"ERROR\"}}]}},\"sort\":[{\"@timestamp\":\"desc\"}]}"
          }
        }
      ]
    }
  }
]
```

### Elasticsearch Queries

#### Elasticsearch Queries for Log Analysis
```json
// 1. Find all errors from last hour
GET logs-order-service-*/_search
{
  "query": {
    "bool": {
      "must": [
        {"term": {"level": "ERROR"}},
        {"range": {"@timestamp": {"gte": "now-1h"}}}
      ]
    }
  },
  "sort": [{"@timestamp": "desc"}],
  "size": 100
}

// 2. Analyze order success rate
GET logs-order-service-*/_search
{
  "query": {
    "terms": {"eventType": ["ORDER_SUCCESS", "ORDER_FAILED"]}
  },
  "aggs": {
    "status_counts": {
      "terms": {"field": "eventType", "size": 10}
    },
    "over_time": {
      "date_histogram": {
        "field": "@timestamp",
        "fixed_interval": "1h"
      },
      "aggs": {
        "status_counts": {
          "terms": {"field": "eventType"}
        }
      }
    }
  }
}

// 3. Find correlated logs by trace ID
GET logs-order-service-*/_search
{
  "query": {
    "term": {"traceId": "abc123def456"}
  },
  "sort": [{"@timestamp": "asc"}],
  "size": 1000
}

// 4. Analyze payment processing duration
GET logs-order-service-*/_search
{
  "query": {
    "match": {"eventType": "PAYMENT_SUCCESS"}
  },
  "aggs": {
    "duration_stats": {
      "stats": {"field": "context.duration"}
    },
    "duration_percentiles": {
      "percentiles": {"field": "context.duration", "percents": [50, 95, 99]}
    }
  }
}

// 5. Detect fraud patterns
GET logs-order-service-*/_search
{
  "query": {
    "bool": {
      "must": [
        {"term": {"eventType": "FRAUD_DETECTED"}},
        {"range": {"@timestamp": {"gte": "now-24h"}}}
      ]
    }
  },
  "aggs": {
    "fraud_by_customer": {
      "terms": {"field": "context.customerId", "size": 10}
    },
    "fraud_by_amount": {
      "histogram": {"field": "context.amount", "interval": 1000}
    }
  }
}
```

---

## 📈 Logging Best Practices

```mermaid
graph TB
    subgraph "Logging Best Practices"
        BP1[1. Use Structured Logging<br/>JSON Format]
        BP2[2. Include Correlation IDs<br/>Trace Across Services]
        BP3[3. Use Appropriate Levels<br/>DEBUG, INFO, WARN, ERROR]
        BP4[4. Include Context<br/>Business & Technical]
        BP5[5. Avoid Sensitive Data<br/>Mask PII, Passwords]
        BP6[6. Log Business Events<br/>Not Just Technical]
        BP7[7. Use MDC<br/>For Thread Context]
        BP8[8. Log Performance<br/>Track Slow Operations]
        BP9[9. Centralized Logging<br/>Aggregate All Services]
        BP10[10. Log Analysis<br/>Dashboards & Alerts]
    end
    
    BP1 --> BP2
    BP2 --> BP3
    BP3 --> BP4
    BP4 --> BP5
    BP5 --> BP6
    BP6 --> BP7
    BP7 --> BP8
    BP8 --> BP9
    BP9 --> BP10
    
    style BP1 fill:#4ECDC4
    style BP2 fill:#45B7D1
    style BP3 fill:#96CEB4
    style BP4 fill:#F9CA24
    style BP5 fill:#FF6B6B
```

### Log Level Strategy
```yaml
# Recommended Log Levels
logging:
  level:
    # Development/Test
    com.banking.order: DEBUG
    
    # Production
    com.banking.order: INFO
    com.banking.order.service.OrderService: INFO
    com.banking.order.client: DEBUG
    
    # Business events always INFO
    com.banking.order.logging.StructuredLogger: INFO
    
    # Performance monitoring
    com.banking.order.metrics: DEBUG
    
    # Security events always INFO
    com.banking.order.security: INFO
```

---

## 🧪 Testing Logging

### LoggingTest.java
```java
package com.banking.order.logging;

import com.banking.order.model.OrderRequest;
import com.banking.order.service.OrderServiceWithLogging;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class LoggingTest {
    
    @Autowired
    private OrderServiceWithLogging orderService;
    
    @Autowired
    private StructuredLogger structuredLogger;
    
    @Test
    public void testLogging() {
        OrderRequest request = OrderRequest.builder()
            .customerId("CUST-12345")
            .amount(new BigDecimal("1500.00"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .build();
        
        var response = orderService.processOrderWithLogging(request);
        System.out.println("Order processed: " + response);
    }
    
    @Test
    public void testConcurrentLogging() throws Exception {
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
                
                orderService.processOrderWithLogging(request);
            }, executor);
        }
        
        CompletableFuture.allOf(futures).get(10, TimeUnit.SECONDS);
    }
    
    @Test
    public void testStructuredLogging() {
        // Test business events
        structuredLogger.logBusinessEvent("TEST_EVENT", "Test message", 
            Map.of("key", "value"));
        
        // Test order events
        structuredLogger.logOrderEvent("ORD-123", "PROCESSED", "CUST-456", 
            new BigDecimal("1000"), Map.of("test", true));
        
        // Test payment events
        structuredLogger.logPaymentEvent("PAY-789", "ORD-123", "SUCCESS", 
            new BigDecimal("1000"), Map.of("test", true));
        
        // Test fraud events
        structuredLogger.logFraudEvent("ORD-123", "CUST-456", 
            new BigDecimal("1000"), "Test reason", 75);
        
        // Test performance events
        structuredLogger.logPerformanceEvent("test.operation", 2500, 
            Map.of("threshold", "2s"));
        
        // Test security events
        structuredLogger.logSecurityEvent("AUTH_SUCCESS", "User logged in",
            "user123", "192.168.1.1", Map.of("test", true));
    }
}
```

---

## 🎯 **Key Takeaways - Logging**

### Benefits:
1. **Complete Visibility** - Know what's happening in your system
2. **Error Investigation** - Debug issues quickly
3. **Business Intelligence** - Track business metrics
4. **Security Auditing** - Monitor security events
5. **Performance Analysis** - Track response times

### Best Practices:
1. **Use Structured Logging** - JSON format for easy parsing
2. **Include Correlation IDs** - Track requests across services
3. **Use Appropriate Log Levels** - Don't log too much or too little
4. **Mask Sensitive Data** - Never log passwords, CVVs, etc.
5. **Log Business Events** - Track what matters to the business
6. **Centralize Logs** - Aggregate logs from all services
7. **Monitor Logs** - Set up alerts for patterns
8. **Rotate Logs** - Prevent disk full issues

---

## 📊 **Phase 4 Complete!**

We've covered all topics in Phase 4:

1. ✅ **Distributed Tracing** - Spring Cloud Sleuth & Zipkin
2. ✅ **Metrics & Monitoring** - Micrometer & Prometheus
3. ✅ **Logging Strategies** - Structured & Centralized Logging

```mermaid
graph TB
    subgraph "Phase 4: Observability Complete"
        Tracing[Distributed Tracing<br/>End-to-End Visibility]
        Metrics[Metrics & Monitoring<br/>Performance Tracking]
        Logging[Logging Strategies<br/>Complete Audit Trail]
    end
    
    subgraph "Combined Observability"
        Result[Complete Observability<br/>Stack]
    end
    
    Tracing --> Result
    Metrics --> Result
    Logging --> Result
    
    Result --> Next[Phase 5: Production<br/>Hardening]
    
    style Tracing fill:#4ECDC4
    style Metrics fill:#45B7D1
    style Logging fill:#96CEB4
    style Result fill:#90EE90
    style Next fill:#FFD93D
```

---

## 🚀 **Next: Phase 5 - Production Hardening**

We'll cover:
1. **Performance Testing**
2. **Chaos Engineering**
3. **Deployment Strategies**
4. **Database Resilience**
5. **Security Hardening**

**Shall I continue with Production Hardening?** 🚀