---
notion_page_id: 3f5db6aa-17a8-8113-87e3-fa2f6862d62c
---
Since you’ve asked to forget past context and focus on creating a Singleton class in Java, I’ll provide three robust and commonly used approaches to implement the Singleton design pattern. These methods ensure a class has only one instance and provides a global point of access to it, tailored for a real-world, production-ready context with thread-safety and best practices in mind.

### 1. Eager Initialization (Thread-Safe, Simple)
This approach creates the Singleton instance when the class is loaded, suitable for cases where the instance is lightweight and always needed.

```java
public class SingletonEager {
    // Eagerly initialize the instance at class loading time
    private static final SingletonEager INSTANCE = new SingletonEager();

    // Private constructor to prevent instantiation
    private SingletonEager() {
        // Prevent reflection-based instantiation
        if (INSTANCE != null) {
            throw new RuntimeException("Use getInstance() method to get the single instance.");
        }
    }

    // Public method to access the instance
    public static SingletonEager getInstance() {
        return INSTANCE;
    }
}
```

**Pros**:
- Thread-safe by default (JVM ensures class initialization is thread-safe).
- Simple and straightforward.
- No synchronization overhead at runtime.

**Cons**:
- Instance is created even if not used, which may waste resources.
- Not suitable for heavy initialization logic.

**Use Case**: Ideal for lightweight objects or when you know the Singleton will always be used.

---

### 2. Lazy Initialization with Double-Checked Locking (Thread-Safe, Efficient)
This approach creates the instance only when needed, using double-checked locking to ensure thread-safety with minimal synchronization overhead.

```java
public class SingletonLazy {
    // Volatile to ensure visibility of the instance across threads
    private static volatile SingletonLazy INSTANCE;

    // Private constructor to prevent instantiation
    private SingletonLazy() {
        // Prevent reflection-based instantiation
        if (INSTANCE != null) {
            throw new RuntimeException("Use getInstance() method to get the single instance.");
        }
    }

    // Public method to access the instance
    public static SingletonLazy getInstance() {
        if (INSTANCE == null) {
            synchronized (SingletonLazy.class) {
                if (INSTANCE == null) {
                    INSTANCE = new SingletonLazy();
                }
            }
        }
        return INSTANCE;
    }
}
```

**Pros**:
- Lazy initialization saves resources if the instance isn’t needed.
- Thread-safe with efficient synchronization (only during first creation).
- `volatile` ensures proper visibility in multi-threaded environments.

**Cons**:
- Slightly more complex than eager initialization.
- Requires careful handling of `volatile` for Java versions before 5 (though modern Java handles this well).

**Use Case**: Suitable for resource-heavy objects or when the Singleton is not always needed.

---

### 3. Initialization-on-Demand Holder Idiom (Thread-Safe, Elegant)
This approach uses a static inner class to lazily initialize the Singleton, leveraging JVM’s class loading mechanism for thread-safety.

```java
public class SingletonHolder {
    // Private constructor to prevent instantiation
    private SingletonHolder() {
        // Prevent reflection-based instantiation
        if (Holder.INSTANCE != null) {
            throw new RuntimeException("Use getInstance() method to get the single instance.");
        }
    }

    // Static inner class for lazy initialization
    private static class Holder {
        private static final SingletonHolder INSTANCE = new SingletonHolder();
    }

    // Public method to access the instance
    public static SingletonHolder getInstance() {
        return Holder.INSTANCE;
    }
}
```

**Pros**:
- Lazy initialization without explicit synchronization.
- Thread-safe by leveraging JVM’s class loading (Holder class is loaded only when `getInstance()` is called).
- Clean and elegant implementation.
- Immune to reflection attacks if properly secured.

**Cons**:
- Slightly less intuitive for developers unfamiliar with the idiom.
- Cannot pass parameters to the constructor (unless modified).

**Use Case**: Best for scenarios requiring lazy initialization with guaranteed thread-safety and minimal code complexity.

---

### Additional Notes
- **Reflection Protection**: All three implementations include a check in the constructor to prevent instantiation via reflection.
- **Serialization**: If the Singleton needs to be serializable, implement `Serializable` and add a `readResolve()` method:
  ```java
  private Object readResolve() {
      return getInstance();
  }
  ```
- **Enum Singleton**: An alternative approach is using an `enum`, which is inherently thread-safe and serialization-safe but less flexible for complex logic:
  ```java
  public enum SingletonEnum {
      INSTANCE;
  }
  ```
  However, I didn’t include it as one of the three main approaches since it’s less commonly used for complex Singletons in real-world applications.

**Testing the Singleton**:
You can test any of these implementations in a Spring Boot application or standalone Java program. Here’s a quick test:

```java
public class SingletonTest {
    public static void main(String[] args) {
        // Test with multiple threads
        Runnable task = () -> {
            SingletonHolder instance = SingletonHolder.getInstance();
            System.out.println(Thread.currentThread().getName() + ": " + instance.hashCode());
        };

        Thread t1 = new Thread(task, "Thread-1");
        Thread t2 = new Thread(task, "Thread-2");
        t1.start();
        t2.start();
    }
}
```

This will confirm that all threads return the same instance (same hash code).

If you need integration with Spring Boot (e.g., as a `@Bean`) or additional features like dependency injection into the Singleton, let me know, and I can provide a tailored example!

Yes — **you _can_ serialize a Singleton object**, but **doing it naively will break the Singleton pattern**.

Let’s unpack that clearly 👇

---

## 🚨 The Problem

When you serialize and then deserialize a Singleton:

- Serialization → writes object state to a file/stream
    
- Deserialization → **creates a _new object_** in memory
    

That means ❌ you now have **two instances**, which violates Singleton.

---

## 🔥 Example (Broken Singleton)

```java
class Singleton implements Serializable {
    private static final Singleton INSTANCE = new Singleton();

    private Singleton() {}

    public static Singleton getInstance() {
        return INSTANCE;
    }
}
```

### What happens:

```java
Singleton s1 = Singleton.getInstance();

// serialize s1

Singleton s2 = deserialize();

// ❌ Different objects
System.out.println(s1 == s2); // false
```

---

## ✅ Solution: Use `readResolve()`

To preserve Singleton during deserialization, override:

```java
protected Object readResolve() {
    return INSTANCE;
}
```

---

## 💡 Correct Singleton with Serialization

```java
import java.io.Serializable;

class Singleton implements Serializable {

    private static final Singleton INSTANCE = new Singleton();

    private Singleton() {}

    public static Singleton getInstance() {
        return INSTANCE;
    }

    protected Object readResolve() {
        return INSTANCE;
    }
}
```

---

## 🧠 Why `readResolve()` Works

- During deserialization, JVM creates a new object ❗
    
- But before returning it → `readResolve()` is called
    
- You **replace the new object with the existing INSTANCE**
    

👉 So effectively:

```java
deserializedObject = INSTANCE;
```

---

## 🧪 Final Result

```java
System.out.println(s1 == s2); // true ✅
```

---

## ⚠️ Important Edge Cases

Even with serialization fixed, Singleton can still break via:

|Issue|Fix|
|---|---|
|Reflection|Throw exception in constructor|
|Cloning|Override `clone()`|
|Serialization|`readResolve()`|

---

## 💥 Best Practice (Interview Killer Answer)

Use **Enum Singleton** 👇

```java
enum Singleton {
    INSTANCE;
}
```

### Why?

- Serialization-safe ✅
    
- Reflection-safe ✅
    
- Thread-safe ✅
    
- Simple ✅
    

---

## 🎯 Interview Answer (Short & Sharp)

> Yes, a Singleton can be serialized, but deserialization creates a new instance, breaking the Singleton. To fix this, we override `readResolve()` to return the same instance. The best approach is using an enum Singleton, which is inherently safe.

---

If you want, I can show you:

- 🔍 how reflection breaks Singleton
    
- 🧪 full serialization + deserialization demo code
    
- ⚔️ compare Enum vs Classic Singleton in detail