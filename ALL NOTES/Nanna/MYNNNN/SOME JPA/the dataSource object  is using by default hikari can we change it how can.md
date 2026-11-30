---
notion_page_id: 3f5db6aa-17a8-8148-b919-f50119a010b7
---
Yes — in Spring Boot, **HikariCP** is the default `DataSource` implementation starting from **Spring Boot 2.x**.  
You can absolutely change it to another connection pool like **Tomcat JDBC** or **Apache DBCP2**.

---

## **1️⃣ How Spring Boot Picks the DataSource**

Spring Boot auto-configures a `DataSource` based on:

- What database driver you have in your classpath.
    
- What connection pool libraries are on the classpath.
    
- Priority order:
    
    1. **HikariCP** (default if available)
        
    2. Tomcat JDBC
        
    3. Commons DBCP2
        

So, **if HikariCP is on the classpath**, Boot uses it automatically.

---

## **2️⃣ How to Change It**

You have **two main ways**:

---

### **Option A — Use Another Connection Pool Dependency**

If you don’t want Hikari at all, remove it and add your preferred pool.

#### Example: Switch to Tomcat JDBC

**`pom.xml`**

```xml
<dependency>
    <groupId>org.apache.tomcat</groupId>
    <artifactId>tomcat-jdbc</artifactId>
</dependency>
```

**and** remove Hikari dependency if you added it manually.

Spring Boot will detect Tomcat JDBC and use it as the `DataSource`.

---

#### Example: Switch to Apache DBCP2

```xml
<dependency>
    <groupId>org.apache.commons</groupId>
    <artifactId>commons-dbcp2</artifactId>
</dependency>
```

---

### **Option B — Keep Multiple Pools & Explicitly Set One**

You can keep multiple connection pools and **explicitly choose** in `application.properties`:

```properties
spring.datasource.type=org.apache.tomcat.jdbc.pool.DataSource
```

or

```properties
spring.datasource.type=org.apache.commons.dbcp2.BasicDataSource
```

---

## **3️⃣ Example with Custom DataSource Bean**

If you want full control:

```java
@Configuration
public class DataSourceConfig {

    @Bean
    @ConfigurationProperties("spring.datasource")
    public DataSource dataSource() {
        return DataSourceBuilder
                .create()
                .type(org.apache.tomcat.jdbc.pool.DataSource.class)
                .build();
    }
}
```

---

✅ **Summary**

- By default, Spring Boot uses **HikariCP**.
    
- To change:
    
    1. Remove Hikari and add your preferred pool dependency.
        
    2. Or explicitly set `spring.datasource.type` in `application.properties`.
        
    3. Or define your own `DataSource` bean.
        

---

If you want, I can also explain **how to tune HikariCP vs Tomcat JDBC settings** so you can decide which is better for your workload. That’s usually where the real performance difference happens.