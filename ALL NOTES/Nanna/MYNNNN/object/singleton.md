---
notion_page_id: 3f5db6aa-17a8-8187-8233-c05f7418ddc0
---
Yes, your current `DbConnection` singleton implementation **is not thread-safe**, which means that **if two threads** access `getInstance()` simultaneously **when `dbConnection` is still null**, **they may both create a new instance**, violating the singleton pattern.

---

### 🔴 Here's a multithreaded scenario that breaks the singleton:

```java
public class TestSingletonThread implements Runnable {

    @Override
    public void run() {
        DbConnection connection = DbConnection.getInstance();
        System.out.println(Thread.currentThread().getName() + ": " + connection.hashCode());
    }

    public static void main(String[] args) {
        Thread thread1 = new Thread(new TestSingletonThread(), "Thread-1");
        Thread thread2 = new Thread(new TestSingletonThread(), "Thread-2");

        thread1.start();
        thread2.start();
    }
}
```

---

### ❗ Output (Possible):

```
Thread-1: 12345678
Thread-2: 87654321
```

Two different hash codes mean **two different `DbConnection` objects were created**, which **should not happen** in a properly implemented singleton.

---

### ✅ How to Fix This (Thread-Safe Singleton)

Use **synchronized** block or **double-checked locking**:

```java
public class DbConnection {

    private static volatile DbConnection dbConnection;
    private String url;

    private DbConnection(String url) {
        this.url = url;
    }

    public static DbConnection getInstance() {
        if (dbConnection == null) {
            synchronized (DbConnection.class) {
                if (dbConnection == null) {
                    dbConnection = new DbConnection("localhost://3306");
                }
            }
        }
        return dbConnection;
    }
}
```

✅ Now, even under multithreaded access, **only one instance will be created**.

Would you like me to show this thread-safe version in action too?