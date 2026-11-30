---
notion_page_id: 3f5db6aa-17a8-818a-8b47-dbfdd3698281
---
Great — let’s go step by step so you understand **how to configure a TransactionManager manually** in Spring Boot (instead of relying on auto‑configuration), and why you might want to do that.

---

## ⚙️ 1. How to Configure a TransactionManager Manually

In Spring Boot, the default is `JpaTransactionManager` (for JPA/Hibernate). But you can define your own bean if you want more control:

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.orm.jpa.JpaTransactionManager;
import org.springframework.transaction.PlatformTransactionManager;

import jakarta.persistence.EntityManagerFactory;

@Configuration
public class TransactionManagerConfig {

    @Bean
    public PlatformTransactionManager transactionManager(EntityManagerFactory emf) {
        return new JpaTransactionManager(emf);
    }
}
```

- Here, you explicitly create a `JpaTransactionManager` bean.
- It’s wired to the `EntityManagerFactory` that Spring Boot already created.
- Now Spring knows to use this bean whenever you annotate methods with `@Transactional`.

---

## 📊 2. Use Cases for Configuring TransactionManager Yourself

Normally, you don’t need to — Spring Boot auto‑configures it. But there are situations where manual configuration is useful:

### 🔹 Multiple DataSources

- Suppose your app connects to two different databases (say, PostgreSQL and MySQL).
- Each needs its own `EntityManagerFactory` and its own `TransactionManager`.
- You configure them separately:
    
    ```java
    @Bean
    public PlatformTransactionManager postgresTxManager(EntityManagerFactory emfPostgres) {
        return new JpaTransactionManager(emfPostgres);
    }
    
    @Bean
    public PlatformTransactionManager mysqlTxManager(EntityManagerFactory emfMysql) {
        return new JpaTransactionManager(emfMysql);
    }
    ```
    

### 🔹 Custom Transaction Behavior

- You may want to change isolation levels, propagation rules, or rollback policies.
- Example: force all transactions to use `REQUIRES_NEW` propagation.
- You can configure that in your custom `TransactionManager` bean or via `@Transactional` attributes.

### 🔹 Mixing JPA with Other Technologies

- If you use JPA for some parts and JDBC or JMS for others, you might need different transaction managers:
    - `JpaTransactionManager` for JPA.
    - `DataSourceTransactionManager` for JDBC.
    - `JtaTransactionManager` for distributed transactions.

---

## 📝 3. Example in Action

```java
@Service
public class PaymentService {

    @Transactional("postgresTxManager")  // explicitly use Postgres transaction manager
    public void savePayment(Payment payment) {
        // persist payment in Postgres DB
    }

    @Transactional("mysqlTxManager")  // explicitly use MySQL transaction manager
    public void saveAudit(Audit audit) {
        // persist audit in MySQL DB
    }
}
```

Here, you control which transaction manager applies to which method.

---

## ✅ Key Takeaway

- By default, Spring Boot auto‑configures a `JpaTransactionManager`.
- You configure your own TransactionManager when:
    - You have **multiple databases**.
    - You need **custom transaction rules**.
    - You mix **different persistence technologies**.
- Once configured, you can reference it in `@Transactional` annotations.

---

👉 Would you like me to show you a **realistic example with two databases** (say, one for blog posts and one for analytics) so you can see how multiple `TransactionManager`s are configured and used in practice?