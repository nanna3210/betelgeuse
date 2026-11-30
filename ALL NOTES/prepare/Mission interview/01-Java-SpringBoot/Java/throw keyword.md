---
notion_page_id: 3f5db6aa-17a8-8153-8f89-c1751de7df87
---
Great! Let's dive into the **`throw`** keyword in Java — a core part of exception handling.

---

## ✅ What is the `throw` Keyword?

The `throw` keyword in Java is used to **explicitly throw an exception** from your code.

### 📌 Syntax:

```java
throw new ExceptionType("Error message");
```

> You can throw either a **checked** or **unchecked** exception.

---

## 🔁 `throw` vs `throws`

|Keyword|Purpose|
|---|---|
|`throw`|Actually **throws** an exception|
|`throws`|**Declares** that a method might throw an exception|

---

## 🧪 Example 1: Throwing a Checked Exception

```java
public class ThrowExample {
    public static void main(String[] args) throws IOException {
        throw new IOException("File not found!");
    }
}
```

- ❗ Since `IOException` is a **checked exception**, we must either:
    
    - Catch it with `try-catch`, **or**
        
    - Declare it with `throws` in the method signature
        

---

## 🧪 Example 2: Throwing an Unchecked Exception

```java
public class ThrowRuntime {
    public static void main(String[] args) {
        throw new IllegalArgumentException("Invalid input");
    }
}
```

- `IllegalArgumentException` is a **RuntimeException** → no need to declare or catch it.
    

---

## 🧪 Example 3: Custom Exception with `throw`

```java
class MyException extends Exception {
    public MyException(String message) {
        super(message);
    }
}

public class ThrowCustom {
    public static void main(String[] args) throws MyException {
        throw new MyException("This is a custom exception");
    }
}
```

---

## ⚠️ Rules for Using `throw`:

1. You can **only throw instances of `Throwable`** (or its subclasses like `Exception`, `Error`).
    
2. If throwing a **checked exception**, it must be:
    
    - Caught using `try-catch`, **or**
        
    - Declared using `throws`
        
3. You can only `throw` **one exception at a time**
    

---

## 🧠 Summary:

|Feature|Description|
|---|---|
|Purpose|To **manually throw** an exception|
|Syntax|`throw new ExceptionType("message");`|
|Throws what?|Any object of type `Throwable` or its subclass|
|Works with|Checked and unchecked exceptions|
|Key difference|`throw` is for throwing, `throws` is for declaring in method signature|

---

Let me know if you want to build a small project or function where `throw` is used for input validation or custom exceptions!