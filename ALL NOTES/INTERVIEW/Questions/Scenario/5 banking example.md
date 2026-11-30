---
notion_page_id: 3f5db6aa-17a8-81dc-b70e-d43224161ef4
---
Haan, Flyweight Design Pattern ek banking application mein use ho sakta hai, khaas kar jab aapko large number of similar objects ke saath kaam karna ho jo memory-intensive hain. Banking systems mein, Flyweight pattern ka use specific scenarios mein memory optimization aur performance improvement ke liye kiya ja sakta hai. Chaliye isko banking application ke context mein detail se samjhte hain, ek real-world scenario ke saath, aur step-by-step implementation dekhte hain, including bina Flyweight ke kya hota aur Flyweight ke baad kaise improve hota hai.

### Banking Application Mein Flyweight Kab Use Hota Hai?

Banking applications mein Flyweight pattern tab useful hota hai jab:

- Aapke system mein bahut saare objects hain jo common data share kar sakte hain, jaise account types, transaction templates, ya currency formats.
- Memory usage kam karna ho, kyunki banking systems large-scale hote hain aur millions of records handle karte hain (e.g., transactions ya customer profiles).
- Objects ke creation aur storage ka cost high ho, aur aap sharing ke through efficiency badhana chahte hain.

**Example Scenario:** Ek banking application mein "Transaction Types" (jaise Deposit, Withdrawal, Transfer) ke objects create karne hain. Har transaction type ka apna metadata hota hai (jaise type name, description, fee structure), jo same rehta hai sab transactions ke liye jo us type ke hain. Agar har transaction ek separate object rakhe, toh yeh metadata duplicate hoga, jo memory waste karega.

### Konsa Problem Solve Karta Hai?

- **Memory Waste:** Agar aap har transaction ke liye pura metadata (type, description, fees) store karte hain, toh millions transactions ke liye memory usage bohot badh jata hai. Example: Ek bank mein 10 million transactions hain, aur har transaction mein 100 bytes metadata duplicate hai, toh 1 GB RAM waste ho sakti hai.
- **Performance Overhead:** Har transaction ke liye naya object banane mein CPU aur memory resources lagte hain, jo system ko slow kar sakta hai.
- **Scalability:** Large datasets ke saath kaam karte waqt (jaise audit logs ya transaction history), bina optimization ke application crash ya slow ho sakti hai.

Flyweight se, common metadata (intrinsic state) ko share karke memory save ki jaati hai, aur unique details (extrinsic state, jaise amount, date) alag se pass kiye jaate hain.

### Bina Flyweight Ke Kya Code Rehta Hai?

Bina Flyweight ke, har transaction object pura data store karta hai, including common metadata. Yeh memory inefficient hai.

**Code Example (Bina Flyweight):**

```java 
public class Transaction {
    private String transactionType; // Common: e.g., "Deposit"
    private String description; // Common: e.g., "Cash deposit to account"
    private double feeRate; // Common: e.g., 0.01 for withdrawals
    private double amount; // Unique
    private String date; // Unique
    private String accountId; // Unique

    public Transaction(String transactionType, String description, double feeRate, double amount, String date, String accountId) {
        this.transactionType = transactionType;
        this.description = description;
        this.feeRate = feeRate;
        this.amount = amount;
        this.date = date;
        this.accountId = accountId;
    }

    public void process() {
        double fee = amount * feeRate;
        System.out.println("Processing " + transactionType + ": " + description + 
                           ", Amount: " + amount + ", Fee: " + fee + ", Account: " + accountId + ", Date: " + date);
    }
}

// Client Code
public class BankingSystem {
    private List<Transaction> transactions = new ArrayList<>();

    public void addTransaction(String type, String description, double feeRate, double amount, String date, String accountId) {
        Transaction transaction = new Transaction(type, description, feeRate, amount, date, accountId);
        transactions.add(transaction);
    }

    public void processAll() {
        for (Transaction t : transactions) {
            t.process();
        }
    }

    public static void main(String[] args) {
        BankingSystem bank = new BankingSystem();
        // Adding transactions (same type, description, feeRate repeated)
        bank.addTransaction("Deposit", "Cash deposit to account", 0.0, 1000.0, "2025-08-27", "ACC123");
        bank.addTransaction("Deposit", "Cash deposit to account", 0.0, 2000.0, "2025-08-27", "ACC456");
        bank.addTransaction("Withdrawal", "Cash withdrawal from account", 0.01, 500.0, "2025-08-27", "ACC123");
        bank.processAll();
    }
}
```

**Problems:**

- Har transaction object mein transactionType, description, aur feeRate duplicate store hote hain, jo memory waste karta hai (e.g., "Deposit" ka metadata har Deposit transaction mein repeat hota hai).
- 1 million transactions ke liye, agar metadata 100 bytes hai, toh ~100 MB extra RAM use hoti hai.
- Object creation slow hota hai kyunki har baar pura object ban raha hai.

### Flyweight Use Karne Ke Baad Kya Code Rehta Hai?

Flyweight ke saath, common metadata (intrinsic state: transactionType, description, feeRate) ko ek shared object (TransactionTypeFlyweight) mein store kiya jata hai, aur unique details (extrinsic state: amount, date, accountId) alag se pass kiye jaate hain. Ek factory class shared flyweights manage karta hai.

example 


```java 
public interface TransactionTypeFlyweight {
    void process(double amount, String date, String accountId); // Extrinsic state passed
}
```


```java
public class ConcreteTransactionType implements TransactionTypeFlyweight {
    private String transactionType; // Intrinsic
    private String description; // Intrinsic
    private double feeRate; // Intrinsic

    public ConcreteTransactionType(String transactionType, String description, double feeRate) {
        this.transactionType = transactionType;
        this.description = description;
        this.feeRate = feeRate;
    }

    @Override
    public void process(double amount, String date, String accountId) {
        double fee = amount * feeRate;
        System.out.println("Processing " + transactionType + ": " + description + 
                           ", Amount: " + amount + ", Fee: " + fee + ", Account: " + accountId + ", Date: " + date);
    }
}

```


```java
public class TransactionTypeFactory {
    private static Map<String, TransactionTypeFlyweight> flyweights = new HashMap<>();

    public static TransactionTypeFlyweight getTransactionType(String transactionType, String description, double feeRate) {
        String key = transactionType + "-" + description + "-" + feeRate; // Unique key
        TransactionTypeFlyweight flyweight = flyweights.get(key);
        if (flyweight == null) {
            flyweight = new ConcreteTransactionType(transactionType, description, feeRate);
            flyweights.put(key, flyweight);
            System.out.println("Created new flyweight for: " + transactionType);
        }
        return flyweight;
    }
}
```


```java
public class Transaction {
    private TransactionTypeFlyweight flyweight; // Shared
    private double amount; // Extrinsic
    private String date; // Extrinsic
    private String accountId; // Extrinsic

    public Transaction(TransactionTypeFlyweight flyweight, double amount, String date, String accountId) {
        this.flyweight = flyweight;
        this.amount = amount;
        this.date = date;
        this.accountId = accountId;
    }

    public void process() {
        flyweight.process(amount, date, accountId);
    }
}
```

```java
public class BankingSystem {
    private List<Transaction> transactions = new ArrayList<>();

    public void addTransaction(String type, String description, double feeRate, double amount, String date, String accountId) {
        TransactionTypeFlyweight flyweight = TransactionTypeFactory.getTransactionType(type, description, feeRate);
        Transaction transaction = new Transaction(flyweight, amount, date, accountId);
        transactions.add(transaction);
    }

    public void processAll() {
        for (Transaction t : transactions) {
            t.process();
        }
    }

    public static void main(String[] args) {
        BankingSystem bank = new BankingSystem();
        bank.addTransaction("Deposit", "Cash deposit to account", 0.0, 1000.0, "2025-08-27", "ACC123");
        bank.addTransaction("Deposit", "Cash deposit to account", 0.0, 2000.0, "2025-08-27", "ACC456");
        bank.addTransaction("Withdrawal", "Cash withdrawal from account", 0.01, 500.0, "2025-08-27", "ACC123");
        bank.processAll();
    }
}

```

o/p 
```text 
Created new flyweight for: Deposit
Created new flyweight for: Withdrawal
Processing Deposit: Cash deposit to account, Amount: 1000.0, Fee: 0.0, Account: ACC123, Date: 2025-08-27
Processing Deposit: Cash deposit to account, Amount: 2000.0, Fee: 0.0, Account: ACC456, Date: 2025-08-27
Processing Withdrawal: Cash withdrawal from account, Amount: 500.0, Fee: 5.0, Account: ACC123, Date: 2025-08-27
```

### Fayde of Flyweight in Banking Context

- **Memory Savings:** Deposit transactions ka metadata (type, description, feeRate) ek hi TransactionTypeFlyweight object mein store hota hai, jo sab Deposit transactions share karte hain. 1 million Deposits ke liye bhi sirf ek flyweight banta hai.
- **Performance:** Flyweight factory caching karta hai, toh object creation ka overhead kam hota hai.
- **Scalability:** Large-scale banking systems mein, jahaan millions transactions hote hain, yeh memory aur CPU usage ko significantly kam karta hai.
- **Maintainability:** Naya transaction type add karna asaan hai; bas factory mein handle ho jayega.

### Step-by-Step Implementation Process

1. **Identify States:**
    - Intrinsic: transactionType, description, feeRate (shared across transactions of same type).
    - Extrinsic: amount, date, accountId (unique per transaction).
2. **Create Flyweight Interface:** TransactionTypeFlyweight banaya jo process method define karta hai, extrinsic state as parameters leta hai.
3. **Create Concrete Flyweight:** ConcreteTransactionType intrinsic state store karta hai aur processing logic implement karta hai.
4. **Create Flyweight Factory:** TransactionTypeFactory shared flyweights manage karta hai using HashMap, same type ke liye ek hi flyweight return karta hai.
5. **Create Transaction Class:** Yeh context hai jo flyweight aur extrinsic state hold karta hai, aur process method call karta hai.
6. **Client (BankingSystem):** Factory se flyweight le, Transaction objects banaye, aur process kare.

### Rules for Flyweight in Banking

- **Immutability:** Flyweights (ConcreteTransactionType) immutable hone chahiye, taaki shared instances safe rahein.
- **Factory Use:** Hamesha factory se flyweights lein taaki sharing ensure ho.
- **Separate Intrinsic/Extrinsic:** Intrinsic state flyweight mein, extrinsic state context mein rakhein.
- **Thread-Safety:** Factory mein HashMap ko ConcurrentHashMap se replace karein agar multi-threaded environment hai.
- **Minimal Flyweight Creation:** Sirf unique combinations ke liye flyweights banayein (key-based caching).
- **Validation:** Factory mein invalid inputs check karein (jaise empty type ya negative feeRate).

### Components in Banking Example

- **Flyweight Interface:** TransactionTypeFlyweight (defines process method).
- **Concrete Flyweight:** ConcreteTransactionType (holds intrinsic state: type, description, feeRate).
- **Flyweight Factory:** TransactionTypeFactory (manages shared flyweights using HashMap).
- **Context/Client:** Transaction (holds flyweight and extrinsic state), BankingSystem (manages transactions and calls process).

### Real-World Banking Example

Flyweight banking mein aur bhi use ho sakta hai:

- **Currency Formatting:** Har currency (INR, USD) ka formatting (symbol, decimal places) shared flyweight mein store ho sakta hai, jabki amount aur account extrinsic honge.
- **Account Type Metadata:** Savings, Current, Fixed Deposit ke rules (interest rate, min balance) shared flyweights mein rakhe ja sakte hain.
- **Audit Log Templates:** Transaction logs ke liye standard templates (jaise "Credit: {amount} to {account}") flyweights mein store ho sakte hain.

Yeh pattern large datasets wale banking systems mein (jaise transaction processing ya reporting) memory aur performance optimize karta hai. Agar aapko specific banking module ya aur detailed code chahiye, toh batayein!
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

