---
notion_page_id: 3f5db6aa-17a8-81a1-a694-fec245172e27
---
Great observation, Nav — let’s clarify this subtle point about **proxy interception** in Spring.

## 🔑 Does the Proxy Intercept Every Method?

- **Yes, every external method call** on a Spring bean goes through the proxy.
    
    - Whether the method is annotated with `@Transactional` or not, the proxy still intercepts the call.
        
    - The proxy checks metadata (annotations, AOP advice, etc.) and decides what to do.
        
- **No, not every method gets transaction logic.**
    
    - If the method has no `@Transactional`, the proxy just forwards the call to the target bean without starting/committing a transaction.
        
    - If the method has `@Transactional`, the proxy wraps the call in transaction handling.
        

## ⚙️ Two Scenarios

### 1. Method Annotated

java

```
@Transactional
public void saveUser(User user) { ... }
```

- External call → proxy intercepts.
    
- Proxy sees `@Transactional` → starts transaction, commits/rolls back.
    

### 2. Method Not Annotated

java

```
public void logUser(User user) { ... }
```

- External call → proxy intercepts.
    
- Proxy sees no `@Transactional` → just delegates to the bean, no transaction started.
    

## 📊 Visual

Code

```
Caller → Proxy → Bean Method
   └─ if @Transactional → transaction logic applied
   └─ if not annotated → plain method call
```

## 🧠 Key Insight

- **Every external call is intercepted.**
    
- **Annotation decides behavior.**
    
- Internal/self‑invocation bypasses proxy → no interception at all.
    

So when you said _“sendBulkEmails is not annotated still how Spring intercepted”_ — the answer is: Spring **always intercepts external calls** because the bean is wrapped in a proxy. But since `sendBulkEmails` had no `@Transactional`, the proxy just forwarded the call without transaction logic.

Would you like me to show a **side‑by‑side diagram of external vs internal calls** so you can visually see why interception happens in one case but not the other?