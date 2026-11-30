---
notion_page_id: 3f5db6aa-17a8-8109-8375-dcad48a3fc6c
---

With **Spring Data JPA**, you don’t need to manually use

```java
EntityManagerFactory → EntityManager → persist/find
```

like in plain JPA.

Instead, you **bind each persistence unit to its own package of repositories** using `@EnableJpaRepositories`.  
Spring will then inject the correct repository that talks to the right database automatically.

---

## **1️⃣ Setup recap**

You already have:

- Two `DataSource`s
    
- Two `EntityManagerFactory` beans
    
- Two `TransactionManager` beans
    

---

## **2️⃣ MySQL Configuration (for Spring Data JPA)**

```java
@Configuration
@EnableTransactionManagement
@EnableJpaRepositories(
    basePackages = "com.example.mysqlrepo", // MySQL repositories
    entityManagerFactoryRef = "mysqlEntityManagerFactory",
    transactionManagerRef = "mysqlTransactionManager"
)
public class MySQLConfig {

    @Bean
    @ConfigurationProperties(prefix = "spring.datasource.mysql")
    public DataSource mysqlDataSource() {
        return DataSourceBuilder.create().build();
    }

    @Bean
    public LocalContainerEntityManagerFactoryBean mysqlEntityManagerFactory(
            EntityManagerFactoryBuilder builder) {
        return builder
                .dataSource(mysqlDataSource())
                .packages("com.example.mysqlentity") // MySQL entities
                .persistenceUnit("mysqlUnit")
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

## **3️⃣ PostgreSQL Configuration**

```java
@Configuration
@EnableTransactionManagement
@EnableJpaRepositories(
    basePackages = "com.example.postgresrepo", // Postgres repositories
    entityManagerFactoryRef = "postgresEntityManagerFactory",
    transactionManagerRef = "postgresTransactionManager"
)
public class PostgresConfig {

    @Bean
    @ConfigurationProperties(prefix = "spring.datasource.postgres")
    public DataSource postgresDataSource() {
        return DataSourceBuilder.create().build();
    }

    @Bean
    public LocalContainerEntityManagerFactoryBean postgresEntityManagerFactory(
            EntityManagerFactoryBuilder builder) {
        return builder
                .dataSource(postgresDataSource())
                .packages("com.example.postgresentity") // Postgres entities
                .persistenceUnit("postgresUnit")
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

## **4️⃣ Define Entities**

**MySQL Entity**

```java
@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String name;
}
```

**Postgres Entity**

```java
@Entity
@Table(name = "audit_log")
public class AuditLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String action;
}
```

---

## **5️⃣ Define Repositories**

**MySQL Repository**  
Located in `com.example.mysqlrepo`

```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
}
```

**Postgres Repository**  
Located in `com.example.postgresrepo`

```java
@Repository
public interface AuditLogRepository extends JpaRepository<AuditLog, Long> {
}
```

---

## **6️⃣ Using them in a Service**

```java
@Service
public class AppService {

    private final UserRepository userRepo;
    private final AuditLogRepository auditRepo;

    public AppService(UserRepository userRepo, AuditLogRepository auditRepo) {
        this.userRepo = userRepo;
        this.auditRepo = auditRepo;
    }

    public void process() {
        // Save in MySQL
        User user = new User();
        user.setName("John");
        userRepo.save(user);

        // Save in Postgres
        AuditLog log = new AuditLog();
        log.setAction("User Created");
        auditRepo.save(log);
    }
}
```

---

## **7️⃣ What’s happening**

- **`UserRepository`** → linked to `mysqlEntityManagerFactory` → talks to MySQL DB.
    
- **`AuditLogRepository`** → linked to `postgresEntityManagerFactory` → talks to Postgres DB.
    
- No need to manually manage `EntityManager`s — Spring Data handles it.
    

---

If you want, I can also give you a **diagram showing how Spring Boot wires both persistence units to different repository packages** so it’s easy to visualize the flow.  
That way you’ll clearly see how `.properties` → DataSource → EntityManagerFactory → Repository works.