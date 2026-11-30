---
notion_page_id: 3f5db6aa-17a8-81ff-ac20-ee7cf50d5a07
---
Got it — here’s a **comprehensive JdbcTemplate method reference** in a clear **tabular structure** with **method name**, **use case**, **parameters**, **return type**, and **purpose**.

---

## **JdbcTemplate Methods Cheat Sheet**

|Method|When to Use|Parameters|Return Type|Purpose|
|---|---|---|---|---|
|`query(String sql, RowMapper<T> rowMapper)`|SELECT query returning multiple rows mapped to objects|`sql` (String), `rowMapper` (RowMapper<T>)|`List<T>`|Execute a query and map each row to an object|
|`query(String sql, RowMapper<T> rowMapper, Object... args)`|SELECT with parameters returning multiple rows|`sql`, `rowMapper`, `args` (varargs for placeholders)|`List<T>`|Query with parameters and custom row mapping|
|`queryForObject(String sql, Class<T> requiredType)`|SELECT returning a single value (1 row, 1 column)|`sql`, `requiredType` (Class<T>)|`T`|Query for a single scalar value|
|`queryForObject(String sql, RowMapper<T> rowMapper, Object... args)`|SELECT returning exactly one row mapped to an object|`sql`, `rowMapper`, `args`|`T`|Query for a single row and map to object|
|`queryForList(String sql, Class<T> elementType)`|SELECT returning single-column values as list|`sql`, `elementType`|`List<T>`|Query and return a list of column values|
|`queryForList(String sql, Object... args, Class<T> elementType)`|SELECT with parameters returning list of single-column values|`sql`, `args`, `elementType`|`List<T>`|Parametrized query for list of values|
|`queryForMap(String sql, Object... args)`|SELECT returning a single row as `Map`|`sql`, `args`|`Map<String,Object>`|Query for one row with column-value pairs|
|`queryForRowSet(String sql, Object... args)`|SELECT returning a `SqlRowSet` (disconnected result set)|`sql`, `args`|`SqlRowSet`|Retrieve tabular results without holding a JDBC connection|
|`update(String sql, Object... args)`|INSERT / UPDATE / DELETE statements|`sql`, `args`|`int`|Execute DML and return affected row count|
|`update(PreparedStatementCreator psc)`|Execute update with custom statement creation|`psc`|`int`|More control over statement preparation|
|`batchUpdate(String sql, List<Object[]> batchArgs)`|Bulk insert/update/delete|`sql`, `batchArgs` (list of parameter arrays)|`int[]`|Execute same SQL with multiple parameter sets|
|`batchUpdate(String... sql)`|Execute multiple SQL statements in batch|`sql` (varargs)|`int[]`|Batch execution of raw SQL|
|`execute(String sql)`|Any arbitrary SQL (DDL, DML)|`sql`|`void`|Run SQL without expecting return|
|`execute(StatementCallback<T> action)`|Custom JDBC statement execution|`action`|`<T>`|Gives low-level access to JDBC `Statement`|
|`execute(PreparedStatementCreator psc, PreparedStatementCallback<T> action)`|Custom prepared statement execution|`psc`, `action`|`<T>`|Full control over prepared statements|
|`execute(CallableStatementCreator csc, CallableStatementCallback<T> action)`|Call stored procedures/functions|`csc`, `action`|`<T>`|Execute callable statements with full control|
|`call(CallableStatementCreator csc, List<SqlParameter> declaredParameters)`|Stored procedure call with declared params|`csc`, `declaredParameters`|`Map<String,Object>`|Execute stored procedure and get output params|

---

### **Legend**

- **`Object... args`** → parameters to bind into `?` placeholders in SQL
    
- **`RowMapper<T>`** → functional interface to map `ResultSet` row to Java object
    
- **`SqlRowSet`** → Spring’s disconnected row set (like `ResultSet`, but not tied to connection)
    
- **`PreparedStatementCreator` / `StatementCallback` / `CallableStatementCreator`** → advanced interfaces for full JDBC control
    

---

If you want, I can make **one master diagram** showing when to choose each `JdbcTemplate` method based on:

- Type of query (SELECT vs UPDATE vs Batch vs Procedure)
    
- Number of rows expected (single vs multiple)
    
- Whether you need a mapped object or raw values
    

That would make it easier to pick the right method without memorizing everything.