---
notion_page_id: 3f5db6aa-17a8-8111-9155-c4d88de20d1a
---
When Spring sees `@Transactional`, it applies **transactional behavior** using **AOP advice**, specifically a **`MethodInterceptor`** that wraps the method execution in a transaction. Here's what happens in detail:

---

### ✅ What Kind of Advice Is Used?

Spring uses an **Around advice** when it processes `@Transactional`.

|Annotation|Type of Advice Applied|Mechanism|
|---|---|---|
|`@Transactional`|**Around advice**|Implemented via AOP (`TransactionInterceptor`)|

---

### 🔄 What the Advice Does (Execution Flow)

The advice around your method works like this:

1. **Before method execution**:
    
    - Checks for existing transaction.
        
    - If none, starts a **new transaction** (based on the propagation level).
        
    - Binds the transaction to the current thread (via `TransactionSynchronizationManager`).
        
2. **Execute the actual method**.
    
3. **After method execution**:
    
    - If successful: commits the transaction.
        
    - If an exception is thrown:
        
        - If it matches rollback rules (by default: `RuntimeException` or `Error`), it **rolls back**.
            
        - Otherwise, it **commits**.
            

---

### 🔧 Internals (Simplified)

The advice is provided by this Spring class:

```java
org.springframework.transaction.interceptor.TransactionInterceptor
```

This interceptor implements `MethodInterceptor` from Spring AOP and acts like this:

```java
public Object invoke(MethodInvocation invocation) throws Throwable {
    TransactionInfo txInfo = createTransactionIfNecessary(...);
    try {
        Object result = invocation.proceed();  // your method runs here
        commitTransactionAfterReturning(txInfo);
        return result;
    } catch (Throwable ex) {
        rollbackOnException(txInfo, ex);
        throw ex;
    } finally {
        cleanupTransactionInfo(txInfo);
    }
}
```

---

### 📌 Summary:

- `@Transactional` applies **around advice** using `TransactionInterceptor`.
    
- It wraps method calls to manage **transaction begin/commit/rollback**.
    
- Spring uses AOP proxying to intercept the method call and handle transactional behavior transparently.
    

---

Would you like to see how to simulate this advice behavior manually using custom AOP for learning purposes?