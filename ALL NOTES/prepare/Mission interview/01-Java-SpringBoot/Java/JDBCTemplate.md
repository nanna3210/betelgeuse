---
notion_page_id: 3f5db6aa-17a8-8129-beb2-f4273240d697
---
**`JdbcTemplate`** is a **Spring Framework class** that simplifies working with relational databases using JDBC (Java Database Connectivity).

It’s part of the `org.springframework.jdbc.core` package.  
Think of it as a **helper** that handles all the low-level JDBC boilerplate so you can focus only on your SQL and mapping results.

---

## **Why We Need `JdbcTemplate`**

In plain JDBC, you have to:

1. Open a `Connection`.
    
2. Create a `Statement` or `PreparedStatement`.
    
3. Set parameters.
    
4. Execute SQL.
    
5. Loop through `ResultSet`.
    
6. Close `ResultSet`, `Statement`, and `Connection` (usually in a `finally` block).
    

That’s a lot of repetitive code, and it’s easy to forget resource cleanup → leading to **memory leaks**.

`JdbcTemplate` automates most of that:

- Opens and closes connections for you.
    
- Handles exceptions and translates them into Spring’s **`DataAccessException`** hierarchy.
    
- Lets you pass a simple callback/lambda for your SQL logic.
    

---

## **Key Features**

- **Connection Management** → No need to manually open/close DB connections.
    
- **Exception Translation** → SQL exceptions become Spring’s consistent `DataAccessException`.
    
- **Parameter Binding** → Safe binding of query parameters.
    
- **Row Mapping** → Map `ResultSet` rows to Java objects via `RowMapper`.
    

---

## **Example: Using `JdbcTemplate`**

### **Insert Example**

```java
@Autowired
private JdbcTemplate jdbcTemplate;

public void addUser(int id, String name) {
    String sql = "INSERT INTO users (id, name) VALUES (?, ?)";
    jdbcTemplate.update(sql, id, name);
}
```

---

### **Select Example**

```java
public User getUserById(int id) {
    String sql = "SELECT * FROM users WHERE id = ?";
    return jdbcTemplate.queryForObject(
        sql,
        new BeanPropertyRowMapper<>(User.class),
        id
    );
}
```

---

### **Select Multiple Rows**

```java
public List<User> getAllUsers() {
    String sql = "SELECT * FROM users";
    return jdbcTemplate.query(
        sql,
        (rs, rowNum) -> new User(rs.getInt("id"), rs.getString("name"))
    );
}
```

---

## **How It Works Internally**

1. `JdbcTemplate` uses a configured **`DataSource`** to get connections.
    
2. Executes your SQL via prepared statements.
    
3. Processes the result with a callback (e.g., `RowMapper`).
    
4. Closes all JDBC resources automatically.
    
5. Translates SQL exceptions into `DataAccessException` types.
    

---

✅ **Bottom line**

- `JdbcTemplate` is like JDBC **without the pain** of managing resources and repetitive code.
    
- Still requires you to write SQL yourself — it’s not an ORM like Hibernate.
    

---

If you want, I can also explain **`JdbcTemplate` vs `NamedParameterJdbcTemplate`** so you know when to choose which. That’s a common interview question.