---
notion_page_id: 3f5db6aa-17a8-812c-8697-e216c590a2cd
---
In **Java enums**, you **cannot** have multiple constructors where _some constants use one constructor and others use another_. All enum constants must **match one constructor signature** — Java does **not support overloading constructors for enum constants** like with regular classes.

---

### 🚫 **This is NOT allowed**:

```java
public enum Status {
    SUCCESS("Done"),
    FAILURE; // ❌ Compilation Error: no constructor Status()

    private final String message;

    Status(String message) {
        this.message = message;
    }
}
```

**Why?**  
Because all enum constants must **explicitly** match a declared constructor — and here, `FAILURE` doesn't supply the required `String`.

---

### ✅ **What you CAN do**:

You can simulate "constructor overloading" using **default values** or **nullable fields**.

---

### ✅ Example: Simulate multiple constructors using default value

```java
public enum Status {
    SUCCESS("Completed successfully"),
    FAILURE("An error occurred"),
    PENDING; // uses default message

    private final String message;

    // One constructor
    Status(String message) {
        this.message = message;
    }

    // Use default message when no value passed
    Status() {
        this("No message provided");
    }

    public String getMessage() {
        return message;
    }
}
```

✅ Output:

```java
System.out.println(Status.SUCCESS.getMessage()); // Completed successfully
System.out.println(Status.PENDING.getMessage()); // No message provided
```

---

### 🔑 Summary

|Question|Answer|
|---|---|
|Can enums have overloaded constructors?|❌ No, not like regular classes|
|Can enums simulate overloading?|✅ Yes, using default constructors|
|Do all enum constants have to call the same constructor?|✅ Yes|

---

Would you like an enum that chooses logic based on whether a field was passed or not? I can give you that pattern too.