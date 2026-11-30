---
notion_page_id: 3f5db6aa-17a8-818e-90ea-e3eebe3d8651
---
Exactly 👍 You caught the core reason why **Factory Pattern** exists.

👉 The **problem** is:

- You have **multiple classes** (e.g., `MySQLConnection`, `OracleConnection`, `PostgresConnection`).
    
- They all share a **common interface or superclass** (`Connection`).
    
- At **compile-time**, you don’t know _which exact class_ you’ll need.
    
- At **runtime**, you must decide based on some input (URL, config, user choice, etc.).
    

If you write `new MySQLConnection()` or `new OracleConnection()` directly everywhere, your code gets **tightly coupled** to concrete classes.  
That means:

- Adding a new DB requires changing code everywhere.
    
- Violates **OCP (Open/Closed Principle)** → not extensible.
    

---

👉 The **solution (Factory Pattern)**:

- Create a **Factory Class** (e.g., `ConnectionFactory`).
    
- Factory checks input (like URL or type) and **decides which subclass to instantiate**.
    
- Caller only depends on the **common interface/superclass** (`Connection`).
    

---

📌 **Simple Example**

```java
// Common interface
interface Connection {
    void connect();
}

// Concrete implementations
class MySQLConnection implements Connection {
    public void connect() {
        System.out.println("Connecting to MySQL...");
    }
}

class OracleConnection implements Connection {
    public void connect() {
        System.out.println("Connecting to Oracle...");
    }
}

// Factory
class ConnectionFactory {
    public static Connection getConnection(String dbType) {
        if (dbType.equalsIgnoreCase("mysql")) {
            return new MySQLConnection();
        } else if (dbType.equalsIgnoreCase("oracle")) {
            return new OracleConnection();
        }
        throw new IllegalArgumentException("Unknown DB type");
    }
}

// Client
public class FactoryPatternDemo {
    public static void main(String[] args) {
        Connection conn1 = ConnectionFactory.getConnection("mysql");
        conn1.connect();

        Connection conn2 = ConnectionFactory.getConnection("oracle");
        conn2.connect();
    }
}
```

---

📌 **So in JDBC**:

- `DriverManager.getConnection(url)` → internally checks the URL and delegates to the right driver (`MySQLDriver`, `OracleDriver`, etc.).
    
- The returned object is always of type `Connection` (common interface).
    
- That’s why it’s a **Factory Method**.
    

---

✅ To summarize in **1 line definition**:  
Factory Pattern solves the **problem of creating objects of multiple subclasses that share a common interface/superclass**, by centralizing the creation logic in a single place, instead of scattering `new` calls everywhere.

---

Do you want me to also explain the difference between **Factory Method** and **Abstract Factory** in this JDBC context?