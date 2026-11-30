---
notion_page_id: 3f5db6aa-17a8-8173-b3f4-d63228525fe4
---
Here is a deep-dive into JdbcTemplate in Spring Boot — one of the most commonly used components when working with relational databases without full ORM (JPA/Hibernate).What is JdbcTemplate?JdbcTemplate is the central class in Spring's JDBC core package (org.springframework.jdbc.core.JdbcTemplate).It is a thin wrapper around plain JDBC that removes most of the repetitive, error-prone boilerplate code while still giving you full control over the SQL.Main purpose:  
Execute SQL statements (queries, updates, batches) with clean, safe, and consistent handling of resources (Connection, Statement, ResultSet).Why do we use JdbcTemplate? / What problems does it solve?

|Problem in plain JDBC|How JdbcTemplate solves it|Benefit|
|---|---|---|
|Manual resource management (close everywhere)|Automatically closes Connection/Statement/ResultSet|No leaks|
|Lots of try-catch-finally boilerplate|Hides it completely|Cleaner code|
|Repeated getConnection() calls|Uses provided DataSource (usually pooled – HikariCP)|Efficient|
|SQL injection risk when concatenating strings|Encourages PreparedStatement + parameter binding|Security|
|Manual mapping ResultSet → objects|Built-in RowMapper, BeanPropertyRowMapper, etc.|Productivity|
|No consistent exception translation|Translates SQLException → Spring's DataAccessException hierarchy|Better layering|
|Difficult batch / batch-update handling|Clean batchUpdate() methods|Bulk operations|
|Hard to write readable code for dynamic queries|NamedParameterJdbcTemplate variant helps a lot|Maintainability|

Bottom line: JdbcTemplate is the sweet spot between raw JDBC (too low-level) and full ORM (too much magic / overhead).How does JdbcTemplate work internally?

1. You inject JdbcTemplate (or NamedParameterJdbcTemplate)
2. You call high-level methods: query(), queryForObject(), update(), batchUpdate(), etc.
3. JdbcTemplate internally:
    - Gets a Connection from DataSource
    - Creates PreparedStatement (almost always)
    - Sets parameters safely
    - Executes the statement
    - Handles ResultSet → maps rows via RowMapper / ResultSetExtractor
    - Catches SQLException → translates to DataAccessException
    - Closes everything (even if exceptions occur)

Most important design: Callback interfaces

- RowMapper<T> — map one row to one object
- RowCallbackHandler — process row without returning value
- ResultSetExtractor<T> — extract arbitrary result (single object, list, map, etc.)
- PreparedStatementSetter — set parameters dynamically
- BatchPreparedStatementSetter — used in batch operations

Code Example – Basic to Intermediate

java

```java
@Service
public class UserService {

    private final JdbcTemplate jdbcTemplate;

    public UserService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 1. Single row – queryForObject
    public User findById(Long id) {
        return jdbcTemplate.queryForObject(
            "SELECT id, username, email, created_at FROM users WHERE id = ?",
            new Object[]{id},
            (rs, rowNum) -> new User(
                rs.getLong("id"),
                rs.getString("username"),
                rs.getString("email"),
                rs.getTimestamp("created_at").toLocalDateTime()
            )
        );
    }

    // 2. Multiple rows – query + RowMapper
    public List<User> findAllActive() {
        return jdbcTemplate.query(
            "SELECT id, username, email FROM users WHERE status = ? ORDER BY created_at DESC",
            new Object[]{"ACTIVE"},
            (rs, rowNum) -> new User(
                rs.getLong("id"),
                rs.getString("username"),
                rs.getString("email"),
                null // created_at omitted for brevity
            )
        );
    }

    // 3. Using BeanPropertyRowMapper (very convenient)
    public List<User> findByRole(String role) {
        return jdbcTemplate.query(
            "SELECT * FROM users WHERE role = ?",
            new BeanPropertyRowMapper<>(User.class),
            role
        );
    }
}
```

Real Enterprise / Production-grade Example

java

```java
@Repository
public class OrderRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate namedJdbc;

    public OrderRepository(JdbcTemplate jdbc, NamedParameterJdbcTemplate namedJdbc) {
        this.jdbc = jdbc;
        this.namedJdbc = namedJdbc;
    }

    @Transactional
    public void createOrder(Order order) {
        KeyHolder keyHolder = new GeneratedKeyHolder();

        jdbc.update(con -> {
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO orders (user_id, total_amount, status, created_at) " +
                "VALUES (?, ?, ?, ?)",
                Statement.RETURN_GENERATED_KEYS
            );
            ps.setLong(1, order.getUserId());
            ps.setBigDecimal(2, order.getTotalAmount());
            ps.setString(3, order.getStatus().name());
            ps.setTimestamp(4, Timestamp.valueOf(order.getCreatedAt()));
            return ps;
        }, keyHolder);

        Long generatedId = keyHolder.getKey().longValue();
        order.setId(generatedId);
    }

    // Batch insert – very common in enterprise
    @Transactional
    public void bulkInsertOrders(List<Order> orders) {
        jdbc.batchUpdate(
            "INSERT INTO orders (user_id, total_amount, status, created_at) VALUES (?, ?, ?, ?)",
            new BatchPreparedStatementSetter() {
                @Override
                public void setValues(PreparedStatement ps, int i) throws SQLException {
                    Order o = orders.get(i);
                    ps.setLong(1, o.getUserId());
                    ps.setBigDecimal(2, o.getTotalAmount());
                    ps.setString(3, o.getStatus().name());
                    ps.setTimestamp(4, Timestamp.valueOf(o.getCreatedAt()));
                }

                @Override
                public int getBatchSize() {
                    return orders.size();
                }
            }
        );
    }

    // Named parameters – cleaner for many params
    public List<OrderSummary> findOrdersByUserAndDateRange(Long userId, LocalDate from, LocalDate to) {
        Map<String, Object> params = new HashMap<>();
        params.put("userId", userId);
        params.put("from", Date.valueOf(from));
        params.put("to", Date.valueOf(to));

        return namedJdbc.query(
            "SELECT id, total_amount, status " +
            "FROM orders " +
            "WHERE user_id = :userId " +
            "AND created_at BETWEEN :from AND :to " +
            "ORDER BY created_at DESC",
            params,
            (rs, rowNum) -> new OrderSummary(
                rs.getLong("id"),
                rs.getBigDecimal("total_amount"),
                OrderStatus.valueOf(rs.getString("status"))
            )
        );
    }
}
```

Execution Flow / Request Lifecycle

mermaid

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant Service
    participant JdbcTemplate
    participant DataSource (HikariCP)
    participant Database

    Client->>Controller: POST /orders
    Controller->>Service: createOrder(order)
    Service->>JdbcTemplate: batchUpdate(...) or update(...)
    JdbcTemplate->>DataSource: getConnection()
    DataSource-->>JdbcTemplate: Connection (pooled)
    JdbcTemplate->>Connection: prepareStatement(sql)
    Connection->>Database: Parse / prepare
    alt Insert with generated keys
        JdbcTemplate->>Connection: executeUpdate() + RETURN_GENERATED_KEYS
    else Normal query/update
        JdbcTemplate->>Connection: set parameters → execute()
    end
    Database-->>Connection: result / generated keys
    loop for query
        Connection->>ResultSet: next() → map row via RowMapper
    end
    JdbcTemplate-->>Service: result (List, object, int, etc.)
    JdbcTemplate->>Connection: close() → returns to pool
    Service-->>Controller: Order / success
    Controller-->>Client: 201 Created
```

Limitations & Trade-offs

- Still SQL-centric → you write and maintain SQL
- No automatic entity lifecycle (dirty checking, lazy loading)
- No built-in caching (2nd level cache)
- More code than Spring Data JPA for simple CRUD
- Manual handling of optimistic locking (version column)
- Large result sets need careful streaming (fetchSize)

Related / Advanced Topics & Best Practices

- Prefer NamedParameterJdbcTemplate when > 3–4 parameters
- Always use @Transactional for write operations
- Use SimpleJdbcInsert for very simple inserts
- Streaming large results: queryForStream(...) (Spring 5.3+)
- Custom RowMapper + constructor injection
- Monitor via Actuator: jdbc.query.active, hikaricp.connections

Common & Tricky Interview Questions

1. What is the main advantage of JdbcTemplate over plain JDBC?
2. Who closes the Connection when using JdbcTemplate?
3. Difference between query(), queryForObject(), queryForList(), queryForMap()?
4. How do you retrieve generated keys after INSERT with JdbcTemplate?
5. Explain the role of RowMapper vs ResultSetExtractor.
6. When would you choose JdbcTemplate over Spring Data JPA?
7. How does JdbcTemplate handle transactions?
8. What happens if you call update() inside a non-transactional method?
9. How do you configure batch size or fetch size?
10. Difference between JdbcTemplate and NamedParameterJdbcTemplate?
11. Can JdbcTemplate be used with multiple DataSources?

Tricky Parts / Gotchas / Production Surprises

- Connection leak — forgetting @Transactional on write methods → connection held forever
- queryForObject throws EmptyResultDataAccessException if no row found (not null!)
- batchUpdate fails → whole batch can be rolled back (depends on driver)
- Generated keys — some databases need new String[]{"id"} instead of RETURN_GENERATED_KEYS
- Large ResultSet without fetchSize → OOM
- Named parameters not supported in all drivers/databases (rare today)
- Mixing JdbcTemplate + JPA in same transaction → can cause unexpected flush/commit order
- BeanPropertyRowMapper is case-sensitive by default → column names must match exactly (or use aliases)
- Nested transactions — JdbcTemplate does not participate in propagation unless wrapped properly

Let me know which part you want to go deeper into (e.g. batch tuning, streaming large results, comparison with JPA, error handling strategies, etc.)!