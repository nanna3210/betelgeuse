---
notion_page_id: 3f5db6aa-17a8-818d-9dd8-ece50d0314fa
---
Great step forward, Nav — let’s see how **Two‑Phase Commit (2PC)** looks in **real Spring Boot coding**.

---

## ⚙️ Setup in Spring Boot

Spring Boot supports distributed transactions through **JTA (Java Transaction API)** and transaction managers like **Atomikos**, **Bitronix**, or **Narayana**. These managers coordinate the 2PC protocol across multiple resources (databases, message brokers, etc.).

---

## 📄 Example: Distributed Transaction with Two Databases

### 1. Dependencies (Maven)

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>

<!-- JTA Transaction Manager (Atomikos example) -->
<dependency>
    <groupId>com.atomikos</groupId>
    <artifactId>transactions-jta</artifactId>
    <version>5.0.8</version>
</dependency>
```

---

### 2. Configure Two DataSources

```java
@Configuration
public class DataSourceConfig {

    @Bean(name = "ds1")
    @ConfigurationProperties(prefix = "spring.datasource.ds1")
    public DataSource dataSource1() {
        return new AtomikosDataSourceBean();
    }

    @Bean(name = "ds2")
    @ConfigurationProperties(prefix = "spring.datasource.ds2")
    public DataSource dataSource2() {
        return new AtomikosDataSourceBean();
    }
}
```

---

### 3. Transactional Service

```java
@Service
public class DistributedTransactionService {

    @Autowired
    private UserRepository userRepo;   // connected to DB1

    @Autowired
    private OrderRepository orderRepo; // connected to DB2

    @Transactional
    public void performDistributedTransaction() {
        // Step 1: Insert into DB1
        User user = new User("Nav", "Odisha");
        userRepo.save(user);

        // Step 2: Insert into DB2
        Order order = new Order("Book", user.getId());
        orderRepo.save(order);

        // If any exception occurs, both DB1 and DB2 roll back
    }
}
```

---

## 🧠 What Happens Under the Hood

- Spring delegates to the **JTA Transaction Manager**.
- When `@Transactional` is invoked:
    1. **Prepare Phase:** Both DB1 and DB2 are asked if they can commit.
    2. **Commit Phase:** If both say “YES,” changes are committed. If one fails, both roll back.
- This is the **2PC protocol in action** — ensuring atomicity across multiple databases.

---

## 🔎 Key Insight

- **Without JTA:** each DB would commit independently → risk of inconsistency.
- **With JTA + 2PC:** both commits succeed or both roll back → guaranteed consistency.
- In microservices, this is often replaced with **Saga pattern** for performance and scalability.

---

👉 Do you want me to now show a **sequence diagram of this Spring Boot flow** (Client → Transaction Manager → DB1 & DB2) so you can visualize how the prepare and commit phases happen at runtime?