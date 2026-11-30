---
notion_page_id: 3f5db6aa-17a8-815f-9c67-c68df42ff7ea
---

Great question!

Yes, `TransactionTemplate` is part of **programmatic transaction management** in Spring. Instead of using `@Transactional` (declarative), you use `TransactionTemplate` to **manually control transactions** in code.

---

### ✅ When to use `TransactionTemplate`

- You need **fine-grained control** over transaction boundaries.
    
- You want to **handle rollback manually** based on logic.
    
- You're mixing transactional and non-transactional logic in the same method.
    
- You want to **avoid AOP proxying issues** (like with self-invocation).
    

---

## ✅ How to Configure and Use `TransactionTemplate`

### 🔧 Step 1: Define a `TransactionTemplate` Bean

```java
@Configuration
public class TxTemplateConfig {

    @Bean
    public TransactionTemplate transactionTemplate(PlatformTransactionManager txManager) {
        return new TransactionTemplate(txManager);
    }
}
```

---

### 🧠 Behind the scenes:

- `TransactionTemplate` uses the provided `PlatformTransactionManager` (like `DataSourceTransactionManager` or `JpaTransactionManager`) to begin, commit, and roll back transactions.
    

---

### 🛠️ Step 2: Use it in Your Service

```java
@Service
public class PaymentService {

    private final TransactionTemplate transactionTemplate;

    @Autowired
    public PaymentService(TransactionTemplate transactionTemplate) {
        this.transactionTemplate = transactionTemplate;
    }

    public void makePayment() {
        transactionTemplate.execute(status -> {
            // Perform transactional operations here
            System.out.println("Transaction started...");

            // If something goes wrong
            if (someConditionFails()) {
                status.setRollbackOnly(); // manual rollback
            }

            System.out.println("Transaction finished.");
            return null;
        });
    }

    private boolean someConditionFails() {
        return false; // or some check
    }
}
```

---

### ✅ Advantages of `TransactionTemplate`

|Feature|Benefit|
|---|---|
|Fine-grained rollback|`status.setRollbackOnly()` gives you full control.|
|No AOP required|Works without proxying (no `@Transactional`).|
|Programmatic|Easier to conditionally apply transactions.|
|Nesting logic|You can combine transactional and non-transactional code easily.|

---

### ❗ When **NOT** to use `TransactionTemplate`

If all your transactional methods are simple and managed declaratively (`@Transactional`), then `TransactionTemplate` may be **overkill**.

---

Would you like a working Spring Boot project example using this?