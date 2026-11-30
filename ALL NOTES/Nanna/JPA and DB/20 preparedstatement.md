---
notion_page_id: 3f5db6aa-17a8-81a9-8121-fcd3e30bc677
---
Here is a deep-dive into PreparedStatement in JDBC (and its usage in Spring Boot applications).What is PreparedStatement?PreparedStatement is a sub-interface of Statement in JDBC (java.sql.PreparedStatement).It represents a precompiled SQL statement that can accept parameters (placeholders ?) at runtime.

- Used for parameterized / dynamic SQL (SELECT, INSERT, UPDATE, DELETE).
- Core goal: Execute the same SQL structure repeatedly with different values safely and efficiently.

Why Use PreparedStatement? / What Problems Does It Solve?

|Problem Solved|How PreparedStatement Helps|Benefit Level|
|---|---|---|
|SQL Injection attacks|Parameters are bound separately (never concatenated into SQL string)|Security – Critical|
|Repeated parsing & planning overhead|SQL parsed/compiled once (or few times), then reused with new parameter values|Performance – High for repeated executions|
|Easier & safer parameter handling|setInt(), setString(), setNull(), etc. → no manual escaping/quoting|Developer productivity + Safety|
|Better network efficiency|Many drivers use binary protocol for parameters (less data sent over wire)|Performance – Medium–High|
|Batch operations efficiency|Ideal for addBatch() / executeBatch() in loops|Bulk ops – Very High|

Rule of thumb in 2025–2026: Always prefer PreparedStatement (or higher abstractions like JdbcTemplate) over plain Statement unless it's a one-time DDL (CREATE/ALTER/DROP).How Does PreparedStatement Work Internally?Two main flavors exist (driver-dependent):

1. Client-side emulation (fallback / default in some drivers)
    - JDBC driver parses SQL locally
    - Replaces ? with escaped values
    - Sends full SQL string each time (like Statement)
    - Still prevents injection (proper escaping)
2. Server-side prepared statements (real performance win)
    - Phase 1: PREPARE → DB parses SQL, builds parse tree, stores it (named statement)
    - Phase 2: EXECUTE → only send parameter values (binary format)
    - DB reuses execution plan → skips parse/plan for every execution

Database-specific behaviors (very important in production):

- PostgreSQL (pgjdbc):
    - Default: client-side for first 4 executions
    - From 5th execution → switches to server-side (controlled by prepareThreshold=5)
    - Can force immediate server-prepare: prepareThreshold=1
- MySQL / MariaDB:
    - Server-side prepared statements disabled by default in many Connector/J versions (due to historical bugs)
    - Enable with: useServerPrepStmts=true
    - Client-side cache possible: cachePrepStmts=true (very useful)
- Oracle:
    - Strong server-side cursor sharing + bind variable peeking

Code Example – Basic to IntermediateBasic (plain JDBC)

java

```java
try (Connection conn = dataSource.getConnection();
     PreparedStatement ps = conn.prepareStatement(
         "SELECT id, name, email FROM users WHERE age > ? AND status = ?")) {

    ps.setInt(1, 18);
    ps.setString(2, "ACTIVE");

    try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            // map row
        }
    }
} catch (SQLException e) {
    // handle
}
```

Batch insert (production pattern)

java

```java
try (PreparedStatement ps = conn.prepareStatement(
    "INSERT INTO orders (user_id, amount, created_at) VALUES (?, ?, ?)")) {

    for (Order order : orders) {
        ps.setLong(1, order.getUserId());
        ps.setBigDecimal(2, order.getAmount());
        ps.setTimestamp(3, Timestamp.valueOf(order.getCreatedAt()));
        ps.addBatch();
    }

    int[] results = ps.executeBatch();  // one network round-trip per batch chunk
}
```

Real Enterprise / Production-grade Example (Spring Boot + JdbcTemplate)

java

```java
@Repository
public class OrderRepository {

    private final JdbcTemplate jdbc;

    public OrderRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Transactional
    public void bulkInsertOrders(List<Order> orders) {
        jdbc.batchUpdate(
            "INSERT INTO orders (user_id, amount, status, created_at) VALUES (?, ?, ?, ?)",
            new BatchPreparedStatementSetter() {
                @Override
                public void setValues(PreparedStatement ps, int i) throws SQLException {
                    Order o = orders.get(i);
                    ps.setLong(1, o.getUserId());
                    ps.setBigDecimal(2, o.getAmount());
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

    public List<OrderSummary> findRecentOrders(long userId, int limit) {
        return jdbc.query(
            "SELECT id, amount, status FROM orders WHERE user_id = ? ORDER BY created_at DESC LIMIT ?",
            ps -> {
                ps.setLong(1, userId);
                ps.setInt(2, limit);
            },
            (rs, rowNum) -> new OrderSummary(
                rs.getLong("id"),
                rs.getBigDecimal("amount"),
                OrderStatus.valueOf(rs.getString("status"))
            )
        );
    }
}
```

Execution Flow / Lifecycle

mermaid


```mermaid
sequenceDiagram
    participant App as Application / JdbcTemplate
    participant Driver as JDBC Driver
    participant DB as Database (e.g. PostgreSQL / MySQL)

    App->>Driver: conn.prepareStatement("SELECT ... WHERE id = ? AND status = ?")
    
    alt First execution (or client-side emulation)
        Driver->>DB: Send full SQL for parsing & planning
        DB-->>Driver: Parse tree / execution plan ready
    else Server-side prepare enabled (e.g. PostgreSQL ≥5 executions or prepareThreshold=1)
        Driver->>DB: PREPARE stmt_name AS "SELECT ... WHERE id = ? AND status = ?"
        DB-->>Driver: Statement prepared (named plan stored)
    end

    loop Repeated executions (most common case)
        App->>Driver: ps.setInt(1, 42)
        App->>Driver: ps.setString(2, "ACTIVE")
        App->>Driver: ps.executeQuery()
        
        alt Server-side prepared
            Driver->>DB: EXECUTE stmt_name WITH (42, 'ACTIVE')   // binary params only
        else Client-side emulation
            Driver->>DB: Send full SQL with escaped values inserted
        end
        
        DB-->>Driver: ResultSet rows
        Driver-->>App: ResultSet
    end

    Note over App,Driver: Best practice: Reuse same PreparedStatement instance

    App->>Driver: ps.close()   // or auto-closed via try-with-resources
    alt Server-side prepared
        Driver->>DB: DEALLOCATE PREPARE stmt_name   // optional / implicit on conn close
    end
```


Limitations & Trade-offs

- Slight overhead for one-time queries (prepare cost)
- Not ideal for very dynamic SQL (hundreds of different WHERE clauses)
- Some drivers disable server-prepare by default (MySQL)
- Large number of unique PreparedStatements → statement cache pressure (some DBs limit ~1000–5000)
- Parameter limit (usually 32767 in PostgreSQL, varies)

Related / Advanced Topics & Best Practices

- Reuse same PreparedStatement instance in loop → best perf
- Use JdbcTemplate / NamedParameterJdbcTemplate → hides boilerplate
- Enable server-prepare: PostgreSQL prepareThreshold=1, MySQL useServerPrepStmts=true
- Batch size: 50–500 (test!), too big → memory issues
- clearParameters() when reusing in long loops
- Monitor statement cache hit/miss via driver metrics

Common & Tricky Interview Questions

1. Why is PreparedStatement safer than Statement against SQL injection?
2. Explain when PreparedStatement is faster than Statement (and when it's not).
3. What is the role of prepareThreshold in PostgreSQL JDBC driver?
4. How do you enable server-side prepared statements in MySQL Connector/J?
5. Difference: Statement, PreparedStatement, CallableStatement?
6. Can you use PreparedStatement for DDL (CREATE/ALTER)? Yes, but no parameters usually.
7. What happens if you call ps.setString(1, null)? → Must use setNull(index, Types.VARCHAR)
8. How to get generated keys with INSERT via PreparedStatement?
9. Why might server-prepare sometimes be slower (parameter sniffing / plan caching)?
10. In Spring Boot, does JdbcTemplate use PreparedStatement internally? (Yes, always)

Tricky Parts / Gotchas / Production Surprises

- MySQL – server-prep disabled by default → no perf gain unless useServerPrepStmts=true
- PostgreSQL – first 4 executions are client-side → looks slow in benchmarks if not looped enough
- Creating new PreparedStatement in tight loop → no reuse → perf same as Statement + extra objects
- Forgetting ps.close() in plain JDBC → statement leak → cursor leak on DB
- cachePrepStmts=true + large number of unique queries → OOM or eviction thrashing
- Parameter type mismatch (e.g. setObject(null) without type) → NPE or wrong binding
- Batch failure → entire batch can rollback (depends on driver/DB); use rewriteBatchedStatements for MySQL
- Connection close → implicitly deallocates server statements (but better explicit)
- Virtual threads + very high concurrency → can create thousands of short-lived PreparedStatements → statement cache pressure

Let me know if you want deeper focus on PostgreSQL/MySQL specifics, batch tuning, or comparison with Spring Data JDBC / JPA!