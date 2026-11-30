---
notion_page_id: 3f5db6aa-17a8-814b-99ed-cedc397063f8
---
Excellent! Since you're learning **Spring Boot and distributed transactions**, let me explain **PlatformTransactionManager** in detail with clear examples and diagrams.

---

## 📚 What is PlatformTransactionManager?

**PlatformTransactionManager** is Spring's **central abstraction** for transaction management. It provides a consistent way to manage transactions across different data access technologies (JDBC, JPA, Hibernate, JTA, etc.).

---

## 🏗️ Core Interface

```java
package org.springframework.transaction;

public interface PlatformTransactionManager {
    
    // Get a transaction (begin or join existing)
    TransactionStatus getTransaction(TransactionDefinition definition) 
        throws TransactionException;
    
    // Commit the transaction
    void commit(TransactionStatus status) 
        throws TransactionException;
    
    // Rollback the transaction
    void rollback(TransactionStatus status) 
        throws TransactionException;
}
```

---

## 🔄 Transaction Flow

```mermaid
sequenceDiagram
    participant App as Application Code
    participant TM as PlatformTransactionManager
    participant DB as Database
    
    App->>TM: getTransaction(definition)
    Note over TM: Create/Join Transaction
    TM-->>App: TransactionStatus
    
    App->>DB: Execute SQL 1
    App->>DB: Execute SQL 2
    
    alt Success
        App->>TM: commit(status)
        TM->>DB: COMMIT
        Note over DB: Changes saved
    else Error
        App->>TM: rollback(status)
        TM->>DB: ROLLBACK
        Note over DB: Changes reverted
    end
```

---

## 📋 Common Implementations

| Implementation | Purpose | When to Use |
|---------------|---------|-------------|
| **DataSourceTransactionManager** | JDBC, MyBatis, iBatis | Single database, JDBC-based |
| **JpaTransactionManager** | JPA (Hibernate, EclipseLink) | Single JPA EntityManager |
| **HibernateTransactionManager** | Hibernate 5+ | Hibernate-only applications |
| **JtaTransactionManager** | Distributed transactions | Multiple resources (DB + JMS) |
| **ReactiveTransactionManager** | Reactive applications | WebFlux, R2DBC |

---

## 🔧 How to Configure

### 1. **DataSourceTransactionManager (JDBC)**

```java
@Configuration
public class TransactionConfig {
    
    @Bean
    public DataSource dataSource() {
        HikariDataSource dataSource = new HikariDataSource();
        dataSource.setJdbcUrl("jdbc:mysql://localhost:3306/mydb");
        dataSource.setUsername("root");
        dataSource.setPassword("password");
        return dataSource;
    }
    
    @Bean
    public PlatformTransactionManager transactionManager(DataSource dataSource) {
        return new DataSourceTransactionManager(dataSource);
    }
}
```

```yaml
# application.yml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mydb
    username: root
    password: password
  # Spring Boot auto-configures DataSourceTransactionManager
```

---

### 2. **JpaTransactionManager (JPA/Hibernate)**

```java
@Configuration
@EnableTransactionManagement
public class JpaConfig {
    
    @Bean
    public LocalContainerEntityManagerFactoryBean entityManagerFactory() {
        LocalContainerEntityManagerFactoryBean em = new LocalContainerEntityManagerFactoryBean();
        em.setDataSource(dataSource());
        em.setPackagesToScan("com.example.entity");
        em.setJpaVendorAdapter(new HibernateJpaVendorAdapter());
        return em;
    }
    
    @Bean
    public PlatformTransactionManager transactionManager(
            EntityManagerFactory entityManagerFactory) {
        return new JpaTransactionManager(entityManagerFactory);
    }
}
```

```yaml
# Spring Boot auto-configures JpaTransactionManager
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mydb
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
```

---

### 3. **JtaTransactionManager (Distributed)**

```java
@Configuration
public class JtaConfig {
    
    @Bean
    public PlatformTransactionManager transactionManager() {
        // For distributed transactions across multiple resources
        return new JtaTransactionManager();
    }
}
```

---

## 💻 Using PlatformTransactionManager

### **Programmatic Approach** (Manual)

```java
@Service
public class UserService {
    
    private final PlatformTransactionManager transactionManager;
    private final UserRepository userRepository;
    
    public UserService(PlatformTransactionManager transactionManager, 
                       UserRepository userRepository) {
        this.transactionManager = transactionManager;
        this.userRepository = userRepository;
    }
    
    public void createUserWithManualTransaction(User user) {
        // 1. Define transaction
        TransactionDefinition def = new DefaultTransactionDefinition();
        
        // 2. Begin transaction
        TransactionStatus status = transactionManager.getTransaction(def);
        
        try {
            // 3. Business logic
            userRepository.save(user);
            
            // 4. Commit
            transactionManager.commit(status);
            
        } catch (Exception e) {
            // 5. Rollback on error
            transactionManager.rollback(status);
            throw e;
        }
    }
}
```

---

### **Declarative Approach** (@Transactional - RECOMMENDED)

```java
@Service
@Transactional  // Class-level: applies to all methods
public class UserService {
    
    private final UserRepository userRepository;
    private final EmailService emailService;
    
    public UserService(UserRepository userRepository, EmailService emailService) {
        this.userRepository = userRepository;
        this.emailService = emailService;
    }
    
    // Method-level: overrides class-level
    @Transactional(propagation = Propagation.REQUIRED, 
                   isolation = Isolation.READ_COMMITTED,
                   timeout = 30,
                   rollbackFor = Exception.class)
    public User createUser(User user) {
        // Both operations in same transaction
        User saved = userRepository.save(user);
        emailService.sendWelcomeEmail(user.getEmail());
        return saved;
    }
    
    // Read-only optimization
    @Transactional(readOnly = true)
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }
}
```

---

## 🎯 Transaction Propagation Types

| Propagation | Description | Example |
|-------------|-------------|---------|
| **REQUIRED** (default) | Join existing transaction or create new | Most operations |
| **REQUIRES_NEW** | Always create new transaction | Logging, audit |
| **MANDATORY** | Must have existing transaction | Nested operations |
| **NESTED** | Savepoint within transaction | Partial rollback |
| **SUPPORTS** | Use transaction if exists | Read operations |
| **NOT_SUPPORTED** | Run without transaction | Batch processing |
| **NEVER** | Throw if transaction exists | Security operations |

### Propagation Examples

```java
@Service
public class OrderService {
    
    @Transactional(propagation = Propagation.REQUIRED)
    public void placeOrder(Order order) {
        // Main transaction
        orderRepository.save(order);
        inventoryService.updateStock(order);  // Joins same transaction
        paymentService.processPayment(order); // Joins same transaction
    }
}

@Service
public class AuditService {
    
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void logAudit(String message) {
        // Always runs in NEW transaction
        // Commits even if parent transaction rolls back
        auditRepository.save(new AuditLog(message));
    }
}
```

---

## 🔒 Transaction Isolation Levels

| Isolation | Description | Use Case |
|-----------|-------------|----------|
| **DEFAULT** | Database default | Most cases |
| **READ_UNCOMMITTED** | Dirty reads allowed | No consistency needed |
| **READ_COMMITTED** | No dirty reads | Most applications |
| **REPEATABLE_READ** | Consistent reads | Financial apps |
| **SERIALIZABLE** | Complete isolation | Critical data |

```java
@Transactional(isolation = Isolation.READ_COMMITTED)
public void transferMoney(Account from, Account to, BigDecimal amount) {
    // Prevents dirty reads
}
```

---

## 🚨 Common Transaction Issues & Solutions

### Issue 1: **Self-Invocation Problem**

```java
@Service
public class UserService {
    
    // ❌ WRONG - Transaction ignored when called from same class
    public void createUsers() {
        createUser(new User("John"));  // @Transactional ignored!
        createUser(new User("Jane"));
    }
    
    @Transactional
    public void createUser(User user) {
        userRepository.save(user);
    }
}
```

### Solution 1: **Inject Self Proxy**

```java
@Service
public class UserService {
    
    @Autowired
    private UserService self;  // Self-injection
    
    public void createUsers() {
        self.createUser(new User("John"));  // Transaction works!
        self.createUser(new User("Jane"));
    }
    
    @Transactional
    public void createUser(User user) {
        userRepository.save(user);
    }
}
```

### Solution 2: **Use @Transactional on public methods only**

```java
@Service
public class UserService {
    
    @Transactional
    public void createUsers() {
        // Internal calls now work if called externally
        createUserInternal(new User("John"));
        createUserInternal(new User("Jane"));
    }
    
    // Transaction works because called from proxy
    private void createUserInternal(User user) {
        userRepository.save(user);
    }
}
```

---

### Issue 2: **Wrong Exception Handling**

```java
// ❌ WRONG - Transaction won't rollback
@Transactional
public void createUser(User user) {
    try {
        userRepository.save(user);
        throw new RuntimeException("Error");
    } catch (RuntimeException e) {
        // Swallowing exception - transaction commits!
        log.error("Error", e);
    }
}

// ✅ CORRECT - Transaction rolls back
@Transactional(rollbackFor = Exception.class)
public void createUser(User user) {
    try {
        userRepository.save(user);
        throw new RuntimeException("Error");
    } catch (RuntimeException e) {
        // Re-throw to trigger rollback
        throw new CustomException("User creation failed", e);
    }
}
```

---

## 🌐 Distributed Transactions with JTA

```java
@Configuration
public class DistributedTransactionConfig {
    
    @Bean
    public PlatformTransactionManager transactionManager(
            DataSource dataSource,
            JmsTemplate jmsTemplate,
            EntityManagerFactory entityManagerFactory) {
        
        // Atomikos or Narayana JTA implementation
        UserTransactionManager userTransactionManager = new UserTransactionManager();
        
        // Configure for multiple resources
        return new JtaTransactionManager(
            userTransactionManager,
            new UserTransaction()
        );
    }
}

@Service
@Transactional  // Works across Database + JMS
public class OrderService {
    
    private final OrderRepository orderRepository;
    private final JmsTemplate jmsTemplate;
    
    public void placeOrder(Order order) {
        // Database operation
        orderRepository.save(order);
        
        // JMS operation - both in same transaction
        jmsTemplate.convertAndSend("order.queue", order);
        
        // Both commit or both rollback together
    }
}
```

---

## 📊 Transaction Status & Management

```java
@Service
public class TransactionManagementService {
    
    @Autowired
    private PlatformTransactionManager transactionManager;
    
    public void customTransactionManagement() {
        // Custom transaction definition
        DefaultTransactionDefinition def = new DefaultTransactionDefinition();
        def.setName("CustomTransaction");
        def.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRED);
        def.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
        def.setTimeout(30); // seconds
        
        TransactionStatus status = transactionManager.getTransaction(def);
        
        try {
            // Business logic
            doSomeWork();
            
            // Check if transaction is active
            if (status.isNewTransaction()) {
                System.out.println("New transaction created");
            }
            
            // Check for rollback-only
            if (status.isRollbackOnly()) {
                System.out.println("Transaction marked for rollback");
                transactionManager.rollback(status);
                return;
            }
            
            transactionManager.commit(status);
            
        } catch (Exception e) {
            // Rollback and rethrow
            transactionManager.rollback(status);
            throw new RuntimeException(e);
        }
    }
    
    private void doSomeWork() {
        // Database operations
    }
}
```

---

## 🔄 Spring Boot Auto-Configuration

Spring Boot automatically configures the appropriate `PlatformTransactionManager` based on your dependencies:

```yaml
# Auto-configures based on classpath
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mydb
  # DataSourceTransactionManager auto-configured

# OR with JPA
spring:
  jpa:
    database: MYSQL
  # JpaTransactionManager auto-configured

# OR with both JPA and JMS
# JtaTransactionManager auto-configured (if JTA provider present)
```

```java
// Spring Boot auto-configures, you just inject!
@Service
public class PaymentService {
    
    @Autowired
    private PlatformTransactionManager transactionManager;  // Injected automatically
    
    // OR use @Transactional instead
}
```

---

## 📝 Best Practices Summary

| Practice | Why |
|----------|-----|
| **Use @Transactional** | Simpler than programmatic |
| **Make methods public** | Proxy-based AOP requires public |
| **Define rollbackFor** | Explicitly specify exception types |
| **Use readOnly for reads** | Performance optimization |
| **Keep transactions short** | Prevent locks and deadlocks |
| **Avoid @Transactional in controllers** | Keep transaction in service layer |
| **Use appropriate isolation** | Balance consistency vs performance |
| **Test transaction behavior** | Verify rollback scenarios |

---

## 🎯 Quick Reference

```java
// 1. Add @EnableTransactionManagement to configuration
@Configuration
@EnableTransactionManagement
public class AppConfig { }

// 2. Use @Transactional on service methods
@Service
public class MyService {
    
    @Transactional
    public void doWork() { }
    
    @Transactional(readOnly = true)
    public List<Data> getData() { }
    
    @Transactional(rollbackFor = CustomException.class)
    public void doWithRollback() { }
    
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void doInNewTransaction() { }
    
    @Transactional(timeout = 60)
    public void doWithinTimeout() { }
}

// 3. Inject and use
@RestController
public class MyController {
    @Autowired
    private MyService service;
    
    @PostMapping("/work")
    public String work() {
        service.doWork();
        return "Done";
    }
}
```

---

This is the foundation of **transaction management in Spring**. Would you like me to dive deeper into **distributed transactions** with patterns like **Saga**, **2PC**, or **TCC**?