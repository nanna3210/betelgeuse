---
notion_page_id: 3f5db6aa-17a8-8164-a24a-e67f77c8f97a
---
Here is a deep-dive explanation of the core JDBC components — DataSource, Connection, Statement, PreparedStatement, and ResultSet — with strong focus on how they behave in Spring Boot applications (plain JDBC, JdbcTemplate, Spring Data JDBC/JPA).What Are These Components?These are the foundational building blocks of JDBC (Java Database Connectivity) — the low-level API for relational database access in Java.

- DataSource — Factory / provider of database connections (modern replacement for DriverManager)
- Connection — Active session / conversation with the database
- Statement — Object for executing static SQL queries
- PreparedStatement — Precompiled SQL with placeholders (?) for safe, efficient parameterized queries
- ResultSet — Cursor / iterator over the rows returned from a SELECT query

Why Do We Need Them? / What Problems Do They Solve?

|Component|Main Problem Solved|Key Benefit in Enterprise|
|---|---|---|
|DataSource|Manual DriverManager + hardcoded credentials = brittle & non-poolable|Connection pooling, lazy init, JNDI lookup, better observability|
|Connection|Need controlled session with DB (transaction boundary)|Isolation, commit/rollback control|
|Statement|Execute simple/static SQL quickly|Rarely used today (security + perf reasons)|
|PreparedStatement|SQL injection + repeated parsing of same query|Security + huge performance gain on repeated executions|
|ResultSet|Streaming large result sets without loading everything in memory|Memory efficiency, forward-only / scrollable modes|

How Do They Work Internally? (Lifecycle & Responsibilities)

1. DataSource.getConnection() → returns Connection (pooled or new)
2. Connection.createStatement() or prepareStatement(sql) → creates Statement / PreparedStatement
3. executeQuery() / executeUpdate() / execute() → sends SQL to DB
4. For SELECT → returns ResultSet
5. Application reads rows via next(), getXXX(column)
6. Close in reverse order: ResultSet → Statement/PreparedStatement → Connection

In Spring Boot (99% of real apps):

- You almost never write plain JDBC anymore.
- DataSource is auto-configured (HikariCP is default).
- You use JdbcTemplate or NamedParameterJdbcTemplate → hides Connection/Statement management.
- Or go higher: Spring Data JDBC / JPA / Hibernate → no visible JDBC at all.

Code Example – Plain JDBC (Educational Only)

java

```java
// NEVER do this in production Spring Boot app

public User findUserByIdBad(int id) throws SQLException {
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    try {
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/db", "root", "pass");
        ps = conn.prepareStatement("SELECT id, name, email FROM users WHERE id = ?");
        ps.setInt(1, id);
        
        rs = ps.executeQuery();
        
        if (rs.next()) {
            return new User(rs.getInt("id"), rs.getString("name"), rs.getString("email"));
        }
        return null;
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
}
```

Real Enterprise / Production-grade Example (Spring Boot + JdbcTemplate)

java

```java
@Service
public class UserService {

    private final JdbcTemplate jdbcTemplate;

    public UserService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // Best practice – use queryForObject / query
    public User findUserById(int id) {
        return jdbcTemplate.queryForObject(
            "SELECT id, name, email FROM users WHERE id = ?",
            new Object[]{id},
            (rs, rowNum) -> new User(
                rs.getInt("id"),
                rs.getString("name"),
                rs.getString("email")
            )
        );
    }

    // Batch insert example – very common in enterprise
    @Transactional
    public void batchInsertUsers(List<User> users) {
        jdbcTemplate.batchUpdate(
            "INSERT INTO users (name, email) VALUES (?, ?)",
            new BatchPreparedStatementSetter() {
                @Override
                public void setValues(PreparedStatement ps, int i) throws SQLException {
                    User u = users.get(i);
                    ps.setString(1, u.getName());
                    ps.setString(2, u.getEmail());
                }
                @Override
                public int getBatchSize() {
                    return users.size();
                }
            }
        );
    }
}
```

Execution Flow / Request Lifecycle (Typical Web Request)

mermaid

```mermaid
sequenceDiagram
    participant Client
    participant Controller
    participant Service
    participant JdbcTemplate
    participant DataSource
    participant HikariPool
    participant Database

    Client->>Controller: HTTP GET /users/42
    Controller->>Service: findUserById(42)
    Service->>JdbcTemplate: queryForObject(sql, params, rowMapper)
    JdbcTemplate->>DataSource: getConnection()
    DataSource->>HikariPool: borrowConnection()
    HikariPool-->>DataSource: Connection (pooled)
    DataSource-->>JdbcTemplate: Connection
    JdbcTemplate->>Connection: prepareStatement(sql)
    Connection->>Database: Parse & plan query (cached if prepared)
    Connection-->>JdbcTemplate: PreparedStatement
    JdbcTemplate->>PreparedStatement: setInt(1, 42), executeQuery()
    PreparedStatement->>Database: Execute with bound values
    Database-->>PreparedStatement: ResultSet data
    loop for each row
        PreparedStatement->>ResultSet: next(), getXXX()
    end
    JdbcTemplate-->>Service: Mapped User object
    Service-->>Controller: User
    Controller-->>Client: JSON 200 OK
    Note over JdbcTemplate,HikariPool: Connection returned to pool (not closed!)
```

Limitations & Trade-offs

|Component|Limitations / Drawbacks|
|---|---|
|Plain JDBC|Boilerplate, resource leak risk, no pooling by default|
|DataSource (without pool)|No pooling → connection storms, slow performance|
|Statement|SQL injection risk, no plan caching, slower for repeated queries|
|PreparedStatement|Slightly more overhead for one-time queries (driver-dependent)|
|ResultSet|Forward-only by default, memory pressure on huge result sets|
|JdbcTemplate|Still SQL-centric (vs ORM), no automatic entity lifecycle|

Related / Advanced Topics & Best Practices

- Always use try-with-resources in plain JDBC
- Prefer PreparedStatement / JdbcTemplate over Statement
- Use NamedParameterJdbcTemplate when >3–4 params
- Enable statement caching in HikariCP (default in recent versions)
- Use fetchSize for large ResultSets
- Prefer Spring Data JDBC or JPA for most CRUD
- Monitor HikariCP metrics via Actuator

Common & Tricky Interview Questions

1. Why is PreparedStatement preferred over Statement? (security + performance)
2. Explain how PreparedStatement prevents SQL injection.
3. What is the difference between execute(), executeQuery(), executeUpdate()?
4. Can you reuse the same PreparedStatement object multiple times? Yes — and it's encouraged.
5. What happens if you forget to close a ResultSet / Statement / Connection when using plain JDBC?
6. In Spring Boot, who manages closing the Connection when using JdbcTemplate?
7. What is connection pooling and why is HikariCP the default in Spring Boot 2+?
8. Explain Statement vs PreparedStatement vs CallableStatement.
9. How can you get auto-generated keys after INSERT (e.g., ID)?
10. What is prepareThreshold in PostgreSQL JDBC driver? (when real server-side prepare happens)
11. Why might JdbcTemplate be slower than plain JDBC in micro-benchmarks? (usually isn't in real apps)
12. How do you handle large ResultSet without OOM? (fetchSize, streaming)

Tricky Parts / Gotchas / Production Surprises

- Forgetting to close resources in plain JDBC → connection leaks → pool exhaustion
- Using Statement with user input → SQL injection in production (very common security finding)
- PreparedStatement not reused → driver creates new plan each time (some DBs cache anyway)
- ResultSet is closed when Statement is closed — don't try to use it afterward
- Connection from pool returned dirty (uncommitted changes) if you forget rollback/commit
- HikariCP leaks if you call dataSource.getConnection() manually and don't close it
- PostgreSQL — real server-side prepared statement only after 5 executions by default (prepareThreshold)
- MySQL — server-side prepared statements disabled by default in some drivers (useServerPrepStmts=true)
- JdbcTemplate batchUpdate fails partially → no partial success unless you use custom BatchSqlUpdate
- Setting null in PreparedStatement → must use setNull(index, Types.XXX) — not just setObject(null)

Let me know which of these you want to dive even deeper into (e.g. HikariCP tuning, batching strategies, PostgreSQL extended protocol, etc.)!