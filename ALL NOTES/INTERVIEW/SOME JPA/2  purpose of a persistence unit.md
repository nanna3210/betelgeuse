---
notion_page_id: 3f5db6aa-17a8-819b-9447-e01bb7c57940
---
In **Spring Boot**, the `EntityManagerFactory` is created **automatically** by Spring’s auto-configuration mechanism — you never have to call `Persistence.createEntityManagerFactory(...)` manually.

Here’s the step-by-step behind the scenes:

---

## **1️⃣ Spring Boot starts**

When you run a Spring Boot app:

```java
@SpringBootApplication
public class MyApp {
    public static void main(String[] args) {
        SpringApplication.run(MyApp.class, args);
    }
}
```

Spring Boot loads a ton of **auto-configurations**.

---

## **2️⃣ `application.properties` is read**

Example:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/mydb
spring.datasource.username=root
spring.datasource.password=pass
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

These properties tell Spring:

- How to connect to the DB
    
- How Hibernate should behave
    
- Which JPA dialect to use
    

---

## **3️⃣ Spring Boot creates a `DataSource`**

From the `spring.datasource.*` properties, Spring Boot creates a **`DataSource` bean** (e.g., `HikariDataSource` by default).

This `DataSource` is basically the connection pool for the DB.

---

## **4️⃣ Auto-configures JPA via `HibernateJpaAutoConfiguration`**

Spring Boot detects:

- There’s **JPA** (`spring-boot-starter-data-jpa` in dependencies)
    
- There’s a `DataSource` bean
    
- There’s **Hibernate** as the JPA provider
    

Then it runs `HibernateJpaAutoConfiguration` → which internally uses **`EntityManagerFactoryBuilder`**.

---

## **5️⃣ Creates `EntityManagerFactory` bean**

Spring Boot calls:

```java
LocalContainerEntityManagerFactoryBean factoryBean = builder
    .dataSource(dataSource)
    .packages("com.example") // packages where @Entity classes are found
    .persistenceUnit("default")
    .build();
```

- `LocalContainerEntityManagerFactoryBean` wraps Hibernate’s `SessionFactory`
    
- It’s built using all the settings from your `.properties`
    

When the factory bean initializes, it **scans for `@Entity` classes** in your project and registers them.

---

## **6️⃣ Makes it available for injection**

After this, you can inject it anywhere:

```java
@Autowired
private EntityManagerFactory emf;
```

Or let Spring inject the `EntityManager` directly:

```java
@PersistenceContext
private EntityManager em;
```

---

💡 **In summary:**

```
application.properties
       ↓
Spring Boot reads DB + JPA config
       ↓
Creates DataSource
       ↓
Runs HibernateJpaAutoConfiguration
       ↓
Builds EntityManagerFactory bean
       ↓
Injectable anywhere in the app
```

---

If you want, I can show you **the actual Spring Boot source code** that builds the `EntityManagerFactory` so you can see the internal method calls. That’s the part most developers never see, but it’s where the magic happens.