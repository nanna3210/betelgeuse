---
notion_page_id: 3f5db6aa-17a8-8121-8288-e9055f5073fd
---
To achieve **two separate `EntityManagerFactory` beans** — one for MySQL and one for PostgreSQL — you configure **multiple persistence units** in Spring Boot (or plain Spring JPA). Each factory scans its own entity package and is wired to its own repository package.

---

## ⚙️ Step‑by‑Step Setup

### 1. Define Two DataSources

```yaml
spring:
  datasource:
    mysql:
      url: jdbc:mysql://localhost:3306/mydb
      username: root
      password: root
      driver-class-name: com.mysql.cj.jdbc.Driver

    postgres:
      url: jdbc:postgresql://localhost:5432/mydb
      username: postgres
      password: postgres
      driver-class-name: org.postgresql.Driver
```

---

### 2. Configure MySQL EntityManagerFactory

```java
@Configuration
@EnableJpaRepositories(
    basePackages = "com.example.mysqlrepo",
    entityManagerFactoryRef = "mysqlEntityManagerFactory",
    transactionManagerRef = "mysqlTransactionManager"
)
public class MysqlConfig {

    @Bean
    @ConfigurationProperties("spring.datasource.mysql")
    public DataSource mysqlDataSource() {
        return DataSourceBuilder.create().build();
    }

    @Bean
    public LocalContainerEntityManagerFactoryBean mysqlEntityManagerFactory(
            EntityManagerFactoryBuilder builder) {
        return builder
                .dataSource(mysqlDataSource())
                .packages("com.example.mysqlentity") // scan MySQL entities
                .persistenceUnit("mysqlPU")
                .build();
    }

    @Bean
    public PlatformTransactionManager mysqlTransactionManager(
            @Qualifier("mysqlEntityManagerFactory") EntityManagerFactory emf) {
        return new JpaTransactionManager(emf);
    }
}
```

---

### 3. Configure PostgreSQL EntityManagerFactory

```java
@Configuration
@EnableJpaRepositories(
    basePackages = "com.example.postgresrepo",
    entityManagerFactoryRef = "postgresEntityManagerFactory",
    transactionManagerRef = "postgresTransactionManager"
)
public class PostgresConfig {

    @Bean
    @ConfigurationProperties("spring.datasource.postgres")
    public DataSource postgresDataSource() {
        return DataSourceBuilder.create().build();
    }

    @Bean
    public LocalContainerEntityManagerFactoryBean postgresEntityManagerFactory(
            EntityManagerFactoryBuilder builder) {
        return builder
                .dataSource(postgresDataSource())
                .packages("com.example.postgresentity") // scan Postgres entities
                .persistenceUnit("postgresPU")
                .build();
    }

    @Bean
    public PlatformTransactionManager postgresTransactionManager(
            @Qualifier("postgresEntityManagerFactory") EntityManagerFactory emf) {
        return new JpaTransactionManager(emf);
    }
}
```

---

## 📊 Diagram

```mermaid
flowchart TD
    subgraph MySQL
        A[mysqlEntityManagerFactory] --> B[Scans: com.example.mysqlentity]
        A --> C[Works with: com.example.mysqlrepo]
    end

    subgraph PostgreSQL
        D[postgresEntityManagerFactory] --> E[Scans: com.example.postgresentity]
        D --> F[Works with: com.example.postgresrepo]
    end
```

---

## ✅ Key Points

- Each `EntityManagerFactory` is tied to its own **DataSource**, **entity package**, and **repository package**.
- `@EnableJpaRepositories` is used twice, each pointing to the correct factory and transaction manager.
- This setup allows you to run MySQL and PostgreSQL side‑by‑side in the same Spring Boot application.

---

Would you like me to also show you a **sample repository call flow** (e.g., `mysqlRepo.save()` vs `postgresRepo.save()`) with a diagram of how each call routes through its respective factory and transaction manager? That would make the wiring crystal clear.