---
notion_page_id: 3f5db6aa-17a8-8159-a1cd-d1d8a370ece7
---
In Java (especially in JDBC and Spring), a **`DataSource` object** is an interface that represents a source of database connections.

Think of it as a **factory for `Connection` objects** — instead of calling  
`DriverManager.getConnection(...)` directly, you ask the `DataSource` to give you a ready-to-use connection.

---

## **Why use `DataSource`?**

1. **Connection pooling** → Reuses database connections for efficiency.
    
2. **Centralized configuration** → You define database URL, username, and password once.
    
3. **Easier integration** with frameworks like Spring or JEE servers.
    
4. **Supports transaction management** more cleanly.
    

---

## **Basic Types**

A `DataSource` can be:

- **Basic implementation** → Creates a new connection each time.
    
- **Pooled implementation** → Uses a connection pool (like HikariCP, Apache DBCP, or C3P0).
    
- **JNDI-based** → Obtained from an application server’s naming context.
    

---

## **Example: Basic JDBC DataSource**

```java
import org.apache.commons.dbcp2.BasicDataSource;

public class DataSourceExample {
    public static DataSource getDataSource() {
        BasicDataSource ds = new BasicDataSource();
        ds.setUrl("jdbc:mysql://localhost:3306/mydb");
        ds.setUsername("root");
        ds.setPassword("password");
        ds.setDriverClassName("com.mysql.cj.jdbc.Driver");
        return ds;
    }
}
```

Here:

- `ds` is your **DataSource object**.
    
- You call `ds.getConnection()` to get a DB connection.
    

---

## **Spring Boot Example**

In Spring Boot, you rarely create it manually — Boot auto-configures a `DataSource` from `application.properties`:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/mydb
spring.datasource.username=root
spring.datasource.password=pass
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
```

Then you can inject it:

```java
@Autowired
private DataSource dataSource;
```

---

If you want, I can show you **how `DataSource` works internally compared to `DriverManager`**, so you see why it’s preferred. Would you like me to do that?