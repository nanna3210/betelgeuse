---
notion_page_id: 3f5db6aa-17a8-8128-b61f-c140aac6fe6f
---
To configure a **specific `PlatformTransactionManager`** in a Spring Boot application, you typically declare it as a `@Bean` inside a `@Configuration` class. This is especially useful when:

- You have **multiple data sources**
    
- You want to use a **specific transaction manager** (e.g., `JpaTransactionManager`, `DataSourceTransactionManager`, etc.)
    
- You want to **override the default one**
    

---

## ✅ Example 1: Configuring a specific `DataSourceTransactionManager`

```java
@Configuration
public class TxConfig {

    @Bean
    public DataSource dataSource() {
        // Configure your datasource here (can also be from application.yml)
        DriverManagerDataSource ds = new DriverManagerDataSource();
        ds.setDriverClassName("com.mysql.cj.jdbc.Driver");
        ds.setUrl("jdbc:mysql://localhost:3306/mydb");
        ds.setUsername("root");
        ds.setPassword("password");
        return ds;
    }

    @Bean
    public PlatformTransactionManager transactionManager(DataSource dataSource) {
        return new DataSourceTransactionManager(dataSource);
    }
}
```

> Spring will now use **this `transactionManager` bean** for all `@Transactional` operations unless explicitly told otherwise.

---

## ✅ Example 2: Named TransactionManager for Multiple Managers

If you have multiple datasources and want to use a specific one:

```java
@Bean(name = "myTxManager")
public PlatformTransactionManager myTxManager(@Qualifier("myDataSource") DataSource ds) {
    return new DataSourceTransactionManager(ds);
}
```

Then, in your service:

```java
@Transactional("myTxManager")
public void someMethod() {
    // uses myTxManager
}
```

---

## ✅ Example 3: `JpaTransactionManager` (for JPA/Hibernate)

```java
@Bean
public PlatformTransactionManager transactionManager(EntityManagerFactory emf) {
    return new JpaTransactionManager(emf);
}
```

---

## ⚠️ Notes:

- Spring Boot **auto-configures** a transaction manager based on your dependencies (e.g., JPA auto-configures `JpaTransactionManager`).
    
- You can override it by **declaring your own** `@Bean PlatformTransactionManager`.
    

---

Let me know if you need a working example with multiple datasources or dynamic transaction manager resolution.