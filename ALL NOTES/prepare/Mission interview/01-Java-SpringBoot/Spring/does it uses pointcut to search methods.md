---
notion_page_id: 3f5db6aa-17a8-81f4-b8d2-f6f8207ff992
---
Yes, `@Transactional` **does use pointcuts internally**, as part of Spring AOP, to apply transaction management to appropriate methods.

---

### ✅ How it works under the hood:

1. **Spring AOP (Aspect-Oriented Programming)** is used to intercept method calls and apply cross-cutting concerns like transactions.
    
2. The `@Transactional` annotation triggers Spring to:
    
    - Create a **proxy** (JDK dynamic proxy or CGLIB subclass) around the target bean.
        
    - Apply a **pointcut** that matches all public methods annotated with `@Transactional` (or all methods of a class annotated with it).
        
3. A **transaction advice (around advice)** is then weaved into the proxy method call, which:
    
    - Opens a transaction before the method starts.
        
    - Commits the transaction if the method completes normally.
        
    - Rolls back the transaction on exceptions.
        

---

### 🔍 Internal Pointcut

Spring uses something like this internally:

```java
execution(@(@org.springframework.transaction.annotation.Transactional *) * *(..))
```

Or practically:

```java
execution(@Transactional * *(..))
```

Which means: _"Any method annotated with `@Transactional`, no matter the return type or arguments."_

---

### 📌 Example

```java
@Service
@Transactional
public class UserService {
    public void createUser(User user) {
        // transaction begins before this method runs
        // and commits or rolls back based on outcome
    }
}
```

Spring uses a **pointcut** to match `createUser()` and wraps it with **transactional advice**.

---

### 🧠 Summary

- ✅ Yes, `@Transactional` uses **pointcuts** internally.
    
- ✅ Spring defines **advice** for transaction handling.
    
- ✅ AOP proxy wraps your bean and intercepts method calls to apply transactional behavior.
    

Let me know if you want to see the proxy class behind the scenes or how to inspect it in a running Spring app.