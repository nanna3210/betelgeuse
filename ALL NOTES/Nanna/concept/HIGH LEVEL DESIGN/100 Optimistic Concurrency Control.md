---
notion_page_id: 3f5db6aa-17a8-8185-b734-f7815187bb00
---
Perfect 👌 Let’s **simplify Optimistic Concurrency Control (OCC)** step by step.  
We’ll use **time markers (T1, T2, …)** and **transactions (TA, TB)**.  
No pessimistic locking mention — only OCC.

---

# 🔹 Optimistic Concurrency Control (OCC)

### Idea:

- Every row in DB has a **version number**.
    
- Each transaction reads data **with version**.
    
- At commit, DB checks if the version is still the same.
    
    - If yes → update succeeds, version is incremented.
        
    - If no → conflict → transaction rollback.
        

---

## 🧾 Example Table: `accounts`

|id|balance|version|
|---|---|---|
|1|1000|1|

---

## 📖 Step-by-Step Timeline

### **T1**

- **TA** (Transaction A) reads account  
    → balance = 1000, version = 1
    
- **TB** (Transaction B) also reads account  
    → balance = 1000, version = 1
    

---

### **T2**

- **TA** plans to withdraw 100 → new balance = 900 (local, not in DB yet).
    
- **TB** plans to deposit 50 → new balance = 1050 (local).
    

---

### **T3**

- **TA commits**
    
    - DB checks version = 1 (matches).
        
    - Update succeeds → balance=900, version=2.
        

---

### **T4**

- **TB tries to commit**
    
    - DB checks version = 1 (expected).
        
    - But row is now version=2.
        
    - Conflict → DB rejects TB.
        

✅ Result: Only **TA** succeeds. TB must **retry**.

---

## 🖼️ Sequence Diagram (with T1–T4)

```mermaid
sequenceDiagram
    autonumber
    participant TA as Transaction A
    participant DB as Database
    participant TB as Transaction B

    Note over DB: Initial: Balance=1000, Version=1

    Note over TA,TB: T1 - Both read the row
    TA->>DB: Read balance=1000, version=1
    TB->>DB: Read balance=1000, version=1

    Note over TA,TB: T2 - Work locally
    TA->>TA: Withdraw 100 → 900 (local, version=1)
    TB->>TB: Deposit 50 → 1050 (local, version=1)

    Note over TA: T3 - TA commits
    TA->>DB: Update balance=900 if version=1
    DB-->>TA: Success, version=2

    Note over TB: T4 - TB commits
    TB->>DB: Update balance=1050 if version=1
    DB-->>TB: Fail, version mismatch (expected 1, found 2)
    TB-->>DB: Rollback
```

---

## 🛠️ MySQL Code

```sql
-- T1: Both TA and TB read
SELECT balance, version FROM accounts WHERE id = 1;

-- T2: Local changes (not applied yet)

-- T3: TA commits
UPDATE accounts 
SET balance = 900, version = version + 1
WHERE id = 1 AND version = 1;
-- success → balance=900, version=2

-- T4: TB tries to commit
UPDATE accounts 
SET balance = 1050, version = version + 1
WHERE id = 1 AND version = 1;
-- fails → 0 rows updated (because version=2)
```

---

## 🏗️ Spring Boot (JPA with @Version)

```java
@Entity
public class Account {
    @Id
    private Long id;

    private Double balance;

    @Version   // OCC handled automatically
    private Integer version;
}
```

### Service

```java
@Transactional
public void withdraw(Long id, double amount) {
    Account acc = repo.findById(id).orElseThrow();
    acc.setBalance(acc.getBalance() - amount);
    repo.save(acc); // fails if version changed
}

@Transactional
public void deposit(Long id, double amount) {
    Account acc = repo.findById(id).orElseThrow();
    acc.setBalance(acc.getBalance() + amount);
    repo.save(acc); // fails if version changed
}
```

➡️ If two transactions clash, Spring/Hibernate will throw  
`OptimisticLockException`.

---

✅ **Simple Summary**

- OCC = “Check version before writing.”
    
- If **versions match** → commit succeeds.
    
- If **versions don’t match** → rollback & retry.
    

---

Would you like me to now also **add the expected Spring Boot console outputs** (like “TA committed”, “TB failed with OptimisticLockException”), so you can see exactly what happens at runtime?