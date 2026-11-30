---
notion_page_id: 3f5db6aa-17a8-815c-ba6f-c2a3810caca5
---
Builder Design Pattern ko director ke saath implement karne ke liye hum ek complex banking application ka example banayenge. Director ka use tab hota hai jab hume predefined construction sequences chahiye, jaise alag-alag types ke bank accounts (Savings, Current, Fixed Deposit) ke liye specific configurations banani ho. Director builder ko guide karta hai aur construction process ko control karta hai, jisse client code aur bhi simple ho jata hai.

Niche hum ek banking application ka example dete hain jisme BankAccount class hai, aur hum director ke through teen types ke accounts banayenge: Savings, Current, aur Fixed Deposit. Har account ke liye specific rules honge (jaise Savings mein interest rate mandatory, Current mein overdraft limit, aur Fixed Deposit mein tenure). Code Java mein hoga, aur hum step-by-step builder pattern with director implement karenge.


```java
public class BankAccount {
    private final String accountNumber; // Required
    private final String ownerName; // Required
    private final double balance; // Optional, default 0
    private final String accountType; // Required
    private final double interestRate; // Optional, for Savings
    private final double overdraftLimit; // Optional, for Current
    private final int tenureMonths; // Optional, for Fixed Deposit

    // Private constructor, only accessible via Builder
    private BankAccount(Builder builder) {
        this.accountNumber = builder.accountNumber;
        this.ownerName = builder.ownerName;
        this.balance = builder.balance;
        this.accountType = builder.accountType;
        this.interestRate = builder.interestRate;
        this.overdraftLimit = builder.overdraftLimit;
        this.tenureMonths = builder.tenureMonths;
    }

    // Getters
    public String getAccountNumber() { return accountNumber; }
    public String getOwnerName() { return ownerName; }
    public double getBalance() { return balance; }
    public String getAccountType() { return accountType; }
    public double getInterestRate() { return interestRate; }
    public double getOverdraftLimit() { return overdraftLimit; }
    public int getTenureMonths() { return tenureMonths; }

    // Builder class
    public static class Builder {
        private final String accountNumber;
        private final String ownerName;
        private double balance = 0.0;
        private String accountType = "savings";
        private double interestRate = 0.0;
        private double overdraftLimit = 0.0;
        private int tenureMonths = 0;

        // Constructor for required fields
        public Builder(String accountNumber, String ownerName) {
            this.accountNumber = accountNumber;
            this.ownerName = ownerName;
        }

        // Fluent setters for optional fields
        public Builder balance(double balance) {
            this.balance = balance;
            return this;
        }

        public Builder accountType(String accountType) {
            this.accountType = accountType;
            return this;
        }

        public Builder interestRate(double interestRate) {
            this.interestRate = interestRate;
            return this;
        }

        public Builder overdraftLimit(double overdraftLimit) {
            this.overdraftLimit = overdraftLimit;
            return this;
        }

        public Builder tenureMonths(int tenureMonths) {
            this.tenureMonths = tenureMonths;
            return this;
        }

        // Build method with validation
        public BankAccount build() {
            if (accountType.equals("savings") && interestRate <= 0) {
                throw new IllegalStateException("Savings account must have a positive interest rate");
            }
            if (accountType.equals("current") && overdraftLimit <= 0) {
                throw new IllegalStateException("Current account must have a positive overdraft limit");
            }
            if (accountType.equals("fixed") && tenureMonths <= 0) {
                throw new IllegalStateException("Fixed Deposit must have a tenure greater than 0");
            }
            return new BankAccount(this);
        }
    }
}
```

```java
public class AccountDirector {
    // Method to construct a Savings Account
    public BankAccount constructSavingsAccount(BankAccount.Builder builder, double balance, double interestRate) {
        return builder
                .accountType("savings")
                .balance(balance)
                .interestRate(interestRate)
                .build();
    }

    // Method to construct a Current Account
    public BankAccount constructCurrentAccount(BankAccount.Builder builder, double balance, double overdraftLimit) {
        return builder
                .accountType("current")
                .balance(balance)
                .overdraftLimit(overdraftLimit)
                .build();
    }

    // Method to construct a Fixed Deposit Account
    public BankAccount constructFixedDepositAccount(BankAccount.Builder builder, double balance, int tenureMonths) {
        return builder
                .accountType("fixed")
                .balance(balance)
                .tenureMonths(tenureMonths)
                .interestRate(6.0) // Default interest rate for Fixed Deposit
                .build();
    }
}
```

```java
public class Main {
    public static void main(String[] args) {
        AccountDirector director = new AccountDirector();

        // Create Savings Account
        BankAccount.Builder savingsBuilder = new BankAccount.Builder("SA123456", "Rahul Sharma");
        BankAccount savingsAccount = director.constructSavingsAccount(savingsBuilder, 1000.0, 4.5);
        System.out.println("Savings Account: " + savingsAccount.getAccountNumber() + ", Type: " + 
                savingsAccount.getAccountType() + ", Balance: " + savingsAccount.getBalance() + 
                ", Interest Rate: " + savingsAccount.getInterestRate());

        // Create Current Account
        BankAccount.Builder currentBuilder = new BankAccount.Builder("CA789012", "Priya Singh");
        BankAccount currentAccount = director.constructCurrentAccount(currentBuilder, 5000.0, 2000.0);
        System.out.println("Current Account: " + currentAccount.getAccountNumber() + ", Type: " + 
                currentAccount.getAccountType() + ", Balance: " + currentAccount.getBalance() + 
                ", Overdraft Limit: " + currentAccount.getOverdraftLimit());

        // Create Fixed Deposit Account
        BankAccount.Builder fixedBuilder = new BankAccount.Builder("FD345678", "Amit Patel");
        BankAccount fixedAccount = director.constructFixedDepositAccount(fixedBuilder, 10000.0, 36);
        System.out.println("Fixed Deposit Account: " + fixedAccount.getAccountNumber() + ", Type: " + 
                fixedAccount.getAccountType() + ", Balance: " + fixedAccount.getBalance() + 
                ", Tenure: " + fixedAccount.getTenureMonths() + " months");
    }
}
```

### Explanation (Without Mentioning Artifacts)

Is example mein, humne teen classes banayi:

1. **BankAccount**: Yeh product class hai jisme saare fields hain (accountNumber, ownerName, balance, accountType, interestRate, overdraftLimit, tenureMonths). Builder class iske andar hai jo step-by-step construction karta hai aur validations (jaise savings ke liye interest rate mandatory) lagata hai.
2. **AccountDirector**: Yeh director class hai jo predefined construction sequences ko handle karta hai. Har account type ke liye alag method hai (constructSavingsAccount, constructCurrentAccount, constructFixedDepositAccount). Yeh builder ko guide karta hai.
3. **Main**: Yeh client code hai jo director aur builder ka use karke alag-alag accounts banata hai.

**Fayde**:

- Director ke wajah se client code simple hai; client ko bas required parameters dena hai, baki director handle karta hai.
- Validations builder mein hain, jisse invalid objects nahi ban sakte.
- Code extensible hai; naya account type (jaise NRI account) add karna asaan hai, bas director mein naya method add karein.
- Fluent interface (builder methods chaining) se code readable hai.
Output:
```text
Savings Account: SA123456, Type: savings, Balance: 1000.0, Interest Rate: 4.5
Current Account: CA789012, Type: current, Balance: 5000.0, Overdraft Limit: 2000.0
Fixed Deposit Account: FD345678, Type: fixed, Balance: 10000.0, Tenure: 36 months

```

Yeh implementation complex banking scenarios ke liye perfect hai, jahaan multiple account types ke liye fixed construction logic chahiye. Director ke use se hum construction process ko centralize kar sakte hain, aur builder ke through flexibility maintain kar sakte hain.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

