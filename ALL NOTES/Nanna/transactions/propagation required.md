---
notion_page_id: 3f5db6aa-17a8-812b-847c-db64858ceeaf
---
Perfect, Nav — let’s start with **one real‑world scenario at a time** and demonstrate how different propagation types behave. We’ll go step by step so you can see how transactions are propagated, committed, or rolled back.

---

## 📊 Scenario: Money Transfer with Audit Logging

Imagine you have two services:

- **AccountService** → handles money transfer between accounts.
- **AuditService** → logs every transfer into an audit table.

### Tables

**account**

|id|name|balance|
|---|---|---|
|1|Nav|5000|
|2|Sai|3000|

**audit_log**

|id|message|
|---|---|
|1|Transfer started|
|2|Transfer completed|

---

## 🧩 Case 1: Propagation = REQUIRED (default)

### Code

```java
@Service
public class AccountService {
    @Autowired
    private AuditService auditService;

    @Transactional // REQUIRED
    public void transfer(Long fromId, Long toId, double amount) {
        auditService.log("Transfer started"); // REQUIRED → joins parent TX

        Account from = repo.findById(fromId).get();
        Account to = repo.findById(toId).get();

        from.setBalance(from.getBalance() - amount);
        to.setBalance(to.getBalance() + amount);

        repo.save(from);
        repo.save(to);

        if (amount > 10000) {
            throw new RuntimeException("Limit exceeded"); // rollback parent TX
        }

        auditService.log("Transfer completed"); // REQUIRED → joins parent TX
    }
}

@Service
public class AuditService {
    @Transactional // REQUIRED
    public void log(String message) {
        auditRepo.save(new AuditLog(message));
    }
}
```

---

### Flow Diagram

```mermaid
sequenceDiagram
    participant Client
    participant AccountService
    participant AuditService
    participant DB

    Client->>AccountService: transfer()
    AccountService->>DB: Begin TX
    AccountService->>AuditService: log("Transfer started")
    AuditService->>DB: Joins parent TX
    AccountService->>DB: Update balances
    AccountService->>AuditService: log("Transfer completed")
    AuditService->>DB: Joins parent TX
    AccountService-->>Client: RuntimeException thrown
    DB->>DB: Rollback entire TX (accounts + audit logs)
```

---

### Behavior

- Both **AccountService** and **AuditService** share the same transaction.
- If parent fails → **everything rolls back** (balances + audit logs).
- ✅ Ensures consistency, but audit logs are lost if rollback happens.

---

## ✅ Summary for REQUIRED

- **Propagation**: Child joins parent transaction.
- **Rollback**: If parent fails, child’s work also rolls back.
- **Use Case**: When you want all operations to succeed or fail together.

---

Would you like me to now demonstrate the **REQUIRES_NEW scenario** (where audit logs are committed independently even if the parent transaction rolls back), using the same money transfer example?