---
notion_page_id: 3f5db6aa-17a8-81c8-aa4f-f5157299c969
---
# Phase 5: Database Resilience 💾

## Part 3: Connection Pooling, Read Replicas & Failover

Let's implement comprehensive **Database Resilience** for our banking application!

---

## 🎯 What We'll Cover Today

1. **Database Connection Pooling**
2. **Read Replicas & Load Balancing**
3. **Database Failover Strategies**
4. **Transaction Management**
5. **Query Optimization**
6. **Connection Retry Logic**

---

## 📊 Database Resilience Architecture

```mermaid
graph TB
    subgraph "Application Layer"
        App1[Order Service]
        App2[Payment Service]
        App3[Fraud Service]
    end
    
    subgraph "Connection Pool"
        Hikari[HikariCP<br/>Connection Pool]
        Pool[Pool Management<br/>Size: 10-20]
    end
    
    subgraph "Database Layer"
        Master[(Master DB<br/>Write)]
        Replica1[(Replica 1<br/>Read)]
        Replica2[(Replica 2<br/>Read)]
        Replica3[(Replica 3<br/>Read)]
    end
    
    subgraph "Load Balancing"
        LB[Read/Write Splitter]
        Health[Health Check]
        Failover[Failover Manager]
    end
    
    App1 --> Hikari
    App2 --> Hikari
    App3 --> Hikari
    
    Hikari --> Pool
    Pool --> LB
    
    LB -->|Write| Master
    LB -->|Read| Replica1
    LB -->|Read| Replica2
    LB -->|Read| Replica3
    
    Health --> Master
    Health --> Replica1
    Health --> Replica2
    Health --> Replica3
    
    Failover --> Master
    
    style Hikari fill:#4ECDC4
    style Master fill:#FF6B6B
    style Replica1 fill:#45B7D1
    style Replica2 fill:#45B7D1
    style Replica3 fill:#45B7D1
```

---

## 🏦 Database Resilience Implementation

### 1. Advanced Connection Pool Configuration

#### DatabaseConfig.java
```java
package com.banking.order.config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.jdbc.datasource.LazyConnectionDataSourceProxy;
import org.springframework.orm.jpa.JpaTransactionManager;
import org.springframework.orm.jpa.LocalContainerEntityManagerFactoryBean;
import org.springframework.orm.jpa.vendor.HibernateJpaVendorAdapter;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.EnableTransactionManagement;

import javax.sql.DataSource;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;

@Configuration
@EnableTransactionManagement
@EnableJpaRepositories(
    basePackages = "com.banking.order.repository",
    entityManagerFactoryRef = "entityManagerFactory",
    transactionManagerRef = "transactionManager"
)
public class DatabaseConfig {
    
    @Value("${spring.datasource.url}")
    private String masterUrl;
    
    @Value("${spring.datasource.replica.url}")
    private String replicaUrl;
    
    @Value("${spring.datasource.username}")
    private String username;
    
    @Value("${spring.datasource.password}")
    private String password;
    
    /**
     * MASTER DATA SOURCE WITH CONNECTION POOL
     */
    @Primary
    @Bean(name = "masterDataSource")
    public DataSource masterDataSource() {
        HikariConfig config = new HikariConfig();
        
        // Basic configuration
        config.setJdbcUrl(masterUrl);
        config.setUsername(username);
        config.setPassword(password);
        config.setDriverClassName("org.postgresql.Driver");
        
        // Connection pool settings
        config.setMaximumPoolSize(20);
        config.setMinimumIdle(5);
        config.setIdleTimeout(300000); // 5 minutes
        config.setMaxLifetime(600000); // 10 minutes
        config.setConnectionTimeout(30000); // 30 seconds
        config.setValidationTimeout(5000); // 5 seconds
        config.setLeakDetectionThreshold(60000); // 60 seconds
        
        // Advanced settings
        config.addDataSourceProperty("cachePrepStmts", "true");
        config.addDataSourceProperty("prepStmtCacheSize", "250");
        config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
        config.addDataSourceProperty("useServerPrepStmts", "true");
        config.addDataSourceProperty("useLocalSessionState", "true");
        config.addDataSourceProperty("rewriteBatchedStatements", "true");
        config.addDataSourceProperty("cacheResultSetMetadata", "true");
        config.addDataSourceProperty("cacheServerConfiguration", "true");
        config.addDataSourceProperty("elideSetAutoCommits", "true");
        config.addDataSourceProperty("maintainTimeStats", "false");
        
        // Connection test query
        config.setConnectionTestQuery("SELECT 1");
        
        // Metrics
        config.setMetricRegistry(getMetricRegistry());
        
        return new HikariDataSource(config);
    }
    
    /**
     * REPLICA DATA SOURCE (Read-Only)
     */
    @Bean(name = "replicaDataSource")
    public DataSource replicaDataSource() {
        HikariConfig config = new HikariConfig();
        
        config.setJdbcUrl(replicaUrl);
        config.setUsername(username);
        config.setPassword(password);
        config.setDriverClassName("org.postgresql.Driver");
        
        // Replica specific settings
        config.setMaximumPoolSize(30); // More connections for reads
        config.setMinimumIdle(10);
        config.setIdleTimeout(300000);
        config.setMaxLifetime(600000);
        config.setConnectionTimeout(30000);
        config.setValidationTimeout(5000);
        config.setLeakDetectionThreshold(60000);
        
        config.addDataSourceProperty("readOnly", "true");
        config.setConnectionTestQuery("SELECT 1");
        
        return new HikariDataSource(config);
    }
    
    /**
     * READ/WRITE ROUTING DATA SOURCE
     */
    @Bean
    public DataSource routingDataSource(
            @Qualifier("masterDataSource") DataSource master,
            @Qualifier("replicaDataSource") DataSource replica) {
        
        Map<Object, Object> targetDataSources = new HashMap<>();
        targetDataSources.put(DataSourceType.WRITE, master);
        targetDataSources.put(DataSourceType.READ, replica);
        
        RoutingDataSource routingDataSource = new RoutingDataSource();
        routingDataSource.setDefaultTargetDataSource(master);
        routingDataSource.setTargetDataSources(targetDataSources);
        
        return routingDataSource;
    }
    
    /**
     * LAZY CONNECTION DATA SOURCE
     */
    @Primary
    @Bean(name = "dataSource")
    public DataSource dataSource(@Qualifier("routingDataSource") DataSource routingDataSource) {
        return new LazyConnectionDataSourceProxy(routingDataSource);
    }
    
    /**
     * ENTITY MANAGER FACTORY
     */
    @Primary
    @Bean(name = "entityManagerFactory")
    public LocalContainerEntityManagerFactoryBean entityManagerFactory(
            @Qualifier("dataSource") DataSource dataSource) {
        
        LocalContainerEntityManagerFactoryBean em = new LocalContainerEntityManagerFactoryBean();
        em.setDataSource(dataSource);
        em.setPackagesToScan("com.banking.order.entity");
        
        HibernateJpaVendorAdapter vendorAdapter = new HibernateJpaVendorAdapter();
        vendorAdapter.setGenerateDdl(false);
        vendorAdapter.setShowSql(false);
        em.setJpaVendorAdapter(vendorAdapter);
        
        Map<String, Object> properties = new HashMap<>();
        properties.put("hibernate.dialect", "org.hibernate.dialect.PostgreSQLDialect");
        properties.put("hibernate.hbm2ddl.auto", "validate");
        properties.put("hibernate.default_schema", "public");
        properties.put("hibernate.connection.autocommit", "false");
        properties.put("hibernate.id.new_generator_mappings", "true");
        properties.put("hibernate.jdbc.lob.non_contextual_creation", "true");
        properties.put("hibernate.cache.use_second_level_cache", "true");
        properties.put("hibernate.cache.region.factory_class", 
            "org.hibernate.cache.jcache.JCacheRegionFactory");
        properties.put("hibernate.javax.cache.provider", 
            "org.ehcache.jsr107.EhcacheCachingProvider");
        properties.put("hibernate.cache.use_query_cache", "true");
        properties.put("hibernate.generate_statistics", "false");
        properties.put("hibernate.format_sql", "false");
        properties.put("hibernate.use_sql_comments", "false");
        
        // Connection settings
        properties.put("hibernate.jdbc.fetch_size", "100");
        properties.put("hibernate.jdbc.batch_size", "50");
        properties.put("hibernate.order_inserts", "true");
        properties.put("hibernate.order_updates", "true");
        properties.put("hibernate.jdbc.batch_versioned_data", "true");
        
        em.setJpaPropertyMap(properties);
        
        return em;
    }
    
    /**
     * TRANSACTION MANAGER
     */
    @Primary
    @Bean(name = "transactionManager")
    public PlatformTransactionManager transactionManager(
            @Qualifier("entityManagerFactory") LocalContainerEntityManagerFactoryBean emf) {
        return new JpaTransactionManager(emf.getObject());
    }
    
    /**
     * READ-ONLY TRANSACTION MANAGER
     */
    @Bean(name = "readOnlyTransactionManager")
    public PlatformTransactionManager readOnlyTransactionManager(
            @Qualifier("replicaDataSource") DataSource dataSource) {
        return new JpaTransactionManager(entityManagerFactory(dataSource).getObject());
    }
}
```

---

### 2. Read/Write Routing Data Source

#### RoutingDataSource.java
```java
package com.banking.order.config;

import org.springframework.jdbc.datasource.lookup.AbstractRoutingDataSource;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * ROUTING DATA SOURCE
 * Routes read operations to replicas and writes to master
 */
public class RoutingDataSource extends AbstractRoutingDataSource {
    
    @Override
    protected Object determineCurrentLookupKey() {
        boolean isReadOnly = TransactionSynchronizationManager.isCurrentTransactionReadOnly();
        return isReadOnly ? DataSourceType.READ : DataSourceType.WRITE;
    }
}

/**
 * DATA SOURCE TYPES
 */
enum DataSourceType {
    READ, WRITE
}
```

### 3. Database Health Check

#### DatabaseHealthIndicator.java
```java
package com.banking.order.health;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Component
@Slf4j
@RequiredArgsConstructor
public class DatabaseHealthIndicator implements HealthIndicator {
    
    private final DataSource masterDataSource;
    private final DataSource replicaDataSource;
    
    private final ConcurrentHashMap<String, DatabaseStatus> dbStatus = new ConcurrentHashMap<>();
    private final AtomicLong totalChecks = new AtomicLong(0);
    private final AtomicLong failedChecks = new AtomicLong(0);
    
    @Override
    public Health health() {
        totalChecks.incrementAndGet();
        
        Health.Builder builder = Health.up();
        
        // Check master database
        Health masterHealth = checkMasterDatabase();
        builder.withDetail("master", masterHealth);
        
        // Check replica database
        Health replicaHealth = checkReplicaDatabase();
        builder.withDetail("replica", replicaHealth);
        
        // Check connection pool status
        builder.withDetail("pool", getConnectionPoolStatus());
        
        // Determine overall status
        if (masterHealth.getStatus() == Status.DOWN) {
            builder.down();
            failedChecks.incrementAndGet();
        }
        
        return builder.build();
    }
    
    private Health checkMasterDatabase() {
        try (Connection conn = masterDataSource.getConnection();
             Statement stmt = conn.createStatement()) {
            
            long startTime = System.currentTimeMillis();
            ResultSet rs = stmt.executeQuery("SELECT 1");
            long duration = System.currentTimeMillis() - startTime;
            
            if (rs.next()) {
                dbStatus.put("master", DatabaseStatus.builder()
                    .status("UP")
                    .responseTime(duration)
                    .lastCheck(System.currentTimeMillis())
                    .build());
                
                return Health.up()
                    .withDetail("status", "UP")
                    .withDetail("responseTime", duration + "ms")
                    .build();
            }
        } catch (Exception e) {
            log.error("Master database health check failed: {}", e.getMessage());
            dbStatus.put("master", DatabaseStatus.builder()
                .status("DOWN")
                .error(e.getMessage())
                .lastCheck(System.currentTimeMillis())
                .build());
            
            return Health.down()
                .withDetail("status", "DOWN")
                .withDetail("error", e.getMessage())
                .build();
        }
        return Health.down().build();
    }
    
    private Health checkReplicaDatabase() {
        try (Connection conn = replicaDataSource.getConnection();
             Statement stmt = conn.createStatement()) {
            
            long startTime = System.currentTimeMillis();
            ResultSet rs = stmt.executeQuery("SELECT 1");
            long duration = System.currentTimeMillis() - startTime;
            
            if (rs.next()) {
                dbStatus.put("replica", DatabaseStatus.builder()
                    .status("UP")
                    .responseTime(duration)
                    .lastCheck(System.currentTimeMillis())
                    .build());
                
                return Health.up()
                    .withDetail("status", "UP")
                    .withDetail("responseTime", duration + "ms")
                    .build();
            }
        } catch (Exception e) {
            log.error("Replica database health check failed: {}", e.getMessage());
            dbStatus.put("replica", DatabaseStatus.builder()
                .status("DOWN")
                .error(e.getMessage())
                .lastCheck(System.currentTimeMillis())
                .build());
            
            return Health.down()
                .withDetail("status", "DOWN")
                .withDetail("error", e.getMessage())
                .build();
        }
        return Health.down().build();
    }
    
    private Map<String, Object> getConnectionPoolStatus() {
        Map<String, Object> poolStatus = new HashMap<>();
        
        // Get HikariCP metrics
        try {
            HikariDataSource master = (HikariDataSource) masterDataSource;
            HikariPoolMXBean masterPool = master.getHikariPoolMXBean();
            
            poolStatus.put("master.active", masterPool.getActiveConnections());
            poolStatus.put("master.idle", masterPool.getIdleConnections());
            poolStatus.put("master.total", masterPool.getTotalConnections());
            poolStatus.put("master.waiting", masterPool.getThreadsAwaitingConnection());
            
            HikariDataSource replica = (HikariDataSource) replicaDataSource;
            HikariPoolMXBean replicaPool = replica.getHikariPoolMXBean();
            
            poolStatus.put("replica.active", replicaPool.getActiveConnections());
            poolStatus.put("replica.idle", replicaPool.getIdleConnections());
            poolStatus.put("replica.total", replicaPool.getTotalConnections());
            poolStatus.put("replica.waiting", replicaPool.getThreadsAwaitingConnection());
            
        } catch (Exception e) {
            poolStatus.put("error", "Unable to get pool metrics");
        }
        
        return poolStatus;
    }
    
    /**
     * GET DATABASE STATUS HISTORY
     */
    public Map<String, Object> getDatabaseStatusHistory() {
        Map<String, Object> status = new HashMap<>();
        status.put("totalChecks", totalChecks.get());
        status.put("failedChecks", failedChecks.get());
        status.put("successRate", totalChecks.get() > 0 ? 
            (double) (totalChecks.get() - failedChecks.get()) / totalChecks.get() * 100 : 100);
        status.put("currentStatus", dbStatus);
        return status;
    }
}
```

---

### 4. Transaction Management with Retry

#### TransactionalService.java
```java
package com.banking.order.service;

import com.banking.order.entity.Order;
import com.banking.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DeadlockLoserDataAccessException;
import org.springframework.retry.annotation.Backoff;
import org.springframework.retry.annotation.Recover;
import org.springframework.retry.annotation.Retryable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
public class TransactionalService {
    
    private final OrderRepository orderRepository;
    
    /**
     * TRANSACTIONAL OPERATION WITH RETRY
     */
    @Transactional(
        propagation = Propagation.REQUIRED,
        isolation = Isolation.READ_COMMITTED,
        timeout = 30,
        rollbackFor = Exception.class
    )
    @Retryable(
        value = {DeadlockLoserDataAccessException.class, DataAccessException.class},
        maxAttempts = 3,
        backoff = @Backoff(delay = 1000, multiplier = 2)
    )
    public Order processOrderTransactionally(Order order) {
        log.info("Processing order transactionally: {}", order.getOrderId());
        
        // Save order
        Order savedOrder = orderRepository.save(order);
        
        // Update related data
        updateRelatedData(savedOrder);
        
        return savedOrder;
    }
    
    /**
     * READ-ONLY TRANSACTION
     * Uses replica database
     */
    @Transactional(
        readOnly = true,
        propagation = Propagation.SUPPORTS,
        isolation = Isolation.READ_COMMITTED
    )
    public List<Order> findOrdersByCustomer(String customerId) {
        log.info("Finding orders for customer: {}", customerId);
        return orderRepository.findByCustomerId(customerId);
    }
    
    /**
     * TRANSACTION WITH TIMEOUT
     */
    @Transactional(timeout = 10)
    public void batchUpdateOrders(List<Order> orders) {
        log.info("Batch updating {} orders", orders.size());
        
        orders.forEach(order -> {
            // Process order
            order.setUpdatedAt(LocalDateTime.now());
        });
        
        orderRepository.saveAll(orders);
    }
    
    /**
     * TRANSACTION WITH OPTIMISTIC LOCKING
     */
    @Transactional
    public Order updateOrderWithOptimisticLock(String orderId, Order update) {
        Order order = orderRepository.findById(orderId)
            .orElseThrow(() -> new RuntimeException("Order not found"));
        
        // Update fields
        order.setStatus(update.getStatus());
        order.setAmount(update.getAmount());
        order.setUpdatedAt(LocalDateTime.now());
        
        // Optimistic locking will be handled by @Version field
        return orderRepository.save(order);
    }
    
    /**
     * TRANSACTION WITH PESSIMISTIC LOCKING
     */
    @Transactional
    public Order lockOrderForProcessing(String orderId) {
        Order order = orderRepository.findByIdWithPessimisticLock(orderId)
            .orElseThrow(() -> new RuntimeException("Order not found"));
        
        // Process order while holding lock
        order.setStatus("PROCESSING");
        order.setLockedAt(LocalDateTime.now());
        
        return orderRepository.save(order);
    }
    
    /**
     * RECOVER METHOD
     * Called when retry fails
     */
    @Recover
    public Order recoverOrderProcessing(DataAccessException e, Order order) {
        log.error("Failed to process order after retries: {}", order.getOrderId(), e);
        
        // Queue order for later processing
        queueOrderForLater(order);
        
        // Return partially processed order
        order.setStatus("QUEUED");
        order.setErrorMessage(e.getMessage());
        order.setUpdatedAt(LocalDateTime.now());
        
        return orderRepository.save(order);
    }
    
    private void updateRelatedData(Order order) {
        // Update related entities
        log.debug("Updating related data for order: {}", order.getOrderId());
    }
    
    private void queueOrderForLater(Order order) {
        log.info("Queueing order for later processing: {}", order.getOrderId());
        // Implementation depends on queuing system
    }
}
```

---

### 5. Database Failover Service

#### DatabaseFailoverService.java
```java
package com.banking.order.resilience;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import javax.sql.DataSource;
import java.sql.Connection;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;

@Service
@Slf4j
@RequiredArgsConstructor
public class DatabaseFailoverService {
    
    private final DataSource masterDataSource;
    private final DataSource replicaDataSource;
    
    private final ConcurrentHashMap<String, Boolean> dbStatus = new ConcurrentHashMap<>();
    private final AtomicBoolean isFailoverActive = new AtomicBoolean(false);
    
    /**
     * MONITOR DATABASE HEALTH
     * Runs every 10 seconds
     */
    @Scheduled(fixedDelay = 10000)
    public void monitorDatabaseHealth() {
        // Check master
        boolean masterHealthy = checkDatabase(masterDataSource, "master");
        dbStatus.put("master", masterHealthy);
        
        // Check replica
        boolean replicaHealthy = checkDatabase(replicaDataSource, "replica");
        dbStatus.put("replica", replicaHealthy);
        
        // Handle failover if needed
        if (!masterHealthy && replicaHealthy && !isFailoverActive.get()) {
            initiateFailover();
        }
        
        // Handle failback when master recovers
        if (masterHealthy && isFailoverActive.get()) {
            initiateFailback();
        }
    }
    
    /**
     * CHECK DATABASE CONNECTION
     */
    private boolean checkDatabase(DataSource dataSource, String name) {
        try (Connection conn = dataSource.getConnection()) {
            boolean isValid = conn.isValid(2);
            log.debug("Database {} health check: {}", name, isValid ? "UP" : "DOWN");
            return isValid;
        } catch (Exception e) {
            log.error("Database {} health check failed: {}", name, e.getMessage());
            return false;
        }
    }
    
    /**
     * INITIATE FAILOVER
     * Switch to replica
     */
    private void initiateFailover() {
        log.warn("🚨 Initiating database failover to replica");
        
        try {
            // 1. Stop writes to master
            stopWrites();
            
            // 2. Promote replica to master
            promoteReplicaToMaster();
            
            // 3. Update connection pool
            updateConnectionPool();
            
            // 4. Mark failover as active
            isFailoverActive.set(true);
            
            // 5. Send alert
            sendFailoverAlert();
            
            log.info("✅ Database failover completed successfully");
            
        } catch (Exception e) {
            log.error("❌ Database failover failed: {}", e.getMessage());
            // Emergency procedures
            emergencyFailover();
        }
    }
    
    /**
     * INITIATE FAILBACK
     * Switch back to original master
     */
    private void initiateFailback() {
        log.info("🔄 Initiating database failback to master");
        
        try {
            // 1. Sync data from replica to master
            syncDataToMaster();
            
            // 2. Test master connectivity
            if (checkDatabase(masterDataSource, "master")) {
                // 3. Switch back to master
                switchBackToMaster();
                
                // 4. Mark failover as inactive
                isFailoverActive.set(false);
                
                log.info("✅ Database failback completed successfully");
            }
            
        } catch (Exception e) {
            log.error("❌ Database failback failed: {}", e.getMessage());
        }
    }
    
    private void stopWrites() {
        log.info("Stopping writes to master database");
        // Implementation depends on database
    }
    
    private void promoteReplicaToMaster() {
        log.info("Promoting replica to master");
        // Implementation depends on database
    }
    
    private void updateConnectionPool() {
        log.info("Updating connection pool to use new master");
        // Implementation depends on connection pool
    }
    
    private void sendFailoverAlert() {
        log.warn("🚨 Database failover alert sent");
        // Send to monitoring system
    }
    
    private void emergencyFailover() {
        log.error("🚨 Emergency failover initiated");
        // Emergency procedures
    }
    
    private void syncDataToMaster() {
        log.info("Syncing data to master");
        // Implementation depends on database
    }
    
    private void switchBackToMaster() {
        log.info("Switching back to master database");
        // Implementation depends on database
    }
    
    /**
     * GET FAILOVER STATUS
     */
    public Map<String, Object> getFailoverStatus() {
        Map<String, Object> status = new HashMap<>();
        status.put("isFailoverActive", isFailoverActive.get());
        status.put("masterHealthy", dbStatus.getOrDefault("master", false));
        status.put("replicaHealthy", dbStatus.getOrDefault("replica", false));
        status.put("timestamp", LocalDateTime.now());
        return status;
    }
}
```

---

### 6. Entity with Optimistic Locking

#### Order.java
```java
package com.banking.order.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "orders")
@Data
@NoArgsConstructor
public class Order {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "order_id", unique = true, nullable = false)
    private String orderId;
    
    @Column(name = "customer_id", nullable = false)
    private String customerId;
    
    @Column(name = "amount", nullable = false)
    private BigDecimal amount;
    
    @Column(name = "status", nullable = false)
    private String status;
    
    @Column(name = "payment_id")
    private String paymentId;
    
    @Column(name = "error_message")
    private String errorMessage;
    
    @Column(name = "locked_at")
    private LocalDateTime lockedAt;
    
    @Version
    @Column(name = "version")
    private Long version;
    
    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
    
    @Column(name = "queued_at")
    private LocalDateTime queuedAt;
    
    // Indexes for performance
    @Index(name = "idx_order_customer", columnList = "customer_id")
    @Index(name = "idx_order_status", columnList = "status")
    @Index(name = "idx_order_created", columnList = "created_at")
    private void addIndexes() {
        // JPA will create these indexes
    }
}
```

---

## 📊 Database Resilience Flow

```mermaid
sequenceDiagram
    participant App
    participant Pool as Connection Pool
    participant Router as Read/Write Router
    participant Master
    participant Replica
    participant Health as Health Check
    
    App->>Pool: Get Connection
    
    alt Write Operation
        App->>Router: Write Request
        Router->>Master: Route to Master
        Master-->>App: Write Success
    end
    
    alt Read Operation
        App->>Router: Read Request
        Router->>Replica: Route to Replica
        Replica-->>App: Read Success
    end
    
    loop Health Check
        Health->>Master: Check Status
        Health->>Replica: Check Status
        
        alt Master Down
            Master-->>Health: ❌ Down
            Health->>App: Failover Initiated
            App->>Replica: Promote to Master
        end
        
        alt Replica Down
            Replica-->>Health: ❌ Down
            Health->>App: Switch to Master
        end
    end
    
    alt Connection Failure
        App->>Pool: Retry with Backoff
        Pool->>App: Connection Restored
    end
    
    alt Deadlock
        App->>Master: Update
        Master-->>App: ❌ Deadlock
        App->>App: Retry (3 attempts)
        App->>Master: Update Success
    end
```

---

## 🧪 Database Resilience Testing

### DatabaseResilienceTest.java
```java
package com.banking.order.test;

import com.banking.order.entity.Order;
import com.banking.order.service.TransactionalService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

@SpringBootTest
public class DatabaseResilienceTest {
    
    @Autowired
    private TransactionalService transactionalService;
    
    @Test
    public void testTransactionWithRetry() {
        Order order = createTestOrder();
        
        // This will retry if deadlock occurs
        Order processed = transactionalService.processOrderTransactionally(order);
        System.out.println("Order processed: " + processed);
    }
    
    @Test
    public void testConcurrentTransactions() throws Exception {
        List<CompletableFuture<Void>> futures = new ArrayList<>();
        
        // Simulate concurrent updates
        for (int i = 0; i < 10; i++) {
            final int index = i;
            CompletableFuture<Void> future = CompletableFuture.runAsync(() -> {
                Order order = createTestOrder();
                order.setOrderId("CONC-" + index);
                Order processed = transactionalService.processOrderTransactionally(order);
                System.out.println("Concurrent order " + index + " processed: " + processed);
            });
            futures.add(future);
        }
        
        CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
            .get(30, TimeUnit.SECONDS);
    }
    
    @Test
    public void testOptimisticLocking() throws Exception {
        // Create order
        Order order = createTestOrder();
        Order saved = transactionalService.processOrderTransactionally(order);
        
        // Simulate concurrent updates
        CompletableFuture.runAsync(() -> {
            Order update1 = new Order();
            update1.setStatus("UPDATED_1");
            transactionalService.updateOrderWithOptimisticLock(saved.getOrderId(), update1);
        });
        
        CompletableFuture.runAsync(() -> {
            Order update2 = new Order();
            update2.setStatus("UPDATED_2");
            transactionalService.updateOrderWithOptimisticLock(saved.getOrderId(), update2);
        });
        
        Thread.sleep(3000);
        System.out.println("Optimistic locking test completed");
    }
    
    @Test
    public void testReadReplica() {
        String customerId = "CUST-123";
        
        // This should use replica for read
        List<Order> orders = transactionalService.findOrdersByCustomer(customerId);
        System.out.println("Found " + orders.size() + " orders for customer " + customerId);
    }
    
    @Test
    public void testTransactionTimeout() {
        List<Order> orders = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            orders.add(createTestOrder());
        }
        
        // This will timeout if taking too long
        transactionalService.batchUpdateOrders(orders);
        System.out.println("Batch update completed");
    }
    
    private Order createTestOrder() {
        Order order = new Order();
        order.setOrderId("ORD-" + System.currentTimeMillis());
        order.setCustomerId("CUST-123");
        order.setAmount(new BigDecimal("1500.00"));
        order.setStatus("PENDING");
        return order;
    }
}
```

---

## 📈 Database Metrics

```yaml
# Database Metrics
database:
  metrics:
    connection_pool:
      active: 0
      idle: 0
      total: 0
      waiting: 0
    
    queries:
      total: 0
      slow_queries: 0
      average_time_ms: 0
    
    transactions:
      total: 0
      committed: 0
      rolled_back: 0
    
    failover:
      failover_events: 0
      failover_duration_ms: 0
      current_status: "ACTIVE"
```

---

## 🎯 **Key Takeaways - Database Resilience**

| Strategy | Purpose | Implementation |
|----------|---------|----------------|
| **Connection Pool** | Manage connections efficiently | HikariCP |
| **Read/Write Splitting** | Scale reads to replicas | Routing DataSource |
| **Optimistic Locking** | Handle concurrent updates | @Version |
| **Transaction Retry** | Handle deadlocks | @Retryable |
| **Database Failover** | High availability | Failover Service |

---

## 🚀 **Next Up: Phase 6 - Design Patterns & Best Practices**

We'll cover:
1. **Event-Driven Resilience**
2. **Saga Pattern**
3. **Security & Resilience**
4. **Anti-Patterns**

**Shall I continue?** 🚀