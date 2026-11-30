---
notion_page_id: 3f5db6aa-17a8-8127-9afe-d38403bcd3f0
---
# SQL Injection — simple, deep, and practical

**Short definition:** SQL injection is a class of security vulnerability where an attacker manipulates input that your application inserts into an SQL query, causing the database to execute unintended commands (read, modify, or delete data; escalate privileges; or even run administrative statements).

---

## How it works (the concept)

- Your app builds an SQL statement using user-controlled input (from a web form, query string, JSON body, etc.).
    
- If you concatenate that input directly into the SQL string, an attacker can include SQL syntax (like `'; DROP TABLE users; --`) that changes the meaning of the query.
    
- The database executes the modified SQL — and bad things happen.
    

---

## Simple example — unsafe (DO NOT DO THIS)

```java
// Vulnerable — concatenating user input into SQL
String username = request.getParameter("username");
String sql = "SELECT * FROM users WHERE username = '" + username + "'";
Statement stmt = connection.createStatement();
ResultSet rs = stmt.executeQuery(sql);
```

If `username` is: `nanna' OR '1'='1`, the query becomes:

```sql
SELECT * FROM users WHERE username = 'nanna' OR '1'='1'
```

That returns all users (authentication bypass, data leak, etc).

---

## Safer alternative — use prepared statements / parameterized queries

**JDBC (safe):**

```java
String sql = "SELECT * FROM users WHERE username = ?";
PreparedStatement ps = connection.prepareStatement(sql);
ps.setString(1, username);
ResultSet rs = ps.executeQuery();
```

**Spring JdbcTemplate:**

```java
User u = jdbcTemplate.queryForObject(
    "SELECT * FROM users WHERE username = ?",
    new Object[]{username},
    new BeanPropertyRowMapper<>(User.class));
```

**JPA / Hibernate (safe usage):**

```java
TypedQuery<UserEntity> q = em.createQuery(
    "SELECT u FROM UserEntity u WHERE u.username = :username", UserEntity.class);
q.setParameter("username", username);
UserEntity user = q.getSingleResult();
```

> Parameter binding delegates escaping to the driver/ORM — prevents injection in most normal cases.

---

## Common pitfalls (where infections still happen)

- **String-building JPQL/SQL**: `"... WHERE u.name = '" + name + "'"` — still vulnerable.
    
- **Dynamic ORDER BY or IN lists**: you must validate or build safely; don't inject raw user text.
    
- **Native queries with concatenation**: `createNativeQuery(sql + userInput)` — risky.
    
- **Using `EntityManager.createQuery()` with concatenated strings**.
    
- **Allowing users to supply raw SQL fragments** (filters, sort expressions) without strict validation or whitelisting.
    

---

## Handling special cases

### Dynamic IN-lists

Use parameter expansion (e.g., JPA `setParameterList` in Hibernate) or build placeholders safely:

```java
// Using NamedParameterJdbcTemplate
String sql = "SELECT * FROM items WHERE id IN (:ids)";
MapSqlParameterSource params = new MapSqlParameterSource("ids", idList);
namedJdbcTemplate.query(sql, params, rowMapper);
```

### Dynamic ORDER BY or column names

Whitelist acceptable values:

```java
List<String> allowed = List.of("name", "created_at");
if (!allowed.contains(sortBy)) throw new BadRequest();
String sql = "SELECT ... ORDER BY " + sortBy + " " + direction;
```

Never accept arbitrary SQL for identifiers.

---

## Prevention checklist (practical)

1. **Always** use parameterized queries / prepared statements (JDBC, ORM parameter binding).
    
2. **Never** concatenate raw user input into SQL.
    
3. Use an ORM (JPA/Hibernate) correctly — **with parameter binding**, not string concatenation.
    
4. Use **least-privilege database accounts**: separate read and write accounts; avoid DB superuser for app connections.
    
5. **Validate & sanitize** input for format (length, characters, types) and whitelist where possible.
    
6. For dynamic SQL fragments (column names, sort keys), **use whitelists** only.
    
7. Use **stored procedures** only as part of defense-in-depth — they’re not a silver bullet.
    
8. **Escape** output only when needed and by using safe APIs — but don’t rely on escaping instead of parameters.
    
9. **Logging & monitoring**: log suspicious queries, use WAF or DB auditing.
    
10. **Automated scanning**: run SAST/DAST and dependency checks, and include SQLi test cases.
    
11. **Unit and integration tests**: include tests that try typical injection payloads.
    
12. Keep DB drivers and frameworks up to date.
    

---

## Attack impact examples

- Data leakage (SELECT sensitive data)
    
- Authentication bypass (`OR '1'='1'`)
    
- Data modification or deletion (`UPDATE`, `DELETE`, `DROP`)
    
- Privilege escalation or remote code execution (rare, DB specific)
    
- Pivot to other systems if DB contains credentials
    

---

## Example: vulnerable vs fixed in Spring Data JPA

**Bad (vulnerable):**

```java
@Query("SELECT u FROM UserEntity u WHERE u.username = ?1 AND u.tenant = '" + tenant + "'")
List<UserEntity> findByUsername(String username); // tenant concatenation vulnerability
```

**Good (safe):**

```java
@Query("SELECT u FROM UserEntity u WHERE u.username = :username AND u.tenant = :tenant")
List<UserEntity> findByUsername(@Param("username") String username, @Param("tenant") String tenant);
```

---

## Defense-in-depth recommendations

- Parameterized queries + ORMs = first line of defence.
    
- Least privilege DB account.
    
- Input validation and whitelisting for non-value inputs (column names, sort, etc).
    
- Use web application firewall (WAF) for quick mitigation.
    
- Regular security testing (pentests, automated scans).
    
- Harden DB (disable features not needed, patch promptly).
    
- Monitor logs and set alerts for anomalous queries.
    

---

## Quick reference — "Do this" vs "Don't do this"

**Do**

- `PreparedStatement` / `setParameter()`
    
- `@Param` in JPA queries
    
- Whitelist for identifiers
    
- Hash and restrict inputs (length/type)
    

**Don't**

- String-concatenate user input into SQL
    
- Trust client-side validation only
    
- Use DB superuser for app connections
    

---

If you want, I can:

- show **concrete vulnerable example + exploit payload** (educational), or
    
- generate **unit tests** that assert your endpoints are not vulnerable, or
    
- scan a sample code file you paste here and point out possible SQLi points.
    

Which of those would you like next?