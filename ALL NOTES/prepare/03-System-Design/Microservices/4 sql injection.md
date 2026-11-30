---
notion_page_id: 3f5db6aa-17a8-816e-b7d7-dcc5ea82723a
---
Good — let’s do a focused, practical rundown of **SQL Injection**: what it is, how it works (examples), how to prevent it (concrete fixes and code), how to test/detect it, and remediation tips. I’ll keep it pragmatic so you can apply it immediately.

---

# What is SQL Injection?

**SQL Injection (SQLi)** is an attack where an attacker supplies malicious input that’s concatenated into a SQL statement, causing the database to execute commands the developer never intended. Attackers can read/modify/delete data, bypass auth, or escalate privileges.

---

# How it works (simple example)

Vulnerable code (pseudo-JDBC):

```java
String sql = "SELECT * FROM users WHERE username = '" + user + "' AND password = '" + pass + "'";
Statement stmt = conn.createStatement();
ResultSet rs = stmt.executeQuery(sql);
```

If `user = alice` and `pass = ' OR '1'='1`, SQL becomes:

```sql
SELECT * FROM users WHERE username = 'alice' AND password = '' OR '1'='1'
```

`OR '1'='1'` makes the WHERE true → login bypass.

---

# Real-world consequences

- Dump entire database (sensitive data, PII)
    
- Bypass authentication / escalate privileges
    
- Modify or delete tables (ransom, sabotage)
    
- Run OS commands (via some DBs)
    
- Create new DB users or drop schemas
    

---

# Prevention — the golden rules (short)

1. **Never** concatenate user input into SQL.
    
2. Use **parameterized (prepared) statements** or **ORM parameter binding**.
    
3. Validate input (allowlist) and enforce types/lengths.
    
4. Least privilege DB accounts (no superuser).
    
5. Escape if absolutely necessary (context-aware).
    
6. Use ORM / query builders or stored procedures correctly.
    
7. Monitor, scan, and WAF for defense-in-depth.
    

---

# Concrete fixes — code examples

### 1) JDBC — use `PreparedStatement`

**Vulnerable:**

```java
String sql = "SELECT * FROM users WHERE email = '" + email + "'";
Statement s = conn.createStatement();
s.executeQuery(sql);
```

**Safe:**

```java
String sql = "SELECT * FROM users WHERE email = ?";
PreparedStatement ps = conn.prepareStatement(sql);
ps.setString(1, email);
ResultSet rs = ps.executeQuery();
```

Prepared statements separate code from data — safe.

---

### 2) Spring `JdbcTemplate` / NamedParameterJdbcTemplate

**Unsafe:**

```java
String sql = "SELECT * FROM product WHERE name LIKE '%" + name + "%'";
jdbcTemplate.query(sql, ...);
```

**Safe:**

```java
String sql = "SELECT * FROM product WHERE name LIKE :name";
MapSqlParameterSource params = new MapSqlParameterSource("name", "%" + name + "%");
namedParameterJdbcTemplate.query(sql, params, rowMapper);
```

---

### 3) JPA / Spring Data — use parameters, not string concat

**Unsafe (bad):**

```java
@Query("SELECT u FROM User u WHERE u.email = '" + "?1" + "'")
List<User> bad(String email);
```

**Safe:**

```java
@Query("SELECT u FROM User u WHERE u.email = :email")
List<User> findByEmail(@Param("email") String email);
```

For native queries, still use parameter binding (`?1` / named params) — do not concatenate.

---

### 4) LIKE with parameters — remember to escape wildcards

If you accept `%` or `_` from user input, escape them:

```java
String escaped = userInput.replace("\\", "\\\\")
                          .replace("%", "\\%").replace("_", "\\_");
ps.setString(1, "%" + escaped + "%");
```

And ensure SQL uses `ESCAPE '\\'` if needed.

---

### 5) Stored Procedures — still use parameters

Stored procedures can help but are not a silver bullet. Use parameters inside proc calls.

---

# Validation & allowlist (don’t rely solely on it)

- Validate types: integers, dates, booleans — reject or parse before use.
    
- Use allowlists for enums, column names, order by fields (never accept raw field names from user).
    
- Example: if `sortField` comes from client, map it server-side to allowed columns.
    

---

# ORM caveats

- ORMs help, but **native queries** and string-built JPQL are vulnerable if you concatenate strings.
    
- Use Criteria API, Specifications, or parameter binding provided by ORM.
    

---

# Principle of least privilege

- DB user used by app should have minimum required rights.
    
- Avoid `DROP`, `ALTER`, or `GRANT` privileges for app user.
    
- Even if attacker injects, damage is limited.
    

---

# Detection & testing

- Manual tests: inject payloads like `' OR '1'='1' --`, `'; DROP TABLE users; --`, `admin'--`.
    
- Use automated scanners: SQLMap, OWASP ZAP, Burp Suite.
    
- Code review: look for string concatenation in SQL / queries.
    
- Logging & alerts: monitor unusual queries, high number of errors, or schema changes.
    

---

# Remediation checklist (if you find a vuln)

1. Patch code to use parameterized queries.
    
2. Rotate DB credentials if leak suspected.
    
3. Review DB logs for malicious queries.
    
4. Restore from backup if data tampering occurred.
    
5. Harden DB account permissions.
    
6. Add input validation and WAF rules.
    
7. Add regression tests and scanner in CI.
    

---

# Defense-in-depth (extra layers)

- WAF / RASP to block known injection patterns.
    
- Database audit logging.
    
- CSP / app-level protections (not directly SQL-related but part of hygiene).
    
- Periodic pentests and automated scans in CI pipeline.
    

---

# Quick practical checklist for devs

-  No string concatenation for SQL/JPQL/native queries.
    
-  All inputs bound as parameters.
    
-  Validate/allowlist inputs (esp. column names, sort fields).
    
-  Use least-privilege DB user.
    
-  Escape LIKE wildcards when using LIKE.
    
-  Review native queries carefully.
    
-  Add automated SQLi scanning to CI/CD.
    

---

If you want, I can:

- scan a code snippet you paste and point out vulnerabilities, **or**
    
- produce 3 small, runnable examples (vulnerable JDBC, fixed PreparedStatement, fixed Spring Data JPA) you can drop into a test project to see differences.
    

Which one would you prefer?