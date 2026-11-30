# DataSource, Connection, Statement, ResultSet in Spring Boot / JDBC

## 1. Introduction

- **Definition of the concept**  
  `DataSource` is a factory interface (from `javax.sql.DataSource`) that provides a standard way to obtain database connections. In Spring Boot, it is the central bean that manages connection pooling, configuration (URL, username, password, driver), and hands out `Connection` objects.

- **Short one-liner purpose**  
  To abstract and efficiently manage database connections (with pooling) so your application doesn't create a new connection for every query.

## 2. Historical Context

- **Why it was introduced**  
  Introduced in JDBC 2.0 (late 1990s) to replace direct `DriverManager.getConnection()` calls which were inefficient (no pooling, repeated driver loading).

- **What developers used before it**  
  `Class.forName("driver")` + `DriverManager.getConnection(url, user, pass)` directly in code.

- **Limitations of older approaches**  
  - No connection pooling → slow, resource-heavy (opening/closing TCP connections repeatedly)  
  - Hard-coded credentials → security & config issues  
  - No standardized way for containers (J2EE servers) to provide connections (via JNDI)

## 3. Problem Statement

- **What problem it solves**  
  Managing database connections efficiently, securely, and in a configurable, poolable way without hard-coding them everywhere.

- **Key pain points addressed**  
  - Performance hit from creating new connections per request  
  - Security risk of credentials in source code  
  - Difficulty switching databases/environments  
  - No automatic transaction management or exception translation

## 4. Core Explanation

- **Deep dive into how it works internally**  
  Spring Boot auto-configures a `DataSource` bean (usually HikariCP pool) when it detects JDBC driver on classpath and `spring.datasource.*` properties.  
  `DataSource.getConnection()` → pool gives an already-established connection (or creates one if needed).  
  After use → connection is returned to pool (not closed).

- **Lifecycle or execution flow**  
  1. Spring Boot starts → reads `application.properties` / `yml` (`spring.datasource.url`, `username`, etc.)  
  2. Auto-configuration creates `DataSource` bean (HikariDataSource by default)  
  3. You `@Autowired DataSource ds`  
  4. `Connection conn = ds.getConnection()`  
  5. Create `Statement` / `PreparedStatement` from `conn`  
  6. Execute query → get `ResultSet` (for SELECT)  
  7. Process data  
  8. Close `ResultSet` → `Statement` → `Connection` (returns to pool)

## 5. Syntax & Code Example

**Do we need DataSource?**  
Yes — almost always in Spring Boot apps that talk to SQL databases (unless using only Spring Data JPA repositories, which use it behind the scenes).

**How to get the DataSource bean?**

```java
import javax.sql.DataSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

@Repository
public class MyDao {

    @Autowired
    private DataSource dataSource;          // ← Spring injects it automatically

    public void someMethod() throws Exception {
        try (Connection conn = dataSource.getConnection()) {   // ← get pooled connection
            // use conn here
        }
    }
}
```

**How to get the connection details?** (URL, username, driver, etc.)

```java
@Autowired
private DataSource dataSource;

public void printConnectionDetails() throws Exception {
    try (Connection conn = dataSource.getConnection()) {
        DatabaseMetaData meta = conn.getMetaData();

        System.out.println("URL: "      + meta.getURL());
        System.out.println("User: "     + meta.getUserName());
        System.out.println("Driver: "   + meta.getDriverName());
        System.out.println("DB Product: " + meta.getDatabaseProductName());
        System.out.println("DB Version: " + meta.getDatabaseProductVersion());
    }
}
```

**What is a Statement?**

```java
try (Connection conn = dataSource.getConnection();
     Statement stmt = conn.createStatement()) {              // ← creates Statement

    ResultSet rs = stmt.executeQuery("SELECT * FROM users"); // ← execute static SQL
    while (rs.next()) {
        System.out.println(rs.getString("name"));
    }
}
```

**What is PreparedStatement?** (preferred — safer & faster)

```java
try (Connection conn = dataSource.getConnection();
     PreparedStatement ps = conn.prepareStatement(
         "SELECT * FROM users WHERE age > ? AND city = ?")) {

    ps.setInt(1, 18);
    ps.setString(2, "Bhubaneswar");

    try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) { ... }
    }
}
```

**What is ResultSet?**

```java
// inside the above try-with-resources
while (rs.next()) {                     // cursor moves row by row
    Long id    = rs.getLong("id");      // column by name or index (1-based)
    String name = rs.getString(2);
    boolean active = rs.getBoolean("active");
    // getInt, getDouble, getDate, getTimestamp, etc.
}
```

## 6. Real-Life Example

**Scenario**: User login service in REST API

- Controller receives email/password  
- Service calls DAO  
- DAO uses `DataSource → Connection → PreparedStatement → ResultSet` to check credentials

**Request JSON** (POST /api/login)

```json
{
  "email": "nanna@example.com",
  "password": "secret123"
}
```

**Response JSON**

```json
{
  "success": true,
  "userId": 101,
  "message": "Login successful"
}
```

## 7. Industry Use Case

- Companies use `DataSource` in **every production Spring Boot app** that talks to RDBMS.  
- Microservices use one `DataSource` per service (often per tenant/DB).  
- High-traffic apps rely on HikariCP pooling for thousands of concurrent requests.  
- Integrates with monitoring (Micrometer, Prometheus) to track pool usage, connection leaks.

## 8. Mermaid Diagram (Flow/Architecture)

```mermaid
graph TD
    A[Spring Boot App] --> B[application.properties / yml]
    B --> C[Auto-Configuration]
    C --> D[DataSource Bean<br>(HikariCP usually)]
    D -->|getConnection()| E[Pooled Connection]
    E --> F[PreparedStatement]
    F --> G[executeQuery / executeUpdate]
    G --> H[ResultSet<br>(for SELECT)]
    H --> I[Your Code reads rows]
    style D fill:#bbf,stroke:#333
```

## 9. Advantages

- Connection pooling → huge performance gain  
- Centralized configuration (properties file)  
- Spring auto-configures best pool (HikariCP)  
- Easy switching between dev/test/prod DBs  
- Works seamlessly with `@Transactional`

## 10. Limitations

- Misconfiguration → connection leaks or pool exhaustion  
- Extra layer of abstraction (harder to debug raw JDBC)  
- Pool tuning needed for very high-load apps  
- Still need to close resources properly (use try-with-resources!)

## 11. Comparison

| Concept              | Purpose                              | When to use                          | Preferred in modern code? |
|----------------------|--------------------------------------|--------------------------------------|----------------------------|
| DataSource           | Factory for connections (with pool)  | Always in Spring Boot                | Yes                        |
| DriverManager        | Direct, no-pool connection           | Testing / one-off scripts            | No                         |
| Statement            | Execute static SQL                   | Simple, fixed queries                | Rarely                     |
| PreparedStatement    | Precompiled SQL + parameters         | All dynamic queries (99% cases)      | Yes (prevents SQL injection)|
| ResultSet            | Holds SELECT results                 | Reading query output                 | Yes                        |

**Interview possible questions on the topic**

1. Do we need to define a `DataSource` bean manually in Spring Boot? When yes / no?  
2. How does Spring Boot auto-configure `DataSource`? Which pool does it prefer?  
3. How can you `@Autowired` a `DataSource` and get connection details from it?  
4. Explain the difference between `Statement` and `PreparedStatement`. Why avoid `Statement`?  
5. What happens if you forget to close a `ResultSet` or `Connection`?  
6. How would you handle multiple `DataSource`s in one Spring Boot app?  
7. What is connection pooling and why is `DataSource` better than `DriverManager`?  
8. Write code to fetch a user by ID using only raw JDBC + `DataSource`.  
9. What metadata can you get from a `Connection` object?  
10. If Spring Boot says "Cannot determine embedded database driver class", what went wrong?

Ready for next topic — maybe `@Transactional`, JdbcTemplate, or Spring Data JPA? Just tell me! 🚀