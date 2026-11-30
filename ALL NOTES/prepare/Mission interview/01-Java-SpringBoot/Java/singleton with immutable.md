---
notion_page_id: 3f5db6aa-17a8-814b-8279-de9459015027
---
You're on the right track! Let's break it down clearly and give examples to confidently answer this interview question:

---

## ✅ **Q: How do you make a class immutable in Java?**

### 🔑 The core principles are:

1. Make the class `final` so it can’t be extended.
    
2. Make all fields `private` and `final`.
    
3. Don’t provide setters.
    
4. Initialize all fields through constructor.
    
5. Ensure mutable objects are deeply copied (defensive copy).
    
6. Optional: Use an `enum` (which is inherently immutable).
    

---

## ✅ **1. Immutable Class using `final` and `private constructor`**

```java
public final class Person {
    private final String name;
    private final int age;

    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }

    // Only getters, no setters
    public String getName() {
        return name;
    }

    public int getAge() {
        return age;
    }

    // No setters or mutators — immutable
}
```

### ✅ Why this is immutable:

- Fields are `private final`
    
- No way to modify after creation
    
- Class is `final` so can't be subclassed and altered
    

---

## ✅ **2. Immutable Class using an `enum` (Singleton-like)**

Enums in Java are implicitly:

- `final`
    
- Singleton-like
    
- Thread-safe
    
- Can't be subclassed
    
- Immutable by design
    

### Example:

```java
public enum Config {
    INSTANCE;

    private final String appName = "SuperApp";
    private final int maxUsers = 100;

    public String getAppName() {
        return appName;
    }

    public int getMaxUsers() {
        return maxUsers;
    }
}
```

### Usage:

```java
String name = Config.INSTANCE.getAppName();
```

This is **immutable**, **thread-safe**, and commonly used in **Singleton patterns**.

---

## ✅ Summary to Answer in Interview:

> "To make a class immutable in Java, I would:
> 
> - Declare the class `final`
>     
> - Make all fields `private final`
>     
> - Provide only getters, no setters
>     
> - Initialize values through constructor
>     
> 
> Alternatively, if the use case is Singleton or limited values, I’d use an `enum`, which is inherently immutable and ensures thread safety."

---

Let me know if you want an example with a mutable field (like `Date`) made immutable using defensive copy.