---
notion_page_id: 3f5db6aa-17a8-812a-b173-f02f27a960f3
---
Good question 👍

Let’s break it down step by step.

You want to model **BankAccount** with variations like `SavingsBankAccount`, `FixedDepositAccount`, and `CurrentAccount` — each having its own properties and behaviors.

---

## 1. **Modeling the domain**

At the **domain model level** (OOP design), you can use **inheritance** or **composition + interfaces**.

### Using Inheritance

```java
public abstract class BankAccount {
    protected String accountNumber;
    protected String accountHolderName;
    protected double balance;

    public abstract void deposit(double amount);
    public abstract void withdraw(double amount);
    public abstract double calculateInterest();
}
```

Then extend it:

```java
public class SavingsBankAccount extends BankAccount {
    private double interestRate;

    @Override
    public void deposit(double amount) {
        balance += amount;
    }

    @Override
    public void withdraw(double amount) {
        balance -= amount;
    }

    @Override
    public double calculateInterest() {
        return balance * interestRate;
    }
}
```

```java
public class FixedDepositAccount extends BankAccount {
    private double fixedDepositRate;
    private int tenure;

    @Override
    public void deposit(double amount) {
        throw new UnsupportedOperationException("Deposit not allowed in FD once opened");
    }

    @Override
    public void withdraw(double amount) {
        throw new UnsupportedOperationException("Withdraw not allowed before maturity");
    }

    @Override
    public double calculateInterest() {
        return balance * fixedDepositRate * tenure;
    }
}
```

```java
public class CurrentAccount extends BankAccount {
    private double overdraftLimit;

    @Override
    public void deposit(double amount) {
        balance += amount;
    }

    @Override
    public void withdraw(double amount) {
        if (balance + overdraftLimit >= amount) {
            balance -= amount;
        } else {
            throw new RuntimeException("Exceeds overdraft limit");
        }
    }

    @Override
    public double calculateInterest() {
        return 0; // usually no interest
    }
}
```

---

## 2. **Which Design Pattern?**

This depends on how you want to create and use these accounts in your Spring Boot app:

1. **Factory Method Pattern**  
    If account creation varies based on type (Savings/FD/Current), use a factory:
    
    ```java
    public class BankAccountFactory {
        public static BankAccount createAccount(String type) {
            return switch (type.toLowerCase()) {
                case "savings" -> new SavingsBankAccount();
                case "fd" -> new FixedDepositAccount();
                case "current" -> new CurrentAccount();
                default -> throw new IllegalArgumentException("Unknown account type");
            };
        }
    }
    ```
    
    ✅ Good when creation logic varies and you don’t want to expose `new` everywhere.
    

---

2. **Strategy Pattern**  
    If behaviors like **interest calculation** differ but you want to keep account classes simpler, you can extract strategies:
    
    ```java
    public interface InterestCalculationStrategy {
        double calculate(double balance, int tenure);
    }
    
    public class SavingsInterestStrategy implements InterestCalculationStrategy {
        @Override
        public double calculate(double balance, int tenure) {
            return balance * 0.04; // 4% interest
        }
    }
    ```
    
    Then inject into account:
    
    ```java
    public class SavingsBankAccount extends BankAccount {
        private final InterestCalculationStrategy strategy;
    
        public SavingsBankAccount(InterestCalculationStrategy strategy) {
            this.strategy = strategy;
        }
    
        @Override
        public double calculateInterest() {
            return strategy.calculate(balance, 0);
        }
    }
    ```
    
    ✅ Good when behavior changes often or needs to be configured dynamically (Spring Beans).
    

---

3. **Template Method Pattern**  
    If the workflow is similar (deposit → update balance → audit log), but steps differ slightly, you can define a **template** in the base class and override hooks in subclasses.
    

---

## 3. **Best for Spring Boot app**

- **Factory Method / Factory Bean** → for account creation (e.g., REST API takes `"accountType": "savings"`, factory builds correct object).
    
- **Strategy Pattern** → for pluggable logic like interest calculation, overdraft policies, fees, etc.
    
- **Template Method** → if you want to standardize workflows with minor variations.
    

👉 A combination of **Factory + Strategy** is the most common in banking applications.

- Use **Factory** to instantiate the right account type.
    
- Use **Strategy** to inject policies (interest, withdrawal, charges) via Spring Beans (makes it testable and configurable).
    

---

Do you want me to **sketch a Spring Boot REST example** where you can create an account (via Factory) and calculate interest (via Strategy), so it’s closer to how you’ll actually code it?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

