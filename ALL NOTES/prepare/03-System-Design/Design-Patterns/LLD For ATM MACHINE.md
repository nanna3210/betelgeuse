---
notion_page_id: 3f5db6aa-17a8-81f0-bed9-d9284efa6104
---
Here’s a **clean Low-Level Design (LLD) of an ATM Machine** — structured the way interviewers expect (especially for backend/system design rounds).

---

# 🧠 1. What is an ATM System?

An ATM allows users to:

- Withdraw cash
    
- Check balance
    
- Deposit money
    
- Change PIN
    

---

# 🏗️ 2. High-Level Flow

```mermaid
flowchart TD
A[Insert Card] --> B[Authenticate PIN]
B --> C{Valid?}
C -- No --> D[Reject Card]
C -- Yes --> E[Select Operation]
E --> F[Withdraw / Deposit / Balance]
F --> G[Update Bank System]
G --> H[Print Receipt]
H --> I[Eject Card]
```

---

# 🧩 3. Core Entities (Classes)

## 🔑 Main Classes

### 1. ATM

```java
class ATM {
    private ATMState currentState;
    private CashDispenser cashDispenser;
    private CardReader cardReader;
    private Screen screen;

    public void setState(ATMState state) {
        this.currentState = state;
    }
}
```

---

### 2. Card

```java
class Card {
    private String cardNumber;
    private String expiryDate;
    private int pin;
}
```

---

### 3. Account

```java
class Account {
    private String accountNumber;
    private double balance;

    public void debit(double amount) {
        balance -= amount;
    }

    public void credit(double amount) {
        balance += amount;
    }
}
```

---

### 4. BankService (Important 🔥)

```java
interface BankService {
    boolean authenticate(String cardNumber, int pin);
    double getBalance(String accountNumber);
    void debit(String accountNumber, double amount);
}
```

👉 This connects ATM → Bank backend

---

### 5. Transaction (Abstract)

```java
abstract class Transaction {
    protected String transactionId;
    protected Account account;

    public abstract void execute();
}
```

---

### 6. WithdrawTransaction

```java
class WithdrawTransaction extends Transaction {
    private double amount;

    public void execute() {
        account.debit(amount);
    }
}
```

---

### 7. DepositTransaction

```java
class DepositTransaction extends Transaction {
    private double amount;

    public void execute() {
        account.credit(amount);
    }
}
```

---

# 🎯 4. State Pattern (Very Important 🔥)

ATM behavior changes based on state.

---

## 🧠 ATM States

- IdleState
    
- CardInsertedState
    
- AuthenticatedState
    
- TransactionState
    

---

### ATMState Interface

```java
interface ATMState {
    void insertCard(ATM atm, Card card);
    void enterPin(ATM atm, int pin);
    void selectOperation(ATM atm, String operation);
}
```

---

### Example: IdleState

```java
class IdleState implements ATMState {

    public void insertCard(ATM atm, Card card) {
        System.out.println("Card inserted");
        atm.setState(new CardInsertedState());
    }

    public void enterPin(ATM atm, int pin) {
        System.out.println("Insert card first");
    }

    public void selectOperation(ATM atm, String operation) {}
}
```

---

# 💰 5. Cash Dispenser

```java
class CashDispenser {

    public void dispense(double amount) {
        System.out.println("Dispensing: " + amount);
    }
}
```

---

# 🧾 6. Receipt

```java
class Receipt {
    private String transactionId;
    private double amount;
    private String type;
}
```

---

# 🔄 7. Sequence Flow (Withdraw)

```mermaid
sequenceDiagram
participant User
participant ATM
participant Bank

User->>ATM: Insert Card
ATM->>Bank: Validate Card
User->>ATM: Enter PIN
ATM->>Bank: Authenticate
User->>ATM: Withdraw Request
ATM->>Bank: Check Balance
Bank-->>ATM: OK
ATM->>ATM: Dispense Cash
ATM->>Bank: Deduct Balance
ATM->>User: Show Receipt
```

---

# ⚙️ 8. Important Design Patterns Used

|Pattern|Usage|
|---|---|
|State Pattern|ATM states|
|Strategy Pattern|Transaction types|
|Singleton|ATM instance|
|Factory|Transaction creation|

---

# 💡 9. Real-Time Considerations

- Network failure handling
    
- Cash availability
    
- Security (PIN encryption)
    
- Timeout handling
    
- Fraud detection
    

---

# 🚫 10. Common Mistakes

❌ No state management  
❌ Mixing UI + business logic  
❌ No abstraction for bank service  
❌ No transaction hierarchy

---

# 🎯 Interview Answer (Short & Strong)

> ATM LLD is designed using the State pattern to manage different states like idle, card inserted, and authenticated. Core components include ATM, Card, Account, BankService, and Transaction classes. The system interacts with a bank backend for authentication and balance updates, and handles operations like withdrawal and deposit through specialized transaction classes.

---

# 🧠 Common & Tricky Interview Questions

### 1. Why State Pattern?

👉 Behavior changes based on ATM state

---

### 2. How to handle insufficient balance?

👉 Validate via BankService before transaction

---

### 3. How to handle concurrency?

👉 Lock account during transaction

---

### 4. How to extend for UPI / Cardless?

👉 Add new transaction type (Strategy pattern)

---

---

If you want next level 🔥  
I can show:

✅ **Production-grade ATM design (with DB + microservices)**  
✅ **Thread-safe & concurrent withdrawal handling**  
✅ **Spring Boot implementation of ATM system**