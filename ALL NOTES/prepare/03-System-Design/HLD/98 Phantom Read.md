---
notion_page_id: 3f5db6aa-17a8-81e6-85dc-ebe05d02c490
---

Perfect 🚀 Now let’s do the **Phantom Read** case with the same structured answer:

- ✅ MySQL SQL example
    
- ✅ Spring Boot code
    
- ✅ Timeline diagram
    

---

# 🟡 Phantom Read

---

## 📖 Definition

A **Phantom Read** happens when **a transaction re-executes a query with the same condition and sees new rows** inserted/updated by another transaction in between.

Unlike Non-Repeatable Read (which is about the **same row changing**), Phantom Read is about **new or missing rows appearing**.

---

## 🗄️ MySQL Example

```sql
-- Transaction A (Reader)
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;

-- T1: First read
SELECT * FROM accounts WHERE balance > 500;
-- Suppose it returns 2 rows (id=1, id=2)

-- Transaction B (Writer) in parallel
START TRANSACTION;
INSERT INTO accounts (id, balance) VALUES (3, 600);
COMMIT; -- new row committed

-- T2: Transaction A runs the same query again
SELECT * FROM accounts WHERE balance > 500;
-- Now it returns 3 rows (id=1, id=2, id=3)

-- Same query, different number of rows = Phantom Read
COMMIT;
```

👉 At **REPEATABLE READ**, you can still get **phantom rows**. Only **SERIALIZABLE** prevents them.

---

## 🏗️ Spring Boot Example

### Transaction A (Reader – experiences phantom read)

```java
@Service
public class TransactionAService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional(isolation = Isolation.REPEATABLE_READ) // allows phantom read
    public void readWithPhantom() {
        System.out.println("First query:");
        List<Account> firstRead = accountRepository.findByBalanceGreaterThan(500.0);
        firstRead.forEach(acc -> System.out.println(acc.getId() + " -> " + acc.getBalance()));

        try {
            Thread.sleep(10000); // wait so Transaction B can insert
        } catch (InterruptedException e) {
            e.printStackTrace();
        }

        System.out.println("Second query:");
        List<Account> secondRead = accountRepository.findByBalanceGreaterThan(500.0);
        secondRead.forEach(acc -> System.out.println(acc.getId() + " -> " + acc.getBalance()));
    }
}
```

---

### Transaction B (Writer – inserts a new row)

```java
@Service
public class TransactionBService {

    @Autowired
    private AccountRepository accountRepository;

    @Transactional
    public void insertAccount(Long id, double balance) {
        Account acc = new Account();
        acc.setId(id);
        acc.setBalance(balance);
        accountRepository.save(acc);
    }
}
```

---

### Repository

```java
public interface AccountRepository extends JpaRepository<Account, Long> {
    List<Account> findByBalanceGreaterThan(Double balance);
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

    @GetMapping("/phantom")
    public void phantomRead() {
        transactionAService.readWithPhantom();
    }

    @PostMapping("/insert/{id}/{balance}")
    public String insert(@PathVariable Long id, @PathVariable double balance) {
        transactionBService.insertAccount(id, balance);
        return "Inserted account " + id;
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

    Note over A,DB: T0 - Transaction A starts (REPEATABLE READ)
    A->>DB: SELECT * FROM accounts WHERE balance > 500
    DB-->>A: Returns rows [id=1, id=2]

    Note over B,DB: T1 - Transaction B starts
    B->>DB: INSERT INTO accounts (id=3, balance=600)
    B->>DB: COMMIT
    Note over DB: New row added

    Note over A,DB: T2 - Transaction A re-runs same query
    A->>DB: SELECT * FROM accounts WHERE balance > 500
    DB-->>A: Returns rows [id=1, id=2, id=3]

    Note over A: New phantom row appeared → Phantom Read
```

---

## ✅ Fixing Phantom Reads

- Use **SERIALIZABLE isolation level**:
    

```java
@Transactional(isolation = Isolation.SERIALIZABLE)
```

This ensures queries behave like transactions are executed **one after another** → no phantoms.

---

⚡ Now you have **Dirty Read**, **Non-Repeatable Read**, and **Phantom Read** explained with **MySQL + Spring Boot + Timeline Diagrams**.

👉 Do you also want me to prepare a **comparison diagram showing which isolation level prevents which issue** (like a visual summary of the table we made earlier)?

**Setup**:

- Isolation: `REPEATABLE_READ` (default in MySQL InnoDB).
    
- Transaction A queries a set of rows by condition. Transaction B inserts a new row that matches the condition.
    

### Console Output (Transaction A):

`First query: Account 1 -> 600.0 Account 2 -> 700.0  ... meanwhile Transaction B inserts new row (id=3, balance=900) ...  Second query: Account 1 -> 600.0 Account 2 -> 700.0 Account 3 -> 900.0   <-- phantom row appears`

👉 Problem: Same query condition returned **extra rows** on re-execution.