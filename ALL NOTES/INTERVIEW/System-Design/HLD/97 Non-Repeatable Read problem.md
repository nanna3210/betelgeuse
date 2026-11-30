---
notion_page_id: 3f5db6aa-17a8-81da-849c-ff7727f6b719
---
Perfect 🔥 Let’s now tackle **Non-Repeatable Read** with the **same full package**:

- ✅ MySQL code
    
- ✅ Spring Boot code
    
- ✅ Timeline diagram
    

---

# 🟠 Non-Repeatable Read

---

## 📖 Definition

A **Non-Repeatable Read** happens when **the same transaction reads the same row twice, but gets different results** because another transaction modified and committed the row in between.

---

## 🗄️ MySQL Example

```sql
-- Transaction A (Reader)
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;

-- T1: Transaction A reads
SELECT balance FROM accounts WHERE id = 1;  -- returns 1000

-- Transaction B (Writer) in parallel
START TRANSACTION;
UPDATE accounts SET balance = balance - 200 WHERE id = 1;
COMMIT; -- committed change

-- T2: Transaction A reads again (same query)
SELECT balance FROM accounts WHERE id = 1;  -- now returns 800

-- Same transaction, but different results = Non-Repeatable Read
COMMIT;
```

👉 At **READ COMMITTED**, Transaction A sees the latest committed value (not the one it read before).

---

## 🏗️ Spring Boot Example

### Transaction A (Reader – experiences non-repeatable read)

```java
@Service
public class TransactionAService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional(isolation = Isolation.READ_COMMITTED) // allows non-repeatable read
    public void readTwice(Long accountId) {
        Account acc1 = accountRepository.findById(accountId).orElseThrow();
        System.out.println("First read balance: " + acc1.getBalance());

        try {
            Thread.sleep(10000); // Wait so Transaction B can update
        } catch (InterruptedException e) {
            e.printStackTrace();
        }

        Account acc2 = accountRepository.findById(accountId).orElseThrow();
        System.out.println("Second read balance: " + acc2.getBalance());
    }
}
```

---

### Transaction B (Writer – updates balance)

```java
@Service
public class TransactionBService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional
    public void updateBalance(Long accountId, double amount) {
        Account acc = accountRepository.findById(accountId).orElseThrow();
        acc.setBalance(acc.getBalance() + amount);
        accountRepository.save(acc);
    }
}
```

---

### Controller

```java
@RestController
@RequestMapping("/accounts")
public class AccountController {

    @Autowired
    private TransactionAService transactionAService;

    @Autowired
    private TransactionBService transactionBService;

    @GetMapping("/readTwice/{id}")
    public void readTwice(@PathVariable Long id) {
        transactionAService.readTwice(id);
    }

    @PostMapping("/update/{id}/{amount}")
    public String update(@PathVariable Long id, @PathVariable double amount) {
        transactionBService.updateBalance(id, amount);
        return "Updated balance by " + amount;
    }
}
```

---

## 🖼️ Sequence Diagram with Timeline

```mermaid
sequenceDiagram
    autonumber
    participant A as Transaction A (Reader)
    participant DB as Database
    participant B as Transaction B (Writer)

    Note over A,DB: T0 - Transaction A starts (READ COMMITTED)
    A->>DB: SELECT balance (id=1)
    DB-->>A: Returns 1000

    Note over B,DB: T1 - Transaction B starts
    B->>DB: UPDATE balance -200 (id=1)
    B->>DB: COMMIT
    Note over DB: Balance now = 800

    Note over A,DB: T2 - Transaction A reads again
    A->>DB: SELECT balance (id=1)
    DB-->>A: Returns 800 (different from first read)

    Note over A: Same transaction, two different results → Non-Repeatable Read
```

---

## ✅ Fixing It

Use **REPEATABLE READ** isolation level:

```java
@Transactional(isolation = Isolation.REPEATABLE_READ)
```

Now Transaction A will always see **the same snapshot of data** during its transaction.

---

⚡ Would you like me to continue next with **Phantom Read** in the exact same way (MySQL + Spring Boot + diagram with timeline)?