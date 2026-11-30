---
notion_page_id: 3f5db6aa-17a8-819f-9e7d-ce48dce99c49
---
# Phase 5: Deployment Strategies 🚀

## Part 2: Blue-Green, Canary & Rolling Updates

Let's implement comprehensive **Deployment Strategies** for our banking application to ensure zero-downtime deployments!

---

## 🎯 What We'll Cover Today

1. **Deployment Strategy Fundamentals**
2. **Blue-Green Deployment**
3. **Canary Releases**
4. **Rolling Updates**
5. **Feature Flags in Deployment**
6. **Database Migration Strategies**
7. **Automated Rollback**

---

## 📊 Deployment Architecture

```mermaid
graph TB
    subgraph "Deployment Strategies"
        BG[Blue-Green<br/>Zero Downtime]
        Canary[Canary Releases<br/>Gradual Rollout]
        Rolling[Rolling Updates<br/>Phased Updates]
        Feature[Feature Flags<br/>Toggle Control]
    end
    
    subgraph "Traffic Management"
        LB[Load Balancer]
        Router[Traffic Router]
        Split[Traffic Split]
    end
    
    subgraph "Environments"
        Prod[Production]
        Staging[Staging]
        Preview[Preview]
    end
    
    BG --> LB
    Canary --> Router
    Canary --> Split
    Rolling --> Prod
    
    Feature --> Staging
    Feature --> Preview
    
    style BG fill:#4ECDC4
    style Canary fill:#45B7D1
    style Rolling fill:#96CEB4
    style Feature fill:#F9CA24
```

---

## 🏦 Deployment Configuration

### 1. Blue-Green Deployment Configuration

#### blue-green-deployment.yaml
```yaml
# Blue-Green Deployment for Order Service
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service-blue
  namespace: banking
  labels:
    app: order-service
    version: blue
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-service
      version: blue
  template:
    metadata:
      labels:
        app: order-service
        version: blue
    spec:
      containers:
      - name: order-service
        image: order-service:blue
        imagePullPolicy: Always
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "blue,prod"
        - name: SERVICE_VERSION
          value: "blue"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: db-secrets
              key: url
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8081
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8081
          initialDelaySeconds: 20
          periodSeconds: 5
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service-green
  namespace: banking
  labels:
    app: order-service
    version: green
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-service
      version: green
  template:
    metadata:
      labels:
        app: order-service
        version: green
    spec:
      containers:
      - name: order-service
        image: order-service:green
        imagePullPolicy: Always
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "green,prod"
        - name: SERVICE_VERSION
          value: "green"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: db-secrets
              key: url
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8081
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8081
          initialDelaySeconds: 20
          periodSeconds: 5
---
# Service pointing to active deployment (Blue or Green)
apiVersion: v1
kind: Service
metadata:
  name: order-service
  namespace: banking
  labels:
    app: order-service
spec:
  selector:
    app: order-service
    version: blue  # Changed to green during deployment
  ports:
  - port: 80
    targetPort: 8081
  type: LoadBalancer
```

### 2. Canary Deployment Configuration

#### canary-deployment.yaml
```yaml
# Canary Deployment with Traffic Splitting
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service-stable
  namespace: banking
  labels:
    app: order-service
    track: stable
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-service
      track: stable
  template:
    metadata:
      labels:
        app: order-service
        track: stable
    spec:
      containers:
      - name: order-service
        image: order-service:stable
        imagePullPolicy: Always
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "prod"
        - name: DEPLOYMENT_TRACK
          value: "stable"
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service-canary
  namespace: banking
  labels:
    app: order-service
    track: canary
spec:
  replicas: 1  # Small initial canary
  selector:
    matchLabels:
      app: order-service
      track: canary
  template:
    metadata:
      labels:
        app: order-service
        track: canary
    spec:
      containers:
      - name: order-service
        image: order-service:canary
        imagePullPolicy: Always
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "prod"
        - name: DEPLOYMENT_TRACK
          value: "canary"
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
---
# Service for both stable and canary
apiVersion: v1
kind: Service
metadata:
  name: order-service
  namespace: banking
  labels:
    app: order-service
spec:
  selector:
    app: order-service
  ports:
  - port: 80
    targetPort: 8081
  type: LoadBalancer
---
# Virtual Service for traffic splitting (Istio)
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: order-service
  namespace: banking
spec:
  hosts:
  - order-service
  http:
  - match:
    - headers:
        canary:
          exact: "true"
    route:
    - destination:
        host: order-service
        subset: canary
      weight: 100
  - route:
    - destination:
        host: order-service
        subset: stable
      weight: 90
    - destination:
        host: order-service
        subset: canary
      weight: 10
---
# Destination Rules for subsets
apiVersion: networking.istio.io/v1alpha3
kind: DestinationRule
metadata:
  name: order-service
  namespace: banking
spec:
  host: order-service
  subsets:
  - name: stable
    labels:
      track: stable
  - name: canary
    labels:
      track: canary
```

---

### 3. Rolling Update Strategy

#### rolling-update.yaml
```yaml
# Rolling Update Configuration
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: banking
  labels:
    app: order-service
spec:
  replicas: 5
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2          # Can create 2 extra pods during update
      maxUnavailable: 1    # Can have 1 pod unavailable during update
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      containers:
      - name: order-service
        image: order-service:latest
        imagePullPolicy: Always
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "prod"
        lifecycle:
          preStop:
            exec:
              command: ["sh", "-c", "sleep 30"]  # Graceful shutdown
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8081
          initialDelaySeconds: 10
          periodSeconds: 5
          successThreshold: 1
          failureThreshold: 3
        livenessProbe:
          httpGet:
            path: /actuator/health/liveness
            port: 8081
          initialDelaySeconds: 30
          periodSeconds: 10
          successThreshold: 1
          failureThreshold: 3
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
---
# Pod Disruption Budget for high availability
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: order-service-pdb
  namespace: banking
spec:
  minAvailable: 3
  selector:
    matchLabels:
      app: order-service
```

---

### 4. Feature Flag Deployment Service

#### FeatureFlagDeploymentService.java
```java
package com.banking.order.deployment;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * FEATURE FLAG DEPLOYMENT SERVICE
 * Manages feature flags for deployment control
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class FeatureFlagDeploymentService {
    
    private final RestTemplate restTemplate;
    private final MeterRegistry meterRegistry;
    
    // Feature flags
    private final ConcurrentHashMap<String, FeatureFlag> flags = new ConcurrentHashMap<>();
    
    // Deployment state
    private final ConcurrentHashMap<String, DeploymentState> deploymentStates = new ConcurrentHashMap<>();
    private final AtomicInteger canaryPercentage = new AtomicInteger(0);
    private final AtomicBoolean isBlueActive = new AtomicBoolean(true);
    
    @PostConstruct
    public void init() {
        // Initialize feature flags
        flags.put("new-payment-flow", FeatureFlag.builder()
            .name("new-payment-flow")
            .enabled(false)
            .percentage(0)
            .description("Enable new payment processing flow")
            .build());
        
        flags.put("redis-cache-v2", FeatureFlag.builder()
            .name("redis-cache-v2")
            .enabled(false)
            .percentage(20)
            .description("Use Redis cache v2 with improved performance")
            .build());
        
        flags.put("fraud-detection-ml", FeatureFlag.builder()
            .name("fraud-detection-ml")
            .enabled(false)
            .percentage(10)
            .description("Use ML-based fraud detection")
            .build());
        
        flags.put("async-notifications", FeatureFlag.builder()
            .name("async-notifications")
            .enabled(true)
            .percentage(100)
            .description("Send notifications asynchronously")
            .build());
    }
    
    /**
     * CHECK IF FEATURE IS ENABLED
     */
    public boolean isFeatureEnabled(String featureName, String userId) {
        FeatureFlag flag = flags.get(featureName);
        if (flag == null) {
            return false;
        }
        
        if (flag.isEnabled()) {
            // Check percentage rollout
            if (flag.getPercentage() >= 100) {
                return true;
            }
            
            // Use consistent hashing for user
            int hash = Math.abs(userId.hashCode()) % 100;
            return hash < flag.getPercentage();
        }
        
        return false;
    }
    
    /**
     * ENABLE/DISABLE FEATURE
     */
    public void setFeatureFlag(String name, boolean enabled, int percentage) {
        FeatureFlag flag = flags.get(name);
        if (flag != null) {
            flag.setEnabled(enabled);
            flag.setPercentage(percentage);
            log.info("🔧 Feature flag '{}' set to enabled={}, percentage={}%", 
                name, enabled, percentage);
            
            // Record metric
            meterRegistry.counter("feature.flag.changes",
                "feature", name,
                "enabled", String.valueOf(enabled)
            ).increment();
        }
    }
    
    /**
     * GET FEATURE FLAG STATUS
     */
    public Map<String, Object> getFeatureFlags() {
        Map<String, Object> status = new HashMap<>();
        flags.forEach((name, flag) -> {
            Map<String, Object> flagStatus = new HashMap<>();
            flagStatus.put("enabled", flag.isEnabled());
            flagStatus.put("percentage", flag.getPercentage());
            flagStatus.put("description", flag.getDescription());
            status.put(name, flagStatus);
        });
        return status;
    }
    
    /**
     * UPDATE CANARY DEPLOYMENT PERCENTAGE
     */
    public void updateCanaryPercentage(int percentage) {
        if (percentage < 0 || percentage > 100) {
            throw new IllegalArgumentException("Percentage must be between 0 and 100");
        }
        
        canaryPercentage.set(percentage);
        log.info("🔄 Canary deployment percentage updated to {}%", percentage);
        
        // Update deployment state
        deploymentStates.put("canary", DeploymentState.builder()
            .percentage(percentage)
            .status(percentage == 100 ? "COMPLETE" : 
                    percentage > 0 ? "IN_PROGRESS" : "NOT_STARTED")
            .timestamp(LocalDateTime.now())
            .build());
    }
    
    /**
     * SWITCH BLUE-GREEN DEPLOYMENT
     */
    public void switchBlueGreen(boolean activateBlue) {
        isBlueActive.set(activateBlue);
        String activeColor = activateBlue ? "BLUE" : "GREEN";
        log.info("🔄 Switching to {} deployment", activeColor);
        
        // Update deployment state
        deploymentStates.put("blue-green", DeploymentState.builder()
            .status(activeColor)
            .timestamp(LocalDateTime.now())
            .build());
    }
    
    /**
     * CHECK IF REQUEST SHOULD ROUTE TO CANARY
     */
    public boolean shouldRouteToCanary(String userId) {
        int percentage = canaryPercentage.get();
        if (percentage <= 0) {
            return false;
        }
        if (percentage >= 100) {
            return true;
        }
        
        // Consistent hashing
        int hash = Math.abs(userId.hashCode()) % 100;
        return hash < percentage;
    }
    
    /**
     * GET DEPLOYMENT STATUS
     */
    public Map<String, Object> getDeploymentStatus() {
        Map<String, Object> status = new HashMap<>();
        
        status.put("canaryPercentage", canaryPercentage.get());
        status.put("blueActive", isBlueActive.get());
        status.put("activeColor", isBlueActive.get() ? "BLUE" : "GREEN");
        status.put("featureFlags", getFeatureFlags());
        status.put("deployments", deploymentStates);
        
        return status;
    }
    
    /**
     * AUTO ROLLBACK ON ERROR
     */
    public void autoRollback(String deployment, String reason) {
        log.error("🔄 Auto-rollback triggered for {}: {}", deployment, reason);
        
        // Record rollback
        meterRegistry.counter("deployment.rollbacks",
            "deployment", deployment,
            "reason", reason
        ).increment();
        
        // Perform rollback actions
        switch (deployment) {
            case "canary":
                canaryPercentage.set(0);
                log.info("⏪ Canary deployment rolled back to 0%");
                break;
            case "blue-green":
                // Switch back to previous color
                isBlueActive.set(!isBlueActive.get());
                log.info("⏪ Blue-Green deployment rolled back");
                break;
            case "feature":
                // Disable feature
                flags.values().forEach(flag -> flag.setEnabled(false));
                log.info("⏪ All features disabled");
                break;
        }
        
        // Send alert
        sendRollbackAlert(deployment, reason);
    }
    
    private void sendRollbackAlert(String deployment, String reason) {
        // In production, send to Slack, PagerDuty, etc.
        log.warn("🚨 ALERT: Rollback triggered for {} - {}", deployment, reason);
    }
}
```

---

### 5. Deployment Automation Service

#### DeploymentAutomationService.java
```java
package com.banking.order.deployment;

import io.micrometer.core.instrument.MeterRegistry;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * DEPLOYMENT AUTOMATION SERVICE
 * Automates deployment processes
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class DeploymentAutomationService {
    
    private final FeatureFlagDeploymentService featureFlagService;
    private final MeterRegistry meterRegistry;
    
    // Deployment tracking
    private final ConcurrentHashMap<String, DeploymentInfo> activeDeployments = new ConcurrentHashMap<>();
    private final AtomicBoolean isDeploymentInProgress = new AtomicBoolean(false);
    
    /**
     * AUTOMATED CANARY DEPLOYMENT
     * Gradually increases canary traffic
     */
    @Scheduled(fixedDelay = 60000) // Check every minute
    public void automateCanaryDeployment() {
        if (!isDeploymentInProgress.get()) {
            return;
        }
        
        DeploymentInfo canaryDeployment = activeDeployments.get("canary");
        if (canaryDeployment == null) {
            return;
        }
        
        int currentPercentage = featureFlagService.getCanaryPercentage();
        int targetPercentage = canaryDeployment.getTargetPercentage();
        
        if (currentPercentage < targetPercentage) {
            int newPercentage = Math.min(currentPercentage + 10, targetPercentage);
            featureFlagService.updateCanaryPercentage(newPercentage);
            log.info("📈 Increasing canary deployment to {}%", newPercentage);
            
            // Record metric
            meterRegistry.counter("deployment.canary.progress",
                "percentage", String.valueOf(newPercentage)
            ).increment();
            
            // Check for issues before continuing
            if (detectDeploymentIssues("canary")) {
                log.warn("⚠️ Issues detected in canary deployment");
                featureFlagService.autoRollback("canary", "detected issues");
                isDeploymentInProgress.set(false);
            }
            
        } else {
            log.info("✅ Canary deployment completed at {}%", targetPercentage);
            isDeploymentInProgress.set(false);
            activeDeployments.remove("canary");
        }
    }
    
    /**
     * START CANARY DEPLOYMENT
     */
    public void startCanaryDeployment(int targetPercentage, String version) {
        if (isDeploymentInProgress.get()) {
            throw new IllegalStateException("Another deployment is in progress");
        }
        
        log.info("🚀 Starting canary deployment to {}% for version {}", targetPercentage, version);
        
        isDeploymentInProgress.set(true);
        activeDeployments.put("canary", DeploymentInfo.builder()
            .version(version)
            .targetPercentage(targetPercentage)
            .startTime(Instant.now())
            .status("IN_PROGRESS")
            .build());
        
        // Start with 10% traffic
        featureFlagService.updateCanaryPercentage(10);
    }
    
    /**
     * START BLUE-GREEN DEPLOYMENT
     */
    public void startBlueGreenDeployment(String version) {
        if (isDeploymentInProgress.get()) {
            throw new IllegalStateException("Another deployment is in progress");
        }
        
        log.info("🚀 Starting Blue-Green deployment for version {}", version);
        
        isDeploymentInProgress.set(true);
        activeDeployments.put("blue-green", DeploymentInfo.builder()
            .version(version)
            .targetPercentage(100)
            .startTime(Instant.now())
            .status("IN_PROGRESS")
            .build());
        
        // Deploy green version
        deployGreenVersion(version);
    }
    
    /**
     * DETECT DEPLOYMENT ISSUES
     */
    private boolean detectDeploymentIssues(String deployment) {
        // Check error rates
        double errorRate = getErrorRate();
        if (errorRate > 5.0) {
            log.error("⚠️ High error rate: {}%", errorRate);
            return true;
        }
        
        // Check response times
        double responseTime = getAverageResponseTime();
        if (responseTime > 2000) {
            log.error("⚠️ High response time: {}ms", responseTime);
            return true;
        }
        
        // Check health
        boolean healthy = checkHealth();
        if (!healthy) {
            log.error("⚠️ Health check failed");
            return true;
        }
        
        return false;
    }
    
    private double getErrorRate() {
        // Get from metrics
        return 0.0;
    }
    
    private double getAverageResponseTime() {
        // Get from metrics
        return 0.0;
    }
    
    private boolean checkHealth() {
        // Health check implementation
        return true;
    }
    
    private void deployGreenVersion(String version) {
        // Deploy green version implementation
        log.info("Deploying green version: {}", version);
    }
}
```

---

### 6. Database Migration Strategy

#### DatabaseMigrationService.java
```java
package com.banking.order.deployment;

import liquibase.Liquibase;
import liquibase.database.Database;
import liquibase.database.DatabaseFactory;
import liquibase.database.jvm.JdbcConnection;
import liquibase.resource.ClassLoaderResourceAccessor;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.sql.DataSource;
import java.sql.Connection;
import java.time.LocalDateTime;
import java.util.concurrent.ConcurrentHashMap;

/**
 * DATABASE MIGRATION SERVICE
 * Manages database migrations with zero downtime
 */
@Service
@Slf4j
@RequiredArgsConstructor
public class DatabaseMigrationService {
    
    private final DataSource dataSource;
    private final ConcurrentHashMap<String, MigrationStatus> migrationStatus = new ConcurrentHashMap<>();
    
    /**
     * EXECUTE MIGRATION
     */
    @Transactional
    public void executeMigration(String migrationName) {
        log.info("🔄 Starting database migration: {}", migrationName);
        
        try {
            // Check if migration already executed
            if (isMigrationExecuted(migrationName)) {
                log.info("Migration {} already executed", migrationName);
                return;
            }
            
            // Start migration
            MigrationStatus status = new MigrationStatus(migrationName, LocalDateTime.now());
            migrationStatus.put(migrationName, status);
            
            // Execute migration
            performMigration(migrationName);
            
            // Update status
            status.setCompleted(true);
            status.setCompletedAt(LocalDateTime.now());
            status.setSuccess(true);
            
            log.info("✅ Migration {} completed successfully", migrationName);
            
        } catch (Exception e) {
            log.error("❌ Migration {} failed: {}", migrationName, e.getMessage());
            migrationStatus.computeIfPresent(migrationName, (k, v) -> {
                v.setSuccess(false);
                v.setErrorMessage(e.getMessage());
                return v;
            });
            throw e;
        }
    }
    
    /**
     * PERFORM MIGRATION
     */
    private void performMigration(String migrationName) throws Exception {
        // Use Liquibase
        try (Connection connection = dataSource.getConnection()) {
            Database database = DatabaseFactory.getInstance()
                .findCorrectDatabaseImplementation(new JdbcConnection(connection));
            
            Liquibase liquibase = new Liquibase(
                "classpath:db/changelog/db.changelog-master.xml",
                new ClassLoaderResourceAccessor(),
                database
            );
            
            // Execute migration
            liquibase.update(migrationName);
        }
    }
    
    /**
     * CHECK IF MIGRATION WAS EXECUTED
     */
    private boolean isMigrationExecuted(String migrationName) {
        // Check if migration already executed
        // In production, query the database changelog table
        return false;
    }
    
    /**
     * ROLLBACK MIGRATION
     */
    public void rollbackMigration(String migrationName, int rollbackCount) {
        log.warn("⏪ Rolling back migration: {}", migrationName);
        
        try (Connection connection = dataSource.getConnection()) {
            Database database = DatabaseFactory.getInstance()
                .findCorrectDatabaseImplementation(new JdbcConnection(connection));
            
            Liquibase liquibase = new Liquibase(
                "classpath:db/changelog/db.changelog-master.xml",
                new ClassLoaderResourceAccessor(),
                database
            );
            
            liquibase.rollback(rollbackCount, null);
            log.info("✅ Rollback for {} completed", migrationName);
            
        } catch (Exception e) {
            log.error("❌ Rollback failed: {}", e.getMessage());
            throw new RuntimeException("Rollback failed", e);
        }
    }
    
    /**
     * GET MIGRATION STATUS
     */
    public Map<String, Object> getMigrationStatus() {
        Map<String, Object> status = new HashMap<>();
        migrationStatus.forEach((name, migrationStatus) -> {
            Map<String, Object> detail = new HashMap<>();
            detail.put("completed", migrationStatus.isCompleted());
            detail.put("success", migrationStatus.isSuccess());
            detail.put("startTime", migrationStatus.getStartTime());
            detail.put("completedAt", migrationStatus.getCompletedAt());
            if (migrationStatus.getErrorMessage() != null) {
                detail.put("error", migrationStatus.getErrorMessage());
            }
            status.put(name, detail);
        });
        return status;
    }
}
```

---

## 📊 Deployment Flow Diagram

```mermaid
sequenceDiagram
    participant Developer
    participant CI/CD
    participant Staging
    participant Canary
    participant Production
    participant Monitoring
    
    Developer->>CI/CD: Push Code
    CI/CD->>Staging: Deploy to Staging
    
    Note over Staging: Run Tests
    Staging-->>CI/CD: Tests Pass
    
    CI/CD->>Canary: Deploy Canary (10%)
    Canary-->>Monitoring: Start Monitoring
    
    loop Canary Analysis
        Monitoring->>Canary: Check Metrics
        Canary-->>Monitoring: Metrics OK
    end
    
    CI/CD->>Canary: Increase to 50%
    Note over Canary: Monitor for Issues
    
    CI/CD->>Canary: Increase to 100%
    Canary->>Production: Promote to Production
    
    Note over Production: Blue-Green Switch
    Production-->>Developer: Deployment Complete
    
    alt Issues Detected
        Canary-->>CI/CD: ⚠️ Error Rate High
        CI/CD->>Canary: Auto-Rollback
        Canary->>Production: Rollback Complete
        Production-->>Developer: Rollback Notification
    end
```

---

## 🧪 Deployment Testing

### DeploymentTest.java
```java
package com.banking.order.deployment;

import com.banking.order.model.OrderRequest;
import com.banking.order.service.OrderServiceWithResilience;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class DeploymentTest {
    
    @Autowired
    private FeatureFlagDeploymentService featureFlagService;
    
    @Autowired
    private DeploymentAutomationService deploymentAutomationService;
    
    @Autowired
    private OrderServiceWithResilience orderService;
    
    @Test
    public void testFeatureFlagRollout() throws Exception {
        // Enable feature for 10% of users
        featureFlagService.setFeatureFlag("new-payment-flow", true, 10);
        
        // Test with multiple users
        for (int i = 0; i < 100; i++) {
            String userId = "user-" + i;
            boolean enabled = featureFlagService.isFeatureEnabled("new-payment-flow", userId);
            System.out.println("User " + i + ": " + (enabled ? "ENABLED" : "DISABLED"));
        }
        
        // Check statistics
        Map<String, Object> status = featureFlagService.getFeatureFlags();
        System.out.println("Feature flag status: " + status);
    }
    
    @Test
    public void testCanaryDeployment() throws Exception {
        // Start canary deployment
        deploymentAutomationService.startCanaryDeployment(100, "v2.0.0");
        
        // Simulate traffic
        for (int i = 0; i < 50; i++) {
            String userId = "canary-user-" + i;
            boolean isCanary = featureFlagService.shouldRouteToCanary(userId);
            
            OrderRequest request = createTestRequest(userId);
            var response = orderService.processOrder(request);
            
            System.out.println("User " + i + ": " + 
                (isCanary ? "CANARY" : "STABLE") + 
                " - " + response.getStatus());
            
            Thread.sleep(100);
        }
        
        // Check deployment status
        Map<String, Object> status = featureFlagService.getDeploymentStatus();
        System.out.println("Deployment status: " + status);
    }
    
    @Test
    public void testBlueGreenDeployment() throws Exception {
        // Check current active color
        Map<String, Object> status = featureFlagService.getDeploymentStatus();
        System.out.println("Current deployment: " + status.get("activeColor"));
        
        // Switch to blue
        featureFlagService.switchBlueGreen(true);
        
        // Test requests
        for (int i = 0; i < 20; i++) {
            OrderRequest request = createTestRequest("bg-user-" + i);
            var response = orderService.processOrder(request);
            System.out.println("Request " + i + ": " + response.getStatus());
        }
        
        // Switch back to green
        featureFlagService.switchBlueGreen(false);
        System.out.println("Switched back to GREEN");
    }
    
    @Test
    public void testAutoRollback() throws Exception {
        // Simulate deployment with issues
        deploymentAutomationService.startCanaryDeployment(100, "v2.0.0");
        
        // Simulate high error rate
        for (int i = 0; i < 20; i++) {
            OrderRequest request = createTestRequest("rollback-user-" + i);
            
            // Make some requests fail
            if (i % 3 == 0) {
                // Simulate failure
                Thread.sleep(2000);
            }
            
            var response = orderService.processOrder(request);
            System.out.println("Request " + i + ": " + response.getStatus());
        }
        
        // Wait for auto-rollback detection
        Thread.sleep(65000);
        
        // Check status
        Map<String, Object> status = featureFlagService.getDeploymentStatus();
        System.out.println("Final status: " + status);
    }
    
    private OrderRequest createTestRequest(String userId) {
        return OrderRequest.builder()
            .customerId(userId)
            .amount(new BigDecimal("1500"))
            .cardNumber("4111111111111111")
            .cvv("123")
            .expiryDate("12/25")
            .description("Deployment Test Order")
            .build();
    }
}
```

---

## 📈 Deployment Metrics

```yaml
# Deployment Metrics
deployment:
  metrics:
    total_deployments: 0
    successful_deployments: 0
    failed_deployments: 0
    rollback_count: 0
    deployment_duration_seconds: 0
    
  canary:
    current_percentage: 0
    canary_error_rate: 0
    stable_error_rate: 0
    
  blue_green:
    active_color: "BLUE"
    switch_count: 0
    switch_duration_seconds: 0
    
  feature_flags:
    enabled_count: 0
    disabled_count: 0
    active_flags: []
```

---

## 🎯 **Key Takeaways - Deployment Strategies**

| Strategy | Best For | Pros | Cons |
|----------|----------|------|------|
| **Blue-Green** | Critical applications | Zero downtime, quick rollback | Double infrastructure cost |
| **Canary** | Gradual rollout | Risk reduction, gradual testing | Complex traffic management |
| **Rolling Update** | General applications | Simple, no extra cost | Slower rollback |
| **Feature Flags** | Development flexibility | Controlled rollout, A/B testing | Code complexity |

---

## 🚀 **Next Up: Database Resilience**

We'll cover:
1. **Connection Pooling**
2. **Read Replicas**
3. **Database Failover**
4. **Transaction Timeouts**

**Shall I continue?** 🚀