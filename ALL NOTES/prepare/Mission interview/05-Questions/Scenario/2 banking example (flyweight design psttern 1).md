---
notion_page_id: 3f5db6aa-17a8-819b-a280-d64839db9451
---
Very good thinking 👌 — you’re asking: _“Can Flyweight be applied in a **banking application**?”_

👉 **Yes, absolutely** — although Flyweight is more famous in graphics/text apps, the **same idea of sharing objects** applies in domains like banking too, especially when we deal with **large volumes of repeating data**.

---

# 🏦 Flyweight in a Banking Application

## 🔹 Where It Can Be Used

1. **Customer Profile Data**
    
    - Banks may have millions of accounts, but many customers share **common attributes**:
        
        - Account type (`SAVINGS`, `CURRENT`, `LOAN`)
            
        - Branch details
            
        - IFSC codes / Bank codes
            
    - Instead of storing these strings for each customer object, we can reuse shared `AccountType` and `Branch` objects.
        
2. **Transaction Types**
    
    - A bank processes millions of transactions: deposits, withdrawals, transfers, bill payments.
        
    - Each transaction object doesn’t need to store its **type description** repeatedly.
        
    - Use Flyweight to store one `TransactionType` object and reference it from many transactions.
        
3. **Currency Representation**
    
    - Instead of creating new objects for `USD`, `EUR`, `INR` every time, store a shared flyweight for each currency.
        
    - Transactions only keep the extrinsic part (amount, date, account).
        

---

## 🔹 Example: Bank Transaction

### Without Flyweight

Each transaction stores:

- Type (`Deposit`)
    
- Description (`Cash Deposit`)
    
- Currency (`INR`)
    
- Account ID, Amount, Date
    

👉 If you have **1 million transactions**, you have **1 million copies** of "Deposit", "INR", etc.

---

### With Flyweight

- Create one shared object for each **TransactionType** (`Deposit`, `Withdrawal`, `Transfer`).
    
- Create one shared object for each **Currency** (`INR`, `USD`, `EUR`).
    
- Each transaction only stores **extrinsic data**: `Account ID, Amount, Date`.
    

👉 Memory drastically reduced because "Deposit", "Withdrawal", "INR" are stored once.

---

## 🔹 Simple Code (Conceptual Example in Java)

```java
// Flyweight
class TransactionType {
    private String name;   // intrinsic
    private String description;

    public TransactionType(String name, String description) {
        this.name = name;
        this.description = description;
    }
    public String getName() { return name; }
}

// Flyweight Factory
class TransactionTypeFactory {
    private static Map<String, TransactionType> cache = new HashMap<>();

    public static TransactionType getTransactionType(String name, String desc) {
        return cache.computeIfAbsent(name, k -> new TransactionType(name, desc));
    }
}

// Transaction object (uses extrinsic data)
class Transaction {
    private TransactionType type; // intrinsic (shared)
    private String accountId;     // extrinsic
    private double amount;        // extrinsic
    private String date;          // extrinsic

    public Transaction(String accountId, double amount, String date, TransactionType type) {
        this.accountId = accountId;
        this.amount = amount;
        this.date = date;
        this.type = type;
    }
}
```

### Usage

```java
TransactionType depositType = TransactionTypeFactory.getTransactionType("Deposit", "Cash deposit");

Transaction t1 = new Transaction("ACC123", 5000, "2025-08-26", depositType);
Transaction t2 = new Transaction("ACC456", 10000, "2025-08-26", depositType); // same object reused!
```

---

## 🔹 Benefit

- Only **1 `TransactionType` object** for "Deposit", no matter how many deposit transactions.
    
- Saves a huge amount of memory when processing millions of transactions.
    

---

✅ **Answer:** Yes, Flyweight can be used in a **banking application** to optimize memory when you have **millions of repeating objects**, such as account types, transaction types, currencies, and branch details. It saves memory by storing shared (intrinsic) data once and separating it from unique (extrinsic) data.

---

👉 Would you like me to also show you **a UML diagram of this banking Flyweight example** (Transaction ↔ TransactionType) so you can easily explain it in interviews?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

