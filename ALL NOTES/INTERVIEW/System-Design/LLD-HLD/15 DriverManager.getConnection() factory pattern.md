---
notion_page_id: 3f5db6aa-17a8-81f8-a614-cdba69481572
---

Exactly 👍

`DriverManager.getConnection()` is a **classic example of the Factory Method pattern** in Java.

### Why?

Because:

- You (the client) just pass **input data** like the database URL, username, password.
    
- The factory (`DriverManager`) decides which **specific Connection object** to create (MySQL, Oracle, PostgreSQL, etc.), based on that data.
    
- You don’t have to write `new MySQLConnection()` or `new OracleConnection()`.
    
- The creation logic is centralized in the factory, and you only get back a `Connection` interface type.
    

---

### General Rule

👉 Yes, the **Factory pattern** creates objects **based on the data you pass** (parameters/config) without exposing the object creation details to the client.

So your example is spot on ✅

Would you like me to also show you a **mini implementation** of `DriverManager.getConnection()`–style factory with multiple database connections?