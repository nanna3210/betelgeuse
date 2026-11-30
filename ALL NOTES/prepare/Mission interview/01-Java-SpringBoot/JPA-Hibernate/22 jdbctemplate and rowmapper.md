---
notion_page_id: 3f5db6aa-17a8-812f-a2e5-f36a2a8ed3ae
---
Alright Nanna 😄 let’s do this **properly, end-to-end**.  
This is a **complete JDBC Template + RowMapper masterclass**, exactly the way interviewers _expect_ you to understand it — not just “how to use”, but **why it exists**.

---

# JDBC Template & RowMapper — Full Tutorial 🚀

## 1️⃣ What is JDBC Template?

**JDBC Template** is a Spring abstraction over **plain JDBC** that:

- Removes boilerplate code (Connection, Statement, ResultSet)
    
- Handles resource closing automatically
    
- Converts SQLExceptions into Spring’s runtime exceptions
    
- Lets you focus on **SQL + business logic**
    

👉 It follows the **Template Method Pattern**.

---

## 2️⃣ Why JDBC Template Exists (Problem It Solves)

### ❌ Plain JDBC pain

```java
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    con = dataSource.getConnection();
    ps = con.prepareStatement("SELECT * FROM users");
    rs = ps.executeQuery();
    while (rs.next()) {
        ...
    }
} finally {
    rs.close();
    ps.close();
    con.close();
}
```

Problems:

- Too much boilerplate
    
- Easy to forget closing resources
    
- SQLException handling everywhere
    
- Hard to read & maintain
    

### ✅ JDBC Template solution

```java
jdbcTemplate.query("SELECT * FROM users", rowMapper);
```

🔥 Clean. Safe. Readable.

---

## 3️⃣ Where RowMapper Fits In (Big Picture)

### High-level flow

```mermaid
sequenceDiagram
    Controller->>Service: request
    Service->>Repository: call
    Repository->>JdbcTemplate: query(sql)
    JdbcTemplate->>Database: execute SQL
    Database->>JdbcTemplate: ResultSet
    JdbcTemplate->>RowMapper: map each row
    RowMapper->>JdbcTemplate: Java Object
    JdbcTemplate->>Repository: List<Object>
```

---

## 4️⃣ What is RowMapper?

**RowMapper** is responsible for:

> 👉 Converting **one row of ResultSet → one Java object**

### Interface

```java
public interface RowMapper<T> {
    T mapRow(ResultSet rs, int rowNum) throws SQLException;
}
```

- `ResultSet rs` → current row
    
- `rowNum` → row index (0-based)
    
- Return → mapped object
    

---

## 5️⃣ Relationship Between JDBC Template & RowMapper

|JDBC Template|RowMapper|
|---|---|
|Executes SQL|Maps result|
|Manages connection|Converts rows|
|Handles exceptions|Creates objects|
|Returns list/single|Stateless|

👉 **JdbcTemplate loops internally**, RowMapper maps **each row**.

---

## 6️⃣ Project Setup (Spring Boot)

### Dependency

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

---

### application.yml

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/testdb
    username: root
    password: root
```

---

## 7️⃣ Domain Model

```java
public class User {
    private Long id;
    private String name;
    private String email;
}
```

---

## 8️⃣ RowMapper Implementation (CORE PART)

### Custom RowMapper

```java
public class UserRowMapper implements RowMapper<User> {

    @Override
    public User mapRow(ResultSet rs, int rowNum) throws SQLException {
        User user = new User();
        user.setId(rs.getLong("id"));
        user.setName(rs.getString("name"));
        user.setEmail(rs.getString("email"));
        return user;
    }
}
```

💡 One row → one object  
💡 Called automatically for every row

---

## 9️⃣ Repository Using JdbcTemplate

```java
@Repository
public class UserRepository {

    private final JdbcTemplate jdbcTemplate;

    public UserRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<User> findAll() {
        String sql = "SELECT * FROM users";
        return jdbcTemplate.query(sql, new UserRowMapper());
    }
}
```

---

## 🔟 How jdbcTemplate.query() Works Internally

```mermaid
flowchart TD
    A[SQL Query] --> B[Execute SQL]
    B --> C[ResultSet]
    C --> D{Next Row?}
    D -->|Yes| E[RowMapper.mapRow()]
    E --> F[Add to List]
    F --> D
    D -->|No| G[Return List]
```

---

## 1️⃣1️⃣ Query for Single Object

```java
public User findById(Long id) {
    String sql = "SELECT * FROM users WHERE id = ?";
    return jdbcTemplate.queryForObject(
        sql,
        new UserRowMapper(),
        id
    );
}
```

⚠️ Throws exception if:

- No row
    
- More than one row
    

---

## 1️⃣2️⃣ Insert / Update / Delete

```java
public int save(User user) {
    String sql = "INSERT INTO users(name, email) VALUES (?, ?)";
    return jdbcTemplate.update(sql, user.getName(), user.getEmail());
}
```

- `update()` returns **affected row count**
    

---

## 1️⃣3️⃣ Built-in RowMappers (VERY IMPORTANT)

### BeanPropertyRowMapper (Auto Mapping)

```java
jdbcTemplate.query(
    "SELECT * FROM users",
    new BeanPropertyRowMapper<>(User.class)
);
```

Rules:

- Column `user_name` → field `userName`
    
- Uses setters
    
- Case-insensitive
    

⚠️ Slower than custom RowMapper  
⚠️ Needs exact naming convention

---

### Lambda RowMapper (Clean & Popular)

```java
jdbcTemplate.query(
    "SELECT * FROM users",
    (rs, rowNum) -> new User(
        rs.getLong("id"),
        rs.getString("name"),
        rs.getString("email")
    )
);
```

🔥 Best for small mappings

---

## 1️⃣4️⃣ When to Use Which RowMapper?

|Scenario|Choice|
|---|---|
|Complex mapping|Custom RowMapper|
|Small projects|Lambda|
|Quick CRUD|BeanPropertyRowMapper|
|Performance critical|Custom|

---

## 1️⃣5️⃣ Real-World Use Case

### Payment Service

- Read-heavy queries
    
- Complex joins
    
- Native SQL
    
- Performance sensitive
    

👉 **JdbcTemplate + RowMapper** beats JPA here.

---

## 1️⃣6️⃣ JDBC Template vs JPA (Interview Gold)

|JdbcTemplate|JPA|
|---|---|
|SQL-centric|Object-centric|
|Faster|Slower|
|Manual mapping|Automatic|
|Great for reports|Great for CRUD|
|No caching|First-level cache|

---

## 1️⃣7️⃣ Common Mistakes ❌

- ❌ Using `queryForObject` for multi-row queries
    
- ❌ Using BeanPropertyRowMapper blindly
    
- ❌ Writing SQL in Controller
    
- ❌ Ignoring SQLException conversion
    

---

## 1️⃣8️⃣ Interview-Ready Answer 🎯

> **JdbcTemplate** is a Spring abstraction over JDBC that simplifies database access by handling connection management, exception translation, and resource cleanup.  
> **RowMapper** is used with JdbcTemplate to convert each row of a ResultSet into a domain object. JdbcTemplate executes the SQL and iterates over the ResultSet, while RowMapper maps individual rows, ensuring separation of concerns and clean data access logic.

---

## 1️⃣9️⃣ One-Line Summary

> **JdbcTemplate executes SQL, RowMapper translates rows, together they give fast, clean, and safe database access.**

---

## 2️⃣0️⃣ What Next? (Recommended Progression)

1️⃣ ResultSetExtractor  
2️⃣ NamedParameterJdbcTemplate  
3️⃣ Batch Updates  
4️⃣ Transactions with JdbcTemplate  
5️⃣ JdbcTemplate vs JPA performance tuning

If you want, next we can:

- 🔥 Build a **real payment query**
    
- 🔥 Compare **JdbcTemplate vs JPA execution plan**
    
- 🔥 Write **unit tests for JdbcTemplate**
    

Just say the word 😎