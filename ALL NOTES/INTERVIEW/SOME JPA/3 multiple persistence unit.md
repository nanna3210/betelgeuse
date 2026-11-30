---
notion_page_id: 3f5db6aa-17a8-81c1-a152-fd7871639461
---
In **Spring Boot**, you can create multiple persistence units by explicitly defining:

1. **Two (or more) DataSources**
    
2. **Two `EntityManagerFactory` beans** (each tied to a persistence unit)
    
3. **Two `TransactionManager` beans**
    

By default, Spring Boot creates **only one persistence unit** (named `"default"`), so for multiple, we have to configure them manually.

---

## **Example: MySQL + PostgreSQL**

Let’s say:

- MySQL manages `User` and `Order` entities.
    
- PostgreSQL manages `AuditLog` entities.
    

---

### **1️⃣ application.properties**

```properties
# ---------------- MySQL ----------------
spring.datasource.mysql.url=jdbc:mysql://localhost:3306/mydb
spring.datasource.mysql.username=root
spring.datasource.mysql.password=pass
spring.datasource.mysql.driver-class-name=com.mysql.cj.jdbc.Driver

# ---------------- PostgreSQL ----------------
spring.datasource.postgres.url=jdbc:postgresql://localhost:5432/auditdb
spring.datasource.postgres.username=postgres
spring.datasource.postgres.password=pass
spring.datasource.postgres.driver-class-name=org.postgresql.Driver
```

---

### **2️⃣ MySQL Configuration**

```java
@Configuration
@EnableTransactionManagement
@EnableJpaRepositories(
    basePackages = "com.example.mysqlrepo", // Repos for MySQL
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
                .packages("com.example.mysqlentity") // Entities for MySQL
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

### **3️⃣ PostgreSQL Configuration**

```java
@Configuration
@EnableTransactionManagement
@EnableJpaRepositories(
    basePackages = "com.example.postgresrepo", // Repos for Postgres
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
                .packages("com.example.postgresentity") // Entities for Postgres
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

### **4️⃣ How it works**

- **`mysqlEntityManagerFactory`** → manages `mysqlUnit`
    
- **`postgresEntityManagerFactory`** → manages `postgresUnit`
    
- Repositories are isolated via `basePackages`
    
- Entities are isolated via `.packages(...)`
    

---

✅ **Result:**  
You now have **two persistence units** in Spring Boot:

- `mysqlUnit` (MySQL DB)
    
- `postgresUnit` (Postgres DB)  
    And you can inject either `EntityManagerFactory`:
    

```java
@Autowired
@Qualifier("mysqlEntityManagerFactory")
private EntityManagerFactory mysqlEmf;

@Autowired
@Qualifier("postgresEntityManagerFactory")
private EntityManagerFactory postgresEmf;
```

---

If you want, I can make you a **diagram** showing how Spring Boot wires two persistence units into two different databases — makes it easier to see the relationship between `.properties`, `DataSource`, `EntityManagerFactory`, and `TransactionManager`.

Once you have both `EntityManagerFactory` beans wired with `@Qualifier`, using them is straightforward — you just create `EntityManager`s from them and run your queries or persist entities.

---

## **1️⃣ Getting an `EntityManager`**

```java
EntityManager mysqlEm = mysqlEmf.createEntityManager();
EntityManager postgresEm = postgresEmf.createEntityManager();
```

---

## **2️⃣ Example: Insert into MySQL**

```java
mysqlEm.getTransaction().begin();

User user = new User();
user.setName("John");
user.setAge(30);

mysqlEm.persist(user);

mysqlEm.getTransaction().commit();
mysqlEm.close();
```

---

## **3️⃣ Example: Fetch from PostgreSQL**

```java
postgresEm.getTransaction().begin();

AuditLog log = postgresEm.find(AuditLog.class, 1L);

postgresEm.getTransaction().commit();
postgresEm.close();
```

---

## **4️⃣ Using inside a Service class**

You can wrap each persistence unit’s usage in a service class so you don’t have to manually call `.createEntityManager()` everywhere.

**MySQL Service**

```java
@Service
public class MySQLUserService {
    @Autowired
    @Qualifier("mysqlEntityManagerFactory")
    private EntityManagerFactory mysqlEmf;

    public void saveUser(User user) {
        EntityManager em = mysqlEmf.createEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.persist(user);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            throw e;
        } finally {
            em.close();
        }
    }
}
```

**Postgres Service**

```java
@Service
public class PostgresAuditService {
    @Autowired
    @Qualifier("postgresEntityManagerFactory")
    private EntityManagerFactory postgresEmf;

    public AuditLog getLog(Long id) {
        EntityManager em = postgresEmf.createEntityManager();
        try {
            return em.find(AuditLog.class, id);
        } finally {
            em.close();
        }
    }
}
```

---

## **5️⃣ Using with Spring Data JPA**

If you’re using `@EnableJpaRepositories` with `basePackages` for each DB (as in the config I showed earlier),  
you **don’t** even need to use `EntityManagerFactory` manually — Spring Data will automatically connect the right repository to the right persistence unit.

Example:

```java
@Autowired
private UserRepository userRepo; // MySQL repo

@Autowired
private AuditLogRepository auditRepo; // Postgres repo

public void process() {
    userRepo.save(new User("John", 30)); // goes to MySQL
    AuditLog log = auditRepo.findById(1L).orElse(null); // goes to Postgres
}
```

---

So in practice:

- If you’re **not using Spring Data JPA**, you use `EntityManagerFactory` → `EntityManager` directly.
    
- If you **are using Spring Data JPA**, you mostly just inject the repositories and let Spring wire them to the correct persistence unit automatically.
    

---

If you want, I can show you **a side-by-side diagram** of both approaches — manual `EntityManager` vs Spring Data JPA repository — so you can see which one’s cleaner in multi-persistence-unit setups.