---
notion_page_id: 3f5db6aa-17a8-816a-92d0-e1262be715f1
---

Yes 👍 a **banking example** is actually one of the classic ways to understand the **Factory Pattern**.  
Let’s build a small example:

---

## 🎯 Problem

A bank offers **different types of accounts**:

- **Savings Account** (with interest rate, minimum balance)
    
- **Current Account** (with overdraft facility)
    
- **Fixed Deposit Account** (with maturity period, interest rate)
    

👉 Instead of the customer (client) directly creating objects like `new SavingsAccount()`, `new CurrentAccount()`, etc.,  
we will create a **Factory (`AccountFactory`)** that decides which account object to give based on the customer’s request.

---

## ✅ Code Example (Java)

```java
// Step 1: Abstract Product
abstract class BankAccount {
    String accountNumber;
    String holderName;

    public BankAccount(String accountNumber, String holderName) {
        this.accountNumber = accountNumber;
        this.holderName = holderName;
    }

    abstract void accountType();
    abstract void features();
}

// Step 2: Concrete Products
class SavingsAccount extends BankAccount {
    double interestRate;

    public SavingsAccount(String accountNumber, String holderName, double interestRate) {
        super(accountNumber, holderName);
        this.interestRate = interestRate;
    }

    @Override
    void accountType() {
        System.out.println("This is a Savings Account");
    }

    @Override
    void features() {
        System.out.println("Interest Rate: " + interestRate + "%, Minimum Balance required.");
    }
}

class CurrentAccount extends BankAccount {
    double overdraftLimit;

    public CurrentAccount(String accountNumber, String holderName, double overdraftLimit) {
        super(accountNumber, holderName);
        this.overdraftLimit = overdraftLimit;
    }

    @Override
    void accountType() {
        System.out.println("This is a Current Account");
    }

    @Override
    void features() {
        System.out.println("Overdraft Limit: " + overdraftLimit);
    }
}

class FixedDepositAccount extends BankAccount {
    int tenureYears;
    double fdRate;

    public FixedDepositAccount(String accountNumber, String holderName, int tenureYears, double fdRate) {
        super(accountNumber, holderName);
        this.tenureYears = tenureYears;
        this.fdRate = fdRate;
    }

    @Override
    void accountType() {
        System.out.println("This is a Fixed Deposit Account");
    }

    @Override
    void features() {
        System.out.println("FD Rate: " + fdRate + "%, Tenure: " + tenureYears + " years");
    }
}

// Step 3: Factory Class
class AccountFactory {
    public static BankAccount createAccount(String type, String accNo, String holder) {
        switch (type.toLowerCase()) {
            case "savings":
                return new SavingsAccount(accNo, holder, 4.5);
            case "current":
                return new CurrentAccount(accNo, holder, 50000);
            case "fd":
                return new FixedDepositAccount(accNo, holder, 5, 6.5);
            default:
                throw new IllegalArgumentException("Unknown account type");
        }
    }
}

// Step 4: Client
public class BankCustomer {
    public static void main(String[] args) {
        BankAccount acc1 = AccountFactory.createAccount("savings", "S123", "Nanna");
        acc1.accountType();
        acc1.features();

        BankAccount acc2 = AccountFactory.createAccount("current", "C456", "Sai");
        acc2.accountType();
        acc2.features();

        BankAccount acc3 = AccountFactory.createAccount("fd", "F789", "Ravi");
        acc3.accountType();
        acc3.features();
    }
}
```

---

## 🔑 Explanation

- **BankAccount (abstract class)** → Common contract (accountNumber, holderName, methods).
    
- **SavingsAccount, CurrentAccount, FixedDepositAccount** → Concrete implementations.
    
- **AccountFactory** → Factory that hides object creation logic.
    
- **BankCustomer (client)** → Simply requests an account by type, no need to know which class to instantiate.
    

---

👉 This way, if tomorrow the bank introduces **CryptoAccount**, only the `AccountFactory` and new class needs updating, not the client.

Would you like me to also show you a **Factory Method with Interfaces instead of Abstract Class** for this banking example (more flexible, like how `DriverManager.getConnection()` works)?