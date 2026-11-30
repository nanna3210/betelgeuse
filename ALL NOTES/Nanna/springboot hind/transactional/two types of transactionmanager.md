---
notion_page_id: 3f5db6aa-17a8-81c5-aa3b-ff74755cca60
---
Here’s a clear comparison of **Declarative** and **Programmatic** transaction management in Spring, along with code examples for each:

---

## ✅ 1. Declarative Transaction Management (Preferred)

**Uses `@Transactional` annotation**  
Spring handles the transaction boundaries automatically via AOP.

### 🔧 Setup:

Just annotate your service class or methods with `@Transactional`.

### 💡 Example:

```java
@Service
public class BankService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional
    public void transfer(String fromAccount, String toAccount, double amount) {
        accountRepository.debit(fromAccount, amount);
        accountRepository.credit(toAccount, amount);
    }
}
```

- **Behind the scenes**, Spring creates a proxy and wraps method execution with transaction start, commit, or rollback based on exceptions.
    
- Requires a `PlatformTransactionManager` bean (like `JpaTransactionManager` or `DataSourceTransactionManager`).
    

---

## ✅ 2. Programmatic Transaction Management

**You explicitly manage the transaction using `TransactionTemplate` or `PlatformTransactionManager`.**

---

### 2A. Using `TransactionTemplate`

```java
@Service
public class BankService {

    private final TransactionTemplate transactionTemplate;
    private final AccountRepository accountRepository;

    @Autowired
    public BankService(PlatformTransactionManager transactionManager, AccountRepository accountRepository) {
        this.transactionTemplate = new TransactionTemplate(transactionManager);
        this.accountRepository = accountRepository;
    }

    public void transfer(String fromAccount, String toAccount, double amount) {
        transactionTemplate.execute(status -> {
            accountRepository.debit(fromAccount, amount);
            accountRepository.credit(toAccount, amount);
            return null;
        });
    }
}
```

---

### 2B. Using `PlatformTransactionManager` directly (more verbose)

```java
@Service
public class BankService {

    @Autowired
    private PlatformTransactionManager transactionManager;

    @Autowired
    private AccountRepository accountRepository;

    public void transfer(String fromAccount, String toAccount, double amount) {
        DefaultTransactionDefinition def = new DefaultTransactionDefinition();
        TransactionStatus status = transactionManager.getTransaction(def);
        try {
            accountRepository.debit(fromAccount, amount);
            accountRepository.credit(toAccount, amount);
            transactionManager.commit(status);
        } catch (Exception e) {
            transactionManager.rollback(status);
            throw e;
        }
    }
}
```

---

## 🆚 Summary

|Feature|Declarative (`@Transactional`)|Programmatic (`TransactionTemplate`)|
|---|---|---|
|Simplicity|✅ Easy to use|❌ Verbose|
|Fine-grained control|❌ Less control|✅ Full control over commit/rollback|
|AOP Required|✅ Yes|❌ No|
|Recommended For|✅ Most use cases|Edge cases (e.g., nested tx, dynamic logic)|

---

Would you like an example of nested transactions or exception handling differences between the two approaches?