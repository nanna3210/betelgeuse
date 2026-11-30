---
notion_page_id: 3f5db6aa-17a8-819e-a17d-d664160c0d57
---
Excellent follow-up! No, the **superclass `Exception`** (which inherits from `Throwable`) does **not** have only a single-parameter constructor.

Java's `Exception` class actually has **multiple overloaded constructors**, allowing you to pass:

- no argument
    
- a message
    
- a cause (another throwable)
    
- both message and cause
    

---

## ✅ Constructors Available in `java.lang.Exception`

|Constructor Signature|Description|
|---|---|
|`Exception()`|No-arg constructor (creates an exception with no message)|
|`Exception(String message)`|With a custom error message|
|`Exception(Throwable cause)`|With a cause (another exception)|
|`Exception(String message, Throwable cause)`|With both message and cause|
|`Exception(String message, Throwable cause, boolean enableSuppression, boolean writableStackTrace)`|Advanced control over suppression and stack trace|

---

### 🔹 Example Usages

```java
// Only message
Exception e1 = new Exception("Something went wrong");

// Only cause (wrapping another exception)
Exception e2 = new Exception(new NullPointerException());

// Message + cause
Exception e3 = new Exception("Database error", new SQLException());

// Full control (rarely used)
Exception e4 = new Exception("Crash", new RuntimeException("Root cause"), true, false);
```

---

### ✅ You can call any of these from your custom exception via `super(...)`

```java
class MyException extends Exception {
    public MyException(String message) {
        super(message); // calls Exception(String)
    }

    public MyException(Throwable cause) {
        super(cause); // calls Exception(Throwable)
    }

    public MyException(String message, Throwable cause) {
        super(message, cause); // calls Exception(String, Throwable)
    }
}
```

---

### 🧠 Summary

> No, the superclass `Exception` does **not** only have a single-parameter constructor.  
> It provides multiple overloaded constructors so you can create exceptions with detailed context — like message and cause.

Let me know if you want to create a full custom exception class with all constructors!