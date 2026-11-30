---
notion_page_id: 3f5db6aa-17a8-81f0-9a78-d6b0e3e16eb5
---
Perfect 👍 Let’s wrap **Dirty Read** into a **full package**:

- ✅ **MySQL SQL example**
    
- ✅ **Spring Boot code**
    
- ✅ **Sequence diagram**
    

---

# 🔴 Dirty Read Problem

---

## 🗄️ MySQL Example

```sql
-- Transaction A
START TRANSACTION;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
-- Not committed yet (still open)

-- Transaction B (in another session)
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
START TRANSACTION;
SELECT balance FROM accounts WHERE id = 1;
-- Sees reduced balance (Dirty Read)

-- Transaction A decides to rollback
ROLLBACK;

-- Transaction B read a value that never actually existed
```

👉 At **READ UNCOMMITTED**, Transaction B sees uncommitted data.

---

## 🏗️ Spring Boot Example

### Entity

```java
@Entity
@Table(name = "accounts")
public class Account {
    @Id
    private Long id;

    private Double balance;

    // getters and setters
}
```

### Repository

```java
public interface AccountRepository extends JpaRepository<Account, Long> {
}
```

### Transaction A (Writer)

```java
@Service
public class TransactionAService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional(isolation = Isolation.READ_UNCOMMITTED) // allows dirty reads
    public void deductBalance(Long accountId, double amount) {
        Account acc = accountRepository.findById(accountId).orElseThrow();
        acc.setBalance(acc.getBalance() - amount);
        accountRepository.save(acc);

        // simulate long transaction
        try {
            Thread.sleep(10000);
        } catch (InterruptedException e) {
            e.printStackTrace();
        }

        // force rollback
        throw new RuntimeException("Rollback this transaction");
    }
}
```

### Transaction B (Reader)

```java
@Service
public class TransactionBService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional(isolation = Isolation.READ_UNCOMMITTED) // can see dirty reads
    public double readBalance(Long accountId) {
        Account acc = accountRepository.findById(accountId).orElseThrow();
        return acc.getBalance();
    }
}
```

### Controller

```java
@RestController
@RequestMapping("/accounts")
public class AccountController {

    @Autowired
    private TransactionAService transactionAService;

    @Autowired
    private TransactionBService transactionBService;

    @PostMapping("/deduct/{id}/{amount}")
    public String deduct(@PathVariable Long id, @PathVariable double amount) {
        transactionAService.deductBalance(id, amount);
        return "Deduction attempted";
    }

    @GetMapping("/read/{id}")
    public double read(@PathVariable Long id) {
        return transactionBService.readBalance(id);
    }
}
```

---

## 🖼️ Sequence Diagram (Dirty Read)

```mermaid
sequenceDiagram
    autonumber
    participant A as Transaction A (Writer)
    participant DB as Database
    participant B as Transaction B (Reader)

    Note over A,DB: T0 - Transaction A starts
    A->>DB: BEGIN TRANSACTION

    Note over A,DB: T1 - Update applied (uncommitted)
    A->>DB: UPDATE accounts SET balance = balance - 100

    Note over B,DB: T2 - Transaction B starts (before A commits)
    B->>DB: SELECT balance (READ UNCOMMITTED)
    DB-->>B: Returns balance -100 (Dirty Read)

    Note over A,DB: T3 - Transaction A rolls back
    A->>DB: ROLLBACK

    Note over B,DB: T4 - B has already read invalid data

```

---

👉 This shows clearly how **Dirty Read** happens across **MySQL** and **Spring Boot**.

⚡ Would you like me to now prepare the **Non-Repeatable Read** case in the same way (MySQL + Spring Boot + diagram)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

