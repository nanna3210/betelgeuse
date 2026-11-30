---
notion_page_id: 3f5db6aa-17a8-81dd-927a-da82cb63a797
---
**Hibernate, Spring Data JPA, JdbcTemplate, Statement, and PreparedStatement all provide ways to interact with databases, but at different abstraction levels. Hibernate and Spring Data JPA are ORM-based (object-relational mapping), while JdbcTemplate, Statement, and PreparedStatement are lower-level JDBC approaches.**

---

## 🔎 Key Methods Overview

### 1. Hibernate / JPA (`EntityManager`)

- **CRUD methods**:
    - `persist(entity)` → insert new entity
    - `merge(entity)` → update existing entity
    - `remove(entity)` → delete entity
    - `find(Class<T>, id)` → fetch by primary key
    - `createQuery("JPQL")` → run JPQL queries
    - `createNativeQuery("SQL")` → run raw SQL
- **Transaction control** (in plain JPA):
    - `getTransaction().begin()`
    - `commit()`
    - `rollback()`

---

### 2. Spring Data JPA (`JpaRepository`)

- **CRUD methods (inherited from `CrudRepository`)**:
    - `save(entity)` → insert/update
    - `findById(id)` → fetch single entity
    - `findAll()` → fetch all entities
    - `delete(entity)` / `deleteById(id)` → delete
    - `count()` → total rows
- **Paging and sorting (from `PagingAndSortingRepository`)**:
    - `findAll(Pageable pageable)`
    - `findAll(Sort sort)`
- **Custom query methods**:
    - Derived queries: `findByTitle(String title)`
    - JPQL/native queries via `@Query`

---

### 3. JdbcTemplate (Spring JDBC)

- **Query methods**:
    - `query(String sql, RowMapper<T>)` → run SELECT, map rows
    - `queryForObject(String sql, Class<T>)` → fetch single value
    - `queryForList(String sql, Class<T>)` → fetch list
- **Update methods**:
    - `update(String sql, Object... args)` → run INSERT/UPDATE/DELETE
- **Batch methods**:
    - `batchUpdate(String sql, List<Object[]>)`

---

### 4. Statement (JDBC core)

- **Methods**:
    - `executeQuery(String sql)` → run SELECT, returns `ResultSet`
    - `executeUpdate(String sql)` → run INSERT/UPDATE/DELETE
    - `execute(String sql)` → run any SQL
- **Limitations**:
    - SQL is concatenated as strings → risk of SQL injection
    - No parameter binding

---

### 5. PreparedStatement (JDBC core, safer)

- **Methods**:
    - `setString(int index, String value)` / `setInt(...)` → bind parameters
    - `executeQuery()` → run SELECT
    - `executeUpdate()` → run INSERT/UPDATE/DELETE
- **Advantages**:
    - Prevents SQL injection
    - Reusable compiled SQL
    - Better performance for repeated queries

---

## 📊 Comparison Table

|Approach|Level of Abstraction|Common Methods|Pros|Cons|
|---|---|---|---|---|
|**Hibernate / JPA**|High (ORM)|`persist`, `merge`, `remove`, `find`, `createQuery`|Object-oriented, less SQL, auto mapping|More overhead, learning curve|
|**Spring Data JPA**|Very High (Repository abstraction)|`save`, `findAll`, `findById`, `delete`|Minimal boilerplate, auto queries, integrates with Spring|Less control, magic can be confusing|
|**JdbcTemplate**|Medium (JDBC helper)|`query`, `queryForObject`, `update`, `batchUpdate`|Simplifies JDBC, handles resources|Still SQL-centric, manual mapping|
|**Statement**|Low (raw JDBC)|`executeQuery`, `executeUpdate`, `execute`|Simple, direct|SQL injection risk, manual resource handling|
|**PreparedStatement**|Low (raw JDBC, safer)|`setXxx`, `executeQuery`, `executeUpdate`|Safe, efficient, parameter binding|Verbose, manual mapping|

---

## ✅ Key Takeaway

- **Hibernate/JPA** → Use when you want full ORM (entities mapped to tables).
- **Spring Data JPA** → Use when you want maximum productivity (repositories, auto queries).
- **JdbcTemplate** → Use when you want SQL control but easier resource management.
- **Statement/PreparedStatement** → Use when you want raw JDBC control (PreparedStatement is safer).

---

👉 If you’re starting from **Core Java background**, I’d suggest practicing with **PreparedStatement** first (to understand raw JDBC), then move to **JdbcTemplate**, and finally master **Hibernate/JPA + Spring Data JPA** for real-world projects.

Would you like me to **show the same CRUD example (insert, select, update, delete)** implemented in all four styles side‑by‑side, so you can see the practical differences in code?