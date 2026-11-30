---
notion_page_id: 3f5db6aa-17a8-81f0-86ec-fcf5fbbbb55d
---
# Phase 3: Health Checks & Readiness Probes 🏥

## Part 5: Health Checks, Liveness & Readiness Probes

Let's implement comprehensive **Health Checks** in our banking application for proper service monitoring and orchestration!

---

## 🎯 What We'll Cover Today

1. **Health Check Fundamentals**
2. **Liveness vs Readiness Probes**
3. **Custom Health Indicators**
4. **Dependency Health Checks**
5. **Health Check Aggregation**
6. **Kubernetes Integration**
7. **Advanced Health Monitoring**

---

## 📊 Health Check Architecture

```mermaid
graph TB
    subgraph "Health Check Hierarchy"
        System[System Health] --> Core[Core Services]
        System --> Dependencies[External Dependencies]
        System --> Resources[System Resources]
        
        Core --> Payment[Payment Service]
        Core --> Fraud[Fraud Service]
        Core --> Account[Account Service]
        
        Dependencies --> DB[(Database)]
        Dependencies --> Redis[(Redis Cache)]
        Dependencies --> Kafka[Kafka Queue]
        Dependencies --> API[External APIs]
        
        Resources --> CPU[CPU Usage]
        Resources --> MEM[Memory Usage]
        Resources --> DISK[Disk Space]
        Resources --> THREAD[Thread Pools]
    end
    
    subgraph "Probe Types"
        Liveness[Liveness Probe<br/>Is App Alive?]
        Readiness[Readiness Probe<br/>Can App Serve Traffic?]
        Startup[Startup Probe<br/>Is App Initialized?]
    end
    
    Liveness --> Core
    Readiness --> Dependencies
    Readiness --> Resources
    Startup --> Core
    
    style Liveness fill:#90EE90
    style Readiness fill:#4ECDC4
    style Startup fill:#45B7D1
```

---

## 🏦 Banking Health Check Implementation

### 1. Custom Health Indicators

#### CustomHealthIndicators.java
```java
package com.banking.order.health;

import io.micrometer.core.instrument.MeterRegistry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.boot.actuate.health.Status;
import org.springframework.stereotype.Component;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;
import java.lang.management.OperatingSystemMXBean;
import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * CUSTOM HEALTH INDICATORS
 * Provides detailed health information for the banking service
 */
@Component
@Slf4j
@RequiredArgsConstructor
public class CustomHealthIndicators {
    
    private final MeterRegistry meterRegistry;
    private final ConcurrentHashMap<String, ComponentHealth> componentHealth = new ConcurrentHashMap<>();
    
    /**
     * PAYMENT SERVICE HEALTH INDICATOR
     */
    @Component
    public static class PaymentServiceHealthIndicator implements HealthIndicator {
        
        private final PaymentServiceClient paymentServiceClient;
        private final MeterRegistry meterRegistry;
        private final AtomicLong lastCheckTime = new AtomicLong(0);
        private Health cachedHealth = Health.unknown().build();
        
        public PaymentServiceHealthIndicator(PaymentServiceClient client, MeterRegistry registry) {
            this.paymentServiceClient = client;
            this.meterRegistry = registry;
        }
        
        @Override
        public Health health() {
            // Cache health check results to avoid hammering dependencies
            long now = System.currentTimeMillis();
            if (now - lastCheckTime.get() < 5000) { // 5 second cache
                return cachedHealth;
            }
            
            try {
                // Check payment service health
                HealthResponse response = paymentServiceClient.healthCheck();
                lastCheckTime.set(now);
                
                if (response.isHealthy()) {
                    cachedHealth = Health.up()
                        .withDetail("payment.service", "available")
                        .withDetail("response.time", response.getResponseTime())
                        .withDetail("active.transactions", response.getActiveTransactions())
                        .build();
                } else {
                    cachedHealth = Health.down()
                        .withDetail("payment.service", "unavailable")
                        .withDetail("error", response.getErrorMessage())
                        .build();
                }
                
                // Record metrics
                meterRegistry.gauge("health.payment.service", 
                    cachedHealth.getStatus() == Status.UP ? 1 : 0);
                
                return cachedHealth;
                
            } catch (Exception e) {
                log.error("Payment service health check failed: {}", e.getMessage());
                cachedHealth = Health.down()
                    .withDetail("payment.service", "unavailable")
                    .withDetail("error", e.getMessage())
                    .build();
                
                return cachedHealth;
            }
        }
    }
    
    /**
     * DATABASE HEALTH INDICATOR
     */
    @Component
    public static class DatabaseHealthIndicator implements HealthIndicator {
        
        private final DataSource dataSource;
        private final MeterRegistry meterRegistry;
        private final AtomicLong lastCheckTime = new AtomicLong(0);
        private Health cachedHealth = Health.unknown().build();
        
        public DatabaseHealthIndicator(DataSource dataSource, MeterRegistry registry) {
            this.dataSource = dataSource;
            this.meterRegistry = registry;
        }
        
        @Override
        public Health health() {
            long now = System.currentTimeMillis();
            if (now - lastCheckTime.get() < 5000) {
                return cachedHealth;
            }
            
            try (Connection connection = dataSource.getConnection()) {
                // Check database connectivity
                boolean isValid = connection.isValid(2);
                
                if (isValid) {
                    // Check connection pool stats
                    HikariPoolMXBean poolMXBean = getPoolMXBean();
                    int activeConnections = poolMXBean != null ? poolMXBean.getActiveConnections() : 0;
                    int idleConnections = poolMXBean != null ? poolMXBean.getIdleConnections() : 0;
                    int totalConnections = poolMXBean != null ? poolMXBean.getTotalConnections() : 0;
                    
                    cachedHealth = Health.up()
                        .withDetail("database", "connected")
                        .withDetail("active.connections", activeConnections)
                        .withDetail("idle.connections", idleConnections)
                        .withDetail("total.connections", totalConnections)
                        .withDetail("connection.timeout", poolMXBean != null ? 
                            poolMXBean.getConnectionTimeout() : "N/A")
                        .build();
                } else {
                    cachedHealth = Health.down()
                        .withDetail("database", "not.valid")
                        .build();
                }
                
                lastCheckTime.set(now);
                return cachedHealth;
                
            } catch (Exception e) {
                log.error("Database health check failed: {}", e.getMessage());
                cachedHealth = Health.down()
                    .withDetail("database", "unavailable")
                    .withDetail("error", e.getMessage())
                    .build();
                
                return cachedHealth;
            }
        }
        
        private HikariPoolMXBean getPoolMXBean() {
            // Implementation to get HikariCP metrics
            // This is a placeholder
            return null;
        }
    }
    
    /**
     * REDIS CACHE HEALTH INDICATOR
     */
    @Component
    public static class RedisHealthIndicator implements HealthIndicator {
        
        private final RedisTemplate<String, Object> redisTemplate;
        private final MeterRegistry meterRegistry;
        private Health cachedHealth = Health.unknown().build();
        private final AtomicLong lastCheckTime = new AtomicLong(0);
        
        public RedisHealthIndicator(RedisTemplate<String, Object> redisTemplate, 
                                   MeterRegistry registry) {
            this.redisTemplate = redisTemplate;
            this.meterRegistry = registry;
        }
        
        @Override
        public Health health() {
            long now = System.currentTimeMillis();
            if (now - lastCheckTime.get() < 5000) {
                return cachedHealth;
            }
            
            try {
                // Ping Redis
                String pong = redisTemplate.getConnectionFactory()
                    .getConnection()
                    .ping();
                
                if ("PONG".equals(pong)) {
                    // Check memory usage
                    Long memoryUsed = redisTemplate.getConnectionFactory()
                        .getConnection()
                        .memoryUsage("cache:*");
                    
                    cachedHealth = Health.up()
                        .withDetail("redis", "connected")
                        .withDetail("memory.used", memoryUsed != null ? memoryUsed + " bytes" : "N/A")
                        .withDetail("ping", pong)
                        .build();
                } else {
                    cachedHealth = Health.down()
                        .withDetail("redis", "ping.failed")
                        .withDetail("response", pong)
                        .build();
                }
                
                lastCheckTime.set(now);
                return cachedHealth;
                
            } catch (Exception e) {
                log.error("Redis health check failed: {}", e.getMessage());
                cachedHealth = Health.down()
                    .withDetail("redis", "unavailable")
                    .withDetail("error", e.getMessage())
                    .build();
                
                return cachedHealth;
            }
        }
    }
    
    /**
     * KAFKA HEALTH INDICATOR
     */
    @Component
    public static class KafkaHealthIndicator implements HealthIndicator {
        
        private final KafkaTemplate<String, Object> kafkaTemplate;
        private final MeterRegistry meterRegistry;
        private Health cachedHealth = Health.unknown().build();
        private final AtomicLong lastCheckTime = new AtomicLong(0);
        
        public KafkaHealthIndicator(KafkaTemplate<String, Object> kafkaTemplate,
                                   MeterRegistry registry) {
            this.kafkaTemplate = kafkaTemplate;
            this.meterRegistry = registry;
        }
        
        @Override
        public Health health() {
            long now = System.currentTimeMillis();
            if (now - lastCheckTime.get() < 10000) { // 10 second cache
                return cachedHealth;
            }
            
            try {
                // Get Kafka metrics
                Map<String, Object> metrics = kafkaTemplate.metrics();
                
                if (!metrics.isEmpty()) {
                    // Check if we can list topics
                    kafkaTemplate.partitionsFor("health-check");
                    
                    cachedHealth = Health.up()
                        .withDetail("kafka", "connected")
                        .withDetail("metrics.count", metrics.size())
                        .build();
                } else {
                    cachedHealth = Health.down()
                        .withDetail("kafka", "no.metrics")
                        .build();
                }
                
                lastCheckTime.set(now);
                return cachedHealth;
                
            } catch (Exception e) {
                log.error("Kafka health check failed: {}", e.getMessage());
                cachedHealth = Health.down()
                    .withDetail("kafka", "unavailable")
                    .withDetail("error", e.getMessage())
                    .build();
                
                return cachedHealth;
            }
        }
    }
}
```

---

### 2. System Resource Health Indicators

#### SystemResourceHealthIndicators.java
```java
package com.banking.order.health;

import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;
import java.lang.management.OperatingSystemMXBean;

/**
 * SYSTEM RESOURCE HEALTH INDICATORS
 * Monitors system resources for proactive health management
 */
@Component
@Slf4j
public class SystemResourceHealthIndicators {
    
    /**
     * MEMORY HEALTH INDICATOR
     * Alerts when memory usage is high
     */
    @Component
    public static class MemoryHealthIndicator implements HealthIndicator {
        
        private final MemoryMXBean memoryMXBean = ManagementFactory.getMemoryMXBean();
        private final OperatingSystemMXBean osMXBean = ManagementFactory.getOperatingSystemMXBean();
        
        @Override
        public Health health() {
            MemoryUsage heapMemory = memoryMXBean.getHeapMemoryUsage();
            MemoryUsage nonHeapMemory = memoryMXBean.getNonHeapMemoryUsage();
            
            long heapUsed = heapMemory.getUsed();
            long heapMax = heapMemory.getMax();
            double heapUsagePercent = (double) heapUsed / heapMax * 100;
            
            Health.Builder builder;
            
            if (heapUsagePercent > 90) {
                builder = Health.down();
                log.warn("⚠️ Heap memory usage critical: {}%", heapUsagePercent);
            } else if (heapUsagePercent > 75) {
                builder = Health.outOfService();
                log.warn("⚠️ Heap memory usage high: {}%", heapUsagePercent);
            } else {
                builder = Health.up();
            }
            
            return builder
                .withDetail("heap.used", formatBytes(heapUsed))
                .withDetail("heap.max", formatBytes(heapMax))
                .withDetail("heap.usage.percent", String.format("%.2f%%", heapUsagePercent))
                .withDetail("non.heap.used", formatBytes(nonHeapMemory.getUsed()))
                .withDetail("non.heap.max", formatBytes(nonHeapMemory.getMax()))
                .build();
        }
        
        private String formatBytes(long bytes) {
            if (bytes < 1024) return bytes + " B";
            if (bytes < 1024 * 1024) return String.format("%.2f KB", bytes / 1024.0);
            if (bytes < 1024 * 1024 * 1024) return String.format("%.2f MB", bytes / (1024.0 * 1024));
            return String.format("%.2f GB", bytes / (1024.0 * 1024 * 1024));
        }
    }
    
    /**
     * CPU HEALTH INDICATOR
     * Monitors CPU usage
     */
    @Component
    public static class CpuHealthIndicator implements HealthIndicator {
        
        private final OperatingSystemMXBean osMXBean = ManagementFactory.getOperatingSystemMXBean();
        
        @Override
        public Health health() {
            double cpuLoad = osMXBean.getSystemLoadAverage();
            int availableProcessors = osMXBean.getAvailableProcessors();
            
            // If load is negative, it means unavailable
            if (cpuLoad < 0) {
                return Health.up()
                    .withDetail("cpu.load", "unavailable")
                    .withDetail("processors", availableProcessors)
                    .build();
            }
            
            // Calculate load percentage per core
            double loadPerCore = cpuLoad / availableProcessors;
            
            Health.Builder builder;
            
            if (loadPerCore > 0.8) {
                builder = Health.down();
                log.warn("⚠️ CPU load critical: {}", cpuLoad);
            } else if (loadPerCore > 0.6) {
                builder = Health.outOfService();
                log.warn("⚠️ CPU load high: {}", cpuLoad);
            } else {
                builder = Health.up();
            }
            
            return builder
                .withDetail("cpu.load.average", String.format("%.2f", cpuLoad))
                .withDetail("cpu.load.per.core", String.format("%.2f", loadPerCore))
                .withDetail("processors", availableProcessors)
                .build();
        }
    }
    
    /**
     * DISK HEALTH INDICATOR
     * Monitors disk space
     */
    @Component
    public static class DiskHealthIndicator implements HealthIndicator {
        
        private final File root = new File("/");
        
        @Override
        public Health health() {
            long totalSpace = root.getTotalSpace();
            long freeSpace = root.getFreeSpace();
            long usableSpace = root.getUsableSpace();
            double freePercent = (double) freeSpace / totalSpace * 100;
            
            Health.Builder builder;
            
            if (freePercent < 5) {
                builder = Health.down();
                log.warn("⚠️ Disk space critical: {}% free", freePercent);
            } else if (freePercent < 15) {
                builder = Health.outOfService();
                log.warn("⚠️ Disk space low: {}% free", freePercent);
            } else {
                builder = Health.up();
            }
            
            return builder
                .withDetail("disk.total", formatBytes(totalSpace))
                .withDetail("disk.free", formatBytes(freeSpace))
                .withDetail("disk.usable", formatBytes(usableSpace))
                .withDetail("disk.free.percent", String.format("%.2f%%", freePercent))
                .build();
        }
        
        private String formatBytes(long bytes) {
            if (bytes < 1024) return bytes + " B";
            if (bytes < 1024 * 1024) return String.format("%.2f KB", bytes / 1024.0);
            if (bytes < 1024 * 1024 * 1024) return String.format("%.2f MB", bytes / (1024.0 * 1024));
            return String.format("%.2f GB", bytes / (1024.0 * 1024 * 1024));
        }
    }
    
    /**
     * THREAD POOL HEALTH INDICATOR
     * Monitors thread pool status
     */
    @Component
    public static class ThreadPoolHealthIndicator implements HealthIndicator {
        
        private final ThreadPoolTaskExecutor taskExecutor;
        
        public ThreadPoolHealthIndicator(ThreadPoolTaskExecutor executor) {
            this.taskExecutor = executor;
        }
        
        @Override
        public Health health() {
            int activeCount = taskExecutor.getActiveCount();
            int corePoolSize = taskExecutor.getCorePoolSize();
            int maxPoolSize = taskExecutor.getMaxPoolSize();
            int queueSize = taskExecutor.getThreadPoolExecutor().getQueue().size();
            long completedTaskCount = taskExecutor.getThreadPoolExecutor().getCompletedTaskCount();
            
            // Calculate utilization
            double utilization = (double) activeCount / maxPoolSize * 100;
            
            Health.Builder builder;
            
            if (utilization > 90) {
                builder = Health.down();
                log.warn("⚠️ Thread pool utilization critical: {}%", utilization);
            } else if (utilization > 75) {
                builder = Health.outOfService();
                log.warn("⚠️ Thread pool utilization high: {}%", utilization);
            } else {
                builder = Health.up();
            }
            
            return builder
                .withDetail("thread.pool.active", activeCount)
                .withDetail("thread.pool.core.size", corePoolSize)
                .withDetail("thread.pool.max.size", maxPoolSize)
                .withDetail("thread.pool.queue.size", queueSize)
                .withDetail("thread.pool.completed.tasks", completedTaskCount)
                .withDetail("thread.pool.utilization", String.format("%.2f%%", utilization))
                .build();
        }
    }
}
```

---

### 3. Business Health Indicators

#### BusinessHealthIndicators.java
```java
package com.banking.order.health;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * BUSINESS HEALTH INDICATORS
 * Monitors business-level health metrics
 */
@Component
@Slf4j
@RequiredArgsConstructor
public class BusinessHealthIndicators {
    
    private final OrderRepository orderRepository;
    private final PaymentRepository paymentRepository;
    
    /**
     * TRANSACTION HEALTH INDICATOR
     * Monitors transaction success rates
     */
    @Component
    public static class TransactionHealthIndicator implements HealthIndicator {
        
        private final AtomicLong totalTransactions = new AtomicLong(0);
        private final AtomicLong failedTransactions = new AtomicLong(0);
        private final ConcurrentHashMap<String, Long> transactionLatency = new ConcurrentHashMap<>();
        
        @Override
        public Health health() {
            long total = totalTransactions.get();
            long failed = failedTransactions.get();
            long success = total - failed;
            
            double successRate = total > 0 ? (double) success / total * 100 : 100;
            
            // Calculate average latency
            double avgLatency = transactionLatency.values().stream()
                .mapToLong(Long::longValue)
                .average()
                .orElse(0);
            
            Health.Builder builder;
            
            if (successRate < 70) {
                builder = Health.down();
                log.error("🚨 Transaction success rate critical: {}%", successRate);
            } else if (successRate < 90) {
                builder = Health.outOfService();
                log.warn("⚠️ Transaction success rate low: {}%", successRate);
            } else {
                builder = Health.up();
            }
            
            return builder
                .withDetail("transactions.total", total)
                .withDetail("transactions.success", success)
                .withDetail("transactions.failed", failed)
                .withDetail("transactions.success.rate", String.format("%.2f%%", successRate))
                .withDetail("transactions.avg.latency.ms", String.format("%.2f", avgLatency))
                .build();
        }
        
        public void recordTransaction(boolean success, long latencyMs) {
            totalTransactions.incrementAndGet();
            if (!success) {
                failedTransactions.incrementAndGet();
            }
            transactionLatency.put(String.valueOf(System.currentTimeMillis()), latencyMs);
            
            // Cleanup old entries
            if (transactionLatency.size() > 1000) {
                transactionLatency.entrySet().removeIf(entry -> 
                    System.currentTimeMillis() - Long.parseLong(entry.getKey()) > 60000
                );
            }
        }
    }
    
    /**
     * PAYMENT GATEWAY HEALTH INDICATOR
     * Monitors payment gateway status
     */
    @Component
    public static class PaymentGatewayHealthIndicator implements HealthIndicator {
        
        private final PaymentGatewayMetrics paymentGatewayMetrics;
        
        @Override
        public Health health() {
            // Check payment gateway status
            GatewayStatus status = paymentGatewayMetrics.getGatewayStatus();
            
            Health.Builder builder = status.isHealthy() ? Health.up() : Health.down();
            
            return builder
                .withDetail("gateway", status.getGatewayName())
                .withDetail("status", status.getStatus())
                .withDetail("response.time", status.getResponseTime() + "ms")
                .withDetail("success.rate", String.format("%.2f%%", status.getSuccessRate()))
                .withDetail("active.transactions", status.getActiveTransactions())
                .build();
        }
    }
    
    /**
     * FRAUD DETECTION HEALTH INDICATOR
     * Monitors fraud detection system health
     */
    @Component
    public static class FraudDetectionHealthIndicator implements HealthIndicator {
        
        private final FraudServiceClient fraudServiceClient;
        private final MeterRegistry meterRegistry;
        private Health cachedHealth = Health.unknown().build();
        private final AtomicLong lastCheckTime = new AtomicLong(0);
        
        @Override
        public Health health() {
            long now = System.currentTimeMillis();
            if (now - lastCheckTime.get() < 5000) {
                return cachedHealth;
            }
            
            try {
                FraudSystemHealth health = fraudServiceClient.getSystemHealth();
                lastCheckTime.set(now);
                
                Health.Builder builder = health.isHealthy() ? Health.up() : Health.down();
                
                cachedHealth = builder
                    .withDetail("fraud.system", health.getStatus())
                    .withDetail("models.loaded", health.getModelCount())
                    .withDetail("models.last.updated", health.getLastModelUpdate())
                    .withDetail("average.scan.time", health.getAverageScanTime() + "ms")
                    .withDetail("fraud.rate", String.format("%.2f%%", health.getFraudRate()))
                    .build();
                
                return cachedHealth;
                
            } catch (Exception e) {
                log.error("Fraud detection health check failed: {}", e.getMessage());
                cachedHealth = Health.down()
                    .withDetail("fraud.system", "unavailable")
                    .withDetail("error", e.getMessage())
                    .build();
                
                return cachedHealth;
            }
        }
    }
}
```

---

### 4. Composite Health Indicator

#### CompositeHealthIndicator.java
```java
package com.banking.order.health;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.actuate.health.CompositeHealth;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

/**
 * COMPOSITE HEALTH INDICATOR
 * Aggregates multiple health indicators into a single view
 */
@Component
@Slf4j
@RequiredArgsConstructor
public class CompositeHealthIndicator implements HealthIndicator {
    
    private final Map<String, HealthIndicator> healthIndicators;
    
    @Override
    public Health health() {
        Map<String, Health> healthMap = new HashMap<>();
        Map<String, Object> details = new HashMap<>();
        
        boolean allUp = true;
        boolean anyOutOfService = false;
        
        for (Map.Entry<String, HealthIndicator> entry : healthIndicators.entrySet()) {
            String name = entry.getKey();
            HealthIndicator indicator = entry.getValue();
            
            try {
                Health health = indicator.health();
                healthMap.put(name, health);
                
                if (health.getStatus() == Status.DOWN) {
                    allUp = false;
                    details.put(name + ".status", "DOWN");
                } else if (health.getStatus() == Status.OUT_OF_SERVICE) {
                    anyOutOfService = true;
                    details.put(name + ".status", "OUT_OF_SERVICE");
                } else {
                    details.put(name + ".status", "UP");
                }
                
                // Add detailed info
                health.getDetails().forEach((key, value) -> 
                    details.put(name + "." + key, value)
                );
                
            } catch (Exception e) {
                log.error("Health check failed for: {}", name, e);
                healthMap.put(name, Health.down().withException(e).build());
                allUp = false;
                details.put(name + ".error", e.getMessage());
            }
        }
        
        // Determine overall status
        Status overallStatus;
        if (allUp) {
            overallStatus = Status.UP;
        } else if (anyOutOfService) {
            overallStatus = Status.OUT_OF_SERVICE;
        } else {
            overallStatus = Status.DOWN;
        }
        
        // Add summary
        details.put("total.indicators", healthIndicators.size());
        details.put("up.indicators", healthMap.values().stream()
            .filter(h -> h.getStatus() == Status.UP)
            .count());
        details.put("down.indicators", healthMap.values().stream()
            .filter(h -> h.getStatus() == Status.DOWN)
            .count());
        
        return Health.status(overallStatus)
            .withDetails(details)
            .build();
    }
}
```

---

### 5. Kubernetes Probes Configuration

#### KubernetesProbesConfig.java
```java
package com.banking.order.config;

import org.springframework.boot.actuate.health.HealthEndpoint;
import org.springframework.boot.actuate.health.HealthIndicatorRegistry;
import org.springframework.boot.actuate.health.HealthStatusHttpMapper;
import org.springframework.boot.actuate.health.HttpCodeStatusMapper;
import org.springframework.boot.actuate.health.SimpleHttpCodeStatusMapper;
import org.springframework.boot.actuate.web.exchange.HttpExchangeHealthIndicator;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

/**
 * KUBERNETES PROBES CONFIGURATION
 * Configures liveness, readiness, and startup probes
 */
@Configuration
public class KubernetesProbesConfig {
    
    /**
     * LIVENESS PROBE CONFIGURATION
     * Checks if application is alive and responsive
     */
    @Bean
    public HealthIndicator livenessHealthIndicator() {
        return new HealthIndicator() {
            @Override
            public Health health() {
                // Check if application is running
                // This should check only core application health
                return Health.up()
                    .withDetail("app", "running")
                    .withDetail("uptime", getUptime())
                    .build();
            }
            
            private String getUptime() {
                long uptime = ManagementFactory.getRuntimeMXBean().getUptime();
                return String.format("%d days, %d hours, %d minutes, %d seconds",
                    TimeUnit.MILLISECONDS.toDays(uptime),
                    TimeUnit.MILLISECONDS.toHours(uptime) % 24,
                    TimeUnit.MILLISECONDS.toMinutes(uptime) % 60,
                    TimeUnit.MILLISECONDS.toSeconds(uptime) % 60);
            }
        };
    }
    
    /**
     * READINESS PROBE CONFIGURATION
     * Checks if application is ready to serve traffic
     */
    @Bean
    public HealthIndicator readinessHealthIndicator() {
        return new HealthIndicator() {
            @Override
            public Health health() {
                // Check dependencies and resources
                boolean allDependenciesReady = checkAllDependencies();
                
                if (allDependenciesReady) {
                    return Health.up()
                        .withDetail("ready", true)
                        .withDetail("dependencies", "all available")
                        .build();
                } else {
                    return Health.down()
                        .withDetail("ready", false)
                        .withDetail("dependencies", "some unavailable")
                        .build();
                }
            }
            
            private boolean checkAllDependencies() {
                // Check critical dependencies
                // Database, Redis, Kafka, etc.
                return true; // Placeholder
            }
        };
    }
    
    /**
     * STARTUP PROBE CONFIGURATION
     * Checks if application has fully initialized
     */
    @Bean
    public HealthIndicator startupHealthIndicator() {
        return new HealthIndicator() {
            private final AtomicBoolean initialized = new AtomicBoolean(false);
            private final Instant startTime = Instant.now();
            
            @Override
            public Health health() {
                if (initialized.get()) {
                    return Health.up()
                        .withDetail("initialized", true)
                        .withDetail("startup.time", Duration.between(startTime, Instant.now()).toMillis() + "ms")
                        .build();
                } else {
                    return Health.down()
                        .withDetail("initialized", false)
                        .withDetail("startup.time", "initializing...")
                        .build();
                }
            }
            
            public void markInitialized() {
                initialized.set(true);
            }
        };
    }
}
```

---

### 6. Health Check Endpoint Configuration

#### application-health.yml
```yaml
# Health Check Configuration
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
      base-path: /actuator
    enabled-by-default: true
  
  endpoint:
    health:
      show-details: always
      show-components: always
      status:
        http-mapping:
          UP: 200
          DOWN: 503
          OUT_OF_SERVICE: 503
          UNKNOWN: 503
      probes:
        enabled: true
      group:
        liveness:
          include: livenessState,diskSpace,memory,cpu
          show-components: always
          show-details: always
        readiness:
          include: readinessState,db,redis,kafka,payment,composite
          show-components: always
          show-details: always
        startup:
          include: startup
          show-components: always
          show-details: always

  health:
    db:
      enabled: true
    disk:
      enabled: true
      threshold: 10MB
    redis:
      enabled: true

# Custom health groups
health:
  groups:
    core:
      - paymentService
      - database
      - redis
      - kafka
    business:
      - transactionHealth
      - paymentGateway
      - fraudDetection
    system:
      - memory
      - cpu
      - disk
      - threadPool
```

---

### 7. Health Check Management Controller

#### HealthManagementController.java
```java
package com.banking.order.controller;

import com.banking.order.health.CompositeHealthIndicator;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthEndpoint;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;

@RestController
@RequestMapping("/api/admin/health")
@RequiredArgsConstructor
@Slf4j
public class HealthManagementController {
    
    private final HealthEndpoint healthEndpoint;
    private final CompositeHealthIndicator compositeHealthIndicator;
    
    /**
     * GET COMPLETE HEALTH STATUS
     */
    @GetMapping
    public Map<String, Object> getHealthStatus() {
        Map<String, Object> status = new HashMap<>();
        Health health = healthEndpoint.health();
        
        status.put("status", health.getStatus().getCode());
        status.put("timestamp", System.currentTimeMillis());
        status.put("uptime", getUptime());
        status.put("details", health.getDetails());
        
        return status;
    }
    
    /**
     * GET SPECIFIC HEALTH COMPONENT
     */
    @GetMapping("/{component}")
    public Map<String, Object> getComponentHealth(@PathVariable String component) {
        Health health = healthEndpoint.health();
        Object componentHealth = health.getDetails().get(component);
        
        if (componentHealth == null) {
            return Map.of("error", "Component not found: " + component);
        }
        
        return Map.of(
            "component", component,
            "health", componentHealth
        );
    }
    
    /**
     * GET HEALTH SUMMARY
     */
    @GetMapping("/summary")
    public Map<String, Object> getHealthSummary() {
        Health health = healthEndpoint.health();
        
        long upCount = health.getDetails().values().stream()
            .filter(detail -> {
                if (detail instanceof Health) {
                    return ((Health) detail).getStatus() == Status.UP;
                }
                return false;
            })
            .count();
        
        long downCount = health.getDetails().values().stream()
            .filter(detail -> {
                if (detail instanceof Health) {
                    return ((Health) detail).getStatus() == Status.DOWN;
                }
                return false;
            })
            .count();
        
        return Map.of(
            "overallStatus", health.getStatus().getCode(),
            "totalComponents", health.getDetails().size(),
            "upComponents", upCount,
            "downComponents", downCount,
            "healthPercentage", String.format("%.2f%%", 
                (double) upCount / health.getDetails().size() * 100),
            "timestamp", System.currentTimeMillis()
        );
    }
    
    /**
     * FORCE HEALTH CHECK REFRESH
     */
    @PostMapping("/refresh")
    public Map<String, Object> refreshHealthCheck() {
        log.info("🔄 Forcing health check refresh");
        Health health = healthEndpoint.health();
        
        return Map.of(
            "status", "refreshed",
            "health", health
        );
    }
    
    private String getUptime() {
        long uptime = ManagementFactory.getRuntimeMXBean().getUptime();
        return String.format("%d days, %d hours, %d minutes, %d seconds",
            TimeUnit.MILLISECONDS.toDays(uptime),
            TimeUnit.MILLISECONDS.toHours(uptime) % 24,
            TimeUnit.MILLISECONDS.toMinutes(uptime) % 60,
            TimeUnit.MILLISECONDS.toSeconds(uptime) % 60);
    }
}
```

---

## 📊 Health Check Flow Diagram

```mermaid
sequenceDiagram
    participant K8s as Kubernetes
    participant App as Application
    participant Liveness as Liveness Probe
    participant Readiness as Readiness Probe
    participant Startup as Startup Probe
    participant Dependencies as Dependencies
    
    Note over K8s,Dependencies: 1. Startup Phase
    K8s->>Startup: GET /actuator/health/startup
    Startup->>App: Check Initialization
    App-->>Startup: Initializing...
    Startup-->>K8s: 503 Service Unavailable
    
    Note over App: Application Initializing...
    App->>Dependencies: Connect to Services
    Dependencies-->>App: Connected
    
    App-->>App: Mark Initialized
    Startup-->>K8s: 200 OK
    
    Note over K8s,Dependencies: 2. Readiness Phase
    K8s->>Readiness: GET /actuator/health/readiness
    Readiness->>Dependencies: Check Dependencies
    Dependencies-->>Readiness: All Available
    Readiness-->>K8s: 200 OK
    
    Note over K8s: Traffic Directed to Pod
    
    Note over K8s,Dependencies: 3. Runtime Phase
    K8s->>Liveness: GET /actuator/health/liveness
    Liveness->>App: Check Core Health
    App-->>Liveness: Alive
    Liveness-->>K8s: 200 OK
    
    alt Dependency Failure
        Note over Dependencies: Database Down        K8s->>Readiness: GET /actuator/health/readiness
        Readiness->>Dependencies: Check Database
        Dependencies-->>Readiness: Unavailable
        Readiness-->>K8s: 503 Service Unavailable
        Note over K8s: Remove Traffic from Pod
    end
    
    alt Application Unresponsive
        K8s->>Liveness: GET /actuator/health/liveness
        Liveness-->>K8s: Timeout
        Note over K8s: Restart Pod
        K8s->>K8s: Kill Pod
    end
```

---

## 🧪 Testing Health Checks

### HealthCheckTest.java
```java
package com.banking.order.health;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.http.ResponseEntity;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
public class HealthCheckTest {
    
    @Autowired
    private TestRestTemplate restTemplate;
    
    @Test
    public void testHealthEndpoint() {
        ResponseEntity<String> response = restTemplate
            .getForEntity("/actuator/health", String.class);
        
        assertThat(response.getStatusCodeValue()).isEqualTo(200);
        assertThat(response.getBody()).contains("\"status\":\"UP\"");
    }
    
    @Test
    public void testLivenessProbe() {
        ResponseEntity<String> response = restTemplate
            .getForEntity("/actuator/health/liveness", String.class);
        
        assertThat(response.getStatusCodeValue()).isEqualTo(200);
        assertThat(response.getBody()).contains("\"status\":\"UP\"");
    }
    
    @Test
    public void testReadinessProbe() {
        ResponseEntity<String> response = restTemplate
            .getForEntity("/actuator/health/readiness", String.class);
        
        assertThat(response.getStatusCodeValue()).isEqualTo(200);
        assertThat(response.getBody()).contains("\"status\":\"UP\"");
    }
    
    @Test
    public void testStartupProbe() {
        ResponseEntity<String> response = restTemplate
            .getForEntity("/actuator/health/startup", String.class);
        
        assertThat(response.getStatusCodeValue()).isEqualTo(200);
        assertThat(response.getBody()).contains("\"status\":\"UP\"");
    }
    
    @Test
    public void testCustomHealthIndicators() {
        ResponseEntity<String> response = restTemplate
            .getForEntity("/actuator/health/paymentService", String.class);
        
        assertThat(response.getStatusCodeValue()).isEqualTo(200);
        assertThat(response.getBody()).contains("payment.service");
    }
    
    @Test
    public void testCompositeHealth() {
        ResponseEntity<String> response = restTemplate
            .getForEntity("/actuator/health/composite", String.class);
        
        assertThat(response.getStatusCodeValue()).isEqualTo(200);
        assertThat(response.getBody()).contains("total.indicators");
    }
}
```

---

## 📈 Prometheus Metrics for Health

```yaml
# Health Metrics
management:
  metrics:
    export:
      prometheus:
        enabled: true
    tags:
      application: order-service

# Custom health metrics
  health:
    metrics:
      enabled: true

# Exposed metrics:
# health.status
# health.diskSpace
# health.db
# health.redis
# health.paymentService
# health.fraudDetection
```

### Grafana Dashboard Queries
```promql
# Overall Health Status
health_status{application="order-service"}

# Component Health Status
health_status{component="paymentService"}

# Health Score (percentage of UP components)
(sum(health_status{status="UP"}) 
 / count(health_status)) * 100

# Health Check Duration
rate(health_check_duration_seconds_sum[5m]) 
/ rate(health_check_duration_seconds_count[5m])

# Uptime
time() - process_start_time_seconds{application="order-service"}
```

---

## 🎯 **Key Takeaways - Health Checks**

| Probe Type | Purpose | Check Frequency | Failure Action |
|------------|---------|----------------|----------------|
| **Liveness** | Is app alive? | 10-30 seconds | Restart Pod |
| **Readiness** | Can app serve traffic? | 10-30 seconds | Remove from Service |
| **Startup** | Is app initialized? | 1-5 seconds | Delay Readiness |

### Best Practices:

1. **Keep Liveness Simple** - Only check core application health
2. **Readiness Should Check Dependencies** - Database, Redis, Kafka, etc.
3. **Startup Probe Prevents Early Traffic** - Wait for full initialization
4. **Use Different Ports** - Security consideration
5. **Cache Health Check Results** - Don't hammer dependencies
6. **Set Appropriate Timeouts** - Don't wait too long
7. **Monitor Health Check Failures** - Alert on repeated failures
8. **Test Health Check Scenarios** - Ensure probes work as expected
9. **Graceful Shutdown** - Handle termination gracefully
10. **Business Health Metrics** - Monitor business-level health

---

## 🚀 **Phase 3 Complete!**

We've covered all topics in Phase 3:

1. ✅ **Advanced Circuit Breaker Patterns**
2. ✅ **Bulkhead Pattern Deep Dive**
3. ✅ **Rate Limiting Strategies**
4. ✅ **Advanced Fallback Patterns**
5. ✅ **Health Checks & Readiness Probes**

---

## 📊 **Phase 3 Summary Diagram**

```mermaid
graph TB
    subgraph "Phase 3: Advanced Resilience Patterns"
        CB[Circuit Breaker<br/>Advanced Patterns]
        BH[Bulkhead<br/>Isolation]
        RL[Rate Limiter<br/>Throttling]
        FB[Fallback<br/>Graceful Degradation]
        HC[Health Checks<br/>Monitoring]
    end
    
    subgraph "Together They Form"
        Result[Complete Resilience<br/>Strategy]
    end
    
    CB --> Result
    BH --> Result
    RL --> Result
    FB --> Result
    HC --> Result
    
    Result --> Next[Phase 4: Observability<br/>& Monitoring]
    
    style CB fill:#FF6B6B
    style BH fill:#4ECDC4
    style RL fill:#45B7D1
    style FB fill:#96CEB4
    style HC fill:#F9CA24
    style Result fill:#90EE90
    style Next fill:#FFD93D
```

---

## 🚀 **Next: Phase 4 - Observability & Monitoring**

In Phase 4, we'll cover:
1. **Distributed Tracing** - Spring Cloud Sleuth & Zipkin
2. **Metrics & Monitoring** - Micrometer & Prometheus
3. **Logging Strategies** - Structured & Centralized Logging
4. **Alerting & Dashboards** - Grafana & AlertManager

**Shall I continue with Phase 4?** 🚀