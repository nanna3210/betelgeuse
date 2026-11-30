---
notion_page_id: 3f5db6aa-17a8-811a-8ab8-fd0b4d690745
---
# Phase 5: Production Hardening 🚀

## Part 1: Performance Testing & Chaos Engineering

Let's implement comprehensive **Production Hardening** for our banking application to ensure it's battle-ready!

---

## 🎯 What We'll Cover Today

1. **Performance Testing Fundamentals**
2. **Load Testing with JMeter**
3. **Chaos Engineering Principles**
4. **Failure Injection Testing**
5. **Performance Optimization**
6. **Capacity Planning**

---

## 📊 Production Hardening Architecture

```mermaid
graph TB
    subgraph "Testing Phases"
        PT[Performance Testing<br/>Load & Stress]
        CT[Chaos Testing<br/>Failure Injection]
        ST[Security Testing<br/>Vulnerability Scan]
        DT[Deployment Testing<br/>Canary & Blue-Green]
    end
    
    subgraph "Test Environments"
        Dev[Development<br/>Unit Tests]
        Staging[Staging<br/>Integration Tests]
        PreProd[Pre-Production<br/>Performance Tests]
        Prod[Production<br/>Chaos Tests]
    end
    
    subgraph "Tools"
        JMeter[JMeter<br/>Load Generation]
        ChaosMonkey[Chaos Monkey<br/>Failure Injection]
        K6[K6<br/>Performance Testing]
        Gatling[Gatling<br/>Load Testing]
    end
    
    PT --> JMeter
    PT --> K6
    CT --> ChaosMonkey
    CT --> Gatling
    
    Dev --> Staging
    Staging --> PreProd
    PreProd --> Prod
    
    style PT fill:#4ECDC4
    style CT fill:#FF6B6B
    style ST fill:#45B7D1
    style DT fill:#96CEB4
```

---

## 🏦 Performance Testing Implementation

### 1. JMeter Test Plan

#### order-processing.jmx
```xml
<?xml version="1.0" encoding="UTF-8"?>
<jmeterTestPlan version="1.2" properties="5.0">
  <hashTree>
    <TestPlan guiclass="TestPlanGui" testclass="TestPlan" testname="Banking Application Performance Test">
      <elementProp name="TestPlan.user_defined_variables" elementType="Arguments">
        <collectionProp name="Arguments.arguments">
          <elementProp name="BASE_URL" elementType="Argument">
            <stringProp name="Argument.name">BASE_URL</stringProp>
            <stringProp name="Argument.value">http://order-service:8081</stringProp>
          </elementProp>
          <elementProp name="THREADS" elementType="Argument">
            <stringProp name="Argument.name">THREADS</stringProp>
            <stringProp name="Argument.value">100</stringProp>
          </elementProp>
          <elementProp name="RAMP_UP" elementType="Argument">
            <stringProp name="Argument.name">RAMP_UP</stringProp>
            <stringProp name="Argument.value">60</stringProp>
          </elementProp>
          <elementProp name="LOOP_COUNT" elementType="Argument">
            <stringProp name="Argument.name">LOOP_COUNT</stringProp>
            <stringProp name="Argument.value">100</stringProp>
          </elementProp>
        </collectionProp>
      </elementProp>
    </TestPlan>
    
    <hashTree>
      <!-- Thread Group -->
      <ThreadGroup guiclass="ThreadGroupGui" testclass="ThreadGroup" testname="Order Processing Load Test">
        <stringProp name="ThreadGroup.num_threads">${THREADS}</stringProp>
        <stringProp name="ThreadGroup.ramp_time">${RAMP_UP}</stringProp>
        <longProp name="ThreadGroup.start_time">0</longProp>
        <longProp name="ThreadGroup.end_time">0</longProp>
        <boolProp name="ThreadGroup.same_user_on_next_iteration">true</boolProp>
        <stringProp name="ThreadGroup.on_sample_error">continue</stringProp>
        <elementProp name="ThreadGroup.main_controller" elementType="LoopController">
          <stringProp name="LoopController.loops">${LOOP_COUNT}</stringProp>
          <boolProp name="LoopController.continue_forever">false</boolProp>
        </elementProp>
      </ThreadGroup>
      
      <hashTree>
        <!-- CSV Data Set Config for test data -->
        <CSVDataSet guiclass="TestBeanGUI" testclass="CSVDataSet" testname="Test Data">
          <stringProp name="filename">test-data/orders.csv</stringProp>
          <stringProp name="fileEncoding">UTF-8</stringProp>
          <stringProp name="variableNames">customerId,amount,cardNumber,cvv,expiryDate</stringProp>
          <boolProp name="ignoreFirstLine">true</boolProp>
          <boolProp name="quotedData">true</boolProp>
          <boolProp name="recycle">true</boolProp>
          <boolProp name="stopThread">false</boolProp>
        </CSVDataSet>
        
        <!-- HTTP Request Defaults -->
        <ConfigTestElement guiclass="HttpDefaultsGui" testclass="ConfigTestElement" testname="HTTP Request Defaults">
          <elementProp name="HTTPsampler.Arguments" elementType="Arguments">
            <collectionProp name="Arguments.arguments"/>
          </elementProp>
          <stringProp name="HTTPSampler.domain">${BASE_URL}</stringProp>
          <stringProp name="HTTPSampler.protocol">http</stringProp>
          <stringProp name="HTTPSampler.contentEncoding">UTF-8</stringProp>
          <boolProp name="HTTPSampler.image_parser">false</boolProp>
          <boolProp name="HTTPSampler.concurrentDwn">false</boolProp>
          <boolProp name="HTTPSampler.use_keepalive">true</boolProp>
          <boolProp name="HTTPSampler.DO_MULTIPART_POST">false</boolProp>
        </ConfigTestElement>
        
        <!-- HTTP Header Manager -->
        <HeaderManager guiclass="HeaderPanel" testclass="HeaderManager" testname="HTTP Header Manager">
          <collectionProp name="HeaderManager.headers">
            <elementProp name="" elementType="Header">
              <stringProp name="Header.name">Content-Type</stringProp>
              <stringProp name="Header.value">application/json</stringProp>
            </elementProp>
            <elementProp name="" elementType="Header">
              <stringProp name="Header.name">X-Correlation-ID</stringProp>
              <stringProp name="Header.value">${__UUID()}</stringProp>
            </elementProp>
          </collectionProp>
        </HeaderManager>
        
        <!-- Transaction Controller for Order Processing -->
        <TransactionController guiclass="TransactionControllerGui" testclass="TransactionController" testname="Process Order">
          <boolProp name="TransactionController.includeTimers">true</boolProp>
          <boolProp name="TransactionController.parent">true</boolProp>
        </TransactionController>
        
        <hashTree>
          <!-- Step 1: Process Order -->
          <HTTPSamplerProxy guiclass="HttpTestSampleGui" testclass="HTTPSamplerProxy" testname="POST /api/orders/process">
            <elementProp name="HTTPsampler.Arguments" elementType="Arguments">
              <collectionProp name="Arguments.arguments">
                <elementProp name="" elementType="HTTPArgument">
                  <boolProp name="HTTPArgument.always_encode">false</boolProp>
                  <stringProp name="Argument.value">
                    {
                      "customerId": "${customerId}",
                      "amount": ${amount},
                      "cardNumber": "${cardNumber}",
                      "cvv": "${cvv}",
                      "expiryDate": "${expiryDate}",
                      "description": "Performance Test Order"
                    }
                  </stringProp>
                  <stringProp name="Argument.metadata">="</stringProp>
                </elementProp>
              </collectionProp>
            </elementProp>
            <stringProp name="HTTPSampler.domain"></stringProp>
            <stringProp name="HTTPSampler.port"></stringProp>
            <stringProp name="HTTPSampler.protocol"></stringProp>
            <stringProp name="HTTPSampler.contentEncoding"></stringProp>
            <stringProp name="HTTPSampler.path">/api/orders/process</stringProp>
            <stringProp name="HTTPSampler.method">POST</stringProp>
            <boolProp name="HTTPSampler.follow_redirects">true</boolProp>
            <boolProp name="HTTPSampler.auto_redirects">false</boolProp>
            <boolProp name="HTTPSampler.use_keepalive">true</boolProp>
            <boolProp name="HTTPSampler.DO_MULTIPART_POST">false</boolProp>
          </HTTPSamplerProxy>
          
          <hashTree>
            <!-- Response Assertion -->
            <AssertionResultCollector guiclass="AssertionGui" testclass="AssertionResultCollector" testname="Response Assertion">
              <collectionProp name="Asserter.test_strings">
                <stringProp name="49586">"status":"COMPLETED"</stringProp>
              </collectionProp>
              <stringProp name="Assertion.test_field">Assertion.response_data</stringProp>
              <boolProp name="Assertion.assume_success">false</boolProp>
              <intProp name="Assertion.assertion_type">2</intProp>
            </AssertionResultCollector>
            
            <!-- Response Time Assertion -->
            <AssertionResultCollector guiclass="AssertionGui" testclass="AssertionResultCollector" testname="Duration Assertion">
              <stringProp name="Assertion.test_field">Assertion.duration</stringProp>
              <stringProp name="Assertion.custom_message">Response time exceeded 2000ms</stringProp>
              <longProp name="Assertion.duration">2000</longProp>
            </AssertionResultCollector>
          </hashTree>
        </hashTree>
        
        <!-- Listeners -->
        <ResultCollector guiclass="ViewResultsFullVisualizer" testclass="ResultCollector" testname="View Results Tree"/>
        <ResultCollector guiclass="StatVisualizer" testclass="ResultCollector" testname="Aggregate Report"/>
        <ResultCollector guiclass="GraphVisualizer" testclass="ResultCollector" testname="Response Time Graph"/>
        
        <!-- Backend Listener for InfluxDB -->
        <BackendListener guiclass="BackendListenerGui" testclass="BackendListener" testname="InfluxDB Backend Listener">
          <elementProp name="arguments" elementType="Arguments">
            <collectionProp name="Arguments.arguments">
              <elementProp name="influxdbMetricsSender" elementType="Argument">
                <stringProp name="Argument.name">influxdbMetricsSender</stringProp>
                <stringProp name="Argument.value">org.apache.jmeter.visualizers.backend.influxdb.InfluxdbMetricsSender</stringProp>
              </elementProp>
              <elementProp name="influxdbUrl" elementType="Argument">
                <stringProp name="Argument.name">influxdbUrl</stringProp>
                <stringProp name="Argument.value">http://localhost:8086/write?db=jmeter</stringProp>
              </elementProp>
              <elementProp name="application" elementType="Argument">
                <stringProp name="Argument.name">application</stringProp>
                <stringProp name="Argument.value">order-service</stringProp>
              </elementProp>
              <elementProp name="measurement" elementType="Argument">
                <stringProp name="Argument.name">measurement</stringProp>
                <stringProp name="Argument.value">jmeter</stringProp>
              </elementProp>
            </collectionProp>
          </elementProp>
          <stringProp name="classname">org.apache.jmeter.visualizers.backend.influxdb.InfluxdbBackendListenerClient</stringProp>
        </BackendListener>
      </hashTree>
    </hashTree>
  </hashTree>
</jmeterTestPlan>
```

---

### 2. K6 Load Test Script

#### load-test.js
```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Custom metrics
const errorRate = new Rate('error_rate');
const responseTimeTrend = new Trend('response_time');

export const options = {
  stages: [
    { duration: '2m', target: 50 },  // Ramp up to 50 users
    { duration: '5m', target: 50 },  // Stay at 50 users
    { duration: '2m', target: 100 }, // Ramp up to 100 users
    { duration: '5m', target: 100 }, // Stay at 100 users
    { duration: '2m', target: 200 }, // Ramp up to 200 users
    { duration: '5m', target: 200 }, // Stay at 200 users
    { duration: '2m', target: 0 },   // Ramp down to 0
  ],
  thresholds: {
    http_req_duration: ['p(95)<2000'], // 95% of requests under 2s
    http_req_failed: ['rate<0.05'],    // Error rate under 5%
    error_rate: ['rate<0.05'],
  },
};

// Test data generation
function generateOrderData() {
  const customers = ['CUST001', 'CUST002', 'CUST003', 'CUST004', 'CUST005'];
  const amounts = [100, 500, 1000, 2500, 5000];
  const cardNumbers = ['4111111111111111', '5555555555554444', '378282246310005', '6011111111111117'];
  
  return {
    customerId: customers[Math.floor(Math.random() * customers.length)],
    amount: amounts[Math.floor(Math.random() * amounts.length)],
    cardNumber: cardNumbers[Math.floor(Math.random() * cardNumbers.length)],
    cvv: '123',
    expiryDate: '12/25',
    description: `K6 Test Order ${new Date().getTime()}`,
  };
}

export default function() {
  const url = 'http://order-service:8081/api/orders/process';
  const orderData = generateOrderData();
  
  const params = {
    headers: {
      'Content-Type': 'application/json',
      'X-Correlation-ID': `k6-${__VU}-${__ITER}`,
    },
    tags: { name: 'order-processing' },
  };
  
  // Start timer
  const startTime = Date.now();
  
  // Make request
  const response = http.post(url, JSON.stringify(orderData), params);
  
  // Record response time
  const duration = Date.now() - startTime;
  responseTimeTrend.add(duration);
  
  // Check response
  const success = check(response, {
    'status is 200': (r) => r.status === 200,
    'response contains order ID': (r) => r.body.includes('orderId'),
    'response time < 2s': (r) => r.timings.duration < 2000,
  });
  
  errorRate.add(!success);
  
  // Record additional metrics
  if (response.status === 429) {
    console.warn(`Rate limited for VU ${__VU} at iteration ${__ITER}`);
  }
  
  // Think time
  sleep(Math.random() * 2 + 1);
}
```

### 3. Chaos Monkey Implementation

#### ChaosMonkeyService.java
```java
package com.banking.order.chaos;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Random;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * CHAOS MONKEY SERVICE
 * Injects failures to test resilience
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class ChaosMonkeyService {
    
    private final Random random = new Random();
    private final RestTemplate restTemplate;
    
    // Chaos configurations
    private final ConcurrentHashMap<String, AtomicBoolean> chaosEnabled = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Double> chaosProbability = new ConcurrentHashMap<>();
    
    public ChaosMonkeyService() {
        // Enable chaos for services
        chaosEnabled.put("payment-service", new AtomicBoolean(true));
        chaosEnabled.put("fraud-service", new AtomicBoolean(true));
        chaosEnabled.put("database", new AtomicBoolean(true));
        chaosEnabled.put("notification-service", new AtomicBoolean(false)); // Non-critical
        
        // Set default probabilities
        chaosProbability.put("payment-service", 0.2); // 20% chance of failure
        chaosProbability.put("fraud-service", 0.3);
        chaosProbability.put("database", 0.15);
        chaosProbability.put("notification-service", 0.1);
    }
    
    /**
     * SCHEDULED CHAOS INJECTION
     * Runs every 30 seconds in chaos mode
     */
    @Scheduled(fixedDelay = 30000)
    public void injectChaos() {
        if (!isChaosModeEnabled()) {
            return;
        }
        
        log.info("🌀 Injecting chaos...");
        
        // Randomly select chaos type
        ChaosType chaosType = ChaosType.values()[random.nextInt(ChaosType.values().length)];
        
        switch (chaosType) {
            case LATENCY:
                injectLatency();
                break;
            case EXCEPTION:
                injectException();
                break;
            case SERVICE_DOWN:
                simulateServiceDown();
                break;
            case NETWORK_PARTITION:
                simulateNetworkPartition();
                break;
            case RESOURCE_EXHAUSTION:
                simulateResourceExhaustion();
                break;
        }
    }
    
    /**
     * INJECT LATENCY INTO SERVICE CALLS
     */
    public void injectLatency() {
        String targetService = getRandomService();
        if (!chaosEnabled.get(targetService).get()) {
            return;
        }
        
        long latency = 1000 + (long)(random.nextDouble() * 9000); // 1-10 seconds
        log.warn("🐒 Injecting {}ms latency into {}", latency, targetService);
        
        // Store latency configuration
        ServiceLatencyConfig.setLatency(targetService, latency);
    }
    
    /**
     * INJECT EXCEPTION INTO SERVICE CALLS
     */
    public void injectException() {
        String targetService = getRandomService();
        if (!chaosEnabled.get(targetService).get()) {
            return;
        }
        
        log.warn("🐒 Injecting exception into {}", targetService);
        
        // Store exception configuration
        ServiceExceptionConfig.setException(targetService, 
            new RuntimeException("Chaos Monkey injected failure"));
    }
    
    /**
     * SIMULATE SERVICE DOWN
     */
    public void simulateServiceDown() {
        String targetService = getRandomService();
        if (!chaosEnabled.get(targetService).get()) {
            return;
        }
        
        log.warn("🐒 Simulating service down for {}", targetService);
        
        // Mark service as down
        ServiceDownConfig.markDown(targetService, 30000); // Down for 30 seconds
    }
    
    /**
     * SIMULATE NETWORK PARTITION
     */
    public void simulateNetworkPartition() {
        log.warn("🐒 Simulating network partition");
        
        // Drop packets for some services
        NetworkPartitionConfig.partition("payment-service", true);
        NetworkPartitionConfig.partition("fraud-service", true);
        
        // Schedule recovery
        new Thread(() -> {
            try {
                Thread.sleep(10000);
                NetworkPartitionConfig.partition("payment-service", false);
                NetworkPartitionConfig.partition("fraud-service", false);
                log.info("🔄 Network partition healed");
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }).start();
    }
    
    /**
     * SIMULATE RESOURCE EXHAUSTION
     */
    public void simulateResourceExhaustion() {
        log.warn("🐒 Simulating resource exhaustion");
        
        // Simulate by allocating large memory
        try {
            byte[] memory = new byte[100 * 1024 * 1024]; // 100MB
            log.info("Allocated 100MB for chaos testing");
            
            // Release after 5 seconds
            new Thread(() -> {
                try {
                    Thread.sleep(5000);
                    System.gc();
                    log.info("Released chaos memory");
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }).start();
        } catch (OutOfMemoryError e) {
            log.error("Chaos monkey caused OOM - This is expected!");
        }
    }
    
    /**
     * CHECK IF CHAOS MODE IS ENABLED
     */
    private boolean isChaosModeEnabled() {
        // Check environment variable
        return "true".equals(System.getenv("CHAOS_MONKEY_ENABLED"));
    }
    
    /**
     * GET RANDOM SERVICE
     */
    private String getRandomService() {
        String[] services = {"payment-service", "fraud-service", "database", "notification-service"};
        return services[random.nextInt(services.length)];
    }
    
    /**
     * CHAOS TYPES
     */
    private enum ChaosType {
        LATENCY, EXCEPTION, SERVICE_DOWN, NETWORK_PARTITION, RESOURCE_EXHAUSTION
    }
    
    /**
     * SERVICE LATENCY CONFIG
     */
    public static class ServiceLatencyConfig {
        private static final ConcurrentHashMap<String, Long> latencies = new ConcurrentHashMap<>();
        
        public static void setLatency(String service, long latency) {
            latencies.put(service, latency);
        }
        
        public static long getLatency(String service) {
            return latencies.getOrDefault(service, 0L);
        }
        
        public static void clearLatency(String service) {
            latencies.remove(service);
        }
    }
    
    /**
     * SERVICE EXCEPTION CONFIG
     */
    public static class ServiceExceptionConfig {
        private static final ConcurrentHashMap<String, RuntimeException> exceptions = new ConcurrentHashMap<>();
        
        public static void setException(String service, RuntimeException exception) {
            exceptions.put(service, exception);
        }
        
        public static RuntimeException getException(String service) {
            return exceptions.get(service);
        }
        
        public static void clearException(String service) {
            exceptions.remove(service);
        }
    }
    
    /**
     * SERVICE DOWN CONFIG
     */
    public static class ServiceDownConfig {
        private static final ConcurrentHashMap<String, Long> downTimes = new ConcurrentHashMap<>();
        
        public static void markDown(String service, long duration) {
            downTimes.put(service, System.currentTimeMillis() + duration);
        }
        
        public static boolean isDown(String service) {
            Long downUntil = downTimes.get(service);
            if (downUntil == null) {
                return false;
            }
            if (System.currentTimeMillis() > downUntil) {
                downTimes.remove(service);
                return false;
            }
            return true;
        }
    }
    
    /**
     * NETWORK PARTITION CONFIG
     */
    public static class NetworkPartitionConfig {
        private static final ConcurrentHashMap<String, Boolean> partitions = new ConcurrentHashMap<>();
        
        public static void partition(String service, boolean enabled) {
            partitions.put(service, enabled);
        }
        
        public static boolean isPartitioned(String service) {
            return partitions.getOrDefault(service, false);
        }
    }
}
```

---

### 4. Chaos Injection Interceptor

#### ChaosInterceptor.java
```java
package com.banking.order.interceptor;

import com.banking.order.chaos.ChaosMonkeyService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;

import javax.interceptor.AroundInvoke;
import javax.interceptor.Interceptor;
import javax.interceptor.InvocationContext;
import java.lang.reflect.Method;

/**
 * CHAOS INTERCEPTOR
 * Injects chaos into service calls
 */
@Component
@Interceptor
@Slf4j
@RequiredArgsConstructor
public class ChaosInterceptor {
    
    private final ChaosMonkeyService chaosMonkeyService;
    
    @AroundInvoke
    public Object injectChaos(InvocationContext context) throws Exception {
        String targetService = getTargetService(context);
        
        // Check if service is down
        if (ChaosMonkeyService.ServiceDownConfig.isDown(targetService)) {
            log.warn("🐒 Service {} is down (chaos)", targetService);
            throw new RestClientException("Service unavailable (chaos injected)");
        }
        
        // Check network partition
        if (ChaosMonkeyService.NetworkPartitionConfig.isPartitioned(targetService)) {
            log.warn("🐒 Network partition for {}", targetService);
            throw new RestClientException("Network error (chaos injected)");
        }
        
        // Inject latency
        long latency = ChaosMonkeyService.ServiceLatencyConfig.getLatency(targetService);
        if (latency > 0) {
            log.warn("🐒 Injecting {}ms latency into {}", latency, targetService);
            Thread.sleep(latency);
            ChaosMonkeyService.ServiceLatencyConfig.clearLatency(targetService);
        }
        
        // Inject exception
        RuntimeException exception = ChaosMonkeyService.ServiceExceptionConfig.getException(targetService);
        if (exception != null) {
            log.warn("🐒 Injecting exception into {}", targetService);
            ChaosMonkeyService.ServiceExceptionConfig.clearException(targetService);
            throw exception;
        }
        
        try {
            return context.proceed();
        } catch (Exception e) {
            log.error("Service call failed: {}", e.getMessage());
            throw e;
        }
    }
    
    private String getTargetService(InvocationContext context) {
        Method method = context.getMethod();
        String className = method.getDeclaringClass().getSimpleName();
        
        if (className.contains("Payment")) {
            return "payment-service";
        } else if (className.contains("Fraud")) {
            return "fraud-service";
        } else if (className.contains("Notification")) {
            return "notification-service";
        } else if (className.contains("Repository")) {
            return "database";
        }
        return "unknown";
    }
}
```

---

### 5. Performance Optimization Service

#### PerformanceOptimizer.java
```java
package com.banking.order.performance;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/**
 * PERFORMANCE OPTIMIZER
 * Monitors performance and applies optimizations
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class PerformanceOptimizer {
    
    private final MeterRegistry meterRegistry;
    private final RedisTemplate<String, Object> redisTemplate;
    
    // Performance metrics
    private final ConcurrentHashMap<String, PerformanceMetric> metrics = new ConcurrentHashMap<>();
    private final AtomicLong totalOptimizations = new AtomicLong(0);
    
    /**
     * SCHEDULED PERFORMANCE OPTIMIZATION
     */
    @Scheduled(fixedDelay = 30000)
    public void optimizePerformance() {
        log.debug("🔄 Running performance optimization");
        
        // Check heap usage
        MemoryMXBean memoryBean = ManagementFactory.getMemoryMXBean();
        MemoryUsage heapMemory = memoryBean.getHeapMemoryUsage();
        double heapUsagePercent = (double) heapMemory.getUsed() / heapMemory.getMax() * 100;
        
        log.debug("Heap usage: {:.2f}%", heapUsagePercent);
        
        // Optimize based on metrics
        if (heapUsagePercent > 80) {
            optimizeMemory();
        }
        
        // Check cache hit rate
        long cacheHits = meterRegistry.find("cache.hits").counter().count();
        long cacheMisses = meterRegistry.find("cache.misses").counter().count();
        long totalCache = cacheHits + cacheMisses;
        
        if (totalCache > 0) {
            double hitRate = (double) cacheHits / totalCache * 100;
            log.debug("Cache hit rate: {:.2f}%", hitRate);
            
            if (hitRate < 50) {
                optimizeCache();
            }
        }
        
        // Check thread pool
        optimizeThreadPool();
    }
    
    /**
     * OPTIMIZE MEMORY
     */
    public void optimizeMemory() {
        log.info("🧹 Optimizing memory usage");
        totalOptimizations.incrementAndGet();
        
        // Clear cache if needed
        redisTemplate.clear();
        
        // Request GC
        System.gc();
        
        // Record metric
        meterRegistry.counter("performance.optimizations", "type", "memory").increment();
    }
    
    /**
     * OPTIMIZE CACHE
     */
    public void optimizeCache() {
        log.info("📊 Optimizing cache configuration");
        totalOptimizations.incrementAndGet();
        
        // Adjust cache TTL
        meterRegistry.counter("performance.optimizations", "type", "cache").increment();
    }
    
    /**
     * OPTIMIZE THREAD POOL
     */
    public void optimizeThreadPool() {
        log.debug("🔧 Optimizing thread pool");
        
        // Check thread pool utilization
        // Adjust based on current load
        totalOptimizations.incrementAndGet();
    }
    
    /**
     * GET PERFORMANCE STATISTICS
     */
    public Map<String, Object> getPerformanceStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalOptimizations", totalOptimizations.get());
        stats.put("memoryUsage", getMemoryUsage());
        stats.put("cacheStats", getCacheStats());
        stats.put("threadPoolStats", getThreadPoolStats());
        return stats;
    }
    
    private Map<String, Object> getMemoryUsage() {
        MemoryMXBean memoryBean = ManagementFactory.getMemoryMXBean();
        MemoryUsage heapUsage = memoryBean.getHeapMemoryUsage();
        MemoryUsage nonHeapUsage = memoryBean.getNonHeapMemoryUsage();
        
        Map<String, Object> memory = new HashMap<>();
        memory.put("heapUsed", heapUsage.getUsed());
        memory.put("heapMax", heapUsage.getMax());
        memory.put("heapUsagePercent", (double) heapUsage.getUsed() / heapUsage.getMax() * 100);
        memory.put("nonHeapUsed", nonHeapUsage.getUsed());
        return memory;
    }
    
    private Map<String, Object> getCacheStats() {
        Map<String, Object> cache = new HashMap<>();
        // Get cache metrics
        return cache;
    }
    
    private Map<String, Object> getThreadPoolStats() {
        Map<String, Object> threadPool = new HashMap<>();
        // Get thread pool metrics
        return threadPool;
    }
}
```

---

## 🧪 Chaos Testing Scenarios

### ChaosTest.java
```java
package com.banking.order.chaos;

import com.banking.order.model.OrderRequest;
import com.banking.order.service.OrderServiceWithResilience;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class ChaosTest {
    
    @Autowired
    private ChaosMonkeyService chaosMonkeyService;
    
    @Autowired
    private OrderServiceWithResilience orderService;
    
    @Test
    public void testLatencyInjection() throws Exception {
        // Enable chaos
        System.setProperty("CHAOS_MONKEY_ENABLED", "true");
        
        // Inject latency
        chaosMonkeyService.injectLatency();
        
        // Make request
        OrderRequest request = createTestRequest();
        var response = orderService.processOrder(request);
        
        System.out.println("Response with latency: " + response);
    }
    
    @Test
    public void testServiceDownScenario() throws Exception {
        System.setProperty("CHAOS_MONKEY_ENABLED", "true");
        
        // Simulate payment service down
        chaosMonkeyService.simulateServiceDown();
        
        // Make request - should fail gracefully
        OrderRequest request = createTestRequest();
        var response = orderService.processOrder(request);
        
        System.out.println("Response with service down: " + response);
        assert response.getStatus() == OrderStatus.PAYMENT_FAILED;
    }
    
    @Test
    public void testNetworkPartition() throws Exception {
        System.setProperty("CHAOS_MONKEY_ENABLED", "true");
        
        // Simulate network partition
        chaosMonkeyService.simulateNetworkPartition();
        
        // Multiple requests should fail
        for (int i = 0; i < 10; i++) {
            OrderRequest request = createTestRequest();
            try {
                var response = orderService.processOrder(request);
                System.out.println("Request " + i + ": " + response.getStatus());
            } catch (Exception e) {
                System.out.println("Request " + i + ": Failed - " + e.getMessage());
            }
            Thread.sleep(1000);
        }
    }
    
    @Test
    public void testResourceExhaustion() throws Exception {
        System.setProperty("CHAOS_MONKEY_ENABLED", "true");
        
        // Simulate resource exhaustion
        chaosMonkeyService.simulateResourceExhaustion();
        
        // Should handle OOM gracefully
        OrderRequest request = createTestRequest();
        var response = orderService.processOrder(request);
        
        System.out.println("Response after resource exhaustion: " + response);
    }
    
    @Test
    public void testCombinedChaos() throws Exception {
        System.setProperty("CHAOS_MONKEY_ENABLED", "true");
        
        // Run chaos for 5 minutes
        CompletableFuture.runAsync(() -> {
            for (int i = 0; i < 10; i++) {
                chaosMonkeyService.injectChaos();
                try {
                    Thread.sleep(30000);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        });
        
        // Send requests during chaos
        for (int i = 0; i < 20; i++) {
            OrderRequest request = createTestRequest();
            try {
                var response = orderService.processOrder(request);
                System.out.println("Request " + i + ": " + response.getStatus());
            } catch (Exception e) {
                System.out.println("Request " + i + ": Failed - " + e.getMessage());
            }
            Thread.sleep(5000);
        }
    }
    
    private OrderRequest createTestRequest() {
        return OrderRequest.builder()
            .customerId("CHAOS-CUST")
            .amount(new BigDecimal("1500"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .description("Chaos Test Order")
            .build();
    }
}
```

---

## 🎯 **Key Takeaways - Production Hardening**

| Practice | Purpose | Implementation |
|----------|---------|----------------|
| **Performance Testing** | Validate performance under load | JMeter, K6 |
| **Chaos Engineering** | Test resilience to failures | Chaos Monkey |
| **Failure Injection** | Validate error handling | Service down, latency |
| **Performance Optimization** | Optimize system performance | Memory, cache, thread pools |
| **Capacity Planning** | Plan for growth | Load testing, monitoring |

---

## 🚀 **Next Up: Deployment Strategies**

We'll cover:
1. **Blue-Green Deployment**
2. **Canary Releases**
3. **Rolling Updates**
4. **Feature Flags**
5. **Database Migrations**

**Shall I continue?** 🚀