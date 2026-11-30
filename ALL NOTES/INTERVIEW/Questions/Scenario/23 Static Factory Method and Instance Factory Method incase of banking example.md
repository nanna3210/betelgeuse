---
notion_page_id: 3f5db6aa-17a8-8130-9fec-dfdb2e9b01e9
---

Got it 👍 Let’s take **Banking Example** and explain both **Static Factory Method** and **Instance Factory Method** clearly:

---

## 1. **Static Factory Method**

- Here, the factory method itself is **static**.
    
- You don’t need to create an object of the factory class.
    
- You just call the method directly using the class name.
    
- Used in many real-world APIs like `DriverManager.getConnection()`.
    

👉 **Example:**

```java
// Common interface
interface BankAccount {
    void accountType();
}

// Different products
class SavingsAccount implements BankAccount {
    @Override
    public void accountType() {
        System.out.println("This is a Savings Account");
    }
}

class CurrentAccount implements BankAccount {
    @Override
    public void accountType() {
        System.out.println("This is a Current Account");
    }
}

// Static Factory Class
class BankAccountFactory {
    // Static Factory Method
    public static BankAccount getAccount(String type) {
        if ("SAVINGS".equalsIgnoreCase(type)) {
            return new SavingsAccount();
        } else if ("CURRENT".equalsIgnoreCase(type)) {
            return new CurrentAccount();
        }
        throw new IllegalArgumentException("Invalid Account Type: " + type);
    }
}

// Client
public class BankingApp {
    public static void main(String[] args) {
        BankAccount acc1 = BankAccountFactory.getAccount("SAVINGS");  // no need new Factory()
        acc1.accountType();

        BankAccount acc2 = BankAccountFactory.getAccount("CURRENT");
        acc2.accountType();
    }
}
```

✅ Advantage: Simple, no need to create factory object.  
❌ Limitation: Harder to extend/customize behavior without modifying factory code.

---

## 2. **Instance Factory Method**

- Here, you must **first create an object** of the factory class.
    
- Then call its instance method to get the object you need.
    
- Often used when factory itself holds configuration (like interest rates, region-specific rules, etc.).
    

👉 **Example:**

```java
// Common interface
interface Loan {
    void loanType();
}

class HomeLoan implements Loan {
    @Override
    public void loanType() {
        System.out.println("This is a Home Loan");
    }
}

class CarLoan implements Loan {
    @Override
    public void loanType() {
        System.out.println("This is a Car Loan");
    }
}

// Instance Factory Class
class LoanFactory {
    private String bankRegion; // config data

    // Constructor injection of config
    public LoanFactory(String bankRegion) {
        this.bankRegion = bankRegion;
    }

    // Instance factory method
    public Loan getLoan(String type) {
        if ("HOME".equalsIgnoreCase(type)) {
            System.out.println("Region: " + bankRegion);
            return new HomeLoan();
        } else if ("CAR".equalsIgnoreCase(type)) {
            System.out.println("Region: " + bankRegion);
            return new CarLoan();
        }
        throw new IllegalArgumentException("Invalid Loan Type: " + type);
    }
}

// Client
public class LoanCustomer {
    public static void main(String[] args) {
        LoanFactory factory = new LoanFactory("India Branch");

        Loan l1 = factory.getLoan("HOME"); // requires factory instance
        l1.loanType();

        Loan l2 = factory.getLoan("CAR");
        l2.loanType();
    }
}
```

✅ Advantage: Factory can have state/config, good for dependency injection frameworks (Spring uses this).  
❌ Slightly more boilerplate (need to create factory instance).

---

🔑 **Summary**

- **Factory Method** → A single method that returns an object (can be static or instance).
    
- **Static Factory Method** → Utility-style, no factory object needed (e.g., `DriverManager.getConnection()`).
    
- **Instance Factory Method** → Needs factory object, allows customization/configuration (used heavily in **Spring beans**).
    

---

Would you like me to also show you **how Spring uses both static and instance factory methods in `beans.xml`** style config? That will connect it to real-world enterprise banking apps 🚀
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

