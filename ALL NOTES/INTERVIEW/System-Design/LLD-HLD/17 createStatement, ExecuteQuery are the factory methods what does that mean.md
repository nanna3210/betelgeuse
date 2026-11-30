---
notion_page_id: 3f5db6aa-17a8-8138-a58f-fbd5af00e36a
---
Good question 👍 Let’s break it down.

### 🔹 What is a **Factory Method** in general?

- A **factory method** is a method that **creates and returns objects**, but it decides **which specific class/object to return** depending on input, configuration, or internal logic.
    
- The caller doesn’t use `new` directly → it just asks the factory method, and the factory method gives the right object.
    

---

### 🔹 Now in JDBC

In JDBC, you never do:

```java
new Statement();
```

or

```java
new ResultSet();
```

Instead, you call methods like:

```java
Connection con = DriverManager.getConnection(...);  // Factory Method
Statement stmt = con.createStatement();             // Factory Method
ResultSet rs = stmt.executeQuery("SELECT * FROM users"); // Factory Method
```

---

### 🔹 Why these are Factory Methods?

- **`DriverManager.getConnection(url, user, pwd)`**  
    Based on the URL (`jdbc:mysql://...` or `jdbc:oracle:...`), it returns a `Connection` object of **MySQL driver** or **Oracle driver** implementation.  
    → Caller just says _“give me a Connection”_, not _“new MySQLConnection()”_.
    
- **`Connection.createStatement()`**  
    Returns a `Statement` object, but the actual class depends on the DB vendor (MySQL, Oracle, Postgres…).  
    → Caller only knows the interface `Statement`, not the actual implementation.
    
- **`Statement.executeQuery(sql)`**  
    Returns a `ResultSet` object, but again, the concrete class depends on the database.  
    → You don’t care if it’s `MySQLResultSet`, `OracleResultSet`, etc.
    

---

### 🔹 Why is this useful?

1. **Database Independence** → You write code using standard JDBC interfaces, but the factory methods return DB-specific implementations. Your code runs for MySQL, Oracle, PostgreSQL… without changes.
    
2. **Encapsulation** → Hides the complex object creation process.
    
3. **Flexibility** → Easily swap underlying implementation (just change the JDBC driver).
    

---

✅ **Simple definition (for JDBC case):**  
Factory methods in JDBC are methods like `getConnection()`, `createStatement()`, `executeQuery()`, which **create and return objects of DB-specific classes (MySQL, Oracle, etc.) but expose them as standard JDBC interfaces** so that the developer’s code stays portable.

---

👉 Do you want me to show you a **mini demo** where `DriverManager.getConnection()` chooses MySQL or Oracle driver behind the scenes (like simulating factory behavior with simple classes)?