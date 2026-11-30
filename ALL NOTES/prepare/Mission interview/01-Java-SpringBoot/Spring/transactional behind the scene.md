---
notion_page_id: 3f5db6aa-17a8-8171-bbd3-cc24e6a2d06d
---
Yes, when you apply `@Transactional` over a **class** in Spring, Spring will indeed create a **proxy** of that class to manage transaction boundaries.

---

### ✅ How It Works:

When `@Transactional` is used, **Spring AOP** wraps the target class in a **proxy** that:

- Begins a transaction before method execution.
    
- Commits it if the method completes successfully.
    
- Rolls it back if a runtime exception occurs.
    

---

### 🔍 Types of Proxies:

1. **JDK Dynamic Proxy**
    
    - Used if the class implements **at least one interface**.
        
    - Proxy will implement the same interface.
        
    - Only methods invoked through the **interface** are transactional.
        
2. **CGLIB Proxy**
    
    - Used if the class **doesn’t implement any interfaces** or if proxyTargetClass=true.
        
    - It creates a **subclass** of the target class at runtime.
        

---

### 💡 Example:

```java
@Service
@Transactional
public class OrderService {

    public void placeOrder() {
        // Transaction starts before this
        // and ends after this method completes
    }
}
```

Spring will **not use the original `OrderService`** directly. Instead, it will inject a **proxy**, something like:

```text
OrderService --> Proxy --> placeOrder() (with transactional logic)
```

---

### 🔥 Important Caution:

**Self-invocation won't trigger the proxy.**

```java
@Transactional
public class OrderService {

    public void methodA() {
        methodB();  // ⚠️ Won’t be transactional!
    }

    @Transactional
    public void methodB() {
        // No transaction will be applied here if called from methodA
    }
}
```

Because `methodB()` is called directly from `this`, it bypasses the proxy.

---

Would you like a code example showing proxy behavior using logs or Spring context introspection?