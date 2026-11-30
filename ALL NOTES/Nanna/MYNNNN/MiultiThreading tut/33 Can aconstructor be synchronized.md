---
notion_page_id: 3f5db6aa-17a8-81bc-bc42-c1c6c5a5cdda
---
No — in Java, **a constructor cannot be declared `synchronized`**.

Here’s why:

### 1️⃣ **Object Lock Availability**

- Synchronization in Java works by acquiring a **monitor lock** (intrinsic lock) of an object.
    
- **When you are inside a constructor, the object has not yet been fully constructed**, so there’s no fully initialized instance to lock on.
    
- Without an existing object, Java can’t use the instance’s monitor for synchronization.
    

---

### 2️⃣ **What the JVM Allows**

If you try to do this:

```java
public class MyClass {
    public synchronized MyClass() {  // ❌ Compilation error
        System.out.println("Hello");
    }
}
```

You’ll get a compile-time error:

```
modifier synchronized not allowed here
```

---

### 3️⃣ **How to Protect Construction Logic**

If you really need to make sure that object creation is thread-safe:

- Synchronize **on a shared static lock** in a factory method.
    
- Or make the **factory method itself synchronized**.
    

Example:

```java
public class MyClass {
    private static final Object lock = new Object();

    private MyClass() {
        System.out.println("Hello");
    }

    public static MyClass createInstance() {
        synchronized (lock) {
            return new MyClass();
        }
    }
}
```

Here, multiple threads calling `createInstance()` will not create instances at the same time because the lock ensures **construction happens in a controlled way**.

---

If you want, I can **draw you a diagram showing why the monitor lock isn’t available yet during a constructor call**.  
It’ll make the reason 100% clear visually.